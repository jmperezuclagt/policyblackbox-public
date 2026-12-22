#!/usr/bin/env python3
"""
SPD / benefits master scraper — best-effort Cursor Chrome pipeline.

Goal: for each known source URL (and optionally rediscovered candidates), fetch
the page/PDF through every recovery path we have, extract basic life / AD&D
amounts when present, and write structured JSONL. DB writes are OFF by default.

INPUT SOURCES (any mix)
  1) policyblackbox_links.csv  — ~1.3k source URLs (multi-employer = "databases")
  2) policyblackbox_sources.csv — employer+figure+url rows
  3) JSONL candidates          — {employer_name, candidate_url, id?}
  4) --from-master-unverified  — pull formula/no_data high-likelihood from Supabase

RECOVERY ORDER (per URL)
  1. Direct PDF download (curl/urllib + pypdf) if URL looks like a PDF
  2. Playwright Chromium render (JS / Cloudflare interstitial)
  3. Wayback Machine CDX → snapshot render
  4. (optional, --rediscover) Brave → Google → Bing → Wikipedia path guesses
  5. (optional, --job-postings) Career/job-board pages for Life Insurance
     checkbox tags → coverage EXISTS + TYPE only (tier ≤ 3, never amounts)

ANTI-BLOCK
  Per-domain delay + concurrency cap, robots.txt respect, stealth UA,
  backoff on 403/429/CAPTCHA, never hammer a fighting domain.
  No proxies — if a domain stays blocked, skip.

EXTRACTION
  Regex heuristics always run (amount / multiple / carrier cues).
  If ANTHROPIC_API_KEY is set, Haiku does structured extraction on top.

USAGE
  # Re-fetch the ~1.3k known links (PDFs first)
  python3 spd_master_scraper.py \\
      --links-csv ~/Documents/policyblackbox_links.csv \\
      --out ../../chrome_agent_out/spd_links.jsonl \\
      --prefer-pdf --limit 50 --resume

  # Multi-employer "database" links only (employer_count >= 2)
  python3 spd_master_scraper.py \\
      --links-csv ~/Documents/policyblackbox_links.csv \\
      --multi-employer-only \\
      --out ../../chrome_agent_out/spd_databases.jsonl --resume

  # Unverified master rows (needs SB_TOKEN / SUPABASE_MGMT_TOKEN)
  python3 spd_master_scraper.py --from-master-unverified --limit 40 \\
      --rediscover --out ../../chrome_agent_out/spd_unverified.jsonl
"""
from __future__ import annotations

import argparse
import asyncio
import csv
import hashlib
import json
import os
import random
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from urllib.parse import urlparse
from urllib.robotparser import RobotFileParser

from playwright.async_api import async_playwright, TimeoutError as PWTimeout

try:
    from pypdf import PdfReader
    import io
except ImportError:
    PdfReader = None

try:
    from anthropic import AsyncAnthropic
except ImportError:
    AsyncAnthropic = None

# Reuse helpers from chrome_benefit_agent when available
_HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(_HERE / "chrome_agent"))
try:
    from job_posting_enricher import enrich_employer as enrich_job_postings  # type: ignore
except Exception:
    enrich_job_postings = None  # type: ignore

try:
    from chrome_benefit_agent import (  # type: ignore
        UA,
        STEALTH_INIT_SCRIPT,
        BLOCK_SIGNALS,
        MAX_TEXT_CHARS,
        DomainLimiter,
        robots_allowed,
        host_skipped,
        wayback_best_snapshot,
        web_search_candidates,
        fetch_pdf_text,
        http_get,
        load_env_local,
        sb_token,
        sql_escape,
        sb_write,
        EXTRACTION_SCHEMA,
        SYSTEM_PROMPT,
    )
except Exception:
    # Minimal fallbacks if import path breaks
    UA = (
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
    )
    STEALTH_INIT_SCRIPT = "Object.defineProperty(navigator, 'webdriver', {get: () => undefined});"
    BLOCK_SIGNALS = re.compile(r"captcha|access denied|cloudflare|verify you are human", re.I)
    MAX_TEXT_CHARS = 40_000

    @dataclass
    class DomainLimiter:
        per_domain_delay: float
        locks: dict = field(default_factory=lambda: defaultdict(asyncio.Lock))
        last_hit: dict = field(default_factory=dict)

        async def wait_turn(self, domain: str):
            async with self.locks[domain]:
                last = self.last_hit.get(domain, 0)
                wait = self.per_domain_delay - (time.monotonic() - last)
                if wait > 0:
                    await asyncio.sleep(wait + random.uniform(0, 0.4))
                self.last_hit[domain] = time.monotonic()

    def robots_allowed(url: str) -> bool:
        return True

    def host_skipped(url: str) -> bool:
        return any(x in urlparse(url).netloc.lower() for x in ("levels.fyi", "glassdoor.com", "linkedin.com"))

    def wayback_best_snapshot(url: str):
        return None

    def load_env_local():
        pass

    def sb_token():
        return os.environ.get("SB_TOKEN") or os.environ.get("SUPABASE_MGMT_TOKEN")

    AsyncAnthropic = None
    EXTRACTION_SCHEMA = None
    SYSTEM_PROMPT = ""

SB_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"

LIFE_RE = re.compile(
    r"(?is)(?:basic\s+)?(?:group\s+)?life(?:\s+insurance|\s+benefit|\s+coverage)?"
    r".{0,80}?"
    r"(?:"
    r"(?P<mult>\d+(?:\.\d+)?)\s*[x×]\s*(?:your\s+)?(?:annual\s+)?(?:base\s+)?"
    r"(?:salary|pay|earnings|compensation|eligible\s+pay)"
    r"|"
    r"(?:of\s+|equal\s+to\s+|coverage\s+(?:of\s+|in\s+the\s+amount\s+of\s+)?|flat\s+)?"
    r"\$\s?(?P<flat>\d{1,3}(?:,\d{3})+|\d{4,7})"
    r")"
)
CAP_RE = re.compile(
    r"(?i)(?:up to|maximum(?:\s+of)?|cap(?:ped)?(?:\s+at)?)\s*\$\s?(\d{1,3}(?:,\d{3})+|\d{4,7})"
)
CARRIER_RE = re.compile(
    r"(?i)\b(MetLife|Prudential|Unum|Lincoln(?:\s+Financial)?|New York Life|"
    r"Guardian|Securian|The Hartford|Hartford|Cigna|Aetna|Voya|Principal|"
    r"Minnesota Life|Sun Life|Reliance Standard|Standard Insurance)\b"
)
PDF_HINT = re.compile(r"\.pdf($|\?|#)", re.I)


def row_key(row: dict) -> str:
    # Prefer stable master id so resume works across empty-URL rediscover rows.
    if row.get("id") is not None:
        return f"id:{row['id']}"
    url = (row.get("candidate_url") or row.get("source_url") or "").strip()
    emp = (row.get("employer_name") or "").strip().lower()
    return hashlib.sha1(f"{emp}|{url}".encode()).hexdigest()


def heuristic_extract(text: str) -> dict:
    out = {
        "basic_life_found": False,
        "salary_multiple": None,
        "flat_amount_usd": None,
        "cap_usd": None,
        "carrier_guess": None,
        "basic_life_text": None,
        "source_tier_guess": "not_found",
    }
    if not text:
        return out
    m = LIFE_RE.search(text)
    if m:
        out["basic_life_found"] = True
        out["basic_life_text"] = m.group(0)[:240]
        if m.groupdict().get("mult"):
            try:
                out["salary_multiple"] = float(m.group("mult"))
            except Exception:
                pass
        if m.groupdict().get("flat"):
            try:
                out["flat_amount_usd"] = float(m.group("flat").replace(",", ""))
            except Exception:
                pass
        out["source_tier_guess"] = "official_document"
    cap = CAP_RE.search(text)
    if cap:
        try:
            out["cap_usd"] = float(cap.group(1).replace(",", ""))
        except Exception:
            pass
    c = CARRIER_RE.search(text)
    if c:
        out["carrier_guess"] = c.group(1)
    # weaker signal
    if not out["basic_life_found"] and re.search(r"(?i)basic\s+life|life\s+insurance", text):
        out["basic_life_found"] = True
        out["basic_life_text"] = "life insurance mentioned (no amount parsed)"
        out["source_tier_guess"] = "reputable_secondary"
    return out


def format_life(h: dict) -> str | None:
    bits = []
    if h.get("salary_multiple") is not None:
        bits.append(f"{h['salary_multiple']}x salary")
    if h.get("flat_amount_usd") is not None:
        bits.append(f"${h['flat_amount_usd']:,.0f} flat")
    if h.get("cap_usd") is not None:
        bits.append(f"cap ${h['cap_usd']:,.0f}")
    if bits:
        return ", ".join(bits)
    return h.get("basic_life_text")


async def render_text(browser, url: str) -> tuple[str | None, str]:
    context = await browser.new_context(
        user_agent=UA,
        viewport={"width": 1440, "height": 900},
        locale="en-US",
        timezone_id="America/Los_Angeles",
        accept_downloads=True,
    )
    await context.add_init_script(STEALTH_INIT_SCRIPT)
    page = await context.new_page()
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=30_000)
        status = resp.status if resp else None
        if status in (403, 429, 503):
            return None, f"http_{status}"
        if status == 404:
            return None, "http_404"
        # PDF navigations sometimes download instead of rendering
        try:
            await page.wait_for_load_state("networkidle", timeout=7_000)
        except PWTimeout:
            pass
        text = await page.locator("body").inner_text()
        if BLOCK_SIGNALS.search(text[:2000]):
            return None, "blocked"
        return text[:MAX_TEXT_CHARS], "ok"
    except PWTimeout:
        return None, "timeout"
    except Exception as e:
        return None, f"error_{type(e).__name__}"
    finally:
        await page.close()
        await context.close()


async def fetch_best(
    browser, limiter: DomainLimiter, url: str, backoff_domains: dict
) -> tuple[str | None, str, str]:
    """Return (text, status, final_url_used)."""
    if not url or host_skipped(url):
        return None, "skipped_host", url
    if not robots_allowed(url):
        return None, "robots_disallowed", url

    domain = urlparse(url).netloc
    if backoff_domains.get(domain, 0) > time.monotonic():
        return None, "skipped_domain_backoff", url

    await limiter.wait_turn(domain)

    # 1) PDF direct
    if PDF_HINT.search(url) or url.lower().endswith(".pdf"):
        text = None
        try:
            text = await asyncio.to_thread(fetch_pdf_text, url)
        except Exception:
            text = None
        if not text and PdfReader is not None:
            try:
                code, raw, _ = http_get(url, timeout=35)
                if code == 200 and raw:
                    reader = PdfReader(io.BytesIO(raw))
                    text = "\n".join((p.extract_text() or "") for p in reader.pages[:50])
            except Exception:
                text = None
        if text:
            return text[:MAX_TEXT_CHARS], "pdf_ok", url

    # 2) Playwright
    text, status = await render_text(browser, url)
    if text:
        return text, status, url
    if status in ("blocked", "http_403", "http_429", "http_503") or (
        status and status.startswith("http_4")
    ):
        backoff_domains[domain] = time.monotonic() + random.uniform(90, 240)

    # 3) Wayback
    snap = await asyncio.to_thread(wayback_best_snapshot, url)
    if snap:
        await limiter.wait_turn("web.archive.org")
        if PDF_HINT.search(url):
            # try PDF bytes via wayback
            try:
                code, raw, _ = http_get(snap, timeout=40)
                if code == 200 and raw and PdfReader is not None:
                    reader = PdfReader(io.BytesIO(raw))
                    text = "\n".join((p.extract_text() or "") for p in reader.pages[:50])
                    if text:
                        return text[:MAX_TEXT_CHARS], "wayback_pdf", snap
            except Exception:
                pass
        text, status = await render_text(browser, snap)
        if text:
            return text, "wayback_ok", snap

    return None, status or "failed", url


async def maybe_llm(client, employer: str, text: str) -> dict | None:
    if client is None or EXTRACTION_SCHEMA is None:
        return None
    try:
        resp = await client.messages.create(
            model="claude-haiku-4-5",
            max_tokens=1024,
            system=SYSTEM_PROMPT or "Extract basic life insurance amounts from the page text only.",
            output_config={"format": {"type": "json_schema", "schema": EXTRACTION_SCHEMA}},
            messages=[{"role": "user", "content": f"Employer: {employer}\n\nPage text:\n{text}"}],
        )
        if resp.stop_reason == "refusal":
            return None
        return json.loads(resp.content[0].text)
    except Exception:
        return None


def load_links_csv(path: str, multi_only: bool, prefer_pdf: bool) -> list[dict]:
    rows = []
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        for r in csv.DictReader(f):
            url = (r.get("source_url") or "").strip()
            if not url:
                continue
            try:
                n = int(r.get("employer_count") or 1)
            except Exception:
                n = 1
            if multi_only and n < 2:
                continue
            employers = [e.strip() for e in (r.get("employers") or "").split(";") if e.strip()]
            # one row per URL; attach primary employer label
            primary = employers[0] if employers else (urlparse(url).netloc or "unknown")
            rows.append(
                {
                    "employer_name": primary,
                    "all_employers": employers,
                    "employer_count": n,
                    "candidate_url": url,
                    "source_url": url,
                    "tiers": r.get("tiers"),
                    "domain": r.get("domain"),
                    "queue": "links_csv",
                    "is_pdf": bool(PDF_HINT.search(url)),
                }
            )
    if prefer_pdf:
        rows.sort(key=lambda x: (0 if x["is_pdf"] else 1, -x["employer_count"]))
    else:
        rows.sort(key=lambda x: -x["employer_count"])
    return rows


def load_sources_csv(path: str) -> list[dict]:
    rows = []
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        for r in csv.DictReader(f):
            url = (r.get("source_url") or "").strip()
            if not url:
                continue
            rows.append(
                {
                    "employer_name": (r.get("employer_name") or "").strip(),
                    "state": r.get("state"),
                    "tier": r.get("tier"),
                    "figure_claimed": r.get("figure"),
                    "candidate_url": url,
                    "source_url": url,
                    "queue": "sources_csv",
                    "is_pdf": bool(PDF_HINT.search(url)),
                }
            )
    return rows


def load_jsonl(path: str) -> list[dict]:
    rows = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            if not r.get("candidate_url") and r.get("source_url"):
                r["candidate_url"] = r["source_url"]
            rows.append(r)
    return rows


def _sb_query(sql: str, tok: str):
    p = subprocess.run(
        [
            "curl",
            "-s",
            "--max-time",
            "115",
            "-X",
            "POST",
            SB_URL,
            "-H",
            f"Authorization: Bearer {tok}",
            "-H",
            "Content-Type: application/json",
            "--data-binary",
            json.dumps({"query": sql}),
        ],
        capture_output=True,
        text=True,
    )
    try:
        data = json.loads(p.stdout)
    except Exception:
        sys.exit(f"bad API response: {p.stdout[:400]}")
    return data


def pull_unverified_master(
    limit: int,
    high_likelihood_only: bool,
    *,
    require_headcount: bool = True,
    skip_attempted: bool = True,
) -> list[dict]:
    """Largest → smallest by employee_count. Skips scrape_attempted by default."""
    tok = sb_token()
    if not tok:
        sys.exit("set SB_TOKEN or SUPABASE_MGMT_TOKEN for --from-master-unverified")
    clauses = [
        "(resolved_source in ('formula','no_data') or resolved_source is null)",
    ]
    if skip_attempted:
        clauses.append("coalesce(scrape_attempted, false) = false")
    if require_headcount:
        clauses.append("employee_count is not null")
    if high_likelihood_only:
        clauses.append("coverage_likelihood_tier = 'high'")
    where = "where " + " and ".join(clauses)
    # Page in chunks — management API / curl can choke on huge single pulls.
    page = min(int(limit), 200)
    out: list[dict] = []
    offset = 0
    while len(out) < int(limit):
        take = min(page, int(limit) - len(out))
        sql = (
            "select id, employer_name, employer_name_norm, carrier_name, employee_count, state, "
            "resolved_source, coverage_likelihood_tier "
            f"from employer_benefit_master {where} "
            "order by employee_count desc nulls last, id asc "
            f"offset {offset} limit {take}"
        )
        data = _sb_query(sql, tok)
        if not isinstance(data, list):
            sys.exit(f"unexpected API response: {data}")
        if not data:
            break
        for r in data:
            out.append(
                {
                    "id": r.get("id"),
                    "employer_name": r.get("employer_name"),
                    "carrier_name": r.get("carrier_name"),
                    "employee_count": r.get("employee_count"),
                    "state": r.get("state"),
                    "resolved_source": r.get("resolved_source"),
                    "coverage_likelihood_tier": r.get("coverage_likelihood_tier"),
                    "candidate_url": None,
                    "queue": "master_unverified",
                    "needs_rediscover": True,
                }
            )
        offset += len(data)
        if len(data) < take:
            break
    return out


def mark_scrape_attempted(ids: list[int], tok: str) -> None:
    """Advance the ranked queue so the next pull skips these employers."""
    ids = [int(i) for i in ids if i is not None]
    if not ids:
        return
    # Chunk updates to keep SQL small.
    for i in range(0, len(ids), 150):
        chunk = ids[i : i + 150]
        id_list = ",".join(str(x) for x in chunk)
        sql = f"update employer_benefit_master set scrape_attempted=true where id in ({id_list});"
        data = _sb_query(sql, tok)
        if data not in ([], None) and not (isinstance(data, list) and len(data) == 0):
            # empty list = success for many mgmt API updates; anything else log
            if isinstance(data, dict) and data.get("message"):
                sys.stderr.write(f"  mark_attempted note: {data}\n")
        time.sleep(0.15)


async def maybe_job_posting_fallback(employer: str, result: dict) -> dict:
    """When SPD/benefits pages fail, check job/career posts for Life tags.

    Caps knowledge at tier 3 (types only) — never amounts from job boards.
    """
    if not employer or enrich_job_postings is None:
        return result
    try:
        jp = await enrich_job_postings(employer, max_pages=5)
    except Exception as e:
        result["job_posting"] = {"status": f"error_{type(e).__name__}"}
        return result
    result["job_posting"] = {k: v for k, v in jp.items() if k != "inspections"}
    if not jp.get("coverage_exists"):
        return result
    # Upgrade exhausted / no_url → confirmed type signal (not an amount match)
    if result.get("status") in (None, "exhausted", "no_url", "fetched_no_life"):
        result["status"] = "job_posting_types"
        result["resolved_source"] = "confirmed_exists"
        types = []
        if jp.get("covers_basic_life"):
            types.append("Basic Life")
        if jp.get("covers_basic_add"):
            types.append("AD&D")
        result["resolved_life"] = (
            "job posting lists: " + ", ".join(types) if types else "job posting lists life benefits"
        )
        result["recovery_path"] = "job_posting"
        if jp.get("evidence_urls"):
            result["final_url"] = jp["evidence_urls"][0]
        result["knowledge_tier_ceiling"] = jp.get("knowledge_tier_ceiling") or 3
    return result


async def process_row(
    row: dict,
    browser,
    limiter: DomainLimiter,
    client,
    out_fh,
    backoff_domains: dict,
    rediscover: bool,
    archive_dir: Path | None,
    job_postings: bool = False,
) -> None:
    employer = row.get("employer_name") or ""
    url = (row.get("candidate_url") or row.get("source_url") or "").strip()
    result = {
        **{k: v for k, v in row.items() if k != "page_text_preview"},
        "status": None,
        "recovery_path": None,
        "final_url": None,
        "text_chars": 0,
        "heuristic": None,
        "llm": None,
        "resolved_life": None,
        "resolved_source": None,
        "carrier_guess": None,
    }

    urls: list[tuple[str, str]] = []
    if url:
        urls.append((url, "direct"))

    # Only search when --rediscover is passed. needs_rediscover on master rows
    # is a hint for callers, not an override (allows turbo queue-clear passes).
    if rediscover and employer and (not url or row.get("needs_rediscover")):
        context = await browser.new_context(
            user_agent=UA,
            viewport={"width": 1440, "height": 900},
            locale="en-US",
            timezone_id="America/Los_Angeles",
        )
        await context.add_init_script(STEALTH_INIT_SCRIPT)
        await limiter.wait_turn("search.brave.com")
        try:
            search_limit = int(os.environ.get("SPD_SEARCH_LIMIT") or "6")
            cands = await web_search_candidates(context, employer, limit=search_limit)
        except Exception:
            cands = []
        await context.close()
        result["rediscover_candidates"] = cands
        for c in cands:
            if not any(c == u for u, _ in urls):
                urls.append((c, "rediscover"))

    if not urls:
        result["status"] = "no_url"
        if job_postings:
            result = await maybe_job_posting_fallback(employer, result)
        out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        out_fh.flush()
        sys.stderr.write(f"  {str(result.get('status')):28} {employer}\n")
        return

    best = None
    for u, label in urls:
        text, status, final = await fetch_best(browser, limiter, u, backoff_domains)
        if not text:
            continue
        h = heuristic_extract(text)
        llm = await maybe_llm(client, employer, text)
        entry = {
            "url": final,
            "label": label,
            "status": status,
            "text": text,
            "heuristic": h,
            "llm": llm,
        }
        # prefer entries with a parsed amount
        score = 0
        if h.get("salary_multiple") or h.get("flat_amount_usd"):
            score += 3
        elif h.get("basic_life_found"):
            score += 1
        if llm and llm.get("basic_life_found") and llm.get("entity_match") == "confirmed":
            score += 4
        if PDF_HINT.search(final or ""):
            score += 1
        entry["score"] = score
        if best is None or score > best["score"]:
            best = entry
        if score >= 4:
            break

    if not best:
        result["status"] = "exhausted"
        if job_postings:
            result = await maybe_job_posting_fallback(employer, result)
        out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        out_fh.flush()
        sys.stderr.write(f"  {str(result.get('status')):28} {employer}\n")
        return

    h = best["heuristic"]
    llm = best.get("llm")
    result["final_url"] = best["url"]
    result["recovery_path"] = best["label"]
    result["fetch_status"] = best["status"]
    result["text_chars"] = len(best["text"])
    result["heuristic"] = {k: v for k, v in h.items() if k != "basic_life_text"} | {
        "basic_life_text": (h.get("basic_life_text") or "")[:300]
    }
    result["carrier_guess"] = h.get("carrier_guess")
    result["page_text_preview"] = best["text"][:1500]

    if llm and llm.get("entity_match") == "confirmed" and llm.get("basic_life_found"):
        result["llm"] = llm
        tier = llm.get("source_tier")
        result["resolved_source"] = "web_v1" if tier == "official_document" else "web_v2"
        bits = []
        if llm.get("salary_multiple"):
            bits.append(f"{llm['salary_multiple']}x salary")
        if llm.get("flat_amount_usd"):
            bits.append(f"${llm['flat_amount_usd']:,.0f} flat")
        if llm.get("cap_usd"):
            bits.append(f"cap ${llm['cap_usd']:,.0f}")
        life = ", ".join(bits) or llm.get("basic_life_text")
        result["resolved_life"] = (
            life if result["resolved_source"] == "web_v1" else f"reported, unverified: {life}"
        )
        result["status"] = "matched_llm"
    elif h.get("salary_multiple") is not None or h.get("flat_amount_usd") is not None:
        result["resolved_source"] = "web_v1"
        result["resolved_life"] = format_life(h)
        result["status"] = "matched_heuristic"
    elif h.get("basic_life_found"):
        result["resolved_source"] = "confirmed_exists"
        result["resolved_life"] = h.get("basic_life_text")
        result["status"] = "confirmed_exists"
    else:
        result["status"] = "fetched_no_life"

    if archive_dir and best["text"] and result["status"].startswith("matched"):
        archive_dir.mkdir(parents=True, exist_ok=True)
        slug = re.sub(r"[^a-z0-9]+", "_", employer.lower())[:60] or "unknown"
        (archive_dir / f"{slug}.txt").write_text(best["text"][:200_000], encoding="utf-8")

    out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
    out_fh.flush()
    sys.stderr.write(f"  {result['status']:28} {employer}\n")


def write_db(results_path: str, token: str, *, allow_heuristic_flats: bool = False):
    """Conservative write into employer_benefit_master when id present.

    Default safety:
      - matched_llm: always eligible
      - matched_heuristic salary-multiple: eligible
      - matched_heuristic flat: only if sane ($10k–$5M, round $1k) AND
        --allow-heuristic-flats was passed
      - job_posting_types / confirmed_exists: never written as amounts
    """
    # Import locally to avoid circulars if review helper missing
    try:
        from review_spd_results import is_safe_to_write
    except Exception:
        is_safe_to_write = None  # type: ignore

    n = 0
    skipped = 0
    with open(results_path) as f:
        for line in f:
            r = json.loads(line)
            if r.get("status") not in ("matched_llm", "matched_heuristic"):
                continue
            if r.get("id") is None or not r.get("resolved_life") or not r.get("final_url"):
                continue
            if is_safe_to_write:
                ok, reason = is_safe_to_write(r)
                if not ok:
                    skipped += 1
                    sys.stderr.write(f"  SKIP id={r.get('id')} {reason}\n")
                    continue
                if reason == "heuristic_flat_sane" and not allow_heuristic_flats:
                    skipped += 1
                    sys.stderr.write(
                        f"  SKIP id={r.get('id')} need --allow-heuristic-flats ({r.get('resolved_life')})\n"
                    )
                    continue
            src = r["resolved_source"]
            col = "v1_source_url" if src == "web_v1" else "v2_source_url"
            sql = (
                f"update employer_benefit_master set "
                f"resolved_source='{src}', "
                f"resolved_life='{sql_escape(r['resolved_life'])}', "
                f"{col}='{sql_escape(r['final_url'])}' "
                f"where id={int(r['id'])};"
            )
            out = sb_write(sql, token)
            if out != []:
                sys.stderr.write(f"  WRITE NOTE id={r['id']}: {out}\n")
            n += 1
            time.sleep(2.5)
    sys.stderr.write(f"wrote {n} rows (skipped {skipped})\n")


async def main_async(args):
    load_env_local()
    rows: list[dict] = []
    if args.links_csv:
        rows.extend(load_links_csv(args.links_csv, args.multi_employer_only, args.prefer_pdf))
    if args.sources_csv:
        rows.extend(load_sources_csv(args.sources_csv))
    if args.input:
        rows.extend(load_jsonl(args.input))
    if args.from_master_unverified:
        pull_n = args.limit or 100
        rows.extend(
            pull_unverified_master(
                pull_n,
                high_likelihood_only=args.high_likelihood_only,
                require_headcount=not args.include_null_headcount,
                skip_attempted=not args.include_attempted,
            )
        )
        if rows:
            sys.stderr.write(
                f"pulled {len(rows)} unverified (largest→smallest); "
                f"top headcount={rows[0].get('employee_count')} "
                f"({rows[0].get('employer_name')})\n"
            )

    # resume
    done = set()
    if args.resume and Path(args.out).exists():
        with open(args.out) as f:
            for line in f:
                try:
                    done.add(row_key(json.loads(line)))
                except Exception:
                    pass
        sys.stderr.write(f"resume: {len(done)} already done\n")

    filtered = []
    for r in rows:
        if row_key(r) in done:
            continue
        filtered.append(r)
        if args.limit and len(filtered) >= args.limit:
            break
    sys.stderr.write(f"{len(filtered)} rows to process\n")
    if not filtered:
        return

    # Turbo queue-clear: no browser when only marking JSONL (no search/job tags).
    if getattr(args, "turbo_fast", False):
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        with open(args.out, "a", encoding="utf-8") as out_fh:
            for r in filtered:
                result = {
                    **{k: v for k, v in r.items() if k != "page_text_preview"},
                    "status": "no_url",
                    "recovery_path": None,
                    "final_url": None,
                    "text_chars": 0,
                    "heuristic": None,
                    "llm": None,
                    "resolved_life": None,
                    "resolved_source": None,
                    "carrier_guess": None,
                }
                out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        from collections import Counter

        with open(args.out) as f:
            statuses = [json.loads(l).get("status") for l in f if l.strip()]
        sys.stderr.write(f"\nDONE turbo_fast {dict(Counter(statuses))}\n")
        return

    api_key = os.environ.get("ANTHROPIC_API_KEY")
    client = AsyncAnthropic(api_key=api_key) if (api_key and AsyncAnthropic) else None
    sys.stderr.write("LLM: ON\n" if client else "LLM: OFF (heuristics only)\n")

    limiter = DomainLimiter(per_domain_delay=args.per_domain_delay)
    backoff: dict = {}
    sem = asyncio.Semaphore(args.concurrency)
    archive = Path(args.archive_dir) if args.archive_dir else None
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)

    async with async_playwright() as pw:
        browser = await pw.chromium.launch(
            headless=not args.headful,
            args=["--disable-blink-features=AutomationControlled"],
        )
        with open(args.out, "a", encoding="utf-8") as out_fh:

            async def guarded(row):
                async with sem:
                    await process_row(
                        row,
                        browser,
                        limiter,
                        client,
                        out_fh,
                        backoff,
                        args.rediscover,
                        archive,
                        job_postings=args.job_postings,
                    )

            await asyncio.gather(*(guarded(r) for r in filtered))
        await browser.close()

    # Advance ranked queue so next batch is the next-largest unscanned set.
    if args.from_master_unverified and not args.no_mark_attempted:
        tok = sb_token()
        if tok:
            ids = [r.get("id") for r in filtered if r.get("id") is not None]
            mark_scrape_attempted(ids, tok)
            sys.stderr.write(f"marked scrape_attempted=true for {len(ids)} ids\n")

    from collections import Counter

    with open(args.out) as f:
        statuses = [json.loads(l).get("status") for l in f if l.strip()]
    sys.stderr.write(f"\nDONE {dict(Counter(statuses))}\n")

    if args.write_db:
        tok = sb_token()
        if not tok:
            sys.exit("need SB_TOKEN for --write-db")
        write_db(args.out, tok, allow_heuristic_flats=args.allow_heuristic_flats)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--links-csv", help="policyblackbox_links.csv path")
    ap.add_argument("--sources-csv", help="policyblackbox_sources.csv path")
    ap.add_argument("--input", help="JSONL candidates")
    ap.add_argument("--from-master-unverified", action="store_true")
    ap.add_argument("--high-likelihood-only", action="store_true")
    ap.add_argument(
        "--include-null-headcount",
        action="store_true",
        help="include employers with null employee_count (default: ranked headcount only)",
    )
    ap.add_argument(
        "--include-attempted",
        action="store_true",
        help="do not filter scrape_attempted=true (default: skip already attempted)",
    )
    ap.add_argument(
        "--no-mark-attempted",
        action="store_true",
        help="do not set scrape_attempted after processing master rows",
    )
    ap.add_argument("--multi-employer-only", action="store_true", help="links with employer_count>=2")
    ap.add_argument("--prefer-pdf", action="store_true")
    ap.add_argument("--rediscover", action="store_true", help="search for URLs when missing/blocked")
    ap.add_argument(
        "--job-postings",
        action="store_true",
        help="on miss, scan career/job pages for Life Insurance tags (tier≤3, never amounts)",
    )
    ap.add_argument("--out", required=True)
    ap.add_argument("--archive-dir", help="save matched page text dumps")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--concurrency", type=int, default=4)
    ap.add_argument("--per-domain-delay", type=float, default=3.0)
    ap.add_argument("--headful", action="store_true")
    ap.add_argument("--resume", action="store_true")
    ap.add_argument(
        "--turbo-fast",
        action="store_true",
        help="skip Playwright; write no_url JSONL only (queue-clear sprint)",
    )
    ap.add_argument("--write-db", action="store_true")
    ap.add_argument(
        "--allow-heuristic-flats",
        action="store_true",
        help="with --write-db, allow sane heuristic flat $ amounts (default: multiples + LLM only)",
    )
    args = ap.parse_args()
    if not any([args.links_csv, args.sources_csv, args.input, args.from_master_unverified]):
        ap.error("provide --links-csv and/or --sources-csv and/or --input and/or --from-master-unverified")
    asyncio.run(main_async(args))


if __name__ == "__main__":
    main()

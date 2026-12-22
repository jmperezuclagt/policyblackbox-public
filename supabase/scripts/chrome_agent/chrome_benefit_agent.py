#!/usr/bin/env python3
"""
Policy Blackbox — Playwright Chrome benefit agent.

Handles all three recovery queues from classify_manifest_urls.py:

  1) http_404        — try Wayback CDX → snapshot fetch; else DuckDuckGo rediscovery
  2) http_403        — render with Chromium (JS/Cloudflare challenges)
  3) placeholder     — search for a real official benefits/SPD URL, then fetch

Does NOT write to Supabase unless --write-db (and SB_TOKEN / SUPABASE_MGMT_TOKEN).
LLM extraction is optional: if ANTHROPIC_API_KEY is set, Haiku extracts structured
life amounts; otherwise the agent still records fetched text + candidate URLs.

Reuse of spd_browser_scraper.py patterns: stealth init, domain limiter, robots.txt,
PDF via curl+pypdf, append-only JSONL, --resume.

USAGE
  # classify first
  python3 classify_manifest_urls.py --workers 20

  # recover 404s
  python3 chrome_benefit_agent.py \\
      --input ../../chrome_agent_queues/http_404.jsonl \\
      --out ../../chrome_agent_out/404_results.jsonl --mode 404

  # render 403s
  python3 chrome_benefit_agent.py \\
      --input ../../chrome_agent_queues/http_403.jsonl \\
      --out ../../chrome_agent_out/403_results.jsonl --mode 403

  # rediscover placeholders (start small!)
  python3 chrome_benefit_agent.py \\
      --input ../../chrome_agent_queues/placeholder.jsonl \\
      --out ../../chrome_agent_out/placeholder_results.jsonl \\
      --mode placeholder --limit 25
"""
from __future__ import annotations

import argparse
import asyncio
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

SB_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)

STEALTH_INIT_SCRIPT = """
Object.defineProperty(navigator, 'webdriver', { get: () => undefined });
Object.defineProperty(navigator, 'plugins', { get: () => [1, 2, 3, 4, 5] });
Object.defineProperty(navigator, 'languages', { get: () => ['en-US', 'en'] });
window.chrome = { runtime: {} };
"""

BLOCK_SIGNALS = re.compile(
    r"verify you are human|captcha|access denied|request blocked|"
    r"unusual traffic|attention required.{0,20}cloudflare|checking your browser",
    re.I,
)

SKIP_HOST_FRAGMENTS = (
    "levels.fyi",
    "glassdoor.com",
    "indeed.com",
    "linkedin.com",
    "ziprecruiter.com",
    "monster.com",
    "comparably.com",
    "zippia.com",
    "teamblind.com",
    "reddit.com",
    "quora.com",
    "wikipedia.org",
    "youtube.com",
    "facebook.com",
    "twitter.com",
    "x.com",
    "google.com",
    "support.google.com",
    "docs.google.com",
    "apple.com",
    "microsoft.com",
)

MAX_TEXT_CHARS = 40_000

EXTRACTION_SCHEMA = {
    "type": "object",
    "properties": {
        "entity_match": {
            "type": "string",
            "enum": ["confirmed", "namesake_mismatch", "cannot_determine"],
        },
        "basic_life_found": {"type": "boolean"},
        "basic_life_text": {"type": ["string", "null"]},
        "salary_multiple": {"type": ["number", "null"]},
        "flat_amount_usd": {"type": ["number", "null"]},
        "cap_usd": {"type": ["number", "null"]},
        "source_tier": {
            "type": "string",
            "enum": ["official_document", "reputable_secondary", "not_found"],
        },
    },
    "required": [
        "entity_match",
        "basic_life_found",
        "basic_life_text",
        "salary_multiple",
        "flat_amount_usd",
        "cap_usd",
        "source_tier",
    ],
    "additionalProperties": False,
}

SYSTEM_PROMPT = (
    "You extract basic life insurance benefit amounts for employer benefit records. "
    "Ground every field ONLY in the page text — never use outside knowledge. "
    "If the page is not about the named employer or has no basic life figure, say so."
)


@dataclass
class DomainLimiter:
    per_domain_delay: float
    locks: dict = field(default_factory=lambda: defaultdict(asyncio.Lock))
    last_hit: dict = field(default_factory=dict)

    async def wait_turn(self, domain: str):
        lock = self.locks[domain]
        async with lock:
            last = self.last_hit.get(domain, 0)
            wait = self.per_domain_delay - (time.monotonic() - last)
            if wait > 0:
                await asyncio.sleep(wait + random.uniform(0, 0.5))
            self.last_hit[domain] = time.monotonic()


_robots_cache: dict = {}


def robots_allowed(url: str) -> bool:
    parsed = urlparse(url)
    base = f"{parsed.scheme}://{parsed.netloc}"
    if base not in _robots_cache:
        rp = RobotFileParser()
        rp.set_url(base + "/robots.txt")
        try:
            rp.read()
        except Exception:
            _robots_cache[base] = None
        else:
            _robots_cache[base] = rp
    rp = _robots_cache[base]
    return True if rp is None else rp.can_fetch(UA, url)


def host_skipped(url: str) -> bool:
    host = urlparse(url).netloc.lower()
    return any(frag in host for frag in SKIP_HOST_FRAGMENTS)


def http_get(url: str, timeout: int = 25) -> tuple[int | None, bytes | None, str]:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "*/*"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, resp.read(), resp.geturl()
    except urllib.error.HTTPError as e:
        try:
            body = e.read()
        except Exception:
            body = None
        return e.code, body, url
    except Exception as e:
        return None, None, f"error:{type(e).__name__}"


def fetch_pdf_text(url: str, timeout: int = 30) -> str | None:
    if PdfReader is None:
        return None
    code, raw, _ = http_get(url, timeout=timeout)
    if code != 200 or not raw:
        return None
    try:
        reader = PdfReader(io.BytesIO(raw))
        return "\n".join((p.extract_text() or "") for p in reader.pages[:40])
    except Exception:
        return None


def wayback_best_snapshot(url: str) -> str | None:
    """Use Wayback CDX API to find the most recent 200 snapshot of url."""
    qs = urllib.parse.urlencode(
        {
            "url": url,
            "output": "json",
            "fl": "timestamp,original,statuscode",
            "filter": "statuscode:200",
            "limit": 5,
            "fastLatest": "true",
        }
    )
    api = f"https://web.archive.org/cdx/search/cdx?{qs}"
    code, raw, _ = http_get(api, timeout=20)
    if code != 200 or not raw:
        return None
    try:
        data = json.loads(raw.decode("utf-8", errors="replace"))
    except Exception:
        return None
    if not data or len(data) < 2:
        return None
    # rows after header
    for row in reversed(data[1:]):
        if len(row) >= 2:
            ts, original = row[0], row[1]
            return f"https://web.archive.org/web/{ts}/{original}"
    return None


async def fetch_rendered_text(context, url: str) -> tuple[str | None, str, int | None]:
    page = await context.new_page()
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=30_000)
        status = resp.status if resp is not None else None
        if status in (403, 429, 503):
            return None, f"http_{status}", status
        if status == 404:
            return None, "http_404", 404
        try:
            await page.wait_for_load_state("networkidle", timeout=8_000)
        except PWTimeout:
            pass
        text = await page.locator("body").inner_text()
        if BLOCK_SIGNALS.search(text[:2000]):
            return None, "blocked", status
        return text[:MAX_TEXT_CHARS], "ok", status
    except PWTimeout:
        return None, "timeout", None
    except Exception as e:
        return None, f"error_{type(e).__name__}", None
    finally:
        await page.close()


def decode_bing_redirect(href: str) -> str | None:
    """Bing wraps results as /ck/a?...&u=a1<base64url>. Decode to the real URL."""
    try:
        qs = urllib.parse.parse_qs(urlparse(href).query)
        raw = (qs.get("u") or [None])[0]
        if not raw:
            return None
        if raw.startswith("a1"):
            raw = raw[2:]
        # base64url
        pad = "=" * (-len(raw) % 4)
        import base64

        decoded = base64.urlsafe_b64decode(raw + pad).decode("utf-8", errors="replace")
        if decoded.startswith("http"):
            return decoded
    except Exception:
        return None
    return None


def wikipedia_official_website(employer_name: str) -> str | None:
    """Resolve an official website via Wikipedia REST summary + Wikidata P856."""
    wiki_ua = {
        "User-Agent": "PolicyBlackboxChromeAgent/1.0 (employer-benefit-research; contact: local)",
        "Accept": "application/json",
    }

    def wiki_get(url: str):
        req = urllib.request.Request(url, headers=wiki_ua)
        try:
            with urllib.request.urlopen(req, timeout=15) as resp:
                return resp.status, resp.read()
        except Exception:
            return None, None

    search_url = "https://en.wikipedia.org/w/api.php?" + urllib.parse.urlencode(
        {
            "action": "opensearch",
            "search": employer_name,
            "limit": 1,
            "namespace": 0,
            "format": "json",
        }
    )
    code, raw = wiki_get(search_url)
    if code != 200 or not raw:
        return None
    try:
        data = json.loads(raw.decode("utf-8", errors="replace"))
        titles = data[1] if isinstance(data, list) and len(data) > 1 else []
        if not titles:
            return None
        title = titles[0]
    except Exception:
        return None

    summary_url = "https://en.wikipedia.org/api/rest_v1/page/summary/" + urllib.parse.quote(
        title.replace(" ", "_")
    )
    code, raw = wiki_get(summary_url)
    if code != 200 or not raw:
        return None
    try:
        summary = json.loads(raw.decode("utf-8", errors="replace"))
        qid = (summary.get("wikibase_item") or "").strip()
    except Exception:
        return None
    if not qid:
        return None

    wd_url = f"https://www.wikidata.org/wiki/Special:EntityData/{qid}.json"
    code, raw = wiki_get(wd_url)
    if code != 200 or not raw:
        return None
    try:
        ent = json.loads(raw.decode("utf-8", errors="replace"))
        claims = ent["entities"][qid]["claims"]
        for snak in claims.get("P856", []):
            val = snak.get("mainsnak", {}).get("datavalue", {}).get("value")
            if val and str(val).startswith("http"):
                return str(val).rstrip("/")
    except Exception:
        return None
    return None


COMMON_BENEFIT_PATHS = (
    "/careers/benefits",
    "/careers/benefits/",
    "/careers/benefits/us-employee-benefits",
    "/benefits",
    "/benefits/",
    "/about/careers/benefits",
    "/en/careers/benefits",
    "/human-resources/benefits",
    "/hr/benefits",
    "/employees/benefits",
    "/total-rewards",
    "/us-employee-benefits",
    "/company/benefits",
)


def guess_benefit_urls(official_site: str) -> list[str]:
    parsed = urlparse(official_site)
    host = parsed.netloc.removeprefix("www.")
    scheme = parsed.scheme or "https"
    # Prefer corporate. first — often hosts US benefits pages (ExxonMobil pattern).
    bases = [
        f"{scheme}://corporate.{host}",
        f"{scheme}://www.{host}",
        f"{scheme}://{host}",
    ]
    # de-dupe bases
    seen_b = set()
    bases_u = []
    for b in bases:
        if b not in seen_b:
            seen_b.add(b)
            bases_u.append(b)

    priority_paths = (
        "/careers/benefits/us-employee-benefits",
        "/careers/benefits",
        "/careers/benefits/",
        "/benefits",
        "/total-rewards",
        "/us-employee-benefits",
        "/company/benefits",
        "/human-resources/benefits",
    )
    out: list[str] = []
    for base in bases_u:
        for path in priority_paths:
            out.append(base.rstrip("/") + path)
    # homepage last as weak fallback
    out.extend(bases_u)
    seen = set()
    uniq = []
    for u in out:
        if u not in seen:
            seen.add(u)
            uniq.append(u)
    return uniq[:12]  # hard cap — Playwright fetches are expensive


async def harvest_benefit_links(context, site_url: str, limit: int = 8) -> list[str]:
    """Open the official homepage and collect on-site links that look like benefits docs."""
    page = await context.new_page()
    found: list[str] = []
    try:
        resp = await page.goto(site_url, wait_until="domcontentloaded", timeout=25_000)
        if resp is None or resp.status >= 400:
            return found
        hrefs = await page.eval_on_selector_all(
            "a[href]",
            "els => els.map(e => e.href)",
        )
        site_host = urlparse(site_url).netloc.lower().removeprefix("www.")
        root = site_host.split(".")[0]
        for href in hrefs:
            if not href or not href.startswith("http"):
                continue
            if host_skipped(href):
                continue
            h = urlparse(href).netloc.lower().removeprefix("www.")
            # same site or corporate.* sibling only
            if h != site_host and not h.endswith("." + site_host) and root not in h.split("."):
                continue
            if h.endswith("google.com") or "google." in h:
                continue
            low = href.lower()
            if any(
                k in low
                for k in (
                    "benefit",
                    "life-insurance",
                    "life_insurance",
                    "total-reward",
                    "spd",
                    "summary-plan",
                    "handbook",
                    "employee-benefits",
                )
            ):
                if href not in found:
                    found.append(href)
            if len(found) >= limit:
                break
    except Exception:
        return found
    finally:
        await page.close()
    return found


async def bing_search_candidates(context, employer_name: str, limit: int = 6) -> list[str]:
    q = f'{employer_name} "life insurance" OR "basic life" benefits OR SPD OR handbook'
    url = "https://www.bing.com/search?" + urllib.parse.urlencode({"q": q})
    page = await context.new_page()
    out: list[str] = []
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=25_000)
        if resp is None or resp.status >= 400:
            return out
        try:
            await page.wait_for_load_state("networkidle", timeout=6_000)
        except PWTimeout:
            pass
        hrefs = await page.eval_on_selector_all(
            "li.b_algo h2 a",
            """els => els.map(e => e.getAttribute('cite') || e.href)""",
        )
        for href in hrefs:
            if not href:
                continue
            if "bing.com/ck/" in href:
                decoded = decode_bing_redirect(href)
                href = decoded or href
            if not href.startswith("http"):
                continue
            host = urlparse(href).netloc.lower()
            if "bing.com" in host or "microsoft.com" in host:
                continue
            if host_skipped(href):
                continue
            if href not in out:
                out.append(href)
            if len(out) >= limit:
                break
    except Exception:
        return out
    finally:
        await page.close()
    return out


async def brave_search_candidates(context, employer_name: str, limit: int = 6) -> list[str]:
    """Brave Search via Playwright — DuckDuckGo HTML 403s automated clients."""
    q = f'{employer_name} "life insurance" OR "basic life" benefits OR SPD OR handbook'
    url = "https://search.brave.com/search?" + urllib.parse.urlencode({"q": q})
    page = await context.new_page()
    out: list[str] = []
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=25_000)
        if resp is None or resp.status >= 400:
            return out
        try:
            await page.wait_for_load_state("networkidle", timeout=6_000)
        except PWTimeout:
            pass
        hrefs = await page.eval_on_selector_all(
            "a[href^='http']",
            "els => els.map(e => e.href)",
        )
        for href in hrefs:
            if not href or not href.startswith("http"):
                continue
            host = urlparse(href).netloc.lower()
            if "brave.com" in host or "brave.software" in host:
                continue
            if host_skipped(href):
                continue
            if href not in out:
                out.append(href)
            if len(out) >= limit:
                break
    except Exception:
        return out
    finally:
        await page.close()
    return out


def _unwrap_google_href(href: str) -> str | None:
    """Turn Google redirect /url?q=… links into the destination URL."""
    if not href:
        return None
    try:
        parsed = urlparse(href)
        host = parsed.netloc.lower()
        if "google." in host and parsed.path.startswith("/url"):
            qs = urllib.parse.parse_qs(parsed.query)
            for key in ("q", "url"):
                vals = qs.get(key) or []
                if vals and vals[0].startswith("http"):
                    return vals[0]
            return None
        if href.startswith("http"):
            return href
    except Exception:
        return None
    return None


async def google_search_candidates(context, employer_name: str, limit: int = 6) -> list[str]:
    """Google Search via Playwright — last-resort only (CAPTCHA / bot walls common)."""
    q = f'{employer_name} "life insurance" OR "basic life" benefits OR SPD OR handbook'
    url = "https://www.google.com/search?" + urllib.parse.urlencode(
        {"q": q, "hl": "en", "num": str(min(limit + 4, 10))}
    )
    page = await context.new_page()
    out: list[str] = []
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=30_000)
        if resp is None or resp.status >= 400:
            return out
        try:
            await page.wait_for_load_state("networkidle", timeout=8_000)
        except PWTimeout:
            pass
        body = ""
        try:
            body = (await page.inner_text("body"))[:2000]
        except Exception:
            body = ""
        if BLOCK_SIGNALS.search(body or "") or re.search(
            r"unusual traffic|not a robot|recaptcha|sorry.{0,40}automated",
            body or "",
            re.I,
        ):
            return out
        hrefs = await page.eval_on_selector_all(
            "a[href]",
            "els => els.map(e => e.href)",
        )
        for raw in hrefs:
            href = _unwrap_google_href(raw)
            if not href or not href.startswith("http"):
                continue
            host = urlparse(href).netloc.lower()
            if "google." in host or "gstatic.com" in host or "youtube.com" in host:
                continue
            if host_skipped(href):
                continue
            if href not in out:
                out.append(href)
            if len(out) >= limit:
                break
    except Exception:
        return out
    finally:
        await page.close()
    return out


async def web_search_candidates(context, employer_name: str, limit: int = 6) -> list[str]:
    """Brave → Google → Bing → Wikipedia path guesses."""
    cands = await brave_search_candidates(context, employer_name, limit=limit)
    if cands:
        return cands
    # Google promoted (was last resort) — CAPTCHA'd runs just return []
    await asyncio.sleep(random.uniform(0.6, 1.4))
    cands = await google_search_candidates(context, employer_name, limit=limit)
    if cands:
        return cands
    await asyncio.sleep(random.uniform(1.0, 2.0))
    cands = await bing_search_candidates(context, employer_name, limit=limit)
    if cands:
        return cands
    site = await asyncio.to_thread(wikipedia_official_website, employer_name)
    if not site:
        return []
    guessed = guess_benefit_urls(site)
    harvested = await harvest_benefit_links(context, site, limit=limit)
    merged: list[str] = []
    for u in harvested + guessed:
        if u not in merged:
            merged.append(u)
        if len(merged) >= max(limit, 10):
            break
    return merged


# Back-compat alias
async def ddg_search_candidates(context, employer_name: str, limit: int = 6) -> list[str]:
    return await web_search_candidates(context, employer_name, limit=limit)


async def extract_with_llm(
    client, employer_name: str, carrier_name: str | None, page_text: str
) -> dict:
    resp = await client.messages.create(
        model="claude-haiku-4-5",
        max_tokens=1024,
        system=SYSTEM_PROMPT,
        output_config={"format": {"type": "json_schema", "schema": EXTRACTION_SCHEMA}},
        messages=[
            {
                "role": "user",
                "content": (
                    f"Target employer: {employer_name}\n"
                    f"Carrier on file: {carrier_name or 'unknown'}\n\n"
                    f"Page text:\n{page_text}"
                ),
            }
        ],
    )
    if resp.stop_reason == "refusal":
        return {
            "source_tier": "not_found",
            "entity_match": "cannot_determine",
            "basic_life_found": False,
            "basic_life_text": None,
            "salary_multiple": None,
            "flat_amount_usd": None,
            "cap_usd": None,
        }
    return json.loads(resp.content[0].text)


def apply_extraction(result: dict, extraction: dict) -> None:
    if extraction["entity_match"] != "confirmed" or not extraction["basic_life_found"]:
        result["status"] = f"no_match:{extraction['entity_match']}"
        return
    tier = extraction["source_tier"]
    if tier == "not_found":
        result["status"] = "fetched_no_amount"
        return
    result["resolved_source"] = "web_v1" if tier == "official_document" else "web_v2"
    bits = []
    if extraction.get("salary_multiple"):
        bits.append(f"{extraction['salary_multiple']}x salary")
    if extraction.get("flat_amount_usd"):
        bits.append(f"${extraction['flat_amount_usd']:,.0f} flat")
    if extraction.get("cap_usd"):
        bits.append(f"cap ${extraction['cap_usd']:,.0f}")
    life = ", ".join(bits) or extraction.get("basic_life_text")
    result["resolved_life"] = (
        life if tier == "official_document" else f"reported, unverified: {life}"
    )
    result["basic_life_text"] = extraction.get("basic_life_text")
    result["status"] = "matched"


def quick_probe_ok(url: str, timeout: float = 8.0) -> bool:
    """Cheap reachability check before spending a Playwright render."""
    headers = {"User-Agent": UA, "Accept": "*/*"}
    for method in ("HEAD", "GET"):
        try:
            req = urllib.request.Request(url, method=method, headers=headers)
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return 200 <= resp.status < 400
        except urllib.error.HTTPError as e:
            if method == "HEAD" and e.code in (403, 405, 501):
                continue
            # 403 may still render in Playwright — keep it
            return e.code in (401, 403)
        except Exception:
            if method == "HEAD":
                continue
            return False
    return False


async def filter_reachable(urls: list[str], max_keep: int = 8) -> list[str]:
    kept: list[str] = []
    for u in urls:
        ok = await asyncio.to_thread(quick_probe_ok, u)
        if ok:
            kept.append(u)
        if len(kept) >= max_keep:
            break
    # If nothing probed OK, still return first few for Playwright (403/JS cases)
    return kept or urls[:3]


async def fetch_url_text(browser, limiter: DomainLimiter, url: str) -> tuple[str | None, str, str]:
    """Return (text, status, final_url)."""
    if host_skipped(url):
        return None, "skipped_host", url
    if not robots_allowed(url):
        return None, "robots_disallowed", url

    domain = urlparse(url).netloc
    await limiter.wait_turn(domain)

    if url.lower().endswith(".pdf") or ".pdf?" in url.lower():
        text = await asyncio.to_thread(fetch_pdf_text, url)
        return text, ("ok" if text else "pdf_fetch_failed"), url

    context = await browser.new_context(
        user_agent=UA,
        viewport={"width": 1440, "height": 900},
        locale="en-US",
        timezone_id="America/Los_Angeles",
    )
    await context.add_init_script(STEALTH_INIT_SCRIPT)
    text, status, _code = await fetch_rendered_text(context, url)
    await context.close()
    return text, status, url


async def process_row(
    row: dict,
    mode: str,
    browser,
    limiter: DomainLimiter,
    client,
    out_fh,
    backoff_domains: dict,
) -> None:
    employer = row.get("employer_name") or ""
    carrier = row.get("carrier_name")
    original = row.get("candidate_url") or row.get("source_url") or ""
    result = {
        **row,
        "mode": mode,
        "status": None,
        "recovery_path": None,
        "final_url": None,
        "resolved_source": None,
        "resolved_life": None,
        "text_chars": 0,
        "candidates": [],
    }

    domain = urlparse(original).netloc if original else ""
    if domain and backoff_domains.get(domain, 0) > time.monotonic():
        result["status"] = "skipped_domain_backoff"
        out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        out_fh.flush()
        return

    urls_to_try: list[tuple[str, str]] = []  # (url, path_label)

    if mode == "403":
        if original:
            urls_to_try.append((original, "playwright_direct"))
            snap = await asyncio.to_thread(wayback_best_snapshot, original)
            if snap:
                urls_to_try.append((snap, "wayback_snapshot"))
    elif mode == "404":
        if original:
            snap = await asyncio.to_thread(wayback_best_snapshot, original)
            if snap:
                urls_to_try.append((snap, "wayback_snapshot"))
            # always also try rediscovery for a live official page
        context = await browser.new_context(
            user_agent=UA,
            viewport={"width": 1440, "height": 900},
            locale="en-US",
            timezone_id="America/Los_Angeles",
        )
        await context.add_init_script(STEALTH_INIT_SCRIPT)
        await limiter.wait_turn("search.brave.com")
        cands = await web_search_candidates(context, employer)
        await context.close()
        cands = await filter_reachable(cands, max_keep=6)
        result["candidates"] = cands
        for c in cands:
            urls_to_try.append((c, "web_rediscovery"))
    elif mode == "placeholder":
        context = await browser.new_context(
            user_agent=UA,
            viewport={"width": 1440, "height": 900},
            locale="en-US",
            timezone_id="America/Los_Angeles",
        )
        await context.add_init_script(STEALTH_INIT_SCRIPT)
        await limiter.wait_turn("search.brave.com")
        cands = await web_search_candidates(context, employer, limit=8)
        await context.close()
        cands = await filter_reachable(cands, max_keep=6)
        result["candidates"] = cands
        for c in cands:
            urls_to_try.append((c, "web_placeholder_search"))
    else:
        result["status"] = f"unknown_mode:{mode}"
        out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        out_fh.flush()
        return

    if not urls_to_try:
        result["status"] = "no_candidates"
        out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
        out_fh.flush()
        sys.stderr.write(f"  {'no_candidates':28} {employer}\n")
        return

    for url, path_label in urls_to_try:
        text, status, final_url = await fetch_url_text(browser, limiter, url)
        if status in ("blocked", "http_403", "http_429", "http_503") or status.startswith("http_4") or status.startswith("http_5"):
            d = urlparse(url).netloc
            backoff_domains[d] = time.monotonic() + random.uniform(90, 240)

        if not text:
            continue

        result["recovery_path"] = path_label
        result["final_url"] = final_url
        result["candidate_url"] = final_url
        result["text_chars"] = len(text)
        result["fetch_status"] = status

        if client is not None:
            try:
                extraction = await extract_with_llm(client, employer, carrier, text)
                apply_extraction(result, extraction)
            except Exception as e:
                result["status"] = f"llm_error_{type(e).__name__}"
                result["page_text_preview"] = text[:1500]
        else:
            # no API key — still save a usable fetch record for later extraction
            result["status"] = "fetched_no_llm"
            result["page_text_preview"] = text[:2000]
            # cheap heuristic: look for life-insurance signal
            if re.search(r"basic\s+life|life\s+insurance|AD&D|accidental death", text, re.I):
                result["life_signal"] = True

        # Prefer a confirmed match, or a fetch that actually mentions life insurance.
        # Otherwise keep trying remaining candidates.
        if result["status"] == "matched":
            break
        if result["status"] == "fetched_no_llm" and result.get("life_signal"):
            break
        if result["status"] == "fetched_no_amount":
            # page was about the employer but no amount — still useful provenance; keep as candidate but continue
            continue
        # reset soft statuses so a later candidate can overwrite
        if result["status"] in ("fetched_no_llm", "no_match:cannot_determine", "no_match:namesake_mismatch"):
            result["status"] = None
            result["recovery_path"] = None
            result["final_url"] = None
            result["text_chars"] = 0
            result.pop("page_text_preview", None)
            result.pop("life_signal", None)

    if result["status"] is None:
        result["status"] = "exhausted_candidates"

    out_fh.write(json.dumps(result, ensure_ascii=False) + "\n")
    out_fh.flush()
    sys.stderr.write(f"  {str(result['status']):28} {employer}\n")


def load_env_local():
    """Best-effort load of supabase/.env.local / repo .env.local without overriding env."""
    here = Path(__file__).resolve()
    candidates = [
        here.parents[3] / ".env.local",  # repo root
        here.parents[2] / ".env.local",  # supabase/
    ]
    for path in candidates:
        if not path.exists():
            continue
        for line in path.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            k, v = k.strip(), v.strip().strip('"').strip("'")
            if k and k not in os.environ:
                os.environ[k] = v


def sb_token() -> str | None:
    return os.environ.get("SB_TOKEN") or os.environ.get("SUPABASE_MGMT_TOKEN")


def sql_escape(s: str) -> str:
    return s.replace("'", "''")


def sb_write(sql: str, token: str):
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
            f"Authorization: Bearer {token}",
            "-H",
            "Content-Type: application/json",
            "--data-binary",
            json.dumps({"query": sql}),
        ],
        capture_output=True,
        text=True,
    )
    try:
        return json.loads(p.stdout)
    except Exception:
        return p.stdout


def write_matched_to_facts(results_path: str, token: str):
    """
    Update employer_benefit_facts.source_url for matched / fetched rows by employer_name.
    Conservative: only updates source_url (+ confidence bump medium→high when matched official).
    """
    rows = []
    with open(results_path) as f:
        for line in f:
            r = json.loads(line)
            if r.get("final_url") and r.get("status") in ("matched", "fetched_no_llm"):
                rows.append(r)
    sys.stderr.write(f"writing source_url for {len(rows)} rows to employer_benefit_facts...\n")
    for r in rows:
        url = sql_escape(r["final_url"])
        name = sql_escape(r["employer_name"])
        sql = (
            f"update employer_benefit_facts set source_url='{url}' "
            f"where lower(employer_name)=lower('{name}');"
        )
        out = sb_write(sql, token)
        if out != []:
            sys.stderr.write(f"  WRITE NOTE {r['employer_name']}: {out}\n")
        time.sleep(2.5)


async def main_async(args):
    load_env_local()

    done_keys = set()
    if args.resume and os.path.exists(args.out):
        with open(args.out) as f:
            for line in f:
                try:
                    r = json.loads(line)
                    done_keys.add(r.get("employer_name", "").lower())
                except Exception:
                    pass
        sys.stderr.write(f"resume: skipping {len(done_keys)} already in {args.out}\n")

    # Map CLI mode → queue label written by classify_manifest_urls.py
    mode_queue = {"404": "http_404", "403": "http_403", "placeholder": "placeholder"}
    expected_queue = mode_queue.get(args.mode)

    rows = []
    with open(args.input) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            if r.get("employer_name", "").lower() in done_keys:
                continue
            # If the row carries a queue label, only keep rows for this mode
            q = r.get("queue")
            if expected_queue and q and q != expected_queue:
                continue
            rows.append(r)
            if args.limit and len(rows) >= args.limit:
                break

    sys.stderr.write(f"{len(rows)} rows to process (mode={args.mode})\n")
    if not rows:
        return

    api_key = os.environ.get("ANTHROPIC_API_KEY")
    client = None
    if api_key and AsyncAnthropic is not None:
        client = AsyncAnthropic(api_key=api_key)
        sys.stderr.write("LLM extraction: ON (ANTHROPIC_API_KEY)\n")
    else:
        sys.stderr.write("LLM extraction: OFF (set ANTHROPIC_API_KEY for structured amounts)\n")

    limiter = DomainLimiter(per_domain_delay=args.per_domain_delay)
    backoff_domains: dict = {}
    sem = asyncio.Semaphore(args.concurrency)

    async with async_playwright() as pw:
        browser = await pw.chromium.launch(
            headless=not args.headful,
            args=["--disable-blink-features=AutomationControlled"],
        )
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        with open(args.out, "a", encoding="utf-8") as out_fh:

            async def guarded(row):
                async with sem:
                    await process_row(
                        row, args.mode, browser, limiter, client, out_fh, backoff_domains
                    )

            await asyncio.gather(*(guarded(r) for r in rows))
        await browser.close()

    with open(args.out) as f:
        statuses = [json.loads(l).get("status") for l in f if l.strip()]
    from collections import Counter

    sys.stderr.write(f"\nDONE status counts: {dict(Counter(statuses))}\n")

    if args.write_db:
        tok = sb_token()
        if not tok:
            sys.exit("set SB_TOKEN or SUPABASE_MGMT_TOKEN for --write-db")
        write_matched_to_facts(args.out, tok)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--input", required=True, help="JSONL queue from classify_manifest_urls.py")
    ap.add_argument("--out", required=True, help="append-only JSONL results")
    ap.add_argument(
        "--mode",
        required=True,
        choices=["404", "403", "placeholder"],
        help="recovery strategy",
    )
    ap.add_argument("--limit", type=int, default=0, help="process at most N rows (0=all)")
    ap.add_argument("--concurrency", type=int, default=4)
    ap.add_argument("--per-domain-delay", type=float, default=4.0)
    ap.add_argument("--headful", action="store_true")
    ap.add_argument("--resume", action="store_true")
    ap.add_argument("--write-db", action="store_true", help="update employer_benefit_facts.source_url")
    args = ap.parse_args()
    asyncio.run(main_async(args))


if __name__ == "__main__":
    main()

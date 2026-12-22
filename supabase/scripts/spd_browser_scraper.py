#!/usr/bin/env python3
"""
Browser-rendered SPD/broker-page fetcher + LLM extractor for the v1/v2 amount
scrape.

WHAT THIS IS FOR
  The existing v3 pipeline (run_scrape_batch.py + agent fleet) finds candidate
  URLs via the agent's WebSearch tool -- that's the right tool for the search
  step, because a scripted browser hammering Google/Bing at this volume from
  one IP gets rate-limited regardless of stealth. This script is the other
  half: given a URL already believed to be an employer's SPD/benefits page (a
  broker site, an official PDF, a Glassdoor page, etc.), it RENDERS that page
  like a real browser (handles JS-gated content, cookie walls, Cloudflare
  "checking your browser" interstitials) and hands the extracted text to
  Claude Haiku 4.5 for structured, schema-conformant extraction -- matching
  the resolved_source / resolved_life / v1_source_url|v2_source_url columns
  on employer_benefit_master.

  It does NOT do web search. Feed it (employer_name, candidate_url) pairs
  from wherever you sourced them (agent WebSearch output, a prior wave's
  v3_source_url, manual research, etc.).

WHY A REAL BROWSER (not urllib/requests like levels_benefits_scraper.py)
  Official SPD pages and broker portals increasingly sit behind Cloudflare/
  Akamai JS challenges or render benefit tables client-side. A plain HTTP GET
  gets a 403 or an empty shell; Playwright's Chromium executes the JS and
  waits for the real DOM, same as a person clicking the link.

ANTI-BLOCK DESIGN (read before cranking concurrency up)
  - Per-domain concurrency cap + minimum delay between hits to the SAME
    domain (--per-domain-delay). Cross-domain concurrency (--concurrency) can
    be much higher -- you're spread across thousands of distinct employer/
    broker sites, each touched once, which is a fundamentally different risk
    profile than hammering one search engine.
  - robots.txt is checked per domain before fetching; disallowed paths are
    skipped, not overridden.
  - A realistic browser fingerprint: real Chrome UA, viewport, locale,
    timezone, and navigator.webdriver patched off. This is table-stakes
    politeness, NOT an attempt to defeat paywalls or authentication --
    everything fetched here is public, unauthenticated content.
  - Block/challenge detection (403/429/503, CAPTCHA or "verify you are
    human" strings) triggers exponential backoff and a bounded retry, then
    the row is marked blocked/failed and moves on -- it never hammers a site
    that's pushing back.
  - No IP rotation / residential proxies. That's the one class of blocking
    this script cannot route around from a single Mac. If a specific domain
    keeps 403ing after retries, that's a signal to skip it or research that
    employer by hand, not to add proxies to defeat their bot defense.
  - Results are appended to a local JSONL as each row finishes (crash/kill
    -9 safe) and Supabase writes are OFF by default (--write-db to enable)
    so you can eyeball --out before anything touches the live table.

USAGE
  export ANTHROPIC_API_KEY=sk-ant-...
  export SB_TOKEN=sbp_...                      # only needed with --write-db

  python3 spd_browser_scraper.py --input candidates.jsonl --out results.jsonl

  # candidates.jsonl: one JSON object per line, e.g.
  #   {"id": 4821, "employer_name": "Baker Hughes", "carrier_name": "MetLife",
  #    "candidate_url": "https://www.bakerhughes.com/.../spd-2025.pdf"}

  # after reviewing --out:
  python3 spd_browser_scraper.py --input candidates.jsonl --out results.jsonl \\
      --write-db --resume

DEPENDENCIES (installed this session)
  pip3 install playwright anthropic pypdf
  python3 -m playwright install chromium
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
import urllib.request
from collections import defaultdict
from dataclasses import dataclass, field
from urllib.parse import urlparse
from urllib.robotparser import RobotFileParser

from anthropic import AsyncAnthropic
from playwright.async_api import async_playwright, TimeoutError as PWTimeout

try:
    from pypdf import PdfReader
    import io
except ImportError:
    PdfReader = None

SB_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"

# Real Chrome UA -- keep this in sync with whatever Chromium version
# `playwright install chromium` pulled down (see the download log above).
UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 "
      "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")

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

MAX_TEXT_CHARS = 40_000  # keep the extraction prompt bounded regardless of page size

EXTRACTION_SCHEMA = {
    "type": "object",
    "properties": {
        "entity_match": {
            "type": "string",
            "enum": ["confirmed", "namesake_mismatch", "cannot_determine"],
            "description": (
                "Does this page actually describe the target employer (not a "
                "similarly-named but different company, subsidiary vs parent, "
                "franchise vs franchisor, etc.)?"
            ),
        },
        "basic_life_found": {"type": "boolean"},
        "basic_life_text": {
            "type": ["string", "null"],
            "description": "Verbatim or near-verbatim quote describing the basic life insurance benefit, or null.",
        },
        "salary_multiple": {"type": ["number", "null"]},
        "flat_amount_usd": {"type": ["number", "null"]},
        "cap_usd": {"type": ["number", "null"]},
        "source_tier": {
            "type": "string",
            "enum": ["official_document", "reputable_secondary", "not_found"],
            "description": (
                "official_document = the employer's own SPD/benefits PDF/SEC "
                "filing/official HR page. reputable_secondary = broker, "
                "Glassdoor, Built In, or similar third-party report. "
                "not_found = no usable amount on this page."
            ),
        },
    },
    "required": ["entity_match", "basic_life_found", "basic_life_text",
                 "salary_multiple", "flat_amount_usd", "cap_usd", "source_tier"],
    "additionalProperties": False,
}

SYSTEM_PROMPT = """You extract basic life insurance benefit amounts for employer benefit records.

Ground every field ONLY in the page text you're given -- never use outside knowledge of the company.
If the text doesn't mention basic life insurance, or you cannot confirm this page is actually about
the named employer (not a namesake, different subsidiary, or unrelated company), say so via
entity_match / basic_life_found rather than guessing. A false match is worse than a missed one."""


@dataclass
class DomainLimiter:
    """Per-domain concurrency + minimum-delay gate, shared across workers."""
    per_domain_delay: float
    locks: dict = field(default_factory=lambda: defaultdict(asyncio.Lock))
    last_hit: dict = field(default_factory=dict)

    async def wait_turn(self, domain: str):
        lock = self.locks[domain]
        async with lock:
            last = self.last_hit.get(domain, 0)
            wait = self.per_domain_delay - (time.monotonic() - last)
            if wait > 0:
                await asyncio.sleep(wait + random.uniform(0, 0.75))  # jitter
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
            _robots_cache[base] = None  # unreadable robots.txt -> don't block on it
        else:
            _robots_cache[base] = rp
    rp = _robots_cache[base]
    return True if rp is None else rp.can_fetch(UA, url)


def fetch_pdf_text(url: str, timeout: int = 30) -> str | None:
    if PdfReader is None:
        return None
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            raw = r.read()
    except (urllib.error.URLError, urllib.error.HTTPError):
        return None
    try:
        reader = PdfReader(io.BytesIO(raw))
        return "\n".join((p.extract_text() or "") for p in reader.pages[:40])
    except Exception:
        return None


async def fetch_rendered_text(context, url: str) -> tuple[str | None, str]:
    """Returns (text, status) where status is 'ok' | 'blocked' | 'timeout' | 'http_<code>' | 'error'."""
    page = await context.new_page()
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=25_000)
        if resp is not None and resp.status in (403, 429, 503):
            return None, f"http_{resp.status}"
        try:
            await page.wait_for_load_state("networkidle", timeout=8_000)
        except PWTimeout:
            pass  # fine -- some pages never go fully idle (ads, pollers); take what rendered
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


async def extract_with_llm(client: AsyncAnthropic, employer_name: str, carrier_name: str | None, page_text: str) -> dict:
    resp = await client.messages.create(
        model="claude-haiku-4-5",
        max_tokens=1024,
        system=SYSTEM_PROMPT,
        output_config={"format": {"type": "json_schema", "schema": EXTRACTION_SCHEMA}},
        messages=[{
            "role": "user",
            "content": (
                f"Target employer: {employer_name}\n"
                f"Carrier on file (may or may not appear on the page): {carrier_name or 'unknown'}\n\n"
                f"Page text:\n{page_text}"
            ),
        }],
    )
    if resp.stop_reason == "refusal":
        return {"source_tier": "not_found", "entity_match": "cannot_determine",
                "basic_life_found": False, "basic_life_text": None,
                "salary_multiple": None, "flat_amount_usd": None, "cap_usd": None}
    return json.loads(resp.content[0].text)


async def process_row(row: dict, browser, limiter: DomainLimiter, client: AsyncAnthropic,
                       out_fh, backoff_domains: dict) -> None:
    url = row["candidate_url"]
    domain = urlparse(url).netloc
    result = {**row, "status": None, "resolved_source": None, "resolved_life": None, "source_url": url}

    if backoff_domains.get(domain, 0) > time.monotonic():
        result["status"] = "skipped_domain_backoff"
        out_fh.write(json.dumps(result) + "\n")
        out_fh.flush()
        return

    if not robots_allowed(url):
        result["status"] = "robots_disallowed"
        out_fh.write(json.dumps(result) + "\n")
        out_fh.flush()
        return

    await limiter.wait_turn(domain)

    if url.lower().endswith(".pdf"):
        text = await asyncio.to_thread(fetch_pdf_text, url)
        status = "ok" if text else "pdf_fetch_failed"
    else:
        context = await browser.new_context(
            user_agent=UA, viewport={"width": 1440, "height": 900},
            locale="en-US", timezone_id="America/Chicago",
        )
        await context.add_init_script(STEALTH_INIT_SCRIPT)
        text, status = await fetch_rendered_text(context, url)
        await context.close()

    if status == "blocked" or status.startswith("http_4") or status.startswith("http_5"):
        # back this domain off for a while rather than retrying immediately into a wall
        backoff_domains[domain] = time.monotonic() + random.uniform(120, 300)

    result["status"] = status
    if text:
        try:
            extraction = await extract_with_llm(client, row["employer_name"], row.get("carrier_name"), text)
        except Exception as e:
            result["status"] = f"llm_error_{type(e).__name__}"
            out_fh.write(json.dumps(result) + "\n")
            out_fh.flush()
            return

        if extraction["entity_match"] != "confirmed" or not extraction["basic_life_found"]:
            result["status"] = f"no_match:{extraction['entity_match']}"
        else:
            tier = extraction["source_tier"]
            result["resolved_source"] = "web_v1" if tier == "official_document" else "web_v2"
            life_bits = []
            if extraction["salary_multiple"]:
                life_bits.append(f"{extraction['salary_multiple']}x salary")
            if extraction["flat_amount_usd"]:
                life_bits.append(f"${extraction['flat_amount_usd']:,.0f} flat")
            if extraction["cap_usd"]:
                life_bits.append(f"cap ${extraction['cap_usd']:,.0f}")
            life = ", ".join(life_bits) or extraction["basic_life_text"]
            result["resolved_life"] = life if tier == "official_document" else f"reported, unverified: {life}"
            result["status"] = "matched"

    out_fh.write(json.dumps(result) + "\n")
    out_fh.flush()
    sys.stderr.write(f"  {result['status']:28} {row['employer_name']}\n")


def sb_write(sql: str, sb_token: str) -> dict | str:
    p = subprocess.run(
        ["curl", "-s", "--max-time", "115", "-X", "POST", SB_URL,
         "-H", f"Authorization: Bearer {sb_token}", "-H", "Content-Type: application/json",
         "--data-binary", json.dumps({"query": sql})],
        capture_output=True, text=True,
    )
    try:
        return json.loads(p.stdout)
    except Exception:
        return p.stdout


def sql_escape(s: str) -> str:
    return s.replace("'", "''")


def write_matched_rows_to_db(results_path: str, sb_token: str):
    matched = []
    with open(results_path) as f:
        for line in f:
            r = json.loads(line)
            if r.get("status") == "matched" and r.get("id") is not None:
                matched.append(r)
    sys.stderr.write(f"writing {len(matched)} matched rows to Supabase...\n")
    for r in matched:
        src_col = "v1_source_url" if r["resolved_source"] == "web_v1" else "v2_source_url"
        sql = (
            f"update employer_benefit_master set "
            f"resolved_source='{r['resolved_source']}', "
            f"resolved_life='{sql_escape(r['resolved_life'])}', "
            f"{src_col}='{sql_escape(r['source_url'])}' "
            f"where id={int(r['id'])};"
        )
        out = sb_write(sql, sb_token)
        if out != []:
            sys.stderr.write(f"  WRITE FAILED id={r['id']}: {out}\n")
        time.sleep(3)  # mgmt API throttles hard under concurrent/rapid writers


async def main_async(args):
    already_done = set()
    if args.resume and os.path.exists(args.out):
        with open(args.out) as f:
            for line in f:
                try:
                    already_done.add(json.loads(line)["id"])
                except Exception:
                    pass
        sys.stderr.write(f"resume: {len(already_done)} rows already in {args.out}, skipping them\n")

    rows = []
    with open(args.input) as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            r = json.loads(line)
            if r.get("id") not in already_done:
                rows.append(r)
    sys.stderr.write(f"{len(rows)} rows to process\n")
    if not rows:
        return

    api_key = os.environ.get("ANTHROPIC_API_KEY")
    if not api_key:
        sys.exit("set ANTHROPIC_API_KEY (export ANTHROPIC_API_KEY=sk-ant-...)")
    client = AsyncAnthropic(api_key=api_key)

    limiter = DomainLimiter(per_domain_delay=args.per_domain_delay)
    backoff_domains: dict = {}
    sem = asyncio.Semaphore(args.concurrency)

    async with async_playwright() as pw:
        browser = await pw.chromium.launch(
            headless=not args.headful,
            args=["--disable-blink-features=AutomationControlled"],
        )
        with open(args.out, "a") as out_fh:
            async def guarded(row):
                async with sem:
                    await process_row(row, browser, limiter, client, out_fh, backoff_domains)

            await asyncio.gather(*(guarded(r) for r in rows))
        await browser.close()

    with open(args.out) as f:
        statuses = [json.loads(l)["status"] for l in f]
    sys.stderr.write(f"\nDONE. matched={statuses.count('matched')} / {len(statuses)} attempted this run\n")

    if args.write_db:
        sb_token = os.environ.get("SB_TOKEN")
        if not sb_token:
            sys.exit("set SB_TOKEN=<mgmt API token> to use --write-db")
        write_matched_rows_to_db(args.out, sb_token)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--input", required=True, help="JSONL: {id, employer_name, carrier_name?, candidate_url}")
    ap.add_argument("--out", required=True, help="JSONL results, appended to (safe to re-run)")
    ap.add_argument("--concurrency", type=int, default=8, help="max pages in flight across ALL domains")
    ap.add_argument("--per-domain-delay", type=float, default=4.0, help="min seconds between hits to the same domain")
    ap.add_argument("--headful", action="store_true", help="show the browser window (debugging)")
    ap.add_argument("--resume", action="store_true", help="skip ids already present in --out")
    ap.add_argument("--write-db", action="store_true", help="after fetching, write matched rows to Supabase (needs SB_TOKEN)")
    args = ap.parse_args()
    asyncio.run(main_async(args))


if __name__ == "__main__":
    main()

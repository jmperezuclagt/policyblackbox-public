#!/usr/bin/env python3
"""
Job-posting enrichment for employer coverage knowledge.

Honest finding: every readable
job board shows benefits as a checkbox/tag ("Life Insurance") — NEVER carrier
or dollar amount. So this module only ever contributes:

  • coverage EXISTS  → knowledge tier ≤ 4
  • coverage TYPE    → Basic Life / AD&D tags → knowledge tier ≤ 3

It never invents amounts. Skip Glassdoor / Indeed / LinkedIn / ZipRecruiter
(403 or login-walled). Prefer company career pages + accessible boards
(CareerOneStop, Dice, SimplyHired, TheMuse, USAJOBS, Idealist, HigherEdJobs).

USAGE (standalone)
  python3 job_posting_enricher.py --employer "Harvard University" --out /tmp/jp.json
"""
from __future__ import annotations

import argparse
import asyncio
import json
import random
import re
import sys
import time
import urllib.parse
from urllib.parse import urlparse

from playwright.async_api import async_playwright, TimeoutError as PWTimeout

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)
STEALTH = "Object.defineProperty(navigator, 'webdriver', { get: () => undefined });"

# Hard skip — known dead weight / blocked for this project
SKIP_HOSTS = (
    "glassdoor.com",
    "indeed.com",
    "linkedin.com",
    "ziprecruiter.com",
    "monster.com",
    "careerbuilder.com",
    "comparably.com",
    "levels.fyi",
)

# Prefer these when ranking search hits
PREFERRED_HOST_FRAGMENTS = (
    "careers.",
    "jobs.",
    "greenhouse.io",
    "lever.co",
    "myworkdayjobs.com",
    "icims.com",
    "jobvite.com",
    "smartrecruiters.com",
    "ashbyhq.com",
    "careeronestop.org",
    "dice.com",
    "simplyhired.com",
    "themuse.com",
    "usajobs.gov",
    "idealist.org",
    "higheredjobs.com",
    "talent.com",
    "flexjobs.com",
)

LIFE_TAG = re.compile(
    r"(?i)\b(?:basic\s+)?life(?:\s+insurance)?\b|\blife\s+&\s*ad&d\b|\bgroup\s+life\b"
)
ADD_TAG = re.compile(
    r"(?i)\bAD&D\b|\baccidental\s+death\b|\baccidental\s+death\s*(?:and|&)\s*dismemberment\b"
)
# Explicit amount in a posting is vanishingly rare — capture if present, but
# mark as unverified_job_post (never promote to web_v1).
AMOUNT_IN_POST = re.compile(
    r"(?i)(?:basic\s+)?life(?:\s+insurance)?[^.\n]{0,60}"
    r"(?:(?P<mult>\d+(?:\.\d+)?)\s*[x×]\s*(?:salary|pay)|\$\s?(?P<flat>\d{1,3}(?:,\d{3})+|\d{4,7}))"
)


def host_skipped(url: str) -> bool:
    h = urlparse(url).netloc.lower()
    return any(s in h for s in SKIP_HOSTS)


def rank_url(url: str) -> int:
    h = urlparse(url).netloc.lower() + url.lower()
    for i, frag in enumerate(PREFERRED_HOST_FRAGMENTS):
        if frag in h:
            return i
    return 100


def _unwrap_google_href(href: str) -> str | None:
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


async def _collect_search_hrefs(page, search_url: str, *, skip_hosts: tuple[str, ...]) -> list[str]:
    out: list[str] = []
    try:
        resp = await page.goto(search_url, wait_until="domcontentloaded", timeout=30_000)
        if resp is None or resp.status >= 400:
            return out
        try:
            await page.wait_for_load_state("networkidle", timeout=6_000)
        except PWTimeout:
            pass
        hrefs = await page.eval_on_selector_all(
            "a[href]", "els => els.map(e => e.href)"
        )
        for raw in hrefs:
            href = _unwrap_google_href(raw) if "google." in (raw or "") else raw
            if not href or not href.startswith("http"):
                continue
            host = urlparse(href).netloc.lower()
            if any(s in host for s in skip_hosts):
                continue
            if host_skipped(href):
                continue
            if href not in out:
                out.append(href)
    except Exception:
        return out
    return out


async def brave_job_urls(context, employer: str, limit: int = 8) -> list[str]:
    queries = [
        f'{employer} "life insurance" (job OR careers OR "we offer" OR benefits)',
        f'{employer} careers benefits "life insurance"',
        f'site:greenhouse.io OR site:lever.co OR site:myworkdayjobs.com {employer} life insurance',
    ]
    seen: list[str] = []
    page = await context.new_page()
    try:
        for q in queries:
            url = "https://search.brave.com/search?" + urllib.parse.urlencode({"q": q})
            for href in await _collect_search_hrefs(
                page, url, skip_hosts=("brave.com", "brave.software")
            ):
                if href not in seen:
                    seen.append(href)
            await asyncio.sleep(random.uniform(1.2, 2.5))
            if len(seen) >= limit * 2:
                break
        # Google promoted: run after first Brave query if still thin
        if len(seen) < 3:
            await asyncio.sleep(random.uniform(1.5, 3.0))
            gq = queries[0]
            gurl = "https://www.google.com/search?" + urllib.parse.urlencode(
                {"q": gq, "hl": "en"}
            )
            for href in await _collect_search_hrefs(
                page,
                gurl,
                skip_hosts=("google.", "gstatic.com", "youtube.com"),
            ):
                if href not in seen:
                    seen.append(href)
    finally:
        await page.close()
    seen.sort(key=rank_url)
    return seen[:limit]


async def inspect_posting(context, url: str) -> dict:
    """Fetch a posting/career page and extract life/AD&D checkbox signals."""
    out = {
        "url": url,
        "status": None,
        "life_tag": False,
        "add_tag": False,
        "amount_text": None,
        "snippet": None,
    }
    if host_skipped(url):
        out["status"] = "skipped_host"
        return out
    page = await context.new_page()
    try:
        resp = await page.goto(url, wait_until="domcontentloaded", timeout=25_000)
        status = resp.status if resp else None
        if status in (403, 404, 429, 503):
            out["status"] = f"http_{status}"
            return out
        try:
            await page.wait_for_load_state("networkidle", timeout=6_000)
        except PWTimeout:
            pass
        text = await page.locator("body").inner_text()
        text = text[:30_000]
        out["life_tag"] = bool(LIFE_TAG.search(text))
        out["add_tag"] = bool(ADD_TAG.search(text))
        m = AMOUNT_IN_POST.search(text)
        if m:
            out["amount_text"] = m.group(0)[:200]
        # Keep a short context snippet around the first life mention
        m2 = LIFE_TAG.search(text)
        if m2:
            a = max(0, m2.start() - 80)
            b = min(len(text), m2.end() + 120)
            out["snippet"] = re.sub(r"\s+", " ", text[a:b]).strip()
        out["status"] = "ok" if (out["life_tag"] or out["add_tag"]) else "no_life_tag"
        return out
    except PWTimeout:
        out["status"] = "timeout"
        return out
    except Exception as e:
        out["status"] = f"error_{type(e).__name__}"
        return out
    finally:
        await page.close()


def summarize(employer: str, inspections: list[dict]) -> dict:
    """Roll inspections into a knowledge-tier contribution (never > tier 3)."""
    hits = [i for i in inspections if i.get("life_tag") or i.get("add_tag")]
    life = any(i.get("life_tag") for i in hits)
    add = any(i.get("add_tag") for i in hits)
    amount_hits = [i for i in hits if i.get("amount_text")]
    # Job posts: existence + types only. Amount text is logged but NOT trusted
    # as verified (structural: no disclosure mandate).
    if life or add:
        knowledge_tier_ceil = 3 if (life or add) else 4
        coverage_exists = True
    else:
        knowledge_tier_ceil = None
        coverage_exists = False
    return {
        "employer_name": employer,
        "source": "job_posting",
        "coverage_exists": coverage_exists,
        "covers_basic_life": life,
        "covers_basic_add": add,
        "has_types": life or add,
        # Never claim verified amounts from job posts
        "has_amount": False,
        "unverified_amount_mentions": [i["amount_text"] for i in amount_hits if i.get("amount_text")],
        "knowledge_tier_ceiling": knowledge_tier_ceil,
        "hit_count": len(hits),
        "checked": len(inspections),
        "evidence_urls": [i["url"] for i in hits][:5],
        "snippets": [i.get("snippet") for i in hits if i.get("snippet")][:3],
        "inspections": inspections,
    }


async def enrich_employer(employer: str, max_pages: int = 6) -> dict:
    async with async_playwright() as pw:
        browser = await pw.chromium.launch(
            headless=True,
            args=["--disable-blink-features=AutomationControlled"],
        )
        context = await browser.new_context(
            user_agent=UA,
            viewport={"width": 1440, "height": 900},
            locale="en-US",
        )
        await context.add_init_script(STEALTH)
        urls = await brave_job_urls(context, employer, limit=max_pages)
        inspections = []
        for u in urls:
            inspections.append(await inspect_posting(context, u))
            await asyncio.sleep(random.uniform(0.8, 1.6))
        await browser.close()
    return summarize(employer, inspections)


async def enrich_batch(employers: list[str], out_path: str, resume: bool = True):
    done = set()
    if resume:
        try:
            with open(out_path) as f:
                for line in f:
                    try:
                        done.add(json.loads(line)["employer_name"].lower())
                    except Exception:
                        pass
        except FileNotFoundError:
            pass
    todo = [e for e in employers if e.lower() not in done]
    sys.stderr.write(f"{len(todo)} employers to enrich ({len(done)} already done)\n")
    with open(out_path, "a", encoding="utf-8") as fh:
        for emp in todo:
            try:
                result = await enrich_employer(emp)
            except Exception as e:
                result = {
                    "employer_name": emp,
                    "source": "job_posting",
                    "status": f"error_{type(e).__name__}",
                    "coverage_exists": False,
                }
            fh.write(json.dumps(result, ensure_ascii=False) + "\n")
            fh.flush()
            flag = "HIT" if result.get("coverage_exists") else "miss"
            sys.stderr.write(f"  {flag:4} {emp}\n")
            await asyncio.sleep(random.uniform(1.5, 3.0))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--employer", help="single employer name")
    ap.add_argument("--employers-file", help="text file, one employer per line")
    ap.add_argument("--out", required=True, help="JSONL output")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--resume", action="store_true")
    args = ap.parse_args()

    employers: list[str] = []
    if args.employer:
        employers.append(args.employer)
    if args.employers_file:
        with open(args.employers_file) as f:
            employers.extend(l.strip() for l in f if l.strip())
    if not employers:
        ap.error("provide --employer or --employers-file")
    if args.limit:
        employers = employers[: args.limit]

    if len(employers) == 1 and not args.employers_file:
        result = asyncio.run(enrich_employer(employers[0]))
        with open(args.out, "w", encoding="utf-8") as f:
            f.write(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
        print(json.dumps({k: result[k] for k in result if k != "inspections"}, indent=2))
    else:
        asyncio.run(enrich_batch(employers, args.out, resume=args.resume))


if __name__ == "__main__":
    main()

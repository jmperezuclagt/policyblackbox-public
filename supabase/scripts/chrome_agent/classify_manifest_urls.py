#!/usr/bin/env python3
"""
Classify EMPLOYER_BENEFIT_MANIFEST.csv source_urls into action queues.

Queues written under supabase/chrome_agent_queues/:
  placeholder.jsonl  — sec.gov root / DOL EBSA stubs (need rediscovery)
  alive.jsonl        — HTTP 2xx/3xx (optional re-extract)
  http_404.jsonl     — dead/moved pages (Wayback + rediscovery)
  http_403.jsonl     — bot-blocked / forbidden (Playwright render)
  other_error.jsonl  — timeouts, DNS, 5xx, etc.
  levels.jsonl       — levels.fyi (policy: do not re-scrape/re-link)

Does not write to the DB. Safe to re-run; overwrites queue files.
"""
from __future__ import annotations

import argparse
import concurrent.futures as futures
import csv
import json
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path
from urllib.parse import urlparse

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)

PLACEHOLDER_EXACT = {
    "https://www.sec.gov",
    "https://www.sec.gov/",
    "https://www.dol.gov/agencies/ebsa",
    "https://www.dol.gov/agencies/ebsa/",
}


def is_placeholder(url: str) -> str | None:
    u = url.strip().rstrip("/")
    if u in {p.rstrip("/") for p in PLACEHOLDER_EXACT}:
        return "placeholder_root"
    if "sec.gov/edgar/searchedgar" in url or url.rstrip("/").endswith("companysearch"):
        return "placeholder_sec_search"
    if "levels.fyi" in url:
        return "levels"
    return None


def probe(url: str, timeout: float = 12.0) -> tuple[int | None, str]:
    """Return (status_code or None, note). Prefer HEAD, fall back to GET."""
    headers = {"User-Agent": UA, "Accept": "*/*"}
    for method in ("HEAD", "GET"):
        try:
            req = urllib.request.Request(url, method=method, headers=headers)
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return resp.status, f"{method.lower()}_ok"
        except urllib.error.HTTPError as e:
            # Some servers reject HEAD; retry GET once
            if method == "HEAD" and e.code in (403, 405, 501):
                continue
            return e.code, f"{method.lower()}_http_error"
        except Exception as e:
            if method == "HEAD":
                continue
            return None, f"error:{type(e).__name__}"
    return None, "unreachable"


def classify_row(row: dict, probe_live: bool) -> dict:
    name = row.get("employer_name", "").strip()
    url = (row.get("source_url") or "").strip()
    carrier = (row.get("carrier") or "").strip() or None
    conf = (row.get("confidence") or "").strip() or None
    sector = (row.get("sector") or "").strip() or None
    coverage = (row.get("coverage") or "").strip() or None

    base = {
        "employer_name": name,
        "carrier_name": carrier,
        "confidence": conf,
        "sector": sector,
        "coverage": coverage,
        "source_url": url,
        "candidate_url": url,
    }

    kind = is_placeholder(url)
    if kind == "levels":
        return {**base, "queue": "levels", "http_status": None, "reason": "levels_fyi_policy_skip"}
    if kind:
        return {**base, "queue": "placeholder", "http_status": None, "reason": kind}

    if not url:
        return {**base, "queue": "placeholder", "http_status": None, "reason": "empty_url"}

    if not probe_live:
        return {**base, "queue": "alive", "http_status": None, "reason": "not_probed"}

    code, note = probe(url)
    base["probe_note"] = note
    base["http_status"] = code
    if code is None:
        return {**base, "queue": "other_error", "reason": note}
    if code == 404:
        return {**base, "queue": "http_404", "reason": "not_found"}
    if code in (401, 403, 429, 503):
        return {**base, "queue": "http_403", "reason": f"blocked_{code}"}
    if 200 <= code < 400:
        return {**base, "queue": "alive", "reason": "reachable"}
    if 400 <= code < 500:
        return {**base, "queue": "http_404", "reason": f"client_{code}"}
    return {**base, "queue": "other_error", "reason": f"server_{code}"}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    root = Path(__file__).resolve().parents[2]  # supabase/
    ap.add_argument(
        "--manifest",
        default=str(root / "EMPLOYER_BENEFIT_MANIFEST.csv"),
        help="path to EMPLOYER_BENEFIT_MANIFEST.csv",
    )
    ap.add_argument(
        "--out-dir",
        default=str(root / "chrome_agent_queues"),
        help="directory for queue JSONL files",
    )
    ap.add_argument("--limit", type=int, default=0, help="optional cap on rows (0 = all)")
    ap.add_argument("--workers", type=int, default=16, help="parallel probe workers")
    ap.add_argument(
        "--placeholders-only",
        action="store_true",
        help="skip live HTTP probes; still split placeholders vs levels vs rest(as alive)",
    )
    ap.add_argument(
        "--probe-real-only",
        action="store_true",
        help="probe only non-placeholder URLs (default behavior unless --placeholders-only)",
    )
    args = ap.parse_args()

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    rows = list(csv.DictReader(open(args.manifest, newline="", encoding="utf-8")))
    if args.limit:
        rows = rows[: args.limit]

    probe_live = not args.placeholders_only
    sys.stderr.write(f"classifying {len(rows)} rows (probe_live={probe_live})...\n")

    results = []
    t0 = time.time()
    with futures.ThreadPoolExecutor(max_workers=args.workers) as ex:
        futs = [ex.submit(classify_row, r, probe_live) for r in rows]
        for i, fut in enumerate(futures.as_completed(futs), 1):
            results.append(fut.result())
            if i % 100 == 0:
                sys.stderr.write(f"  {i}/{len(rows)} ({time.time()-t0:.0f}s)\n")

    queues = {
        "placeholder": [],
        "alive": [],
        "http_404": [],
        "http_403": [],
        "other_error": [],
        "levels": [],
    }
    for r in results:
        queues[r["queue"]].append(r)

    for name, items in queues.items():
        path = out_dir / f"{name}.jsonl"
        with open(path, "w", encoding="utf-8") as f:
            for item in items:
                f.write(json.dumps(item, ensure_ascii=False) + "\n")
        sys.stderr.write(f"  wrote {len(items):5d} -> {path}\n")

    summary = {k: len(v) for k, v in queues.items()}
    summary_path = out_dir / "classify_summary.json"
    summary_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()

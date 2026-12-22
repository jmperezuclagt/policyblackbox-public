#!/usr/bin/env python3
"""Claim the next largest→smallest unverified employers and split into worker slices.

Pulls N rows ordered by employee_count DESC, immediately marks scrape_attempted
so parallel workers don't double-claim, then writes JSONL slices.

Usage:
  python3 claim_ranked_batch.py --total 200 --workers 5 --out-dir ../chrome_agent_out/slices
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import spd_master_scraper as s


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--total", type=int, default=200, help="employers to claim (default 200 = 5×40)")
    ap.add_argument("--workers", type=int, default=5)
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--high-likelihood-only", action="store_true")
    ap.add_argument(
        "--include-null-headcount",
        action="store_true",
        help="also claim rows with null employee_count (full ~806k queue tail)",
    )
    args = ap.parse_args()

    s.load_env_local()
    tok = s.sb_token()
    if not tok:
        sys.exit("set SUPABASE_MGMT_TOKEN / SB_TOKEN")

    rows = s.pull_unverified_master(
        args.total,
        high_likelihood_only=args.high_likelihood_only,
        require_headcount=not args.include_null_headcount,
        skip_attempted=True,
    )
    if not rows:
        print("0")
        return

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    # clear prior slice files for this wave
    for p in out_dir.glob("slice_*.jsonl"):
        p.unlink()

    workers = max(1, args.workers)
    buckets: list[list[dict]] = [[] for _ in range(workers)]
    for i, r in enumerate(rows):
        buckets[i % workers].append(r)

    for i, bucket in enumerate(buckets):
        path = out_dir / f"slice_{i}.jsonl"
        with open(path, "w", encoding="utf-8") as f:
            for r in bucket:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
        print(f"wrote {path} ({len(bucket)} rows)", file=sys.stderr)

    # Mark only after slices are on disk (avoids false-claims if write crashes).
    ids = [r["id"] for r in rows if r.get("id") is not None]
    s.mark_scrape_attempted(ids, tok)

    top = rows[0]
    print(
        f"claimed {len(rows)} ranked employers; "
        f"top={top.get('employee_count')} {top.get('employer_name')}",
        file=sys.stderr,
    )
    print(len(rows))


if __name__ == "__main__":
    main()

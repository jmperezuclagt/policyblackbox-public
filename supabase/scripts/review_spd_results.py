#!/usr/bin/env python3
"""Review SPD JSONL before any DB write. Flags suspicious heuristic amounts.

Usage:
  python3 review_spd_results.py ../chrome_agent_out/spd_ranked_master.jsonl
  python3 review_spd_results.py ../chrome_agent_out/spd_ranked_master.jsonl --write-safe-only
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

FLAT_RE = re.compile(r"\$([0-9][0-9,]*)\s*flat", re.I)
MULT_RE = re.compile(r"([0-9]+(?:\.[0-9]+)?)\s*x\s*salary", re.I)


def parse_flat(life: str | None) -> int | None:
    if not life:
        return None
    m = FLAT_RE.search(life)
    if not m:
        return None
    try:
        return int(m.group(1).replace(",", ""))
    except ValueError:
        return None


def is_safe_to_write(r: dict) -> tuple[bool, str]:
    status = r.get("status")
    if status == "matched_llm":
        return True, "llm"
    if status == "job_posting_types":
        return False, "job_posting_never_writes_amounts"
    if status == "confirmed_exists":
        return False, "exists_only_no_amount"
    if status != "matched_heuristic":
        return False, f"status={status}"
    life = r.get("resolved_life") or ""
    if MULT_RE.search(life):
        return True, "heuristic_salary_multiple"
    flat = parse_flat(life)
    if flat is None:
        return False, "heuristic_unparsed"
    # Reject junk flats (too small / absurd) without LLM confirmation.
    if flat < 10_000 or flat > 5_000_000:
        return False, f"heuristic_flat_out_of_range:{flat}"
    # Round thousands only — $6,800 style noise fails.
    if flat % 1000 != 0:
        return False, f"heuristic_flat_not_round:{flat}"
    return True, "heuristic_flat_sane"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("jsonl")
    ap.add_argument(
        "--write-safe-only",
        action="store_true",
        help="print only rows safe for --write-db to stdout as JSONL",
    )
    args = ap.parse_args()
    path = Path(args.jsonl)
    if not path.exists():
        sys.exit(f"missing {path}")

    counts: dict[str, int] = {}
    safe_n = 0
    for line in path.open():
        if not line.strip():
            continue
        r = json.loads(line)
        ok, reason = is_safe_to_write(r)
        counts[reason] = counts.get(reason, 0) + 1
        if ok:
            safe_n += 1
            if args.write_safe_only:
                print(json.dumps(r, ensure_ascii=False))
        elif not args.write_safe_only and r.get("status", "").startswith("matched"):
            emp = (r.get("employer_name") or "")[:50]
            print(f"REVIEW  {reason:32}  {emp}  |  {r.get('resolved_life')}", file=sys.stderr)

    print(f"\nsafe_to_write={safe_n}  reasons={counts}", file=sys.stderr)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Re-rank placeholder.jsonl so high-value employers run first.

Priority:
  1. confidence == high
  2. confidence == medium
  3. sector in government/university/k12
  4. everyone else (private stubs like bare sec.gov / DOL EBSA)

Writes placeholder_priority.jsonl alongside the input.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

SECTOR_BOOST = {
    "government_federal",
    "government_state",
    "government_city_county",
    "university",
    "k12",
}


def score(row: dict) -> tuple:
    conf = (row.get("confidence") or "").lower()
    conf_rank = {"high": 0, "medium": 1, "low": 2}.get(conf, 3)
    sector = (row.get("sector") or "").lower()
    sector_rank = 0 if sector in SECTOR_BOOST else 1
    name = (row.get("employer_name") or "").lower()
    return (conf_rank, sector_rank, name)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--input",
        default=str(
            Path(__file__).resolve().parents[2] / "chrome_agent_queues" / "placeholder.jsonl"
        ),
    )
    ap.add_argument(
        "--out",
        default=str(
            Path(__file__).resolve().parents[2]
            / "chrome_agent_queues"
            / "placeholder_priority.jsonl"
        ),
    )
    args = ap.parse_args()
    rows = [json.loads(l) for l in open(args.input) if l.strip()]
    rows.sort(key=score)
    with open(args.out, "w") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    print(f"wrote {len(rows)} -> {args.out}")
    print("top 10:")
    for r in rows[:10]:
        print(f"  {r.get('confidence')} | {r.get('sector')} | {r.get('employer_name')}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Claim ranked employers — no Playwright/spd_master_scraper import.

Used by Mac Mini turbo sprint when iCloud copy of spd_master_scraper.py is stale.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path

SB_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"


def load_env_local() -> None:
    root = Path(__file__).resolve().parent.parent.parent
    env_path = root / ".env.local"
    if not env_path.exists():
        return
    for line in env_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def sb_token() -> str | None:
    return os.environ.get("SB_TOKEN") or os.environ.get("SUPABASE_MGMT_TOKEN")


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
        return json.loads(p.stdout)
    except Exception:
        sys.exit(f"bad API response: {p.stdout[:400]}")


def pull_unverified_master(
    limit: int,
    high_likelihood_only: bool,
    *,
    require_headcount: bool = True,
    skip_attempted: bool = True,
) -> list[dict]:
    tok = sb_token()
    if not tok:
        sys.exit("set SB_TOKEN or SUPABASE_MGMT_TOKEN")
    clauses = ["(resolved_source in ('formula','no_data') or resolved_source is null)"]
    if skip_attempted:
        clauses.append("coalesce(scrape_attempted, false) = false")
    if require_headcount:
        clauses.append("employee_count is not null")
    if high_likelihood_only:
        clauses.append("coverage_likelihood_tier = 'high'")
    where = "where " + " and ".join(clauses)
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
    ids = [int(i) for i in ids if i is not None]
    if not ids:
        return
    for i in range(0, len(ids), 150):
        chunk = ids[i : i + 150]
        id_list = ",".join(str(x) for x in chunk)
        sql = f"update employer_benefit_master set scrape_attempted=true where id in ({id_list});"
        data = _sb_query(sql, tok)
        if data not in ([], None) and isinstance(data, dict) and data.get("message"):
            sys.stderr.write(f"  mark_attempted note: {data}\n")
        time.sleep(0.15)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--total", type=int, default=200)
    ap.add_argument("--workers", type=int, default=5)
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--high-likelihood-only", action="store_true")
    ap.add_argument(
        "--include-null-headcount",
        action="store_true",
        help="also claim rows with null employee_count (full queue tail)",
    )
    args = ap.parse_args()

    load_env_local()
    tok = sb_token()
    if not tok:
        sys.exit("set SUPABASE_MGMT_TOKEN / SB_TOKEN")

    rows = pull_unverified_master(
        args.total,
        args.high_likelihood_only,
        require_headcount=not args.include_null_headcount,
        skip_attempted=True,
    )
    if not rows:
        print("0")
        return

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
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

    ids = [r["id"] for r in rows if r.get("id") is not None]
    mark_scrape_attempted(ids, tok)

    top = rows[0]
    print(
        f"claimed {len(rows)} ranked employers; "
        f"top={top.get('employee_count')} {top.get('employer_name')}",
        file=sys.stderr,
    )
    print(len(rows))


if __name__ == "__main__":
    main()

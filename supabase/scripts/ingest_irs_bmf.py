#!/usr/bin/env python3
"""Ingest the IRS Exempt Organizations Business Master File into
employer_benefit_master as ESTIMATE-PATH employers (no benefits data).

WHY: the DOL Schedule A dataset only contains employers that file a Schedule A
under a recognizable name. Nonprofits/religious/schools that don't (e.g. Don
Bosco Technical Institute, the Archdiocese of Los Angeles entities) were simply
absent, so no alias could ever route to them. The BMF supplies those canonical
entities; resolve_employer_benefit already degrades gracefully for them
(resolved_life NULL -> estimate_benefit(sector, employee_count)).

Filter: active orgs (STATUS=01) with INCOME_AMT >= $200k (real operations =>
likely employees) OR blank-income group-ruling subordinates (parishes/schools
under e.g. the USCCB 0928 ruling — the exact population DOL misses).

Safety on merge (mirrors the alias invariant, in SQL):
  - skip if employer_name_norm already exists in master
  - skip if the norm is an existing ALIAS (an alias rewrite would shadow the row)
  - DISTINCT ON (norm): first (highest-income) row wins

Usage:
  python3 supabase/scripts/ingest_irs_bmf.py path/to/eo_ca.csv [--dry-run]

Needs SUPABASE_MGMT_TOKEN in .env.local (management API; batches with
throttle backoff). Download files from https://www.irs.gov/pub/irs-soi/eo_ca.csv
(one per state: eo_tx.csv, eo_ny.csv, ...). Re-runnable per state.
"""

import csv
import json
import os
import re
import sys
import time
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROJECT_REF = "xkmluwbtzbpihlzvczdd"
BATCH = 1000

SMALL_WORDS = {"of", "the", "and", "a", "an", "in", "at", "for", "on", "de"}


def mgmt_token():
    tok = os.environ.get("SUPABASE_MGMT_TOKEN")
    if tok:
        return tok.strip()
    p = os.path.join(ROOT, ".env.local")
    if os.path.exists(p):
        with open(p) as f:
            for line in f:
                if line.startswith("SUPABASE_MGMT_TOKEN="):
                    return line.split("=", 1)[1].strip().strip('"')
    sys.exit("SUPABASE_MGMT_TOKEN not found (env or .env.local)")


def run_sql(token, query, retries=8):
    req = urllib.request.Request(
        "https://api.supabase.com/v1/projects/%s/database/query" % PROJECT_REF,
        data=json.dumps({"query": query}).encode(),
        headers={"Authorization": "Bearer " + token, "Content-Type": "application/json",
                 # Cloudflare fronting api.supabase.com blocks urllib's default UA (1010)
                 "User-Agent": "policyblackbox-ingest/1.0"},
        method="POST",
    )
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return json.loads(resp.read().decode())
        except urllib.error.HTTPError as e:
            body = e.read().decode()[:200]
            if e.code == 429 or "Throttler" in body:
                wait = 15 * (attempt + 1)
                print("  throttled, waiting %ds..." % wait)
                time.sleep(wait)
                continue
            sys.exit("SQL failed (%d): %s" % (e.code, body))
        except OSError as e:
            print("  network (%s), retrying..." % e)
            time.sleep(10)
    sys.exit("gave up after %d retries" % retries)


def norm_name(s):
    # Same transform as resolve_employer_candidates, plus whitespace collapse.
    return " ".join(re.sub(r"[^a-z0-9 ]", "", s.lower()).split())


def display_name(caps):
    words = caps.strip().title().split()
    out = [w if i == 0 or w.lower() not in SMALL_WORDS else w.lower() for i, w in enumerate(words)]
    return " ".join(out)


def sector_for(ntee):
    n = (ntee or "").upper()
    if n[:2] in ("B4", "B5"):
        return "university"
    if n[:2] in ("B2",):
        return "k12"
    return "private"


def esc(s):
    return s.replace("'", "''")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry = "--dry-run" in sys.argv
    if not args:
        sys.exit(__doc__)
    path = args[0]

    rows, seen = [], set()
    with open(path, newline="", encoding="utf-8", errors="replace") as f:
        for r in csv.DictReader(f):
            if r["STATUS"] != "01":
                continue
            income = float(r["INCOME_AMT"] or 0)
            group_sub = (not r["INCOME_AMT"]) and r["GROUP"] not in ("0000", "", None)
            if income < 200000 and not group_sub:
                continue
            name = display_name(r["NAME"])
            nn = norm_name(r["NAME"])
            if not nn or len(nn) < 4 or nn in seen:
                continue
            seen.add(nn)
            rows.append((name, nn, r["EIN"], sector_for(r["NTEE_CD"]), r["STATE"] or None, income))

    # Highest income first so DISTINCT ON keeps the most substantial entity.
    rows.sort(key=lambda x: -x[5])
    print("%d candidate rows from %s" % (len(rows), os.path.basename(path)))
    if dry:
        for r in rows[:10]:
            print("  ", r[:5])
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.irs_bmf_staging (
        employer_name text, employer_name_norm text, ein text,
        sector text, state text, income numeric);
      TRUNCATE public.irs_bmf_staging;""")

    for i in range(0, len(rows), BATCH):
        chunk = rows[i:i + BATCH]
        values = ",".join(
            "('%s','%s','%s','%s',%s,%s)" % (
                esc(n), esc(nn), esc(ein), sec,
                "'%s'" % esc(st) if st else "NULL", inc)
            for (n, nn, ein, sec, st, inc) in chunk)
        run_sql(token, "INSERT INTO public.irs_bmf_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(rows)), len(rows)))
        time.sleep(1)

    merged = run_sql(token, """
      WITH ins AS (
        INSERT INTO public.employer_benefit_master
          (employer_name, employer_name_norm, dol_ein, sector, state, aliases_generated)
        SELECT s.employer_name, s.employer_name_norm, s.ein, s.sector, s.state, false
        FROM (SELECT DISTINCT ON (employer_name_norm) *
              FROM public.irs_bmf_staging ORDER BY employer_name_norm, income DESC) s
        WHERE NOT EXISTS (SELECT 1 FROM public.employer_benefit_master m
                          WHERE m.employer_name_norm = s.employer_name_norm)
          AND NOT EXISTS (SELECT 1 FROM public.employer_benefit_aliases a
                          WHERE a.alias_norm = s.employer_name_norm)
        ON CONFLICT (employer_name_norm) DO NOTHING
        RETURNING 1)
      SELECT count(*) AS inserted FROM ins;""")
    print("merged into master:", merged)
    run_sql(token, "ANALYZE public.employer_benefit_master;")
    print("Done. New rows have name_embedding NULL (embed-employers backfill will "
          "pick them up) and aliases_generated=false (alias generator will too).")


if __name__ == "__main__":
    main()

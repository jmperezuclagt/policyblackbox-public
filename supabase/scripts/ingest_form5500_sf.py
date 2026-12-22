#!/usr/bin/env python3
"""Ingest DOL Form 5500-SF (the short-form filing for SMALL plans, <100
participants) as ESTIMATE-PATH employers — same treatment as the base Form
5500 ingest, extending coverage down into small/mid-size employers the
full Form 5500 doesn't capture (SF is a separate, mutually-exclusive filer
population from the standard Form 5500).

Filter: TOT_PARTCP_BOY_CNT >= 10 (small plans by definition, so the bar is
much lower than the base-filing script's 50 — most legitimate small
employers here are in the 10-99 range). One row per EIN (largest plan by
participant count wins), non-employer entities excluded (same regex as
ingest_form5500_base.py).

Usage:
  python3 supabase/scripts/ingest_form5500_sf.py F_5500_SF_2023_Latest.zip [--dry-run]

Needs SUPABASE_MGMT_TOKEN in .env.local. Re-runnable.
"""

import csv
import io
import json
import os
import re
import sys
import time
import urllib.request
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROJECT_REF = "xkmluwbtzbpihlzvczdd"
BATCH = 1000
MIN_PARTICIPANTS = 10

SUFFIX_RE = re.compile(
    r"\b(inc|llc|corp|corporation|company|co|lp|llp|na|n a|the|and consolidated subsidiaries|"
    r"holding|holdings|group|plc|ltd)\b")

NON_EMPLOYER_RE = re.compile(
    r"^trustees|board of trustees|welfare|health fund|benefits? trust|insurance trust|"
    r"\btrust$|joint board|committee|local \d|council|,? afl|totalsource|trinet|insperity|"
    r"paychex|staffing|professional employer|voluntary employee benef|"
    r"association|mutual benefit|fund$", re.IGNORECASE)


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
                 "User-Agent": "policyblackbox-ingest/1.0"},
        method="POST",
    )
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return json.loads(resp.read().decode())
        except urllib.error.HTTPError as e:
            body = e.read().decode()[:300]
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
    n = SUFFIX_RE.sub("", s.lower())
    return " ".join(re.sub(r"[^a-z0-9 ]", "", n).split())


def esc(s):
    return s.replace("'", "''")


def open_csv(path):
    if path.endswith(".zip"):
        zf = zipfile.ZipFile(path)
        inner = next(n for n in zf.namelist() if n.endswith(".csv"))
        return io.TextIOWrapper(zf.open(inner), encoding="utf-8", errors="replace")
    return open(path, newline="", encoding="utf-8", errors="replace")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry = "--dry-run" in sys.argv
    if not args:
        sys.exit(__doc__)

    best = {}  # ein -> (name, norm, state, naics, participants)
    with open_csv(args[0]) as f:
        for r in csv.DictReader(f):
            try:
                n = int(r.get("SF_TOT_PARTCP_BOY_CNT") or 0)
            except ValueError:
                n = 0
            if n < MIN_PARTICIPANTS:
                continue
            ein = (r.get("SF_SPONS_EIN") or "").strip()
            name = (r.get("SF_SPONSOR_NAME") or "").strip()
            if not ein or not name or NON_EMPLOYER_RE.search(name):
                continue
            nn = norm_name(name)
            if len(nn) < 4:
                continue
            naics = (r.get("SF_BUSINESS_CODE") or "").strip()
            state = (r.get("SF_SPONS_US_STATE") or "").strip() or None
            prev = best.get(ein)
            if not prev or n > prev[4]:
                best[ein] = (name.title(), nn, state, naics if naics.isdigit() and len(naics) == 6 else None, n)

    rows = sorted(best.values(), key=lambda x: -x[4])
    print("%d distinct EIN sponsors (>= %d participants, small-plan filers)" % (len(rows), MIN_PARTICIPANTS))
    if dry:
        for r in rows[:10]:
            print("  ", r)
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.f5500sf_staging (
        employer_name text, employer_name_norm text, state text, naics_code text, participants int);
      TRUNCATE public.f5500sf_staging;""")

    for i in range(0, len(rows), BATCH):
        chunk = rows[i:i + BATCH]
        values = ",".join(
            "('%s','%s',%s,%s,%s)" % (
                esc(name), esc(nn),
                "'%s'" % esc(st) if st else "NULL",
                "'%s'" % naics if naics else "NULL",
                n)
            for (name, nn, st, naics, n) in chunk)
        run_sql(token, "INSERT INTO public.f5500sf_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(rows)), len(rows)))
        time.sleep(1)

    merged = run_sql(token, """
      WITH ins AS (
        INSERT INTO public.employer_benefit_master
          (employer_name, employer_name_norm, sector, state, employee_count, naics_code, aliases_generated)
        SELECT s.employer_name, s.employer_name_norm, 'private', s.state, s.participants, s.naics_code, false
        FROM (SELECT DISTINCT ON (employer_name_norm) *
              FROM public.f5500sf_staging ORDER BY employer_name_norm, participants DESC) s
        WHERE NOT EXISTS (SELECT 1 FROM public.employer_benefit_master m
                          WHERE m.employer_name_norm = s.employer_name_norm)
          AND NOT EXISTS (SELECT 1 FROM public.employer_benefit_aliases a
                          WHERE a.alias_norm = s.employer_name_norm)
        ON CONFLICT (employer_name_norm) DO NOTHING
        RETURNING 1)
      SELECT count(*) AS inserted FROM ins;""")
    print("merged into master:", merged)
    run_sql(token, "ANALYZE public.employer_benefit_master;")


if __name__ == "__main__":
    main()

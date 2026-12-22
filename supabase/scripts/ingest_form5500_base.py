#!/usr/bin/env python3
"""Ingest the DOL Form 5500 BASE filing (all plan sponsors) as ESTIMATE-PATH
employers, beyond the existing Schedule A (life-insurance-only) spine.

WHY: employer_benefit_master's DOL spine (migration 20260715000900) only
includes filers with a life-insurance Schedule A. Form 5500 itself covers
every plan sponsor (401k-only, health-only, no life plan at all) — a much
larger universe of "yes this employer exists and files ERISA plans" names
that Schedule A never surfaces. Same treatment as the IRS BMF ingest: these
rows get NULL benefits data and ride the estimate_benefit(sector, headcount)
fallback that resolve_employer_benefit already implements.

Filter: TOT_ACTIVE_PARTCP_CNT >= 50 (skip tiny/personal plans — noise), one
row per EIN (largest plan by participant count wins), excluded if the norm
already exists in master OR matches an alias.

Usage:
  python3 supabase/scripts/ingest_form5500_base.py F_5500_2023.zip [--dry-run]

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
MIN_PARTICIPANTS = 50

SUFFIX_RE = re.compile(
    r"\b(inc|llc|corp|corporation|company|co|lp|llp|na|n a|the|and consolidated subsidiaries|"
    r"holding|holdings|group|plc|ltd)\b")

# Same non-employer exclusion as master_dol_spine.sql — trusts, PEOs, union
# funds, etc. aren't the plan sponsor a person would type as "my employer".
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
    # Mirror the DOL-spine normalization (master_dol_spine.sql) so dedupe
    # against those rows actually catches matches.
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

    best = {}  # ein -> (name, norm, state, participants)
    with open_csv(args[0]) as f:
        for r in csv.DictReader(f):
            try:
                n = int(r.get("TOT_ACTIVE_PARTCP_CNT") or 0)
            except ValueError:
                n = 0
            if n < MIN_PARTICIPANTS:
                continue
            ein = (r.get("SPONS_DFE_EIN") or "").strip()
            name = (r.get("SPONSOR_DFE_NAME") or "").strip()
            if not ein or not name or NON_EMPLOYER_RE.search(name):
                continue
            nn = norm_name(name)
            if len(nn) < 4:
                continue
            prev = best.get(ein)
            if not prev or n > prev[3]:
                best[ein] = (name.title(), nn, (r.get("SPONS_DFE_MAIL_US_STATE") or "").strip() or None, n)

    rows = sorted(best.values(), key=lambda x: -x[3])
    print("%d distinct EIN sponsors (>= %d active participants)" % (len(rows), MIN_PARTICIPANTS))
    if dry:
        for r in rows[:10]:
            print("  ", r)
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.f5500_base_staging (
        employer_name text, employer_name_norm text, state text, participants int);
      TRUNCATE public.f5500_base_staging;""")

    for i in range(0, len(rows), BATCH):
        chunk = rows[i:i + BATCH]
        values = ",".join(
            "('%s','%s',%s,%s)" % (
                esc(name), esc(nn), "'%s'" % esc(st) if st else "NULL", n)
            for (name, nn, st, n) in chunk)
        run_sql(token, "INSERT INTO public.f5500_base_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(rows)), len(rows)))
        time.sleep(1)

    merged = run_sql(token, """
      WITH ins AS (
        INSERT INTO public.employer_benefit_master
          (employer_name, employer_name_norm, sector, state, employee_count, aliases_generated)
        SELECT s.employer_name, s.employer_name_norm, 'private', s.state, s.participants, false
        FROM (SELECT DISTINCT ON (employer_name_norm) *
              FROM public.f5500_base_staging ORDER BY employer_name_norm, participants DESC) s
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

#!/usr/bin/env python3
"""Ingest top USAspending.gov federal award recipients as ESTIMATE-PATH
employers — federal contractors/grantees (defense, research labs, state
Medicaid agencies, university systems) that may not file a DOL Schedule A
under a matching name.

WHY: fills a different gap than IRS BMF (nonprofits) or Form 5500 (ERISA plan
sponsors) — large federal contractors, esp. single-purpose LLCs that operate
federal facilities (e.g. "Triad National Security, LLC" runs Los Alamos) are
real, sizeable employers a person might type, and federal-contractor sector
gets no special estimator row today so they fall to the private-sector default
(reasonable — most are large corporations already covered under BLS access
rates for 5000+ employee private employers).

Source: POST https://api.usaspending.gov/api/v2/recipient/ (no auth, free,
paginated 18M+ recipients sorted by total award $ desc). We only take the
top N by dollar amount — that's where real, well-known employers cluster;
recipient #18,000,000 is a $500 grant to an individual, not an employer.

Usage:
  python3 supabase/scripts/ingest_usaspending.py [--top 20000] [--dry-run]
"""

import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROJECT_REF = "xkmluwbtzbpihlzvczdd"
BATCH = 1000
PAGE_SIZE = 100

# Government agencies / state depts aren't "employers" a person picks from a
# typeahead the way a company is — the DOL spine already covers real state/
# local/federal employment via sector rows. Skip obvious agency-name recipients.
AGENCY_RE = re.compile(
    r"department of|state of |commonwealth of|county of|city of|\bdept\b|"
    r"division of|office of|bureau of|^state \b|\bagency\b|\bcommission\b|\bcommn\b|"
    r"\bauthority\b|\bcabinet\b|\bhealth care admin|family and social|\bsvc\b|"
    r"health.{0,3}human.{0,3}serv|medicaid|public health\b(?! ,)", re.IGNORECASE)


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
    return " ".join(re.sub(r"[^a-z0-9 ]", "", s.lower()).split())


def esc(s):
    return s.replace("'", "''")


def fetch_page(page, retries=5):
    body = json.dumps({"award_type": "all", "page": page, "limit": PAGE_SIZE,
                        "sort": "amount", "order": "desc"}).encode()
    req = urllib.request.Request(
        "https://api.usaspending.gov/api/v2/recipient/",
        data=body, headers={"Content-Type": "application/json",
                             "User-Agent": "policyblackbox-research research@policyblackbox.app"},
        method="POST")
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(req, timeout=30) as resp:
                return json.loads(resp.read().decode())
        except (urllib.error.HTTPError, OSError) as e:
            print("  page %d failed (%s), retry %d..." % (page, e, attempt + 1))
            time.sleep(5 * (attempt + 1))
    return {"results": []}


def main():
    top_n = 20000
    for a in sys.argv:
        if a.startswith("--top"):
            top_n = int(sys.argv[sys.argv.index(a) + 1])
    dry = "--dry-run" in sys.argv

    rows, seen = [], set()
    pages = (top_n + PAGE_SIZE - 1) // PAGE_SIZE
    for page in range(1, pages + 1):
        data = fetch_page(page)
        results = data.get("results", [])
        if not results:
            break
        for r in results:
            name = (r.get("name") or "").strip()
            if not name or AGENCY_RE.search(name):
                continue
            nn = norm_name(name)
            if len(nn) < 4 or nn in seen:
                continue
            seen.add(nn)
            rows.append((name.title(), nn, r.get("amount") or 0))
        if page % 20 == 0:
            print("  page %d/%d, %d candidates so far" % (page, pages, len(rows)))
        time.sleep(0.15)

    print("%d candidate recipient rows (top %d by award $, agencies excluded)" % (len(rows), top_n))
    if dry:
        for r in rows[:10]:
            print("  ", r)
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.usaspending_staging (
        employer_name text, employer_name_norm text, amount numeric);
      TRUNCATE public.usaspending_staging;""")

    for i in range(0, len(rows), BATCH):
        chunk = rows[i:i + BATCH]
        values = ",".join("('%s','%s',%s)" % (esc(n), esc(nn), amt) for (n, nn, amt) in chunk)
        run_sql(token, "INSERT INTO public.usaspending_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(rows)), len(rows)))
        time.sleep(1)

    merged = run_sql(token, """
      WITH ins AS (
        INSERT INTO public.employer_benefit_master
          (employer_name, employer_name_norm, sector, aliases_generated)
        SELECT s.employer_name, s.employer_name_norm, 'private', false
        FROM (SELECT DISTINCT ON (employer_name_norm) *
              FROM public.usaspending_staging ORDER BY employer_name_norm, amount DESC) s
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

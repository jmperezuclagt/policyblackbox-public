#!/usr/bin/env python3
"""Turn SEC EDGAR former company names into search aliases (e.g. "google" ->
Alphabet, "facebook" -> Meta Platforms, "philip morris" -> Altria).

WHY: ingest_edgar_aliases.py only covers ticker + current legal name. Rebrands
and post-merger renames are exactly the kind of query a real person types
("google" for Alphabet) that the current-name-only pass misses. This calls
the per-company EDGAR submissions API (data.sec.gov/submissions/CIK##########.json)
which lists formerNames — not in the free bulk file, so one request per CIK.

Rate limit: SEC asks for a descriptive User-Agent and effectively caps around
10 req/s; this stays well under that (5/s) since it's a one-time backfill, not
worth risking a block over. ~10k CIKs -> ~35 min.

Safety mirrors the alias invariant used everywhere else in this codebase.

Usage:
  python3 supabase/scripts/ingest_edgar_former_names.py company_tickers.json [--dry-run] [--limit N]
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
BATCH = 500
UA = "policyblackbox-research research@policyblackbox.app"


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


SUFFIX_RE = re.compile(
    r"\b(inc|incorporated|corp|corporation|co|company|llc|llp|ltd|limited|plc|holdings?|group|the)\b\.?",
    re.IGNORECASE)


def bare(norm):
    return " ".join(SUFFIX_RE.sub("", norm).split())


def esc(s):
    return s.replace("'", "''")


def fetch_former_names(cik, retries=3):
    url = "https://data.sec.gov/submissions/CIK%010d.json" % cik
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(req, timeout=15) as resp:
                data = json.loads(resp.read().decode())
                return data.get("name"), [fn["name"] for fn in data.get("formerNames", [])]
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None, []
            time.sleep(2 * (attempt + 1))
        except OSError:
            time.sleep(2 * (attempt + 1))
    return None, []


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry = "--dry-run" in sys.argv
    limit = None
    for a in sys.argv:
        if a.startswith("--limit"):
            limit = int(sys.argv[sys.argv.index(a) + 1])
    if not args:
        sys.exit(__doc__)

    with open(args[0]) as f:
        data = json.load(f)
    entries = list(data.values() if isinstance(data, dict) else data)
    if limit:
        entries = entries[:limit]

    pairs = []  # (alias_norm, current_full_norm, current_bare_norm, note)
    for i, e in enumerate(entries):
        cik = e.get("cik_str")
        if not cik:
            continue
        current, formers = fetch_former_names(cik)
        if not formers:
            time.sleep(0.2)
            continue
        cur_norm = norm_name(current or e.get("title", ""))
        cur_bare = bare(cur_norm)
        for fn in formers:
            fn_norm = norm_name(fn)
            fn_bare = bare(fn_norm)
            if fn_bare and fn_bare != cur_bare and len(fn_bare) >= 3:
                pairs.append((fn_bare, cur_norm, cur_bare, "former name: %s -> %s" % (fn, current)))
        if (i + 1) % 200 == 0:
            print("  %d/%d CIKs checked, %d former-name pairs so far" % (i + 1, len(entries), len(pairs)))
        time.sleep(0.2)  # ~5 req/s

    print("%d former-name alias candidates from %d CIKs" % (len(pairs), len(entries)))
    if dry:
        for p in pairs[:15]:
            print("  ", p)
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.edgar_former_staging (
        alias_norm text, full_name_norm text, bare_name_norm text, note text);
      TRUNCATE public.edgar_former_staging;""")

    for i in range(0, len(pairs), BATCH):
        chunk = pairs[i:i + BATCH]
        values = ",".join(
            "('%s','%s','%s','%s')" % (esc(a), esc(fn), esc(bn), esc(n))
            for (a, fn, bn, n) in chunk)
        run_sql(token, "INSERT INTO public.edgar_former_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(pairs)), len(pairs)))
        time.sleep(1)

    merged = run_sql(token, """
      WITH resolved AS (
        SELECT DISTINCT ON (s.alias_norm) s.alias_norm,
               COALESCE(
                 (SELECT m.employer_name_norm FROM public.employer_benefit_master m
                  WHERE m.employer_name_norm = s.full_name_norm),
                 (SELECT m.employer_name_norm FROM public.employer_benefit_master m
                  WHERE m.employer_name_norm = s.bare_name_norm)
               ) AS canonical_norm,
               s.note
        FROM public.edgar_former_staging s
        ORDER BY s.alias_norm, s.note
      ),
      candidates AS (SELECT * FROM resolved WHERE canonical_norm IS NOT NULL),
      safe AS (
        SELECT c.alias_norm, c.canonical_norm, c.note FROM candidates c
        WHERE NOT EXISTS (SELECT 1 FROM public.employer_benefit_master m WHERE m.employer_name_norm = c.alias_norm)
          AND NOT EXISTS (SELECT 1 FROM public.employer_benefit_aliases a
                          WHERE a.alias_norm = c.alias_norm AND a.canonical_norm <> c.canonical_norm)
      ),
      ins AS (
        INSERT INTO public.employer_benefit_aliases (alias_norm, canonical_norm, note)
        SELECT alias_norm, canonical_norm, note FROM safe
        ON CONFLICT (alias_norm) DO NOTHING
        RETURNING 1)
      SELECT count(*) AS inserted FROM ins;""")
    print("aliases inserted:", merged)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Turn SEC EDGAR public-company names + tickers into search aliases.

WHY: public companies are often typed by ticker ("aapl") or a slightly
different legal form than what's on file with DOL ("Apple Inc." typed as
just "apple"). EDGAR's free company_tickers.json gives us name + ticker;
company_tickers_exchange.json / submissions API give former names, but the
free bulk file used here is just current name + ticker (former names need
the per-company submissions API, which is 10k+ requests — out of scope for
a first pass; this covers ticker aliases, the highest-value piece).

Safety mirrors the alias invariant enforced elsewhere in this codebase (see
insert_safe_aliases / .claude/skills/alias-generator): an alias must map to
exactly one canonical, the canonical must exist as employer_name_norm, and
the alias itself must not already be a real employer_name_norm.

Usage:
  python3 supabase/scripts/ingest_edgar_aliases.py path/to/company_tickers.json [--dry-run]

Source: https://www.sec.gov/files/company_tickers.json (no auth, but SEC
requires a descriptive User-Agent on all requests).
"""

import json
import os
import re
import sys
import time
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROJECT_REF = "xkmluwbtzbpihlzvczdd"
BATCH = 500

SUFFIXES = re.compile(
    r"\b(inc|incorporated|corp|corporation|co|company|llc|llp|ltd|limited|plc|holdings?|"
    r"group|the)\b\.?", re.IGNORECASE)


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


def bare_name(norm):
    """Strip corporate suffixes: 'apple inc' -> 'apple'. Only used to derive
    a candidate alias, never stored as the display name."""
    stripped = SUFFIXES.sub("", norm)
    return " ".join(stripped.split())


def esc(s):
    return s.replace("'", "''")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry = "--dry-run" in sys.argv
    if not args:
        sys.exit(__doc__)

    with open(args[0]) as f:
        data = json.load(f)
    entries = data.values() if isinstance(data, dict) else data

    pairs = {}  # alias_norm -> (canonical_candidate_norm, note)
    for e in entries:
        title = e.get("title", "")
        ticker = (e.get("ticker") or "").lower().strip()
        full_norm = norm_name(title)
        bare = bare_name(full_norm)
        if ticker and len(ticker) >= 2:
            pairs.setdefault(ticker, []).append((full_norm, bare, "ticker: " + title))

    print("%d distinct tickers from %d EDGAR entries" % (len(pairs), len(list(entries))))
    if dry:
        for k in list(pairs)[:10]:
            print("  ", k, "->", pairs[k])
        return

    token = mgmt_token()
    run_sql(token, """
      CREATE TABLE IF NOT EXISTS public.edgar_ticker_staging (
        alias_norm text, full_name_norm text, bare_name_norm text, note text);
      TRUNCATE public.edgar_ticker_staging;""")

    rows = []
    for ticker, cands in pairs.items():
        full_norm, bare, note = cands[0]  # first (largest-cap, EDGAR sorts by mcap) wins on dupes
        rows.append((ticker, full_norm, bare, note))

    for i in range(0, len(rows), BATCH):
        chunk = rows[i:i + BATCH]
        values = ",".join(
            "('%s','%s','%s','%s')" % (esc(t), esc(fn), esc(bn), esc(n))
            for (t, fn, bn, n) in chunk)
        run_sql(token, "INSERT INTO public.edgar_ticker_staging VALUES %s;" % values)
        print("  staged %d/%d" % (min(i + BATCH, len(rows)), len(rows)))
        time.sleep(1)

    # Only insert where the canonical (full EDGAR name OR its bare form)
    # exists as a REAL employer_name_norm, and the alias itself doesn't
    # collide with an existing employer or alias — the same invariant
    # insert_safe_aliases enforces for the LLM generator.
    merged = run_sql(token, """
      WITH resolved AS (
        SELECT s.alias_norm,
               COALESCE(
                 (SELECT m.employer_name_norm FROM public.employer_benefit_master m
                  WHERE m.employer_name_norm = s.full_name_norm),
                 (SELECT m.employer_name_norm FROM public.employer_benefit_master m
                  WHERE m.employer_name_norm = s.bare_name_norm)
               ) AS canonical_norm,
               s.note
        FROM public.edgar_ticker_staging s
      ),
      candidates AS (
        SELECT alias_norm, canonical_norm, note FROM resolved WHERE canonical_norm IS NOT NULL
      ),
      safe AS (
        -- exactly one canonical per alias, alias not itself a real employer,
        -- alias not already claimed by a different canonical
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

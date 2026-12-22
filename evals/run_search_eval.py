#!/usr/bin/env python3
"""Employer-search eval: run a golden query set against the LIVE
resolve_employer_candidates RPC (and semantic fallback) and score ranking +
latency. Zero dependencies (stdlib only, Python 3.9+).

Reads the anon key from .env (VITE_SUPABASE_PUBLISHABLE_KEY) or env var
SB_ANON_KEY.

Usage:
  python3 evals/run_search_eval.py                 # full golden set
  python3 evals/run_search_eval.py --only ucla     # substring filter on query
  python3 evals/run_search_eval.py --semantic      # also try semantic fallback
                                                   # for queries the RPC misses

Each run writes evals/results/search-run-<ts>/report.md and prints a summary:
MRR@8, top-1 rate, found@8 rate, latency p50/p95. Exit 0 = every query whose
expectation is currently satisfiable ("expect" non-null) found its target.
"""

import argparse
import datetime
import json
import os
import re
import statistics
import sys
import time
import urllib.error
import urllib.request

EVALS_DIR = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(EVALS_DIR)
RESULTS_DIR = os.path.join(EVALS_DIR, "results")
SUPABASE_URL = "https://xkmluwbtzbpihlzvczdd.supabase.co"

# ------------------------------------------------------------------ golden set
# expect: employer_name_norm the query SHOULD surface in the top 8.
#         None = known coverage gap (tracked, doesn't fail the run) — flip to a
#         norm once the entity is ingested (Phase 4 acceptance flips bosco/archdiocese).
# top1:   True = must be rank 1, not just top 8.
GOLDEN = [
    # exact-ish / canonical
    {"q": "university of california", "expect": "university of california", "top1": True},
    {"q": "kaiser permanente",        "expect": "kaiser permanente", "top1": True},
    {"q": "microsoft",                "expect": "microsoft", "top1": True},
    {"q": "amazon",                   "expect": "amazon", "top1": True},
    {"q": "walmart",                  "expect": "walmart", "top1": True},
    # nicknames / acronyms (alias layer)
    {"q": "ucla",   "expect": "university of california", "top1": True},
    # "usc" is UNFIXABLE by alias: a real employer norm "usc" (Usc, Llc) exists,
    # and invariant #3 forbids hijacking a real employer name. Tracked, unscored.
    {"q": "usc",    "expect": None, "note": "blocked: usc is a real employer_name_norm"},
    {"q": "gsw",    "expect": "gsw sports", "top1": True},
    {"q": "golden state warriors", "expect": "gsw sports", "top1": True},
    {"q": "jpm",    "expect": "jpmorgan chase", "top1": True},
    {"q": "ge",     "expect": "general electric"},
    # misspellings (trigram / alias)
    {"q": "mircosoft",            "expect": "microsoft"},
    {"q": "univeristy of texas",  "expect": "university of texas system", "top1": True},
    {"q": "wallmart",             "expect": "walmart"},
    # prefixes (short-query fast path)
    {"q": "st",   "expect": None, "note": "2-char: just must not error/timeout"},
    {"q": "boe",  "expect": "boeing"},
    {"q": "kais", "expect": "kaiser foundation health plan"},
    # former coverage gaps — closed by the IRS BMF ingest (2026-07-18)
    {"q": "bosco tech",                  "expect": "don bosco technical institute", "top1": True},
    {"q": "don bosco technical institute","expect": "don bosco technical institute", "top1": True},
    {"q": "archdiocese of los angeles",  "expect": "archdiocese of los angeles education welfare corporation", "top1": True},
    {"q": "catholic archdiocese of la",  "expect": "archdiocese of los angeles education welfare corporation"},
    # semantic-ish (described, not named)
    {"q": "the iphone company",  "expect": None, "semantic": True},
    {"q": "big search engine",   "expect": None, "semantic": True},
]

NORM_RE = re.compile(r"[^a-z0-9 ]")


def norm(s):
    return NORM_RE.sub("", s.lower()).strip()


def http_json(url, payload, headers, timeout=30):
    req = urllib.request.Request(
        url, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", **headers}, method="POST")
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, json.loads(resp.read().decode()), time.time() - t0
    except urllib.error.HTTPError as e:
        try:
            body = json.loads(e.read().decode())
        except Exception:
            body = {"error": "HTTP %d" % e.code}
        return e.code, body, time.time() - t0
    except OSError as e:
        return 0, {"error": "network: %s" % e}, time.time() - t0


def anon_key():
    k = os.environ.get("SB_ANON_KEY")
    if k:
        return k.strip()
    for envfile in (".env", ".env.local"):
        p = os.path.join(ROOT, envfile)
        if os.path.exists(p):
            with open(p) as f:
                for line in f:
                    if line.startswith("VITE_SUPABASE_PUBLISHABLE_KEY="):
                        return line.split("=", 1)[1].strip().strip('"')
    sys.exit("No anon key: set SB_ANON_KEY or have VITE_SUPABASE_PUBLISHABLE_KEY in .env")


def pct(xs, p):
    if not xs:
        return 0.0
    xs = sorted(xs)
    i = min(len(xs) - 1, max(0, int(round(p / 100.0 * (len(xs) - 1)))))
    return xs[i]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--url", default=SUPABASE_URL)
    ap.add_argument("--only", help="substring filter on query")
    ap.add_argument("--limit", type=int, default=8)
    ap.add_argument("--semantic", action="store_true", help="also call semantic fallback when RPC misses")
    args = ap.parse_args()

    key = anon_key()
    H = {"apikey": key, "Authorization": "Bearer " + key}
    rpc = args.url.rstrip("/") + "/rest/v1/rpc/resolve_employer_candidates"
    sem = args.url.rstrip("/") + "/functions/v1/resolve-employer-semantic"

    cases = [c for c in GOLDEN if not args.only or args.only.lower() in c["q"].lower()]
    if not cases:
        sys.exit("no queries match --only filter")

    run_dir = os.path.join(RESULTS_DIR, "search-run-" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
    os.makedirs(run_dir, exist_ok=True)

    rows, lat, rr, found, top1_ok, top1_n, hard_fail = [], [], [], 0, 0, 0, []
    scored_n = 0
    for c in cases:
        status, body, dt = http_json(rpc, {"q": c["q"], "p_state": None, "p_limit": args.limit}, H)
        lat.append(dt)
        cands = body if isinstance(body, list) else []
        names = [r.get("employer_name_norm") for r in cands]
        rank = None
        if c["expect"]:
            scored_n += 1
            exp = norm(c["expect"])
            rank = next((i + 1 for i, n in enumerate(names) if n == exp), None)
            rr.append(1.0 / rank if rank else 0.0)
            if rank:
                found += 1
            else:
                hard_fail.append(c["q"])
            if c.get("top1"):
                top1_n += 1
                top1_ok += 1 if rank == 1 else 0
        sem_hit = ""
        if args.semantic and not cands and status == 200:
            s2, b2, dt2 = http_json(sem, {"q": c["q"], "p_limit": args.limit}, H)
            sc = (b2 or {}).get("candidates") or []
            sem_hit = sc[0]["employer_name"] if sc else "(none)"
        rows.append({
            "q": c["q"], "status": status, "ms": round(dt * 1000), "rank": rank,
            "gap": c.get("gap", False), "top": [r.get("employer_name") for r in cands[:3]],
            "semantic_top": sem_hit, "note": c.get("note", ""),
        })
        flag = "GAP " if c.get("gap") else ("MISS" if (c["expect"] and not rank) else "ok  ")
        print("%s %-32s %4dms rank=%s top=%s" % (flag, c["q"], round(dt * 1000), rank, rows[-1]["top"][:1]))

    mrr = statistics.mean(rr) if rr else 0.0
    p50, p95 = pct(lat, 50) * 1000, pct(lat, 95) * 1000
    summary = ("queries=%d scored=%d found@%d=%d/%d MRR=%.3f top1=%d/%d "
               "latency p50=%.0fms p95=%.0fms" % (
                   len(cases), scored_n, args.limit, found, scored_n, mrr, top1_ok, top1_n, p50, p95))
    print("\n" + summary)

    with open(os.path.join(run_dir, "report.md"), "w") as f:
        f.write("# employer search eval — %s\n\n%s\n\n" % (
            datetime.datetime.now().isoformat(timespec="seconds"), summary))
        f.write("| query | status | ms | rank | top-3 | semantic | note |\n|---|---|---|---|---|---|---|\n")
        for r in rows:
            f.write("| %s | %s | %s | %s | %s | %s | %s |\n" % (
                r["q"], r["status"], r["ms"], r["rank"] or ("GAP" if r["gap"] else "-"),
                "; ".join(x or "" for x in r["top"]), r["semantic_top"], r["note"]))
    with open(os.path.join(run_dir, "raw.json"), "w") as f:
        json.dump(rows, f, indent=2)
    print("Report: %s" % os.path.relpath(os.path.join(run_dir, "report.md"), os.getcwd()))
    sys.exit(1 if hard_fail else 0)


if __name__ == "__main__":
    main()

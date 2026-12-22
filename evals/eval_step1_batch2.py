#!/usr/bin/env python3
"""Batch 2: public-sector-only Step 1 eval (federal, state, city, county,
school district, public university) — reuses eval_step1_estimates.py's
harness against just the profiles added after the first run."""

import json
import sys
sys.path.insert(0, ".")
from eval_step1_estimates import get_token, run_one, analyze
from concurrent.futures import ThreadPoolExecutor, as_completed

PROFILES = json.load(open("/tmp/public_sector_batch.json"))


def main():
    token = get_token()
    print("Running %d public-sector profiles (deep research, parallel 4)...\n" % len(PROFILES))
    results = []
    with ThreadPoolExecutor(max_workers=4) as ex:
        futures = {ex.submit(run_one, token, p): p for p in PROFILES}
        for i, fut in enumerate(as_completed(futures), 1):
            r = fut.result()
            results.append(r)
            p = r["profile"]
            print("[%2d/%d] %-38s %-24s $%s" % (i, len(PROFILES), p["employer"], p["title"], p["salary"]))

    rows = [analyze(r) for r in results]
    order = {p["employer"]: i for i, p in enumerate(PROFILES)}
    rows.sort(key=lambda r: order.get(r["employer"], 999))

    print("\n" + "=" * 100)
    print("STEP 1 PUBLIC-SECTOR EVAL — %d profiles" % len(rows))
    print("=" * 100)
    for row in rows:
        print("\n%s — %s ($%s)" % (row["employer"], row["title"], row["salary"]))
        if "error" in row:
            print("  ERROR: %s" % row["error"])
            continue
        print("  policies: %d | sources: %d | overall confidence: %s" %
              (row["policyCount"], row["sourceCount"], row["overallConfidence"]))
        for f in row["findings"]:
            echo = "  <<< SALARY ECHO >>>" if f["SALARY_ECHO_FLAG"] else ""
            print("    %-6s $%-10s %-8s %s%s" % (f["type"], f["amount"], f["confidence"], f["carrier"], echo))

    zero = [r["employer"] for r in rows if r.get("policyCount") == 0 and "error" not in r]
    print("\nZero-policy employers:", zero)
    json.dump(rows, open("results/step1_publicsector_eval.json", "w"), indent=2)


if __name__ == "__main__":
    main()

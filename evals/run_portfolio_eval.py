#!/usr/bin/env python3
"""PORTFOLIO eval: not "did one document parse" but "after everything a
household submits — documents, paystubs, W-2s, typed descriptions, employer
estimates — is the FINAL MERGED PORTFOLIO right?"

Each scenario in evals/corpus/portfolio/*.scenario.json lists a sequence of
inputs (each routed through the real deployed endpoint the app would use).
All extracted policies are then deduped/merged with the SAME algorithm the
client runs (portfolio_merge.py, a faithful port of AddPolicyModal.tsx), and
the resulting portfolio is scored:

  policyCount            exact number of policies after merge
  policies               per-policy field assertions (run_eval semantics:
                         lists = any-of, {"exact": n}, {"min":a,"max":b})
  personTotals           {"Name": {"count": n, "lifeTotal": {...}}} — count and
                         summed life benefit of the merged policies per person
  uniquePersonalNumbers  no two non-Employer policies share a policy number

Scenario input entries:
  {"file": "corpus/synthetic/x.pdf", "endpoint": "parse-policy"}
  {"file": "~/anywhere/real.pdf", "endpoint": "parse-paystub",
   "peopleContext": "...overrides scenario-level context for this input..."}
  {"text": "typed description", "endpoint": "parse-policy"}   # conversation
  {"request": {...}, "endpoint": "estimate-benefits"}          # profile-only

Files may live OUTSIDE the repo (e.g. real documents in iCloud) — they are
read at call time and never copied anywhere.

Auth: same as run_eval.py (PBB_ID_TOKEN or PBB_EMAIL+PBB_PASSWORD).

  python3 evals/run_portfolio_eval.py                 # all scenarios
  python3 evals/run_portfolio_eval.py --only real     # filter by name
  python3 evals/run_portfolio_eval.py --dry-run
"""

import argparse
import base64
import datetime
import glob
import json
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from run_eval import (  # noqa: E402
    EVALS_DIR, RESULTS_DIR, SUPABASE_URL, get_id_token, http_json,
    value_match, match_policy, fmt, call_estimate,
)
from portfolio_merge import (  # noqa: E402
    deduplicate_and_merge, same_person, coverage_kind, normalize_policy_number,
)

PORTFOLIO_DIR = os.path.join(EVALS_DIR, "corpus", "portfolio")


def resolve_path(p):
    p = os.path.expanduser(p)
    return p if os.path.isabs(p) else os.path.join(EVALS_DIR, p)


def build_payload(inp, scenario):
    ctx = inp.get("peopleContext", scenario.get("peopleContext", ""))
    if "request" in inp:
        return inp["request"]
    if "text" in inp:
        return {"documentText": inp["text"], "fileName": inp.get("fileName", "your description"),
                "peopleContext": ctx}
    path = resolve_path(inp["file"])
    name = os.path.basename(path)
    ext = os.path.splitext(path)[1].lower()
    if ext == ".txt":
        with open(path) as f:
            return {"documentText": f.read(), "fileName": name, "peopleContext": ctx}
    media = {".pdf": "application/pdf", ".png": "image/png", ".jpg": "image/jpeg",
             ".jpeg": "image/jpeg", ".webp": "image/webp"}.get(ext, "application/pdf")
    with open(path, "rb") as f:
        b64 = base64.b64encode(f.read()).decode()
    return {"documentBase64": b64, "documentType": media, "fileName": name, "peopleContext": ctx}


def call_endpoint(base_url, token, endpoint, payload):
    headers = ({"Authorization": "Bearer " + token} if endpoint == "parse-policy"
               else {"x-firebase-token": token})
    url = base_url.rstrip("/") + "/functions/v1/" + endpoint
    for attempt in range(1, 4):
        status, body = http_json(url, payload, headers)
        if status in (429, 0) and attempt < 3:
            time.sleep(20 * attempt if status == 429 else 5)
            continue
        return status, body
    return status, body


def input_label(inp):
    if "request" in inp:
        return "estimate:" + inp["request"].get("person", {}).get("employer", "?")
    if "text" in inp:
        return "description"
    return os.path.basename(inp["file"])


def score_portfolio(expected, merged):
    import re as _re
    checks = []
    n = expected.get("policyCount")
    if n is not None:
        ok = value_match("policyCount", n, len(merged)) if isinstance(n, dict) else len(merged) == n
        checks.append(("portfolio has %s policies" % fmt(n), ok, "got %d" % len(merged)))

    pol_raw = json.dumps([[p.get("type"), p.get("policy_subtype"), p.get("carrier"),
                           p.get("insuredName")] for p in merged]).lower()
    for s in expected.get("forbiddenInPolicies", []):
        ok = _re.search(r"\b" + _re.escape(s.lower()) + r"\b", pol_raw) is None
        checks.append(("no policy mentions %r" % s, ok, "FOUND" if not ok else "absent"))
    for c in expected.get("forbiddenCarriers", []):
        from portfolio_merge import similar
        hits = [p.get("carrier") for p in merged if p.get("carrier") and similar(c, p["carrier"])]
        checks.append(("no policy with carrier ~ %r" % c, not hits, "got %s" % hits if hits else "absent"))

    claimed = set()
    for exp_pol in expected.get("policies", []):
        spec = exp_pol.get("_match", {})
        label = " & ".join("%s~%s" % (k, fmt(v)) for k, v in spec.items()) or "policy"
        idx = match_policy(spec, merged, claimed)
        if idx is None:
            checks.append(("[%s] found" % label, False, "no unclaimed policy matched"))
            continue
        claimed.add(idx)
        act = merged[idx]
        for field, want in exp_pol.items():
            if field == "_match":
                continue
            ok = value_match(field, want, act.get(field))
            checks.append(("[%s] %s == %s" % (label, field, fmt(want)), ok, "got %s" % fmt(act.get(field))))

    for person, want in (expected.get("personTotals") or {}).items():
        mine = [p for p in merged if p.get("insuredName") and same_person(person, p["insuredName"])]
        if "count" in want:
            wc = want["count"]
            ok = value_match("count", wc, len(mine)) if isinstance(wc, dict) else len(mine) == wc
            checks.append(("%s has %s policies" % (person, fmt(wc)), ok, "got %d" % len(mine)))
        if "lifeTotal" in want:
            total = sum(p.get("naturalDeathBenefit") or 0 for p in mine if coverage_kind(p) == "life")
            checks.append(("%s life total == %s" % (person, fmt(want["lifeTotal"])),
                           value_match("lifeTotal", want["lifeTotal"], total), "got %s" % total))

    if expected.get("uniquePersonalNumbers"):
        nums = [normalize_policy_number(p["policyNumber"]) for p in merged
                if p.get("policyNumber") and p.get("source") != "Employer"]
        dupes = sorted({x for x in nums if nums.count(x) > 1})
        checks.append(("personal policy numbers unique", not dupes,
                       "duplicates: %s" % dupes if dupes else "all unique"))
    return checks


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--url", default=SUPABASE_URL)
    ap.add_argument("--token")
    ap.add_argument("--only", help="substring filter on scenario name")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    scenarios = []
    for path in sorted(glob.glob(os.path.join(PORTFOLIO_DIR, "**", "*.scenario.json"), recursive=True)):
        name = os.path.basename(path).replace(".scenario.json", "")
        if args.only and args.only.lower() not in name.lower():
            continue
        with open(path) as f:
            scenarios.append((name, json.load(f)))
    if not scenarios:
        sys.exit("No scenarios found in %s" % PORTFOLIO_DIR)

    if args.dry_run:
        for name, sc in scenarios:
            missing = [i["file"] for i in sc["inputs"]
                       if "file" in i and not os.path.exists(resolve_path(i["file"]))]
            print("%-28s %d inputs, %d policy assertions%s" % (
                name, len(sc["inputs"]), len(sc.get("expected", {}).get("policies", [])),
                "  MISSING: %s" % missing if missing else ""))
        print("%d scenarios OK." % len(scenarios))
        return

    token = get_id_token(args)
    run_dir = os.path.join(RESULTS_DIR, "portfolio-" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
    os.makedirs(run_dir, exist_ok=True)

    total_fail = 0
    for name, sc in scenarios:
        print("=== %s (%d inputs)" % (name, len(sc["inputs"])), flush=True)
        raw_policies = []
        errors = []
        for idx, inp in enumerate(sc["inputs"]):
            label = input_label(inp)
            endpoint = inp.get("endpoint", "parse-policy")
            if endpoint == "estimate-benefits" and "request" in inp:
                status, body = call_estimate(args.url, token, inp["request"])
            else:
                status, body = call_endpoint(args.url, token, endpoint, build_payload(inp, sc))
            if status != 200 or not body.get("success"):
                err = body.get("error", "HTTP %d" % status)
                print("  ✗ %-42s ERROR: %s" % (label, err), flush=True)
                errors.append((label, err))
                continue
            pols = body["data"].get("policies") or []
            for p in pols:
                p["sourceFileIdx"] = [idx]
            raw_policies.extend(pols)
            print("  ✓ %-42s %d policies" % (label, len(pols)), flush=True)

        merged = deduplicate_and_merge(raw_policies)
        with open(os.path.join(run_dir, name + ".portfolio.json"), "w") as f:
            json.dump({"raw": raw_policies, "merged": merged, "inputErrors": errors}, f, indent=2)

        checks = score_portfolio(sc.get("expected", {}), merged)
        if errors:
            checks.insert(0, ("all inputs succeeded", False, "%d input error(s)" % len(errors)))
        n_ok = sum(1 for c in checks if c[1])
        print("  %d raw -> %d merged. %s %d/%d checks" % (
            len(raw_policies), len(merged), "PASS" if n_ok == len(checks) else "FAIL", n_ok, len(checks)))
        for cname, ok, detail in checks:
            if not ok:
                print("    ✗ %s — %s" % (cname, detail))
                total_fail += 1
        print()

    print("Portfolios + raw responses: %s" % os.path.relpath(run_dir, os.getcwd()))
    sys.exit(1 if total_fail else 0)


if __name__ == "__main__":
    main()

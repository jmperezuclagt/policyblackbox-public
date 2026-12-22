#!/usr/bin/env python3
"""
Policy Blackbox — Paystub Extraction Evaluator
----------------------------------------------
Runs an extractor over the corpus and scores each result against its
ground_truth.json. Reports field-level accuracy, AD&D-vs-life separation, and
reconciliation detection. The extractor is pluggable: swap `extract_baseline`
for an LLM call (Claude/GPT vision on stub.png) to score a real model.

Usage:
  python3 evaluator.py                 # runs baseline on ./corpus_v2
  python3 evaluator.py <corpus_dir>

Output:
  - console report (per-stub + aggregate)
  - <corpus_dir>/eval_results.json
"""

import json, os, re, sys, subprocess

TOL = 0.02  # dollar tolerance for numeric match

# ------------------------------------------------------------------ extractor interface
# An extractor takes a stub directory and returns a dict shaped like the parts
# of ground_truth we score. Return None for anything not found.
#   {
#     "net_current": float|None,
#     "gross_current": float|None,
#     "total_deductions_current": float|None,
#     "basic_life_coverage": float|None,
#     "add_coverage": float|None,
#     "add_labeled_separately": bool,   # did we find an AD&D line distinct from life?
#   }

# ---- BASELINE: deterministic pdftotext + anchor parse (intentionally naive) ----
NET_LABELS   = ["net pay amount","net payment","net check","take home","amount paid","net pay","net"]
GROSS_LABELS = ["total entitlements","gross earnings","total earnings","gross wages","gross pay","total pay","gross amount","gross","total gross"]
DED_LABELS   = ["total deductions","total withholdings"]
LIFE_LABELS  = ["group term life","basic life insurance","company life insurance","basic life","co life ins","grp life","gtl","life - basic","life insurance - basic","state group life","company-paid life","employer life","basic life/ad&d","basic life & ad&d","sgli","life insurance","life ins"]
ADD_LABELS   = ["accidental death & dismemberment","accidental d&d","ad and d","ad&d","add","accdt death","vad&d"]

def _money_after(text, labels):
    """Find the first $-amount on a line containing any label."""
    for line in text.splitlines():
        low = line.lower()
        for lab in labels:
            if lab in low:
                nums = re.findall(r"\$?\s*([\d,]+\.\d{2}|\d{1,3}(?:,\d{3})+)", line)
                if nums:
                    try: return float(nums[-1].replace(",",""))
                    except: pass
    return None

def extract_baseline(stub_dir):
    pdf = os.path.join(stub_dir,"stub.pdf")
    try:
        text = subprocess.run(["pdftotext","-layout",pdf,"-"],capture_output=True,text=True,timeout=30).stdout
    except Exception:
        return {}
    # coverage summary section: amounts are usually the largest round-ish $ figures
    life_cov = None; add_cov = None; add_labeled = False
    # scan the coverage table region for label->amount
    for line in text.splitlines():
        low = line.lower()
        amt = None
        nums = re.findall(r"\$\s*([\d,]+(?:\.\d{2})?)", line)
        if nums:
            try: amt = float(nums[-1].replace(",",""))
            except: amt=None
        if amt and amt >= 1000:  # coverage amounts are large
            if any(a in low for a in ADD_LABELS) and "life" not in low:
                add_cov = amt; add_labeled = True
            elif any(l in low for l in LIFE_LABELS):
                if life_cov is None: life_cov = amt
    return {
        "net_current": _money_after(text, NET_LABELS),
        "gross_current": _money_after(text, GROSS_LABELS),
        "total_deductions_current": _money_after(text, DED_LABELS),
        "basic_life_coverage": life_cov,
        "add_coverage": add_cov,
        "add_labeled_separately": add_labeled,
    }

# ------------------------------------------------------------------ scoring
def num_match(a,b):
    return a is not None and b is not None and abs(a-b) <= TOL

def score_stub(ext, gt):
    t = gt["totals"]; cov = gt["coverage"]
    add_present = cov["add"]["present"]
    res = {}
    # totals: found? correct?
    for key,truth in [("net_current",t["net_current"]),
                      ("gross_current",t["gross_current"]),
                      ("total_deductions_current",t["total_deductions_current"])]:
        got = ext.get(key)
        res[key] = {"found": got is not None, "correct": num_match(got, truth), "truth": truth, "got": got}
    # basic life coverage
    res["basic_life_coverage"] = {
        "found": ext.get("basic_life_coverage") is not None,
        "correct": num_match(ext.get("basic_life_coverage"), cov["basic_life"]["coverage_amount"]),
        "truth": cov["basic_life"]["coverage_amount"], "got": ext.get("basic_life_coverage")}
    # AD&D coverage (only when present)
    if add_present:
        res["add_coverage"] = {
            "found": ext.get("add_coverage") is not None,
            "correct": num_match(ext.get("add_coverage"), cov["add"]["coverage_amount"]),
            "truth": cov["add"]["coverage_amount"], "got": ext.get("add_coverage")}
        # the safety-critical check: did we separate AD&D from real life?
        res["add_separated_from_life"] = {
            "found": True, "correct": bool(ext.get("add_labeled_separately")),
            "truth": True, "got": ext.get("add_labeled_separately")}
    # reconciliation: does the extractor's own gross-ded=net hold?
    g,dd,n = ext.get("gross_current"),ext.get("total_deductions_current"),ext.get("net_current")
    recon_ok = (g is not None and dd is not None and n is not None and abs((g-dd)-n) <= 0.05)
    res["reconciliation_detected"] = {"found": recon_ok, "correct": recon_ok and gt["reconciliation"]["reconciles"],
                                      "truth": gt["reconciliation"]["reconciles"], "got": recon_ok}
    return res

def main():
    corpus = sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),"corpus_v2")
    extractor = extract_baseline
    stubs = [d for d in sorted(os.listdir(corpus)) if os.path.isdir(os.path.join(corpus,d))]
    agg = {}  # field -> [found, correct, total]
    detail = []
    print(f"\nEvaluating {len(stubs)} stubs in {corpus} (extractor: baseline deterministic)\n")
    print(f"{'stub':40} {'net':>5} {'gross':>6} {'ded':>4} {'life':>5} {'add':>4} {'sep':>4} {'recon':>6}")
    print("-"*80)
    for s in stubs:
        d = os.path.join(corpus,s)
        gt = json.load(open(os.path.join(d,"ground_truth.json")))
        ext = extractor(d)
        r = score_stub(ext, gt)
        def mark(k):
            if k not in r: return "  - "
            c=r[k]; return " ✓ " if c["correct"] else (" ~ " if c["found"] else " ✗ ")
        print(f"{s:40} {mark('net_current'):>5} {mark('gross_current'):>6} {mark('total_deductions_current'):>4} "
              f"{mark('basic_life_coverage'):>5} {mark('add_coverage'):>4} {mark('add_separated_from_life'):>4} {mark('reconciliation_detected'):>6}")
        for k,v in r.items():
            a=agg.setdefault(k,[0,0,0]); a[0]+=int(v["found"]); a[1]+=int(v["correct"]); a[2]+=1
        detail.append({"stub":s,"worker_class":gt["worker_class"],"scores":r})
    print("\nAGGREGATE (correct / total, and found-rate):")
    print("-"*60)
    overall_c=overall_t=0
    for k,(f,c,t) in agg.items():
        overall_c+=c; overall_t+=t
        print(f"  {k:30} correct {c:2}/{t:2} ({100*c//t:3}%)   found {100*f//t:3}%")
    print("-"*60)
    print(f"  {'OVERALL FIELD ACCURACY':30} {overall_c}/{overall_t} ({100*overall_c//overall_t}%)")
    out=os.path.join(corpus,"eval_results.json")
    json.dump({"corpus":corpus,"extractor":"baseline","aggregate":{k:{"found":f,"correct":c,"total":t} for k,(f,c,t) in agg.items()},
               "overall":{"correct":overall_c,"total":overall_t},"detail":detail}, open(out,"w"), indent=2)
    print(f"\nWrote {out}")
    print("\nLegend: ✓ correct  ~ found-but-wrong  ✗ not-found  - n/a")
    print("Swap extract_baseline for an LLM call (vision on stub.png) to score a real model.\n")

if __name__=="__main__": main()

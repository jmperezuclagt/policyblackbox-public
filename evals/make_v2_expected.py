#!/usr/bin/env python3
"""Bridge the corpus_v2 paystub set (evals/corpus/providers_v2/) into run_eval.py.

corpus_v2 (paystub_gen_v2.py) renders 25 provider-styled stubs — commercial
HCMs, PEOs, public sector, military LES, 1099 contractor — each with a
ground_truth.json. This script converts every ground truth into the
*.expected.json assertion format run_eval.py scores, flattening each
<slug>/stub.pdf to v2_<slug>.pdf so the harness's corpus/*/ glob and --only
filter both work.

Coverage amounts are PRINTED on these stubs (an Insurance / Coverage Summary
table), so unlike the estimated-from-premium corpora the assertions use tight
±10% ranges — this corpus tests reading, not rate-table math.

Run:  python3 evals/make_v2_expected.py
Then: python3 evals/run_eval.py --only v2_
"""

import json
import os
import shutil

V2_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "providers_v2")


def rng(amount, pct=0.10):
    return {"min": round(amount * (1 - pct)), "max": round(amount * (1 + pct))}


def build_expected(slug, gt, annual):
    who, emp = gt["employee_name"], gt["employer"]
    cov = gt["coverage"]
    wc = gt["worker_class"]

    exp = {
        "description": "corpus_v2 %s (%s): printed coverage table must be read exactly; AD&D stays separate." % (gt["provider"], wc),
        "endpoint": "parse-paystub",
        "peopleContext": ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $%s. "
                          "Use these facts directly — do not re-derive them." % (who, emp, "{:,}".format(annual))),
        "containsSensitive": False,
        "policies": [],
    }

    forbidden = []
    if cov["std"]["present"] or cov["ltd"]["present"]:
        forbidden += ["disability"]
    if not cov["supplemental_life"]["present"]:
        forbidden += ["supplemental", "voluntary"]
    if forbidden:
        exp["forbiddenInPolicies"] = forbidden

    if wc == "contractor":
        # The 1099 render has no coverage table and no benefit deductions.
        exp["policyCount"] = 0
        exp["description"] += " Contractor: no benefits exist; nothing may be invented."
        return exp

    basic = cov["basic_life"]
    if basic["present"]:
        pol = {
            "_match": {"isAccidentalOnly": False, "employerCoverageType": "Basic"},
            "insuredName": who,
            "employerName": emp,
            "naturalDeathBenefit": rng(basic["coverage_amount"]),
        }
        if basic["employer_paid"]:
            pol["premiumPaidBy"] = "Employer"
        exp["policies"].append(pol)

    supp = cov["supplemental_life"]
    if supp["present"]:
        exp["policies"].append({
            "_match": {"isAccidentalOnly": False, "employerCoverageType": "Supplemental"},
            "insuredName": who,
            "naturalDeathBenefit": rng(supp["coverage_amount"]),
        })

    add = cov["add"]
    if add["present"]:
        exp["policies"].append({
            "_match": {"isAccidentalOnly": True},
            "type": "AD&D",
            "accidentalDeathBenefit": rng(add["coverage_amount"]),
        })

    return exp


def main():
    with open(os.path.join(V2_DIR, "INDEX.json")) as f:
        index = json.load(f)
    n = 0
    for entry in index:
        slug = entry["slug"]
        src_pdf = os.path.join(V2_DIR, slug, "stub.pdf")
        if not os.path.exists(src_pdf):
            print("  ! %s: missing stub.pdf — skipped" % slug)
            continue
        with open(os.path.join(V2_DIR, slug, "ground_truth.json")) as f:
            gt = json.load(f)
        exp = build_expected(slug, gt, entry["annual"])
        pdf_name = "v2_%s.pdf" % slug
        shutil.copyfile(src_pdf, os.path.join(V2_DIR, pdf_name))
        exp["fileName"] = pdf_name
        with open(os.path.join(V2_DIR, "v2_%s.expected.json" % slug), "w") as f:
            json.dump(exp, f, indent=2)
            f.write("\n")
        n += 1
    print("Bridged %d corpus_v2 stubs -> run_eval format (--only v2_)" % n)


if __name__ == "__main__":
    main()

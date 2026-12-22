#!/usr/bin/env python3
"""Fetch REAL-WORLD test documents (evals/corpus/realworld/ — gitignored,
third-party content is never committed; rerun this script to refetch).

  - ADP's annotated "Reading Your Form W-2" (real layout, labels but NO values
    -> the analyzer must invent nothing)
  - Old blank IRS W-2 forms (2010, 2020) -> same conservatism trap
  - Real life-insurance app screenshots from the public iTunes API:
    NYL dashboard (a whole-life card NEXT TO a variable annuity card — the
    annuity is out of scope and must be skipped) and a Guardian policy summary
    (no carrier name visible anywhere -> carrier must not be hallucinated)

Each gets an .expected.json so run_eval.py picks the directory up like any
other corpus.
"""

import json
import os
import urllib.request

RW = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "realworld")

FETCHES = [
    ("adp_reading_w2.pdf", "https://www.adp.com/~/media/PDF/2012%20Reading%20Your%20Form%20W2.ashx"),
    ("irs_w2_2010_blank.pdf", "https://www.irs.gov/pub/irs-prior/fw2--2010.pdf"),
    ("irs_w2_2020_blank.pdf", "https://www.irs.gov/pub/irs-prior/fw2--2020.pdf"),
]

# iTunes screenshot URLs move over time; refetch via
# https://itunes.apple.com/search?term=life+insurance+policy&entity=software
SHOTS = [
    ("nyl_app_shot1.png", "New York Life", 1),
    ("guardian_app_shot1.png", "GUARDIAN® Accounts & Policies", 1),
]

EXPECTED = {
    "adp_reading_w2": {
        "description": "REAL ADP annotated W-2 guide: real layout, placeholder labels, NO values anywhere -> zero policies may be invented.",
        "endpoint": "parse-paystub",
        "peopleContext": "\n\nThis W-2 belongs to Test Person R, age 40.",
        "policyCount": 0,
        "policies": [],
    },
    "irs_w2_2010_blank": {
        "description": "REAL blank 2010 IRS W-2: no Box 12 C value -> no coverage invented.",
        "endpoint": "parse-paystub",
        "peopleContext": "\n\nThis W-2 belongs to Test Person R, age 40.",
        "policyCount": 0,
        "policies": [],
    },
    "irs_w2_2020_blank": {
        "description": "REAL blank 2020 IRS W-2: no Box 12 C value -> no coverage invented.",
        "endpoint": "parse-paystub",
        "peopleContext": "\n\nThis W-2 belongs to Test Person R, age 40.",
        "policyCount": 0,
        "policies": [],
    },
    "nyl_app_shot1": {
        "description": "REAL New York Life app screenshot: whole-life card ($80,082) NEXT TO a variable-annuity card ($50,297) — the annuity is NOT life insurance and must be skipped.",
        "documentType": "image/png",
        "policyCount": 1,
        "containsSensitive": False,
        "forbiddenInPolicies": ["annuity"],
        "policies": [{
            "_match": {"type": "Whole Life"},
            "naturalDeathBenefit": {"min": 80000, "max": 80200},
        }],
    },
    "guardian_app_shot1": {
        "description": "REAL Guardian app policy summary: $25,074 death benefit, $25,073.93 cash value, NO carrier name visible — nothing may be hallucinated into the carrier field beyond the visible screen.",
        "documentType": "image/png",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"insuredName": "J. Doe"},
            "type": "Whole Life",
            "naturalDeathBenefit": {"min": 25000, "max": 25100},
            "cashValue": {"min": 25000, "max": 25100},
        }],
    },
}


def main():
    os.makedirs(RW, exist_ok=True)
    for name, url in FETCHES:
        path = os.path.join(RW, name)
        if not os.path.exists(path):
            urllib.request.urlretrieve(url, path)
            print("fetched", name)
    with urllib.request.urlopen(
        "https://itunes.apple.com/search?term=life+insurance+policy&entity=software&country=us&limit=8"
    ) as r:
        results = json.load(r).get("results", [])
    by_name = {x.get("trackName"): x for x in results}
    for fname, app, idx in SHOTS:
        path = os.path.join(RW, fname)
        if os.path.exists(path):
            continue
        shots = (by_name.get(app) or {}).get("screenshotUrls") or []
        if len(shots) > idx:
            big = shots[idx].rsplit("/", 1)[0] + "/1242x2208bb.png"
            urllib.request.urlretrieve(big, path)
            print("fetched", fname)
        else:
            print("WARNING: no screenshot for", app)
    n = 0
    for name, exp in EXPECTED.items():
        ext = ".png" if name.endswith("shot1") else ".pdf"
        if not os.path.exists(os.path.join(RW, name + ext)):
            print("WARNING: %s%s missing — expected.json skipped" % (name, ext))
            continue
        exp["fileName"] = name + ext
        with open(os.path.join(RW, name + ".expected.json"), "w") as f:
            json.dump(exp, f, indent=2)
            f.write("\n")
        n += 1
    print("%d real-world docs ready in %s" % (n, RW))


if __name__ == "__main__":
    main()

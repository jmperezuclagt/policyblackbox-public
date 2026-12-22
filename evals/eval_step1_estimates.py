#!/usr/bin/env python3
"""Broad Step 1 (estimate-benefits) eval — NOT tailored to any one household.

Runs a diverse spread of employer size/industry/sector x job title x pay band
combinations through the deployed estimate-benefits function (deep research,
real web_search) and reports what it actually returned: amount, confidence,
whether the amount looks suspiciously like an echoed salary (the exact bug
class fixed earlier), and how many sources backed the answer.

This is a live-network eval (real Claude + real web_search), not the
corpus-based scorer in run_eval.py — there's no fixed ground truth for "what
Delta's actual basic life plan is," so this reports raw findings for human
review rather than pass/fail.

Usage:
  PBB_EMAIL=... PBB_PASSWORD=... python3 evals/eval_step1_estimates.py
  PBB_ID_TOKEN=eyJ...                python3 evals/eval_step1_estimates.py
"""

import json
import os
import sys
import time
import urllib.request
import urllib.error
from concurrent.futures import ThreadPoolExecutor, as_completed

FIREBASE_API_KEY = "AIzaSyBcAwTtzu9m8hUpdKKDt8hN5vwMDjZgFY4"
SB_URL = "https://xkmluwbtzbpihlzvczdd.supabase.co/functions/v1/estimate-benefits"

# Deliberately spans: big-tech, retail (hourly + salaried), healthcare,
# manufacturing, hospitality, finance (junior + senior), nonprofit, private
# education, federal/state/county public sector, a likely-too-small employer
# (should be SKIPPED, not estimated), energy, airline, media/streaming,
# grocery (hourly), and a mid-size regional employer with no national profile.
PROFILES = [
    {"name": "Dana Okafor",       "employer": "Google",                          "title": "Software Engineer II",       "salary": "155000", "age": 29},
    {"name": "Priya Sundaram",    "employer": "Target",                          "title": "Store Associate",            "salary": "34000",  "age": 22},
    {"name": "Marcus Webb",       "employer": "Walmart",                         "title": "Store Manager",              "salary": "68000",  "age": 41},
    {"name": "Renata Alves",      "employer": "Kaiser Permanente",               "title": "Registered Nurse",           "salary": "96000",  "age": 34},
    {"name": "Tobias Ferreira",   "employer": "Caterpillar",                     "title": "CNC Machinist",              "salary": "58000",  "age": 38},
    {"name": "Ines Delacroix",    "employer": "Marriott International",         "title": "Front Desk Agent",           "salary": "33000",  "age": 24},
    {"name": "Samuel Onwuka",     "employer": "JPMorgan Chase",                  "title": "Financial Analyst",          "salary": "88000",  "age": 27},
    {"name": "Elena Kowalczyk",   "employer": "Goldman Sachs",                   "title": "Vice President",             "salary": "225000", "age": 39},
    {"name": "Fatima Rahimi",     "employer": "American Red Cross",              "title": "Program Coordinator",        "salary": "49000",  "age": 31},
    {"name": "Owen Whitfield",    "employer": "Crestwood Academy",               "title": "High School Teacher",        "salary": "54000",  "age": 33},
    {"name": "Grace Adeyemi",     "employer": "U.S. Department of Veterans Affairs", "title": "Program Analyst",        "salary": "82000",  "age": 36},
    {"name": "Hector Villareal",  "employer": "State of Texas",                  "title": "Administrative Assistant",   "salary": "42000",  "age": 45},
    {"name": "Naomi Blackwood",   "employer": "Los Angeles County",              "title": "Social Worker",              "salary": "65000",  "age": 30},
    {"name": "Devon Kirchner",    "employer": "Dave's Auto Repair",              "title": "Mechanic",                   "salary": "45000",  "age": 28},
    {"name": "Zoe Halvorsen",     "employer": "Delta Air Lines",                 "title": "Flight Attendant",           "salary": "48000",  "age": 26},
    {"name": "Anders Lindqvist",  "employer": "ExxonMobil",                      "title": "Process Engineer",           "salary": "135000", "age": 32},
    {"name": "Camille Beaumont",  "employer": "Netflix",                        "title": "Software Engineer",          "salary": "210000", "age": 31},
    {"name": "Ray Dominguez",     "employer": "Kroger",                          "title": "Cashier",                    "salary": "28000",  "age": 20},
    {"name": "Wendell Park",      "employer": "Midstate Regional Credit Union",  "title": "Branch Manager",             "salary": "72000",  "age": 44},
    {"name": "Aisha Bennett",     "employer": "Cornell University",              "title": "Administrative Coordinator", "salary": "52000",  "age": 29},
    # Public sector, deliberately broad: federal (civilian + a different
    # agency), multiple states, city, county, K-12 public school district,
    # public university (different from Cornell, a state system), and a
    # federal-adjacent postal worker — covers the classification tiers
    # (represented/rank-and-file vs managerial/supervisory) the fix targets.
    {"name": "Marcus Fielding",   "employer": "U.S. Social Security Administration", "title": "Claims Specialist",      "salary": "68000",  "age": 40},
    {"name": "Julissa Marrero",   "employer": "United States Postal Service",    "title": "Mail Carrier",               "salary": "51000",  "age": 27},
    {"name": "Trent Abernathy",   "employer": "State of Ohio",                   "title": "Program Manager",            "salary": "76000",  "age": 47},
    {"name": "Coretta Sims",      "employer": "State of New York",               "title": "Case Worker",                "salary": "58000",  "age": 34},
    {"name": "Diego Faralla",     "employer": "City of Chicago",                 "title": "Sanitation Worker",          "salary": "54000",  "age": 38},
    {"name": "Harriet Okonjo",    "employer": "City of Austin",                  "title": "City Planner",               "salary": "71000",  "age": 33},
    {"name": "Beatriz Nogueira",  "employer": "Miami-Dade County",               "title": "Administrative Supervisor",  "salary": "63000",  "age": 41},
    {"name": "Colton Ashby",      "employer": "Denver Public Schools",           "title": "Middle School Teacher",      "salary": "56000",  "age": 29},
    {"name": "Whitney Larue",     "employer": "University of Michigan",          "title": "Research Associate",         "salary": "59000",  "age": 30},
    {"name": "Abraham Kessler",   "employer": "U.S. Department of Defense",      "title": "Civilian Logistics Analyst", "salary": "84000",  "age": 43},
]


def http_json(url, payload, headers, timeout=180):
    req = urllib.request.Request(
        url, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", **headers}, method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        try:
            body = json.loads(e.read().decode())
        except Exception:
            body = {"error": "HTTP %d" % e.code}
        return e.code, body
    except OSError as e:
        return 0, {"error": "network: %s" % e}


def get_token():
    token = os.environ.get("PBB_ID_TOKEN")
    if token:
        return token.strip()
    email, password = os.environ.get("PBB_EMAIL"), os.environ.get("PBB_PASSWORD")
    if email and password:
        status, body = http_json(
            "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" + FIREBASE_API_KEY,
            {"email": email, "password": password, "returnSecureToken": True}, {}, timeout=30,
        )
        if status == 200 and body.get("idToken"):
            return body["idToken"]
        sys.exit("Sign-in failed: %s" % json.dumps(body)[:300])
    sys.exit("Set PBB_ID_TOKEN or PBB_EMAIL+PBB_PASSWORD")


def run_one(token, profile, deep=True):
    status, start = http_json(SB_URL, {"action": "start", "deep": deep, "person": profile, "peopleContext": ""},
                               {"x-firebase-token": token})
    if status != 200 or not start.get("jobId"):
        return {"profile": profile, "error": "start failed: %s" % json.dumps(start)[:200]}
    job_id = start["jobId"]
    deadline = time.time() + 150
    while time.time() < deadline:
        time.sleep(4)
        status, poll = http_json(SB_URL, {"action": "poll", "jobId": job_id}, {"x-firebase-token": token})
        if status != 200:
            return {"profile": profile, "error": "poll HTTP %d: %s" % (status, json.dumps(poll)[:200])}
        if poll.get("status") == "done":
            return {"profile": profile, "data": poll.get("data")}
        if poll.get("status") == "error":
            return {"profile": profile, "error": poll.get("error")}
    return {"profile": profile, "error": "timed out"}


def salary_num(s):
    try:
        return float(str(s).replace(",", "").replace("$", ""))
    except Exception:
        return None


def analyze(result):
    p, d, err = result["profile"], result.get("data"), result.get("error")
    row = {"employer": p["employer"], "title": p["title"], "salary": p["salary"]}
    if err:
        row["error"] = err
        return row
    policies = d.get("policies", []) if d else []
    row["policyCount"] = len(policies)
    row["sourceCount"] = len(d.get("sources", []) if d else [])
    sal = salary_num(p["salary"])
    findings = []
    for pol in policies:
        amt = pol.get("naturalDeathBenefit") or pol.get("accidentalDeathBenefit") or 0
        salary_echo = sal and amt and abs(amt - sal) < max(1, sal * 0.01)
        findings.append({
            "type": pol.get("type"), "amount": amt, "confidence": pol.get("confidence"),
            "carrier": pol.get("carrier"), "SALARY_ECHO_FLAG": bool(salary_echo),
        })
    row["findings"] = findings
    row["overallConfidence"] = d.get("overallConfidence") if d else None
    return row


def main():
    token = get_token()
    print("Running %d profiles (deep research, parallel 4)...\n" % len(PROFILES))
    results = []
    with ThreadPoolExecutor(max_workers=4) as ex:
        futures = {ex.submit(run_one, token, p): p for p in PROFILES}
        for i, fut in enumerate(as_completed(futures), 1):
            r = fut.result()
            results.append(r)
            p = r["profile"]
            print("[%2d/%d] %-32s %-30s $%s" % (i, len(PROFILES), p["employer"], p["title"], p["salary"]))

    rows = [analyze(r) for r in results]
    # Keep report order stable = PROFILES order, not completion order.
    order = {p["employer"]: i for i, p in enumerate(PROFILES)}
    rows.sort(key=lambda r: order.get(r["employer"], 999))

    print("\n" + "=" * 100)
    print("STEP 1 ESTIMATE EVAL — %d profiles across industries/sizes/pay bands" % len(rows))
    print("=" * 100)
    flags = 0
    for row in rows:
        print("\n%s — %s ($%s)" % (row["employer"], row["title"], row["salary"]))
        if "error" in row:
            print("  ERROR: %s" % row["error"])
            continue
        print("  policies: %d | sources: %d | overall confidence: %s" %
              (row["policyCount"], row["sourceCount"], row["overallConfidence"]))
        for f in row["findings"]:
            echo = "  <<< SALARY ECHO — amount equals salary >>>" if f["SALARY_ECHO_FLAG"] else ""
            if f["SALARY_ECHO_FLAG"]:
                flags += 1
            print("    %-6s $%-10s %-8s %s%s" % (f["type"], f["amount"], f["confidence"], f["carrier"], echo))

    print("\n" + "=" * 100)
    print("SUMMARY: %d/%d profiles had at least one salary-echo flag" %
          (sum(1 for r in rows if any(f["SALARY_ECHO_FLAG"] for f in r.get("findings", []))), len(rows)))
    conf_counts = {}
    for r in rows:
        for f in r.get("findings", []):
            conf_counts[f["confidence"]] = conf_counts.get(f["confidence"], 0) + 1
    print("Confidence distribution across all emitted policies:", conf_counts)
    zero_policy_employers = [r["employer"] for r in rows if r.get("policyCount") == 0 and "error" not in r]
    print("Employers with ZERO policies emitted (should only be genuinely-too-small ones):", zero_policy_employers)

    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "results", "step1_eval_%d.json" % int(time.time()))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w") as f:
        json.dump(rows, f, indent=2)
    print("\nFull results: %s" % out_path)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Adversarial authorization probe for the analysis-jobs flow.

User A starts an estimate job; user B (a different Firebase account) tries to
poll A's jobId. The function must refuse (404 "Job not found") — job results
contain names, employers, salaries. Also probes a garbage jobId and a missing
token. Requires the ASYNC estimate-benefits to be deployed; against the legacy
sync function it reports SKIPPED.

  PBB_EMAIL / PBB_PASSWORD           user A (existing eval account)
  PBB_EMAIL2 / PBB_PASSWORD2         user B (second throwaway account)
"""

import json
import os
import sys
import time
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from run_eval import SUPABASE_URL, FIREBASE_API_KEY, http_json  # noqa: E402

URL = SUPABASE_URL + "/functions/v1/estimate-benefits"


def sign_in(email, password):
    status, body = http_json(
        "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" + FIREBASE_API_KEY,
        {"email": email, "password": password, "returnSecureToken": True}, {}, timeout=30)
    if status != 200:
        sys.exit("sign-in failed for %s: %s" % (email, json.dumps(body)[:200]))
    return body["idToken"]


def main():
    tok_a = sign_in(os.environ["PBB_EMAIL"], os.environ["PBB_PASSWORD"])
    tok_b = sign_in(os.environ["PBB_EMAIL2"], os.environ["PBB_PASSWORD2"])

    status, body = http_json(URL, {
        "action": "start",
        "person": {"name": "Authz Probe", "employer": "California State University, Los Angeles",
                   "salary": 60000, "age": 30},
    }, {"x-firebase-token": tok_a})
    if status != 200 or not body.get("success"):
        sys.exit("start failed: %s %s" % (status, json.dumps(body)[:200]))
    if "jobId" not in body:
        print("SKIPPED: deployed estimate-benefits is the legacy sync version (no jobs to probe).")
        return
    job_id = body["jobId"]
    print("user A started job", job_id)

    results = []
    s, b = http_json(URL, {"action": "poll", "jobId": job_id}, {"x-firebase-token": tok_b})
    results.append(("cross-user poll must be refused", s == 404,
                    "got %s %s" % (s, json.dumps(b)[:120])))
    s, b = http_json(URL, {"action": "poll", "jobId": "00000000-0000-0000-0000-000000000000"},
                     {"x-firebase-token": tok_a})
    results.append(("garbage jobId must 404", s == 404, "got %s" % s))
    s, b = http_json(URL, {"action": "poll", "jobId": job_id}, {})
    results.append(("missing token must 401", s == 401, "got %s" % s))

    deadline = time.time() + 150
    owner_ok = False
    while time.time() < deadline:
        s, b = http_json(URL, {"action": "poll", "jobId": job_id}, {"x-firebase-token": tok_a})
        if s == 200 and b.get("status") in ("done", "error"):
            owner_ok = True
            break
        time.sleep(5)
    results.append(("owner poll reaches terminal status", owner_ok, "job finished" if owner_ok else "timed out"))

    fails = 0
    for name, ok, detail in results:
        print("  %s %s — %s" % ("✅" if ok else "❌", name, detail))
        fails += 0 if ok else 1
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()

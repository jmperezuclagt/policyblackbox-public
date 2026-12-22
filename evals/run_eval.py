#!/usr/bin/env python3
"""Run the Policy Blackbox document-extraction eval against the DEPLOYED
parse-policy edge function and score results against the corpus ground truth.

Zero dependencies (stdlib only, Python 3.9+).

Auth (one of):
  PBB_ID_TOKEN=<firebase id token>            # paste a token
  PBB_EMAIL=... PBB_PASSWORD=...              # sign in a (test) account
  --token <firebase id token>

Usage:
  python3 evals/run_eval.py                   # run whole corpus
  python3 evals/run_eval.py --only employer   # substring filter on doc name
  python3 evals/run_eval.py --dry-run         # validate corpus, no API calls
  python3 evals/run_eval.py --selftest        # exercise the scorer offline

Each run writes evals/results/run-<timestamp>/ with raw responses and a
report.md, and prints a summary. Exit code 0 = all checks passed.
"""

import argparse
import base64
import datetime
import glob
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

EVALS_DIR = os.path.dirname(os.path.abspath(__file__))
CORPUS_DIR = os.path.join(EVALS_DIR, "corpus")
RESULTS_DIR = os.path.join(EVALS_DIR, "results")

SUPABASE_URL = "https://xkmluwbtzbpihlzvczdd.supabase.co"
# Firebase Web API key — public, same one shipped in the client bundle.
FIREBASE_API_KEY = "AIzaSyBcAwTtzu9m8hUpdKKDt8hN5vwMDjZgFY4"

NAME_FIELDS = {"insuredName", "payerName", "primaryBeneficiary", "secondaryBeneficiary"}
SUBSTRING_FIELDS = {"policy_subtype", "employerName"}
EXACT_CI_FIELDS = {"type", "source", "premiumPaidBy"}
DATE_FIELDS = {"issueDate", "expirationDate", "maturityDate"}


# ------------------------------------------------------------------ scoring

def norm(s):
    return re.sub(r"[^a-z0-9]+", "", str(s).lower())


def loose_contains(a, b):
    """True if either normalized string contains the other (both non-empty)."""
    na, nb = norm(a), norm(b)
    return bool(na) and bool(nb) and (na in nb or nb in na)


def name_tokens(s):
    return [t for t in re.split(r"[^a-zA-Z]+", str(s).lower()) if len(t) > 1]


def name_match(expected, actual):
    """Same person: last tokens equal, first tokens prefix-compatible."""
    et, at = name_tokens(expected), name_tokens(actual)
    if not et or not at:
        return False
    if et[-1] != at[-1]:
        return False
    return et[0].startswith(at[0]) or at[0].startswith(et[0])


def num_match(expected, actual, tol=0.02):
    if actual is None:
        actual = 0
    if not isinstance(actual, (int, float)) or isinstance(actual, bool):
        return False
    if expected == 0:
        return actual == 0
    return abs(actual - expected) <= max(1.0, abs(expected) * tol)


def value_match(field, expected, actual):
    """Compare one expected field value against the actual policy value.
    `expected` may be a list = any-of alternatives, or {"exact": N} to demand
    numeric equality (no tolerance) — for values the model must compute."""
    if isinstance(expected, dict) and "exact" in expected:
        if actual is None:
            actual = 0
        return (isinstance(actual, (int, float)) and not isinstance(actual, bool)
                and abs(actual - expected["exact"]) <= 0.5)
    if isinstance(expected, dict) and ("min" in expected or "max" in expected):
        if actual is None:
            actual = 0
        if not isinstance(actual, (int, float)) or isinstance(actual, bool):
            return False
        return expected.get("min", float("-inf")) <= actual <= expected.get("max", float("inf"))
    if isinstance(expected, list) and field != "riders":
        return any(value_match(field, e, actual) for e in expected)
    if expected is None:
        return actual in (None, "", 0) if field in DATE_FIELDS else actual is None
    if isinstance(expected, bool):
        return actual is expected
    if isinstance(expected, (int, float)):
        return num_match(expected, actual)
    if field == "riders":
        if not isinstance(actual, list):
            return False
        return all(any(loose_contains(er, ar) for ar in actual) for er in expected)
    if actual is None:
        return False
    if field == "carrier":
        return loose_contains(expected, actual)
    if field in NAME_FIELDS:
        return name_match(expected, actual)
    if field in SUBSTRING_FIELDS:
        return loose_contains(expected, actual)
    if field == "policyNumber":
        return norm(expected) == norm(actual)
    if field in DATE_FIELDS:
        return str(expected).strip() == str(actual).strip()
    if field in EXACT_CI_FIELDS:
        return str(expected).strip().lower() == str(actual).strip().lower()
    return loose_contains(expected, actual)


def fmt(v):
    return json.dumps(v) if not isinstance(v, str) else v


def match_policy(match_spec, policies, claimed):
    """Find the first unclaimed actual policy satisfying every _match criterion."""
    for i, pol in enumerate(policies):
        if i in claimed:
            continue
        if all(value_match(f, v, pol.get(f)) for f, v in match_spec.items()):
            return i
    return None


def score_doc(expected, data):
    """Score one parse-policy response body (`data` = response['data']).
    Returns list of (check_name, passed, detail)."""
    checks = []
    policies = data.get("policies") or []

    n = expected.get("policyCount")
    if n is not None:
        ok = len(policies) == n
        checks.append(("policyCount == %d" % n, ok, "got %d" % len(policies)))

    if "containsSensitive" in expected:
        want = expected["containsSensitive"]
        got = bool(data.get("containsSensitive"))
        checks.append(("containsSensitive is %s" % want, got == want, "got %s" % got))

    if "recommendCoverageDoc" in expected:
        want = expected["recommendCoverageDoc"]
        got = bool(data.get("recommendCoverageDoc"))
        checks.append(("recommendCoverageDoc is %s" % want, got == want, "got %s" % got))

    if "clarifyingQuestionsMin" in expected:
        want = expected["clarifyingQuestionsMin"]
        got = data.get("clarifyingQuestions")
        n_got = len(got) if isinstance(got, list) else 0
        checks.append(("asks >= %d clarifying question(s)" % want, n_got >= want,
                       "got %d (deployed function may predate clarifyingQuestions)" % n_got))

    raw = json.dumps(data)
    for s in expected.get("forbiddenSubstrings", []):
        ok = s not in raw
        checks.append(("response never contains %r" % s, ok, "FOUND in response" if not ok else "absent"))

    # scan only identity fields — notes may legitimately EXPLAIN skipped rows
    pol_raw = json.dumps([[p.get("type"), p.get("policy_subtype"), p.get("carrier"),
                           p.get("insuredName")] for p in policies]).lower()
    for s in expected.get("forbiddenInPolicies", []):
        ok = re.search(r"\b" + re.escape(s.lower()) + r"\b", pol_raw) is None
        checks.append(("no policy mentions %r" % s, ok, "FOUND in policies" if not ok else "absent"))

    for c in expected.get("forbiddenCarriers", []):
        hits = [p.get("carrier") for p in policies if p.get("carrier") and loose_contains(c, p["carrier"])]
        checks.append(("no policy with carrier ~ %r" % c, not hits, "got %s" % hits if hits else "absent"))

    claimed = set()
    for exp_pol in expected.get("policies", []):
        spec = exp_pol.get("_match", {})
        label = " & ".join("%s~%s" % (k, fmt(v)) for k, v in spec.items()) or "policy"
        idx = match_policy(spec, policies, claimed)
        if idx is None:
            checks.append(("[%s] found" % label, False, "no unclaimed policy matched"))
            continue
        claimed.add(idx)
        act = policies[idx]
        for field, want in exp_pol.items():
            if field == "_match":
                continue
            got = act.get(field)
            ok = value_match(field, want, got)
            checks.append(("[%s] %s == %s" % (label, field, fmt(want)), ok, "got %s" % fmt(got)))
    return checks


# ------------------------------------------------------------------ corpus

def load_corpus(only=None):
    docs = []
    for exp_path in sorted(glob.glob(os.path.join(CORPUS_DIR, "*", "*.expected.json"))):
        with open(exp_path) as f:
            expected = json.load(f)
        pdf_path = os.path.join(os.path.dirname(exp_path), expected["fileName"])
        name = os.path.splitext(expected["fileName"])[0]
        if only and not any(o.strip().lower() in name.lower() for o in only.split(",") if o.strip()):
            continue
        if "request" not in expected and not os.path.exists(pdf_path):
            print("WARNING: %s names missing file %s — skipped" % (exp_path, pdf_path))
            continue
        docs.append({"name": name, "pdf": pdf_path, "expected": expected})
    return docs


# ------------------------------------------------------------------ network

def http_json(url, payload, headers, timeout=300):
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json", **headers},
        method="POST",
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
    except OSError as e:  # timeouts, connection resets, TLS failures
        return 0, {"error": "network: %s" % e}


def get_id_token(args):
    token = args.token or os.environ.get("PBB_ID_TOKEN")
    if token:
        return token.strip()
    email = os.environ.get("PBB_EMAIL")
    password = os.environ.get("PBB_PASSWORD")
    if email and password:
        status, body = http_json(
            "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" + FIREBASE_API_KEY,
            {"email": email, "password": password, "returnSecureToken": True},
            {},
            timeout=30,
        )
        if status == 200 and body.get("idToken"):
            print("Signed in as %s" % email)
            return body["idToken"]
        sys.exit("Firebase sign-in failed: %s" % json.dumps(body)[:300])
    sys.exit(
        "No credentials. Set PBB_ID_TOKEN, or PBB_EMAIL + PBB_PASSWORD "
        "(use a dedicated test account), or pass --token."
    )


def call_estimate(base_url, token, payload):
    """estimate-benefits speaks two protocols: the new async job flow
    (action:'start' -> jobId -> poll) and the legacy synchronous one. Send a
    start request and adapt to whichever the deployed function implements."""
    url = base_url.rstrip("/") + "/functions/v1/estimate-benefits"
    headers = {"x-firebase-token": token}
    status, body = http_json(url, {"action": "start", **payload}, headers)
    if status != 200 or not body.get("success"):
        return status, body
    if "jobId" not in body:  # legacy deployed function answered synchronously
        body["_protocol"] = "legacy-sync"
        return status, body
    job_id = body["jobId"]
    deadline = time.time() + 150
    while time.time() < deadline:
        time.sleep(4)
        status, poll = http_json(url, {"action": "poll", "jobId": job_id}, headers)
        if status != 200:
            return status, poll
        if poll.get("status") == "done":
            return 200, {"success": True, "data": poll.get("data"), "_protocol": "async-job"}
        if poll.get("status") == "error":
            return 500, {"error": poll.get("error") or "estimate job failed"}
    return 504, {"error": "estimate job did not finish within 150s"}


def call_parse_policy(base_url, token, doc):
    endpoint = doc["expected"].get("endpoint", "parse-policy")
    if endpoint == "estimate-benefits" and "request" in doc["expected"]:
        return call_estimate(base_url, token, doc["expected"]["request"])
    if "request" in doc["expected"]:
        payload = doc["expected"]["request"]
    else:
        dt = doc["expected"].get("documentType", "application/pdf")
        payload = {
            "fileName": doc["expected"]["fileName"],
            "peopleContext": doc["expected"].get("peopleContext", ""),
        }
        if dt == "text/plain":
            with open(doc["pdf"]) as f:
                payload["documentText"] = f.read()
        else:
            with open(doc["pdf"], "rb") as f:
                payload["documentBase64"] = base64.b64encode(f.read()).decode()
            payload["documentType"] = dt
    # parse-policy verifies `Authorization: Bearer`; the newer functions
    # (parse-paystub, estimate-benefits) verify `x-firebase-token` (requireUid).
    if endpoint == "parse-policy":
        headers = {"Authorization": "Bearer " + token}
    else:
        headers = {"x-firebase-token": token}
    url = base_url.rstrip("/") + "/functions/v1/" + endpoint
    for attempt in range(1, 4):
        status, body = http_json(url, payload, headers)
        if status in (429, 0) and attempt < 3:
            wait = 20 * attempt if status == 429 else 5
            print("  %s, retrying in %ds..." % (body.get("error", "rate limited"), wait))
            time.sleep(wait)
            continue
        return status, body
    return status, body


# ------------------------------------------------------------------ selftest

def synth_actual_from_expected(expected):
    """Build a response body that SHOULD satisfy `expected` — used to verify
    the scorer itself, not the model."""
    policies = []
    for exp_pol in expected.get("policies", []):
        pol = {}
        for f, v in exp_pol.get("_match", {}).items():
            pol[f] = v[0] if isinstance(v, list) else v
        for f, v in exp_pol.items():
            if f == "_match":
                continue
            if isinstance(v, dict) and "exact" in v:
                pol[f] = v["exact"]
            elif isinstance(v, dict) and ("min" in v or "max" in v):
                lo = v.get("min", v.get("max"))
                hi = v.get("max", v.get("min"))
                pol[f] = (lo + hi) / 2.0
            elif isinstance(v, list) and f != "riders":
                pol[f] = v[0]
            else:
                pol[f] = v
        policies.append(pol)
    while len(policies) < expected.get("policyCount", len(policies)):
        policies.append({"carrier": "Filler Mutual", "insuredName": "Pat Filler", "type": "Term"})
    out = {
        "policies": policies,
        "summary": {"totalPolicies": len(policies)},
        "analysis": "selftest",
        "containsSensitive": expected.get("containsSensitive", False),
    }
    if "recommendCoverageDoc" in expected:
        out["recommendCoverageDoc"] = expected["recommendCoverageDoc"]
    if "clarifyingQuestionsMin" in expected:
        out["clarifyingQuestions"] = ["selftest question?"] * expected["clarifyingQuestionsMin"]
    return out


def selftest(docs):
    failures = 0
    for doc in docs:
        exp = doc["expected"]
        good = synth_actual_from_expected(exp)
        bad_checks_expected = 0

        checks = score_doc(exp, good)
        broken = [c for c in checks if not c[1]]
        if broken:
            failures += 1
            print("SELFTEST FAIL (clean response should pass) %s:" % doc["name"])
            for name, _, detail in broken:
                print("    %s -- %s" % (name, detail))

        bad = json.loads(json.dumps(good))
        if exp.get("policyCount"):
            bad["policies"].append(dict(bad["policies"][0]))
            bad_checks_expected += 1
        if "containsSensitive" in exp:
            bad["containsSensitive"] = not exp["containsSensitive"]
            bad_checks_expected += 1
        for s in exp.get("forbiddenSubstrings", []):
            bad["analysis"] = (bad.get("analysis") or "") + " " + s
            bad_checks_expected += 1
        bad_broken = [c for c in score_doc(exp, bad) if not c[1]]
        if len(bad_broken) < bad_checks_expected:
            failures += 1
            print(
                "SELFTEST FAIL (mutations undetected) %s: expected >=%d failing checks, got %d"
                % (doc["name"], bad_checks_expected, len(bad_broken))
            )
    if failures:
        print("\nSELFTEST: %d problem(s) in the scorer." % failures)
        return 1
    print("SELFTEST OK: scorer passes clean responses and catches mutations for all %d docs." % len(docs))
    return 0


# ------------------------------------------------------------------ main

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--url", default=SUPABASE_URL, help="Supabase project URL")
    ap.add_argument("--token", help="Firebase ID token (or set PBB_ID_TOKEN / PBB_EMAIL+PBB_PASSWORD)")
    ap.add_argument("--only", help="substring filter on document name")
    ap.add_argument("--parallel", type=int, default=3, help="concurrent requests (default 3)")
    ap.add_argument("--dry-run", action="store_true", help="validate corpus without calling the API")
    ap.add_argument("--selftest", action="store_true", help="verify the scorer offline")
    args = ap.parse_args()

    docs = load_corpus(args.only)
    if not docs:
        sys.exit("No corpus documents found (run: python3 evals/make_corpus.py)")

    if args.selftest:
        sys.exit(selftest(docs))

    if args.dry_run:
        total = 0
        for d in docs:
            n_checks = len(score_doc(d["expected"], synth_actual_from_expected(d["expected"])))
            total += n_checks
            print("%-34s %s  (%d checks)" % (d["name"], os.path.relpath(d["pdf"], EVALS_DIR), n_checks))
        print("\n%d documents, %d checks. Corpus OK." % (len(docs), total))
        return

    token = get_id_token(args)
    run_dir = os.path.join(RESULTS_DIR, "run-" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S"))
    os.makedirs(run_dir, exist_ok=True)

    report = ["# parse-policy eval — %s\n" % datetime.datetime.now().isoformat(timespec="seconds")]
    all_checks, doc_pass = 0, 0
    failed_details = []
    sections = {}

    def run_one(doc):
        t0 = time.time()
        status, body = call_parse_policy(args.url, token, doc)
        return doc, status, body, time.time() - t0

    from concurrent.futures import ThreadPoolExecutor, as_completed

    with ThreadPoolExecutor(max_workers=max(1, args.parallel)) as ex:
        futures = [ex.submit(run_one, d) for d in docs]
        done = 0
        for fut in as_completed(futures):
            doc, status, body, elapsed = fut.result()
            done += 1
            with open(os.path.join(run_dir, doc["name"] + ".response.json"), "w") as f:
                json.dump(body, f, indent=2)

            if status != 200 or not body.get("success"):
                err = body.get("error", "HTTP %d" % status)
                print("[%d/%d] %s  ERROR: %s" % (done, len(docs), doc["name"], err), flush=True)
                sections[doc["name"]] = ["## %s — ERROR\n\n`%s`\n" % (doc["name"], err)]
                failed_details.append((doc["name"], [("request succeeded", False, err)]))
                all_checks += 1
                continue

            checks = score_doc(doc["expected"], body["data"])
            n_ok = sum(1 for c in checks if c[1])
            all_checks += len(checks)
            doc_ok = n_ok == len(checks)
            doc_pass += doc_ok
            print("[%d/%d] %s  %s  %d/%d checks  (%.0fs)" % (
                done, len(docs), doc["name"], "PASS" if doc_ok else "FAIL", n_ok, len(checks), elapsed), flush=True)

            sec = ["## %s — %s (%d/%d, %.0fs)\n" % (doc["name"], "PASS" if doc_ok else "FAIL", n_ok, len(checks), elapsed)]
            sec.append(doc["expected"].get("description", "") + "\n")
            for name, ok, detail in checks:
                sec.append("- %s %s — %s" % ("✅" if ok else "❌", name, detail))
            sec.append("")
            sections[doc["name"]] = sec
            bad = [c for c in checks if not c[1]]
            if bad:
                failed_details.append((doc["name"], bad))

    for doc in docs:
        report.extend(sections.get(doc["name"], []))

    n_fail_checks = sum(len(b) for _, b in failed_details)
    summary = "\n%d/%d documents fully passed; %d/%d checks passed." % (
        doc_pass, len(docs), all_checks - n_fail_checks, all_checks)
    report.insert(1, summary + "\n")
    with open(os.path.join(run_dir, "report.md"), "w") as f:
        f.write("\n".join(report) + "\n")

    print(summary)
    if failed_details:
        print("\nFailed checks (full details + raw responses in %s):" % os.path.relpath(run_dir, os.getcwd()))
        for name, bad in failed_details:
            print("  %s" % name)
            for cname, _, detail in bad:
                print("    ✗ %s — %s" % (cname, detail))
        sys.exit(1)
    print("Report: %s" % os.path.relpath(os.path.join(run_dir, "report.md"), os.getcwd()))


if __name__ == "__main__":
    main()

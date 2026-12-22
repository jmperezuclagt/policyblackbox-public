#!/usr/bin/env python3
"""Faithful Python port of the app's client-side policy dedupe/merge:
src/lib/names.ts (samePerson) + AddPolicyModal.tsx (coverageKind, isSamePolicy,
mergePolicies, deduplicateAndMerge). Keep in sync with the TypeScript — the
portfolio eval scores the OUTCOME of extraction + this merge, exactly what the
app stores after a multi-document upload.
"""

import re


def normalize(s):
    return re.sub(r"[^a-z0-9]", "", str(s).lower())


def normalize_policy_number(s):
    base = normalize(s)
    if re.fullmatch(r"\d+", base):
        return base.lstrip("0") or "0"
    return base


def similar(a, b):
    if not a or not b:
        return False
    na, nb = normalize(a), normalize(b)
    return na == nb or nb[:6] in na or na[:6] in nb


def name_tokens(s):
    cleaned = re.sub(r"[^a-z\s]", " ", str(s).lower())
    return [t for t in cleaned.split() if len(t) > 1]


def same_person(a, b):
    if not a or not b:
        return False
    if normalize(a) == normalize(b):
        return True
    ta, tb = name_tokens(a), name_tokens(b)
    if not ta or not tb:
        return False
    if len(ta) == 1 or len(tb) == 1:
        return ta[0] == tb[0]
    return ta[0] == tb[0] and ta[-1] == tb[-1]


def coverage_kind(p):
    if p.get("isAccidentalOnly"):
        return "add"
    if normalize(p.get("type") or "") == "add":
        return "add"
    if not (p.get("naturalDeathBenefit") or 0) > 0 and (p.get("accidentalDeathBenefit") or 0) > 0:
        return "add"
    return "life"


def benefit_of(p):
    return p.get("naturalDeathBenefit") or p.get("accidentalDeathBenefit") or 0


def same_benefit(a, b):
    x, y = benefit_of(a), benefit_of(b)
    if x <= 0 or y <= 0:
        return False
    return abs(x - y) / max(x, y) < 0.02


def is_same_policy(a, b):
    if coverage_kind(a) != coverage_kind(b):
        return False

    if (a.get("source") == "Employer" and b.get("source") == "Employer"
            and a.get("employerCoverageType") and b.get("employerCoverageType")
            and a["employerCoverageType"] == b["employerCoverageType"]
            # same tier under DIFFERENT employers is different coverage
            and (not a.get("employerName") or not b.get("employerName")
                 or similar(a["employerName"], b["employerName"]))
            and a.get("insuredName") and b.get("insuredName")
            and same_person(a["insuredName"], b["insuredName"])):
        return True

    num_a = normalize_policy_number(a["policyNumber"]) if a.get("policyNumber") else ""
    num_b = normalize_policy_number(b["policyNumber"]) if b.get("policyNumber") else ""
    same_num = bool(num_a) and bool(num_b) and num_a == num_b
    groupish = a.get("source") == "Employer" or b.get("source") == "Employer"

    if same_num:
        if not groupish:
            return True
        same_insured = (not a.get("insuredName") or not b.get("insuredName")
                        or same_person(a["insuredName"], b["insuredName"]))
        return same_insured and same_benefit(a, b)

    if (a.get("carrier") and b.get("carrier") and similar(a["carrier"], b["carrier"])
            and a.get("insuredName") and b.get("insuredName")
            and same_person(a["insuredName"], b["insuredName"])
            and same_benefit(a, b)):
        return True

    return False


def completeness(p):
    return sum(1 for v in p.values() if v not in (None, "", 0) and v is not False)


def max_money(a, b):
    m = max(a or 0, b or 0)
    if m > 0:
        return m
    return a if a is not None else b


def is_estimated(p):
    return bool(re.search(r"estimat", p.get("notes") or "", re.I))


def merge_policies(base, incoming):
    richer = incoming if completeness(incoming) > completeness(base) else base
    other = base if richer is incoming else incoming
    merged = dict(other)
    merged.update(richer)
    merged["id"] = base.get("id")
    for key, alt in other.items():
        if merged.get(key) in (None, "", 0) and alt not in (None, "", 0):
            merged[key] = alt

    b_est, i_est = is_estimated(base), is_estimated(incoming)

    def pick_money(bv, iv):
        if b_est != i_est:
            exact = iv if b_est else bv
            if exact and exact > 0:
                return exact
        return max_money(bv, iv)

    merged["naturalDeathBenefit"] = pick_money(base.get("naturalDeathBenefit"), incoming.get("naturalDeathBenefit"))
    merged["accidentalDeathBenefit"] = pick_money(base.get("accidentalDeathBenefit"), incoming.get("accidentalDeathBenefit"))
    merged["cashValue"] = max_money(base.get("cashValue"), incoming.get("cashValue"))
    merged["loanBalance"] = max_money(base.get("loanBalance"), incoming.get("loanBalance"))
    merged["sourceFileIdx"] = sorted(set((base.get("sourceFileIdx") or []) + (incoming.get("sourceFileIdx") or [])))
    return merged


def deduplicate_and_merge(policies):
    result = []
    for policy in policies:
        for i, existing in enumerate(result):
            if is_same_policy(existing, policy):
                result[i] = merge_policies(existing, policy)
                break
        else:
            result.append(dict(policy))
    return result

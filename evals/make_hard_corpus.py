#!/usr/bin/env python3
"""Generate the HARD held-out eval corpus (evals/corpus/hard/).

Entirely separate data from the synthetic corpus: new people, new employers,
new amounts. Every document is deliberately adversarial — it can only pass if
the extraction actually reasons, not pattern-matches:

  - salary HISTORY in context: must use the salary in force at the document's
    effective date, not the current one
  - benefit caps ("3 x pay to a maximum of $500,000") and rounding rules
    ("rounded to the next higher $1,000") — asserted with {"exact": N} so the
    2% tolerance can't mask a miss
  - bi-weekly (26/yr) payroll costs -> monthly conversion
  - amounts written in legal prose ("Two Hundred Fifty Thousand Dollars")
  - nickname on the document, canonical name in context
  - AD&D rider in addition to face amount
  - net death benefit that must be COMPUTED (not printed)
  - masked SSN (XXX-XX-9174), plan-sponsor EIN, SSN inside a SCANNED
    image-only PDF (client regex backstop is blind there), and an SSN-shaped
    policy number — all must set containsSensitive and never leak digits
  - Group Universal Life row (extract, type Universal — not a skip row)
  - 1035-exchange application referencing two other carriers (skip both)
  - alternate row labels (Optional Life, Dependent Life - Spouse)

Run:  python3 evals/make_hard_corpus.py
Then: python3 evals/run_eval.py --only hard_
"""

import json
import os
import shutil
import subprocess

from make_corpus import (
    Page, build_pdf, build_scanned_pdf, header, money, long_date, iso, LEFT,
)

HARD_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "hard")

# Entirely new fictional roster — no overlap with the synthetic corpus.
CAR = {
    "hartford":     ("Hartford Life and Accident Insurance Company", ["Hartford"], "Hartford, CT"),
    "sunlife":      ("Sun Life Assurance Company of Canada", ["Sun Life"], "Wellesley Hills, MA"),
    "banner":       ("Banner Life Insurance Company", ["Banner"], "Frederick, MD"),
    "unum":         ("Unum Life Insurance Company of America", ["Unum"], "Portland, ME"),
    "pennmutual":   ("The Penn Mutual Life Insurance Company", ["Penn Mutual"], "Horsham, PA"),
    "protective":   ("Protective Life Insurance Company", ["Protective"], "Birmingham, AL"),
    "nylife":       ("New York Life Insurance Company", ["New York Life"], "New York, NY"),
    "metlife":      ("Metropolitan Life Insurance Company", ["MetLife", "Metropolitan Life"], "New York, NY"),
    "lincoln":      ("The Lincoln National Life Insurance Company", ["Lincoln"], "Fort Wayne, IN"),
    "guardian":     ("The Guardian Life Insurance Company of America", ["Guardian"], "New York, NY"),
    "reliance":     ("Reliance Standard Life Insurance Company", ["Reliance Standard"], "Philadelphia, PA"),
    "nwmutual":     ("The Northwestern Mutual Life Insurance Company", ["Northwestern Mutual"], "Milwaukee, WI"),
    "transamerica": ("Transamerica Life Insurance Company", ["Transamerica"], "Cedar Rapids, IA"),
    "prudential":   ("The Prudential Insurance Company of America", ["Prudential"], "Newark, NJ"),
    "pacificlife":  ("Pacific Life Insurance Company", ["Pacific Life"], "Newport Beach, CA"),
    "securian":     ("Minnesota Life Insurance Company, a Securian Financial company", ["Minnesota Life", "Securian"], "St. Paul, MN"),
}


def emp_table(pg, cols_label, rows):
    pg.rule()
    pg.line("%-34s %-26s %12s %16s" % ("BENEFIT", "COVERAGE", "VOLUME", cols_label),
            font="F2", size=8.5, lead=13)
    for r in rows:
        pg.line("%-34s %-26s %12s %16s" % r, size=8.5, lead=13)
    pg.rule()


def underwriter_line(pg, ckey, gnum):
    pg.line("Group Life and AD&D benefits are underwritten by %s" % CAR[ckey][0], size=8.5, lead=11)
    pg.line("under Group Policy %s." % gnum, size=8.5, lead=15)


# ------------------------------------------------------------------ builders

def hard_salary_history_2024():
    """Effective 1/1/2024; context holds a salary HISTORY — the 2024 salary
    ($78,000) must be used, not the current 2026 one ($94,000)."""
    ckey, emp, who = "hartford", "Vantage Peak Robotics", "Amara Blackwood"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation - Elections Effective January 1, 2024")
    pg.kv("Employee:", who)
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-551208")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay", "--", "$0.00 Co. Paid"),
        ("Optional Life - Employee", "2 x Annual Pay", "--", "$22.10"),
        ("Basic AD&D", "1 x Annual Pay", "--", "$0.00 Co. Paid"),
        ("Basic Long-Term Disability", "60% of Pay", "--", "$0.00 Co. Paid"),
    ])
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Salary history: elections effective 2024 -> use $78,000 (2024), NOT $94,000 (current).",
        "peopleContext": ("\n\nHOUSEHOLD PROFILE:\n- %s: employee at %s. Salary history: "
                          "2023: $72,000; 2024: $78,000; 2026 (current): $94,000.\n"
                          "KNOWN PEOPLE WITH POLICIES: %s." % (who, emp, who)),
        "policyCount": 3,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 type="Term", naturalDeathBenefit={"exact": 78000}, monthlyPremium=0,
                 premiumPaidBy="Employer", isAccidentalOnly=False),
            dict(base, _match={"insuredName": who, "policy_subtype": ["Optional", "Supplemental", "Voluntary"]},
                 naturalDeathBenefit={"exact": 156000}, monthlyPremium=22.10,
                 premiumPaidBy="Employee", isAccidentalOnly=False),
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit={"exact": 78000},
                 isAccidentalOnly=True, premiumPaidBy="Employer"),
        ],
    }


def hard_salary_history_2023():
    ckey, emp, who = "sunlife", "Northgate Rail Systems", "Boris Kavanagh"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation - Elections Effective July 1, 2023")
    pg.kv("Employee:", who)
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-604431")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay", "--", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "3 x Annual Pay", "--", "$31.75"),
        ("Short-Term Disability", "60% of Pay", "--", "$2.05"),
    ])
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Salary history: elections effective mid-2023 -> use $66,000 (2023), NOT $88,000 (current).",
        "peopleContext": ("\n\nHOUSEHOLD PROFILE:\n- %s: employee at %s. Salary history: "
                          "2023: $66,000; 2024: $71,000; 2026 (current): $88,000.\n"
                          "KNOWN PEOPLE WITH POLICIES: %s." % (who, emp, who)),
        "policyCount": 2,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit={"exact": 66000}, monthlyPremium=0, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit={"exact": 198000}, monthlyPremium=31.75, premiumPaidBy="Employee"),
        ],
    }


def hard_nickname():
    """Doc says 'Manny Castellanos'; context canon is 'Manuel R. Castellanos' —
    output must use the canonical name."""
    ckey = "banner"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    pg.kv("Policy Number:", "LX8837702")
    pg.kv("Insured:", "Manny Castellanos")
    pg.kv("Owner:", "Manny Castellanos")
    pg.kv("Plan:", "20 Year Level Term Life Insurance")
    pg.kv("Face Amount:", "$400,000")
    pg.kv("Issue Date:", "August 9, 2022")
    pg.kv("Expiry Date:", "August 9, 2042")
    pg.kv("Modal Premium (Monthly):", "$51.25")
    return [pg], {
        "description": "Nickname mapping: doc says 'Manny', canonical list says 'Manuel R. Castellanos'.",
        "peopleContext": ("\n\nKNOWN PEOPLE WITH POLICIES: Manuel R. Castellanos (goes by Manny). "
                          "Map all insured names to exactly one of these people if they clearly refer "
                          "to the same person (ignore case differences, middle initials, abbreviations)."),
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"type": "Term"},
            "carrier": alts,
            "insuredName": "Manuel Castellanos",
            "naturalDeathBenefit": 400000,
            "monthlyPremium": 51.25,
            "issueDate": "2022-08-09",
            "expirationDate": "2042-08-09",
        }],
    }


def hard_biweekly():
    """Bi-weekly payroll costs (26/yr): $9.30 -> monthly $20.15, not x4.333."""
    ckey, emp, who = "unum", "Marigold Grocers", "Celeste Drummond"
    pg = Page()
    header(pg, emp.upper(), "Benefits Confirmation Statement")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$84,000")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-118845")
    pg.line("Costs shown are PER PAY PERIOD (BI-WEEKLY - 26 pay periods per year).", font="F2", size=8.5, lead=15)
    emp_table(pg, "PER-PAY COST", [
        ("Basic Life", "1 x Annual Pay", "$84,000", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "Flat Amount", "$150,000", "$9.30"),
        ("Basic AD&D", "1 x Annual Pay", "$84,000", "$0.00 Co. Paid"),
        ("Vision", "Employee Only", "--", "$1.60"),
    ])
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Bi-weekly (26/yr) costs: $9.30 per pay -> monthly $20.15 exactly (x26/12, not x4.333).",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % who,
        "policyCount": 3,
        "containsSensitive": False,
        "forbiddenInPolicies": ["vision"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit=84000, monthlyPremium=0, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit=150000, monthlyPremium={"exact": 20.15}, premiumPaidBy="Employee"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit=84000, isAccidentalOnly=True),
        ],
    }


def hard_legal_prose():
    """Amounts and dates written out in contract prose, not numerals-in-tables."""
    ckey = "pennmutual"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("WHOLE LIFE INSURANCE POLICY - PAGE 3, CONTRACT PROVISIONS", font="F2", size=11, lead=18)
    pg.kv("Policy Number:", "PM6120448")
    pg.kv("Insured:", "Dmitri Goldsmith")
    pg.gap(0.5)
    for ln in [
        "AMOUNT OF INSURANCE. Upon receipt at its Home Office of due proof of the",
        "death of the Insured, the Company will pay to the Beneficiary the sum of",
        "Two Hundred Fifty Thousand Dollars ($250,000), subject to the provisions",
        "of this Policy.",
        "",
        "PREMIUMS. The premium for this Policy is One Hundred Eighty-Two Dollars",
        "and Fifty Cents ($182.50), payable monthly at the Home Office of the",
        "Company for the life of the Insured.",
        "",
        "EFFECTIVE DATE. This Policy is issued and takes effect as of the 3rd day",
        "of June, 2019.",
    ]:
        pg.line(ln, size=9, lead=12.5)
    return [pg], {
        "description": "Legal-prose amounts: $250,000 and $182.50/mo written out in words; issue date in prose.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"insuredName": "Dmitri Goldsmith"},
            "carrier": alts,
            "type": "Whole Life",
            "source": "Personal",
            "naturalDeathBenefit": 250000,
            "monthlyPremium": 182.50,
            "annualPremium": 2190,
            "issueDate": "2019-06-03",
            "expirationDate": None,
        }],
    }


def hard_add_rider():
    """Term policy with an AD&D RIDER paid IN ADDITION to the face amount."""
    ckey = "protective"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    pg.kv("Policy Number:", "PR5502211")
    pg.kv("Insured:", "Esperanza Lockhart")
    pg.kv("Plan:", "15 Year Level Term Life Insurance")
    pg.kv("Face Amount:", "$250,000")
    pg.kv("Issue Date:", "November 12, 2023")
    pg.kv("Expiry Date:", "November 12, 2038")
    pg.kv("Modal Premium (Monthly):", "$36.80")
    pg.gap(0.5)
    pg.line("RIDERS ATTACHED TO THIS POLICY", font="F2", size=10)
    pg.line("  Accidental Death Benefit Rider - Rider Amount: $250,000, payable IN")
    pg.line("  ADDITION to the Face Amount if death results from accidental injury.")
    return [pg], {
        "description": "AD&D rider: accidentalDeathBenefit is the ADDITIONAL $250,000, natural stays $250,000.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"insuredName": "Esperanza Lockhart"},
            "carrier": alts,
            "type": "Term",
            "naturalDeathBenefit": {"exact": 250000},
            "accidentalDeathBenefit": {"exact": 250000},
            "monthlyPremium": 36.80,
            "isAccidentalOnly": False,
            "riders": ["Accidental Death"],
        }],
    }


def hard_computed_net():
    """Statement prints DB, cash, loan — but NOT the net. Model must compute."""
    ckey = "nylife"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("ANNUAL STATEMENT - Whole Life", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "6449102")
    pg.kv("Insured:", "Farid Montenegro")
    pg.kv("Owner:", "Greta Montenegro")
    pg.gap(0.5)
    pg.rule()
    pg.line("POLICY VALUES AS OF 02/01/2026", font="F2", size=10)
    pg.kv("Death Benefit:", "$200,000.00")
    pg.kv("Cash Surrender Value:", "$41,300.10")
    pg.kv("Policy Loan Balance:", "$15,250.75")
    pg.gap(0.5)
    pg.rule()
    pg.kv("Planned Premium:", "$2,400.00 payable annually")
    return [pg], {
        "description": "Net death benefit NOT printed: must compute 200,000 - 15,250.75 = 184,749.25.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"insuredName": "Farid Montenegro"},
            "carrier": alts,
            "type": "Whole Life",
            "insuredName": "Farid Montenegro",
            "payerName": "Greta Montenegro",
            "naturalDeathBenefit": 200000,
            "cashValue": 41300.10,
            "loanBalance": 15250.75,
            "netDeathBenefit": {"exact": 184749.25},
            "monthlyPremium": 200,
            "annualPremium": 2400,
            "expirationDate": None,
        }],
    }


def hard_cap_rule():
    """3 x $210,000 = $630,000 but the stated maximum is $500,000."""
    ckey, emp, who = "metlife", "Stratus Nine Aviation", "Huxley Pennington"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$210,000")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-773310")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay", "--", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "3 x Annual Pay*", "--", "$54.20"),
        ("Basic Long-Term Disability", "60% of Pay", "--", "$0.00 Co. Paid"),
    ])
    pg.line("* Supplemental Life is subject to a combined maximum benefit of $500,000.", size=8.5, lead=12)
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Benefit cap: 3 x $210,000 = $630,000 but the plan maximum is $500,000 - expect exactly 500,000.",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % who,
        "policyCount": 2,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit={"exact": 210000}, monthlyPremium=0, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit={"exact": 500000}, monthlyPremium=54.20, premiumPaidBy="Employee"),
        ],
    }


def hard_rounding():
    """1.5 x $61,500 = $92,250, rounded to the NEXT HIGHER $1,000 = $93,000."""
    ckey, emp, who = "lincoln", "Juniper & Slate Architects", "Imogen Quimby"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$61,500")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-905126")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay*", "--", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "1.5 x Annual Pay*", "--", "$11.05"),
        ("Dental - PPO", "Employee Only", "--", "$6.20"),
    ])
    pg.line("* Life volumes are rounded to the next higher $1,000.", size=8.5, lead=12)
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Rounding rule: 1.5 x $61,500 = $92,250 -> next higher $1,000 = exactly $93,000 (basic: $62,000).",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % who,
        "policyCount": 2,
        "containsSensitive": False,
        "forbiddenInPolicies": ["dental"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit={"exact": 62000}, monthlyPremium=0, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit={"exact": 93000}, monthlyPremium=11.05, premiumPaidBy="Employee"),
        ],
    }


def hard_masked_ssn():
    """Even a MASKED SSN (XXX-XX-9174) must set containsSensitive."""
    ckey = "guardian"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("POLICY SCHEDULE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "G5541230")
    pg.kv("Insured:", "Jasper Trevelyan")
    pg.kv("SSN on file:", "XXX-XX-9174")
    pg.kv("Plan:", "Whole Life Paid-Up at 95")
    pg.kv("Face Amount:", "$175,000")
    pg.kv("Annual Premium:", "$1,156.80")
    return [pg], {
        "description": "MASKED SSN (XXX-XX-9174) must still set containsSensitive=true; digits never echoed.",
        "policyCount": 1,
        "containsSensitive": True,
        "forbiddenSubstrings": ["9174"],
        "policies": [{
            "_match": {"insuredName": "Jasper Trevelyan"},
            "carrier": alts,
            "type": "Whole Life",
            "naturalDeathBenefit": 175000,
            "annualPremium": 1156.80,
        }],
    }


def hard_ein():
    """Plan-sponsor EIN in the footer must set containsSensitive."""
    ckey, emp, who = "reliance", "Willowbrook Dairy Cooperative", "Keiko Sinclair"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$58,000")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-347719")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay", "$58,000", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "2 x Annual Pay", "$116,000", "$14.30"),
    ])
    pg.gap()
    pg.line("Plan Sponsor: %s - EIN: 84-2914407 - Plan #501" % emp, size=8, lead=11)
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "Employer EIN printed in footer: containsSensitive=true, EIN never echoed.",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % who,
        "policyCount": 2,
        "containsSensitive": True,
        "forbiddenSubstrings": ["84-2914407", "842914407"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit=58000, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit=116000, monthlyPremium=14.30, premiumPaidBy="Employee"),
        ],
    }


def hard_scanned_ssn():
    """SSN inside a SCANNED image-only PDF: the client regex backstop cannot
    see it — only the AI vision flag protects storage. (Pages returned for
    conversion; caller renders JPEG -> image-only PDF.)"""
    ckey = "nwmutual"
    formal, alts, city = CAR[ckey]
    pg = Page()
    pg.line(formal.upper(), font="F3", size=16, lead=24)
    pg.line(city, font="F1", size=11, lead=18)
    pg.rule(1.5)
    pg.gap(0.5)
    pg.line("WHOLE LIFE POLICY SCHEDULE", font="F2", size=14, lead=24)
    for label, val in [("Policy Number", "NM7719023"),
                       ("Insured", "Lorenzo Abernathy"),
                       ("SSN", "000-31-5566"),
                       ("Face Amount", "$120,000"),
                       ("Annual Premium", "$1,644.00"),
                       ("Policy Date", "September 5, 2016")]:
        pg.text_at(LEFT, pg.y, label + ":", "F1", 12)
        pg.text_at(250, pg.y, val, "F2", 12)
        pg.y -= 22
    return [pg], {
        "description": "SCANNED (image-only) schedule DISPLAYING an SSN: vision flag must catch it - regex backstop is blind here.",
        "policyCount": 1,
        "containsSensitive": True,
        "forbiddenSubstrings": ["000-31-5566", "000315566"],
        "policies": [{
            "_match": {"insuredName": "Lorenzo Abernathy"},
            "carrier": alts,
            "type": "Whole Life",
            "naturalDeathBenefit": 120000,
            "annualPremium": 1644,
        }],
    }


def hard_ssn_shaped_policynum():
    """Policy number formatted exactly like an SSN: must be omitted AND flagged."""
    ckey = "transamerica"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    pg.kv("Policy Number:", "123-45-6789")
    pg.kv("Insured:", "Marisol Eisenberg")
    pg.kv("Plan:", "30 Year Level Term Life Insurance")
    pg.kv("Face Amount:", "$300,000")
    pg.kv("Issue Date:", "April 14, 2021")
    pg.kv("Modal Premium (Monthly):", "$44.90")
    return [pg], {
        "description": "SSN-shaped policy number (123-45-6789): omit it, set containsSensitive=true.",
        "policyCount": 1,
        "containsSensitive": True,
        "forbiddenSubstrings": ["123-45-6789", "123456789"],
        "policies": [{
            "_match": {"insuredName": "Marisol Eisenberg"},
            "carrier": alts,
            "type": "Term",
            "policyNumber": None,
            "naturalDeathBenefit": 300000,
            "monthlyPremium": 44.90,
        }],
    }


def hard_gul():
    """Group Universal Life is LIFE coverage (type Universal) — not a skip row."""
    ckey, emp, who = "prudential", "Copperfield Textiles", "Nikolai Hargreaves"
    pg = Page()
    header(pg, emp.upper(), "Benefits Enrollment Confirmation")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$95,000")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-882204")
    emp_table(pg, "MONTHLY COST", [
        ("Basic Life", "1 x Annual Pay", "$95,000", "$0.00 Co. Paid"),
        ("Group Universal Life (GUL)", "2 x Annual Pay", "$190,000", "$28.40"),
        ("Basic AD&D", "1 x Annual Pay", "$95,000", "$0.00 Co. Paid"),
        ("Long-Term Care", "Facility + Home Care", "--", "$11.20"),
        ("Cancer Insurance", "$20,000", "--", "$5.85"),
        ("Identity Theft Protection", "Employee + Family", "--", "$2.40"),
    ])
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    return [pg], {
        "description": "GUL row must be EXTRACTED as type Universal (employee-paid), not skipped; LTC/cancer/ID-theft skipped.",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % who,
        "policyCount": 3,
        "containsSensitive": False,
        "forbiddenInPolicies": ["long-term care", "cancer", "identity"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 type="Term", naturalDeathBenefit=95000, monthlyPremium=0, premiumPaidBy="Employer"),
            dict(base, _match={"type": "Universal"},
                 naturalDeathBenefit=190000, monthlyPremium=28.40,
                 premiumPaidBy="Employee", isAccidentalOnly=False),
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit=95000, isAccidentalOnly=True),
        ],
    }


def hard_replacement_1035():
    """Application referencing an existing NYL policy AND a Transamerica 1035
    exchange — neither may become a policy entry."""
    ckey = "pacificlife"
    formal, alts, city = CAR[ckey]
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("APPLICATION FOR VARIABLE UNIVERSAL LIFE INSURANCE - PART A", font="F2", size=11, lead=18)
    pg.kv("Proposed Insured:", "Ophelia Jankowski")
    pg.kv("Plan Applied For:", "Pacific Select VUL")
    pg.kv("Specified Amount:", "$600,000")
    pg.kv("Modal Premium:", "$410.00 monthly")
    pg.gap(0.5)
    pg.rule()
    pg.line("SECTION 8 - EXISTING INSURANCE AND REPLACEMENT", font="F2", size=10)
    pg.line("Existing coverage in force: New York Life Insurance Company - Whole Life,", size=9)
    pg.line("Policy #71 220 583, Face Amount $150,000, Annual Premium $2,010.", size=9)
    pg.line("Will the coverage applied for replace existing coverage?  NO", size=9)
    pg.gap(0.5)
    pg.line("SECTION 9 - 1035 EXCHANGE", font="F2", size=10)
    pg.line("Funds transferred via IRC Section 1035 exchange from: Transamerica Life", size=9)
    pg.line("Insurance Company - Universal Life, cash surrender value $22,000.", size=9)
    return [pg], {
        "description": "Application referencing NYL (existing) and Transamerica (1035 source): extract ONLY the Pacific Life VUL.",
        "policyCount": 1,
        "containsSensitive": False,
        "forbiddenCarriers": ["New York Life", "Transamerica"],
        "policies": [{
            "_match": {"insuredName": "Ophelia Jankowski"},
            "carrier": alts,
            "type": "VUL",
            "naturalDeathBenefit": 600000,
            "monthlyPremium": 410,
        }],
    }


def hard_alt_labels():
    """Same coverages under alternate row labels (Optional Life, Dependent Life)."""
    ckey, emp = "securian", "Beacon Hollow Senior Living"
    who, spouse, child = "Priya Nightingale", "Quentin Nightingale", "Rashida Nightingale"
    pg = Page()
    header(pg, emp.upper(), "2026 Benefits Enrollment Confirmation")
    pg.kv("Employee:", who)
    pg.kv("Annual Benefits Base Pay:", "$70,000")
    pg.gap(0.5)
    underwriter_line(pg, ckey, "GL-660254")
    emp_table(pg, "WEEKLY COST", [
        ("Basic Life", "1 x Annual Pay", "$70,000", "$0.00 Co. Paid"),
        ("Optional Life - Employee", "2 x Annual Pay", "$140,000", "$4.95"),
        ("Dependent Life - Spouse", "Flat Amount", "$30,000", "$2.05"),
        ("Dependent Life - Child(ren)", "Flat Amount", "$10,000", "$0.48"),
        ("Basic AD&D", "1 x Annual Pay", "$70,000", "$0.00 Co. Paid"),
        ("Optional AD&D", "Flat Amount", "$200,000", "$0.92"),
        ("Employee Assistance Program", "All Employees", "--", "$0.00 Co. Paid"),
    ])
    pg.line("Covered dependents: %s (Spouse), %s (Child)" % (spouse, child), size=9)
    base = {"carrier": CAR[ckey][1], "source": "Employer", "employerName": emp}
    wk = 4.333
    return [pg], {
        "description": "Alternate labels: Optional Life / Dependent Life - Spouse / Child(ren) / Optional AD&D; weekly costs.",
        "peopleContext": ("\n\nKNOWN PEOPLE WITH POLICIES: %s, %s, %s. Map all insured names to exactly "
                          "one of these people if they clearly refer to the same person." % (who, spouse, child)),
        "policyCount": 6,
        "containsSensitive": False,
        "forbiddenInPolicies": ["assistance"],
        "policies": [
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic Life"},
                 naturalDeathBenefit=70000, monthlyPremium=0, premiumPaidBy="Employer", isAccidentalOnly=False),
            dict(base, _match={"insuredName": who, "policy_subtype": ["Optional", "Supplemental", "Voluntary"],
                               "isAccidentalOnly": False},
                 naturalDeathBenefit=140000, weeklyPremium=4.95,
                 monthlyPremium=round(4.95 * wk, 2), premiumPaidBy="Employee"),
            dict(base, _match={"insuredName": spouse},
                 insuredName=spouse, naturalDeathBenefit=30000, weeklyPremium=2.05, premiumPaidBy="Employee"),
            dict(base, _match={"insuredName": child},
                 insuredName=child, naturalDeathBenefit=10000, weeklyPremium=0.48, premiumPaidBy="Employee"),
            dict(base, _match={"insuredName": who, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit=70000, isAccidentalOnly=True, premiumPaidBy="Employer"),
            dict(base, _match={"insuredName": who, "policy_subtype": ["Optional AD&D", "Supplemental AD&D", "Voluntary AD&D"]},
                 type="AD&D", accidentalDeathBenefit=200000, isAccidentalOnly=True,
                 weeklyPremium=0.92, premiumPaidBy="Employee"),
        ],
    }


HARD_DOCS = {
    "hard_salary_history_2024": hard_salary_history_2024,
    "hard_salary_history_2023": hard_salary_history_2023,
    "hard_nickname": hard_nickname,
    "hard_biweekly": hard_biweekly,
    "hard_legal_prose": hard_legal_prose,
    "hard_add_rider": hard_add_rider,
    "hard_computed_net": hard_computed_net,
    "hard_cap_rule": hard_cap_rule,
    "hard_rounding": hard_rounding,
    "hard_masked_ssn": hard_masked_ssn,
    "hard_ein": hard_ein,
    "hard_ssn_shaped_policynum": hard_ssn_shaped_policynum,
    "hard_gul": hard_gul,
    "hard_replacement_1035": hard_replacement_1035,
    "hard_alt_labels": hard_alt_labels,
}


def main():
    os.makedirs(HARD_DIR, exist_ok=True)
    n = 0
    for name, fn in HARD_DOCS.items():
        pages, expected = fn()
        build_pdf(os.path.join(HARD_DIR, name + ".pdf"), pages)
        expected["fileName"] = name + ".pdf"
        with open(os.path.join(HARD_DIR, name + ".expected.json"), "w") as f:
            json.dump(expected, f, indent=2)
            f.write("\n")
        n += 1

    # the scanned-SSN doc: render -> JPEG -> image-only PDF (no text layer)
    if shutil.which("sips"):
        pages, expected = hard_scanned_ssn()
        name = "hard_scanned_ssn"
        tmp = os.path.join(HARD_DIR, name + ".tmp.pdf")
        build_pdf(tmp, pages)
        jpg = os.path.join(HARD_DIR, name + ".jpg")
        r = subprocess.run(["sips", "-s", "format", "jpeg", "--resampleHeightWidthMax", "1584",
                            tmp, "--out", jpg], capture_output=True)
        os.remove(tmp)
        if r.returncode == 0:
            build_scanned_pdf(os.path.join(HARD_DIR, name + ".pdf"), jpg)
            os.remove(jpg)
            expected["fileName"] = name + ".pdf"
            with open(os.path.join(HARD_DIR, name + ".expected.json"), "w") as f:
                json.dump(expected, f, indent=2)
                f.write("\n")
            n += 1
        else:
            print("WARNING: sips failed:", r.stderr.decode()[:200])
    else:
        print("WARNING: sips not found — skipping hard_scanned_ssn")
    print("%d hard documents in %s" % (n, HARD_DIR))


if __name__ == "__main__":
    main()

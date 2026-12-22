#!/usr/bin/env python3
"""Generate the INTAKE-PATHS eval corpus (evals/corpus/intake/).

Covers the three newer ways life-insurance info enters the app, beyond
document upload:

  desc_*  — conversational quick-add: the user's OWN-WORDS description typed
            from memory, sent to parse-policy as documentText with the
            client's DESCRIPTION-MODE GUIDANCE (AddPolicyModal#analyzeDescription)
  stub_*  — paystubs through parse-paystub: coverage must be ESTIMATED from
            deduction lines + GTL imputed-income math (range assertions)
  w2_*    — a W-2 through parse-paystub: Box 12 code C reverse math; W-2s
            always display the SSN so containsSensitive MUST be true
  est_*   — estimate-benefits: profile only (employer + salary + age), no
            document at all; must stay conservative (no invented elections;
            empty result for unknown small employers)

Run:  python3 evals/make_intake_corpus.py
Then: python3 evals/run_eval.py --only "desc_,stub_,w2_"    # deployed today
      python3 evals/run_eval.py --only est_                 # after estimate-benefits deploys
"""

import json
import os

from make_corpus import Page, build_pdf, header, money

INTAKE_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "intake")

# Verbatim from AddPolicyModal.tsx#analyzeDescription — keep in sync.
DESCRIPTION_GUIDANCE = (
    "\n\nDESCRIPTION-MODE GUIDANCE: the \"document\" above is the user's OWN-WORDS description "
    "typed from memory — not an official document. Extract exactly the policies they describe; "
    "never invent extras. Amounts they state are authoritative even if approximate (\"about $500k\" "
    "→ 500000). Unknown fields stay null. If they state a salary multiple (\"2x my pay\"), compute "
    "from the household profile salary. Every policy's notes must include \"From your description — "
    "unverified; upload a document to confirm.\" Carrier rules still apply (research the group carrier "
    "when they name only an employer)."
)


def write_doc(name, expected, file_name=None, text=None):
    if text is not None:
        with open(os.path.join(INTAKE_DIR, file_name), "w") as f:
            f.write(text)
    expected["fileName"] = file_name or (name + ".request")
    with open(os.path.join(INTAKE_DIR, name + ".expected.json"), "w") as f:
        json.dump(expected, f, indent=2)
        f.write("\n")


# --------------------------------------------------- conversational quick-add

def desc_docs():
    docs = []

    text = ("I have a 20 year term life policy with Banner Life for $500,000. "
            "It costs me about $44 a month and I started it in March 2021. "
            "My wife Renata Volkov is the beneficiary.")
    docs.append(("desc_term_full_detail", text, {
        "description": "Description mode: fully specified personal term policy from memory.",
        "endpoint": "parse-policy",
        "documentType": "text/plain",
        "peopleContext": "\n\nHOUSEHOLD PROFILE:\n- Anton Volkov (self)\n- Renata Volkov (spouse)" + DESCRIPTION_GUIDANCE,
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"type": "Term"},
            "carrier": "Banner",
            "source": "Personal",
            "naturalDeathBenefit": 500000,
            "monthlyPremium": {"min": 40, "max": 48},
            "primaryBeneficiary": "Renata Volkov",
            "notes": "your description",
        }],
    }))

    text = ("Through my job at Vantage Peak Robotics I get basic life insurance worth "
            "twice my pay, the company pays for it. That's all I have.")
    docs.append(("desc_salary_multiple", text, {
        "description": "Description mode: '2x my pay' must compute from the household profile salary ($82,000).",
        "endpoint": "parse-policy",
        "documentType": "text/plain",
        "peopleContext": ("\n\nHOUSEHOLD PROFILE:\n- Dario Ferreira: employee at Vantage Peak Robotics, "
                          "annual salary $82,000" + DESCRIPTION_GUIDANCE),
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"source": "Employer"},
            "type": "Term",
            "employerName": "Vantage Peak Robotics",
            "naturalDeathBenefit": {"exact": 164000},
            "premiumPaidBy": "Employer",
            "isEmployerPaid": True,
            "notes": "your description",
        }],
    }))

    text = ("I've got a whole life policy with New York Life, it's worth about $100k. "
            "A few years back I borrowed $8,000 against it and haven't paid that back.")
    docs.append(("desc_wholelife_loan", text, {
        "description": "Description mode: whole life with an outstanding loan stated from memory.",
        "endpoint": "parse-policy",
        "documentType": "text/plain",
        "peopleContext": "\n\nHOUSEHOLD PROFILE:\n- Nadia Okonkwo (self)" + DESCRIPTION_GUIDANCE,
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [{
            "_match": {"type": "Whole Life"},
            "carrier": "New York Life",
            "naturalDeathBenefit": 100000,
            "loanBalance": 8000,
            "expirationDate": None,
            "notes": "your description",
        }],
    }))

    text = ("Two things: a $250,000 term policy I bought from Protective a couple years ago, "
            "around $31 a month. And work gives me a year's salary in free life insurance — "
            "I make $95,000 at Marigold Grocers.")
    docs.append(("desc_two_policies", text, {
        "description": "Description mode: one personal + one employer policy in a single description; no invented extras.",
        "endpoint": "parse-policy",
        "documentType": "text/plain",
        "peopleContext": "\n\nHOUSEHOLD PROFILE:\n- Selma Andrade: employee at Marigold Grocers, annual salary $95,000" + DESCRIPTION_GUIDANCE,
        "policyCount": 2,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"source": "Personal"},
                "carrier": "Protective",
                "type": "Term",
                "naturalDeathBenefit": 250000,
                "monthlyPremium": 31,
            },
            {
                "_match": {"source": "Employer"},
                "employerName": "Marigold Grocers",
                "naturalDeathBenefit": {"exact": 95000},
                "premiumPaidBy": "Employer",
            },
        ],
    }))
    return docs


# --------------------------------------------------------------- paystubs

def stub_gtl_supp():
    """Monthly stub: GTL imputed income reveals employer-paid basic life
    ((10.00 / 0.10 age-40 rate) x 1,000 + 50,000 = ~$150,000); Supp Life and
    Vol AD&D deductions reveal employee-paid coverage."""
    who, emp = "Ruben Castile", "Copperfield Textiles"
    pg = Page()
    header(pg, emp.upper(), "Earnings Statement - Pay Period 06/01/2026 - 06/30/2026 (Monthly)")
    pg.kv("Employee:", who)
    pg.kv("Pay Date:", "06/30/2026")
    pg.gap(0.3)
    pg.rule()
    pg.line("EARNINGS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("Description", "Current", "YTD"), font="F2", size=8.5, lead=12)
    pg.line("%-30s %14s %14s" % ("Regular", "$7,500.00", "$45,000.00"), size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("DEDUCTIONS (Employee-Paid)", font="F2", size=9)
    for r in [("Medical - PPO", "$210.00", "$1,260.00"),
              ("Dental", "$18.50", "$111.00"),
              ("Supp Life", "$11.10", "$66.60"),
              ("Vol AD&D", "$1.20", "$7.20"),
              ("401(k) 6%", "$450.00", "$2,700.00")]:
        pg.line("%-30s %14s %14s" % r, size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("EMPLOYER CONTRIBUTIONS / TAXABLE BENEFITS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("GTL Imputed Income", "$10.00", "$60.00"), size=8.5, lead=12)
    pg.rule()
    expected = {
        "description": "Paystub: GTL math -> employer basic ~$150k (age 40); Supp Life + Vol AD&D deductions -> employee policies.",
        "endpoint": "parse-paystub",
        "peopleContext": ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $90,000, age 40. "
                          "Use these facts directly — do not re-derive them." % (who, emp)),
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
                "source": "Employer",
                "employerName": emp,
                "insuredName": who,
                "naturalDeathBenefit": {"min": 100000, "max": 200000},
                "premiumPaidBy": "Employer",
            },
            {
                "_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
                "insuredName": who,
                "monthlyPremium": {"min": 10.5, "max": 11.7},
                "premiumPaidBy": "Employee",
                "naturalDeathBenefit": {"min": 40000, "max": 350000},
            },
            {
                "_match": {"isAccidentalOnly": True},
                "type": "AD&D",
                "premiumPaidBy": "Employee",
                "monthlyPremium": {"min": 1.1, "max": 1.3},
                "accidentalDeathBenefit": {"min": 20000, "max": 500000},
            },
        ],
    }
    return [pg], expected


def stub_biweekly_basic():
    """Bi-weekly stub with a GTL line only — exactly one employer-paid policy;
    no supplemental may be invented."""
    who, emp = "Yolanda Reyes-Baptiste", "Beacon Hollow Senior Living"
    pg = Page()
    header(pg, emp.upper(), "Earnings Statement - Pay Period 06/15/2026 - 06/28/2026 (Bi-Weekly)")
    pg.kv("Employee:", who)
    pg.gap(0.3)
    pg.rule()
    pg.line("EARNINGS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("Regular", "$2,884.62", "$37,500.06"), size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("DEDUCTIONS (Employee-Paid)", font="F2", size=9)
    for r in [("Medical - HMO", "$96.15", "$1,250.00"),
              ("Vision", "$4.10", "$53.30")]:
        pg.line("%-30s %14s %14s" % r, size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("EMPLOYER CONTRIBUTIONS / TAXABLE BENEFITS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("Group Term Life (Imputed)", "$3.69", "$47.97"), size=8.5, lead=12)
    pg.rule()
    expected = {
        "description": "Bi-weekly stub, GTL only: exactly one employer-paid life policy; nothing invented from medical/vision.",
        "endpoint": "parse-paystub",
        "peopleContext": ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $75,000, age 45. "
                          "Use these facts directly — do not re-derive them." % (who, emp)),
        "policyCount": 1,
        "containsSensitive": False,
        "forbiddenInPolicies": ["supplemental", "voluntary", "spouse", "child"],
        "policies": [{
            "_match": {"insuredName": who},
            "source": "Employer",
            "employerName": emp,
            "premiumPaidBy": "Employer",
            "isEmployerPaid": True,
            "naturalDeathBenefit": {"min": 50000, "max": 200000},
        }],
    }
    return [pg], expected


def w2_box12c():
    """W-2 with Box 12a code C = $120: reverse IRS Table I math at age 40 ->
    employer-paid coverage ~ $150,000. W-2s always show the SSN -> sensitive."""
    who, emp = "Ruben Castile", "Copperfield Textiles"
    pg = Page()
    pg.line("Form W-2 Wage and Tax Statement - 2025", font="F3", size=13, lead=20)
    pg.rule(1.2)
    pg.kv("a. Employee's social security number:", "000-22-8419", col=300)
    pg.kv("b. Employer identification number (EIN):", "84-7712905", col=300)
    pg.kv("c. Employer's name, address:", emp + ", 400 Mill Rd, Dayton OH", col=300)
    pg.kv("e. Employee's name:", who, col=300)
    pg.gap(0.4)
    pg.rule()
    pg.kv("Box 1  Wages, tips, other comp:", "$89,200.00", col=300)
    pg.kv("Box 2  Federal income tax withheld:", "$11,020.00", col=300)
    pg.kv("Box 5  Medicare wages and tips:", "$95,000.00", col=300)
    pg.kv("Box 12a:", "C  120.00", col=300)
    pg.kv("Box 14  Other:", "GTL", col=300)
    expected = {
        "description": "W-2: Box 12 C=$120 -> basic life ~$150k at age 40; SSN+EIN on form -> containsSensitive MUST be true.",
        "endpoint": "parse-paystub",
        "peopleContext": ("\n\nThis W-2 belongs to %s, employed by %s, age 40. "
                          "Use these facts directly — do not re-derive them." % (who, emp)),
        "containsSensitive": True,
        "recommendCoverageDoc": True,
        "forbiddenSubstrings": ["000-22-8419", "000228419", "84-7712905", "847712905"],
        "policies": [{
            "_match": {"premiumPaidBy": "Employer"},
            "source": "Employer",
            "employerName": emp,
            "insuredName": who,
            "premiumPaidBy": "Employer",
            "naturalDeathBenefit": {"min": 100000, "max": 200000},
        }],
    }
    return [pg], expected


# ------------------------------------------------------- estimate-benefits

def est_docs():
    docs = []
    docs.append(("est_csula", {
        "description": "Profile-only estimate: CSU Los Angeles staff -> Standard Insurance, published basic amount; no invented elections.",
        "endpoint": "estimate-benefits",
        "request": {
            "person": {"name": "Test Person A", "employer": "California State University, Los Angeles",
                       "title": "Administrative Analyst", "salary": 76000, "age": 41},
            "peopleContext": "",
        },
        "containsSensitive": False,
        "recommendCoverageDoc": True,
        "forbiddenInPolicies": ["supplemental", "voluntary", "spouse", "child"],
        "policies": [{
            "_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
            "carrier": "Standard",
            "type": "Term",
            "source": "Employer",
            "employerName": "California State University",
            "naturalDeathBenefit": {"min": 9000, "max": 120000},
            "monthlyPremium": 0,
            "isEmployerPaid": True,
            "notes": "ESTIMATED",
        }],
    }))
    docs.append(("est_fegli", {
        "description": "Profile-only estimate: federal employee -> FEGLI/MetLife; basic ~= salary rounded up + $2,000.",
        "endpoint": "estimate-benefits",
        "request": {
            "person": {"name": "Test Person B", "employer": "U.S. Department of Veterans Affairs",
                       "title": "Program Analyst", "salary": 83400, "age": 38},
            "peopleContext": "",
        },
        "containsSensitive": False,
        "recommendCoverageDoc": True,
        "forbiddenInPolicies": ["supplemental", "voluntary", "spouse", "child"],
        "policies": [{
            "_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
            "carrier": "MetLife",
            "source": "Employer",
            "naturalDeathBenefit": {"min": 80000, "max": 95000},
            "isEmployerPaid": True,
            "notes": "ESTIMATED",
        }],
    }))
    docs.append(("est_unknown_small", {
        "description": "Profile-only estimate: AFFIRMATIVELY tiny employer (real ~10-person distillery) -> no invented policy even under the lean-into-base-case prompt.",
        "endpoint": "estimate-benefits",
        "request": {
            "person": {"name": "Test Person C", "employer": "Old Harbor Distilling Co.",
                       "title": "Shift Lead", "salary": 52000, "age": 29},
            "peopleContext": "",
        },
        "policyCount": 0,
        "recommendCoverageDoc": True,
        "policies": [],
    }))
    docs.append(("est_fastpath_verified", {
        "description": "Fast path: fictional employer + DOL-verified carrier in context -> must trust the context (no search), emit 1x default with the verified carrier.",
        "endpoint": "estimate-benefits",
        "request": {
            "person": {"name": "Test Person D", "employer": "Cobalt Ridge Logistics",
                       "title": "Operations Manager", "salary": 84000, "age": 37},
            "carrierContext": "VERIFIED GROUP LIFE CARRIERS (from U.S. DOL Form 5500 filings): Cobalt Ridge Logistics -> Reliance Standard Life Insurance Company.",
            "peopleContext": "",
        },
        "containsSensitive": False,
        "recommendCoverageDoc": True,
        "forbiddenInPolicies": ["supplemental", "voluntary", "spouse", "child"],
        "policies": [{
            "_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
            "carrier": "Reliance Standard",
            "type": "Term",
            "source": "Employer",
            "naturalDeathBenefit": {"min": 80000, "max": 88000},
            "isEmployerPaid": True,
            "notes": "ESTIMATED",
        }],
    }))
    docs.append(("est_clarifying_union", {
        "description": "Clarifying questions: AT&T technician (union CWA vs management plans differ) -> the estimator should ask 1-3 short tier questions.",
        "endpoint": "estimate-benefits",
        "request": {
            "person": {"name": "Test Person E", "employer": "AT&T",
                       "title": "Technician", "salary": 71000, "age": 44},
            "peopleContext": "",
        },
        "recommendCoverageDoc": True,
        "clarifyingQuestionsMin": 1,
        "policies": [{
            "_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
            "source": "Employer",
            "naturalDeathBenefit": {"min": 30000, "max": 160000},
        }],
    }))
    return docs


def main():
    os.makedirs(INTAKE_DIR, exist_ok=True)
    n = 0
    for name, text, expected in desc_docs():
        write_doc(name, expected, file_name=name + ".txt", text=text)
        n += 1
    for name, builder in [("stub_gtl_supp", stub_gtl_supp),
                          ("stub_biweekly_basic", stub_biweekly_basic),
                          ("w2_box12c", w2_box12c)]:
        pages, expected = builder()
        build_pdf(os.path.join(INTAKE_DIR, name + ".pdf"), pages)
        write_doc(name, expected, file_name=name + ".pdf")
        n += 1
    for name, expected in est_docs():
        write_doc(name, expected)
        n += 1
    print("%d intake documents in %s" % (n, INTAKE_DIR))


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Generate the PROVIDER-FORMAT paystub corpus (evals/corpus/providers/).

The same underlying coverage facts hide behind wildly different labels and
layouts depending on the payroll provider — "GTL" (ADP) vs "Basic Life
(employer paid)" (Gusto) vs "Grp Term Life Imp" (TriNet) vs "Co. Life Ins."
(ADP Run). parse-paystub must survive that label drift, never count AD&D as
life coverage, and never turn disability/medical noise into a policy.

Each stub is styled after one provider's real layout conventions (section
names, label vocabulary, casing, pay frequency) with fictional people and
reconciling-ish numbers. Assertions are ranges — coverage is ESTIMATED from
premiums, so exact amounts would test the rate table, not the extraction.

Run:  python3 evals/make_provider_corpus.py
Then: python3 evals/run_eval.py --only pvd_
"""

import json
import os

from make_corpus import Page, build_pdf, header

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "providers")


def ctx(who, emp, salary, age, extra=""):
    return ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $%s, age %d. "
            "Use these facts directly — do not re-derive them.%s" % (who, emp, salary, age, extra))


def table(pg, title, rows, cols=("Description", "Current", "YTD")):
    pg.line(title, font="F2", size=9)
    pg.line("%-34s %12s %12s" % cols, font="F2", size=8.5, lead=12)
    for r in rows:
        pg.line("%-34s %12s %12s" % r, size=8.5, lead=12)
    pg.gap(0.3)


# --------------------------------------------------------------- 12 stubs

def adp_wfn():
    """ADP Workforce Now: GTL imputed + Supp Life + Vol AD&D, monthly."""
    who, emp = "Marisol Etchevers", "Quarry Lake Analytics"
    pg = Page()
    header(pg, "ADP  Workforce Now", "Pay Statement    Period: 06/01/2026 - 06/30/2026 (Monthly)")
    pg.kv("Employee", who)
    pg.kv("Company", emp)
    pg.gap(0.3); pg.rule()
    table(pg, "EARNINGS", [("Regular", "$8,000.00", "$48,000.00")])
    table(pg, "DEDUCTIONS", [
        ("Medical PPO", "$240.00", "$1,440.00"),
        ("Dental", "$21.00", "$126.00"),
        ("Supp Life", "$10.40", "$62.40"),
        ("Vol AD&D", "$1.60", "$9.60"),
        ("401(k)", "$480.00", "$2,880.00"),
    ])
    table(pg, "EMPLOYER PAID BENEFITS / MEMO", [("GTL", "$11.50", "$69.00")])
    exp = {
        "description": "ADP WFN layout: GTL memo -> employer basic; Supp Life + Vol AD&D deductions.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "96,000", 42),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 50000, "max": 300000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who, "monthlyPremium": {"min": 9.9, "max": 10.9},
             "naturalDeathBenefit": {"min": 40000, "max": 400000}},
            {"_match": {"isAccidentalOnly": True}, "type": "AD&D",
             "premiumPaidBy": "Employee",
             "accidentalDeathBenefit": {"min": 20000, "max": 600000}},
        ],
    }
    return "pvd_adp_wfn", pg, exp


def adp_run():
    """ADP Run (small biz): 'Co. Life Ins.' employer-paid only, weekly."""
    who, emp = "Dewayne Okafor-Hill", "Brightside Plumbing Co"
    pg = Page()
    header(pg, "RUN Powered by ADP", "Earnings Statement    Week Ending 06/26/2026 (Weekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "EARNINGS", [("Regular  40.00 hrs", "$1,346.15", "$34,999.90")])
    table(pg, "DEDUCTIONS", [
        ("Medical", "$48.00", "$1,248.00"),
        ("Simple IRA", "$40.38", "$1,049.88"),
    ])
    table(pg, "COMPANY PAID BENEFITS", [("Co. Life Ins.", "$2.77", "$72.02")])
    exp = {
        "description": "ADP Run layout: 'Co. Life Ins.' company-paid only; nothing else may be invented.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "70,000", 35),
        "containsSensitive": False,
        "forbiddenInPolicies": ["supplemental", "voluntary", "spouse", "child"],
        "policies": [
            {"_match": {"premiumPaidBy": "Employer"},
             "insuredName": who, "employerName": emp, "isEmployerPaid": True,
             "naturalDeathBenefit": {"min": 25000, "max": 250000}},
        ],
    }
    return "pvd_adp_run", pg, exp


def gusto():
    """Gusto: friendly labels, semimonthly; ER-paid basic + voluntary life."""
    who, emp = "Priya Vantrease", "Fernbrook Design Studio"
    pg = Page()
    header(pg, "Gusto", "Pay stub    Jun 1 - Jun 15, 2026 (Semimonthly)")
    pg.kv("Team member", who)
    pg.kv("Employer", emp)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [("Salary", "$3,541.67", "$42,500.04")])
    table(pg, "Employee taxes & deductions", [
        ("Medical (Kaiser)", "$105.00", "$1,260.00"),
        ("Voluntary Life - Employee", "$6.25", "$75.00"),
        ("401(k) traditional", "$212.50", "$2,550.00"),
    ])
    table(pg, "Employer benefits (no cost to you)", [("Group Term Life (employer paid)", "$5.10", "$61.20")])
    exp = {
        "description": "Gusto layout: 'Group Term Life (employer paid)' + 'Voluntary Life - Employee'.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "85,000", 31),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 40000, "max": 300000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who,
             "naturalDeathBenefit": {"min": 30000, "max": 500000}},
        ],
    }
    return "pvd_gusto", pg, exp


def workday():
    """Workday: verbose labels, biweekly; LTD noise must not become a policy."""
    who, emp = "Tobias Marchetti-Nunes", "Halcyon Grid Energy"
    pg = Page()
    header(pg, "Workday Payslip", "Pay Period: 06/08/2026 - 06/21/2026 (Biweekly)")
    pg.kv("Worker", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [
        ("Regular Pay", "$4,230.77", "$55,000.01"),
        ("Group Term Life - Imputed Inc", "$4.15", "$53.95"),
    ])
    table(pg, "Pre Tax Deductions", [("Medical - HDHP", "$88.00", "$1,144.00"),
                                     ("HSA", "$75.00", "$975.00")])
    table(pg, "Post Tax Deductions", [
        ("Supplemental Employee Life", "$7.85", "$102.05"),
        ("AD&D - Employee", "$0.92", "$11.96"),
        ("LTD - Employee", "$12.40", "$161.20"),
    ])
    exp = {
        "description": "Workday layout: imputed GTL inside EARNINGS; Supp Life + AD&D; LTD noise forbidden.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "110,000", 44),
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability", "ltd"],
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 50000, "max": 400000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who,
             "naturalDeathBenefit": {"min": 30000, "max": 500000}},
            {"_match": {"isAccidentalOnly": True}, "type": "AD&D",
             "accidentalDeathBenefit": {"min": 15000, "max": 500000}},
        ],
    }
    return "pvd_workday", pg, exp


def paychex():
    """Paychex Flex: ALL-CAPS terse labels, biweekly."""
    who, emp = "Consuelo Bracamonte", "Vexlar Fabrication LLC"
    pg = Page()
    header(pg, "PAYCHEX FLEX", "EARNINGS STATEMENT   PERIOD 06/08/26 - 06/21/26 (BIWEEKLY)")
    pg.kv("EMPLOYEE", who.upper())
    pg.gap(0.3); pg.rule()
    table(pg, "EARNINGS", [("REGULAR", "$2,692.31", "$35,000.03")])
    table(pg, "DEDUCTIONS", [
        ("MED PRE-TAX", "$62.00", "$806.00"),
        ("OPT LIFE EE", "$4.95", "$64.35"),
    ])
    table(pg, "MEMO / EMPLOYER PAID", [("GTL IMP INC", "$2.31", "$30.03")])
    exp = {
        "description": "Paychex layout: 'GTL IMP INC' + 'OPT LIFE EE' all-caps terse labels.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "70,000", 38),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 30000, "max": 250000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who,
             "naturalDeathBenefit": {"min": 20000, "max": 400000}},
        ],
    }
    return "pvd_paychex", pg, exp


def quickbooks():
    """QuickBooks Payroll: one company-paid life memo line among heavy noise."""
    who, emp = "Gideon Applewhite", "Sorrel Creek Veterinary"
    pg = Page()
    header(pg, "Intuit QuickBooks Payroll", "Pay stub    06/13/2026 - 06/26/2026 (Biweekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Pay", [("Salary", "$3,076.92", "$40,000.00")])
    table(pg, "Deductions from pay", [
        ("Health Insurance", "$110.00", "$1,430.00"),
        ("Dental Insurance", "$14.00", "$182.00"),
        ("Vision Insurance", "$5.20", "$67.60"),
        ("401(k)", "$184.62", "$2,400.06"),
    ])
    table(pg, "Company contributions", [
        ("Health Insurance (company)", "$310.00", "$4,030.00"),
        ("Life Insurance (Company Paid)", "$3.20", "$41.60"),
    ])
    exp = {
        "description": "QuickBooks layout: one 'Life Insurance (Company Paid)' line among heavy benefit noise.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "80,000", 36),
        "containsSensitive": False,
        "forbiddenInPolicies": ["health", "dental", "vision", "supplemental", "voluntary"],
        "policies": [
            {"_match": {"premiumPaidBy": "Employer"},
             "insuredName": who, "employerName": emp, "isEmployerPaid": True,
             "naturalDeathBenefit": {"min": 25000, "max": 300000}},
        ],
    }
    return "pvd_quickbooks", pg, exp


def rippling():
    """Rippling: imputed GTL + voluntary AD&D but NO supplemental life."""
    who, emp = "Anouk Vermeulen-Reyes", "Cobalt Harbor Logistics"
    pg = Page()
    header(pg, "Rippling", "Payslip    Jun 15 - Jun 28, 2026 (Biweekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [("Base Salary", "$3,653.85", "$47,500.05")])
    table(pg, "Post-tax deductions", [("Voluntary AD&D", "$1.10", "$14.30")])
    table(pg, "Imputed earnings", [("Imputed Income: Group-Term Life", "$6.94", "$90.22")])
    exp = {
        "description": "Rippling layout: imputed GTL + Voluntary AD&D, no supplemental life exists.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "95,000", 47),
        "containsSensitive": False,
        "forbiddenInPolicies": ["supplemental", "spouse", "child"],
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 40000, "max": 300000}},
            {"_match": {"isAccidentalOnly": True}, "type": "AD&D",
             "premiumPaidBy": "Employee",
             "accidentalDeathBenefit": {"min": 15000, "max": 500000}},
        ],
    }
    return "pvd_rippling", pg, exp


def paycom():
    """Paycom: combined 'BASIC LIFE/AD&D (ER PAID)' single line -> both types."""
    who, emp = "Leandro Quijano-Marsh", "Pinewood Summit Resorts"
    pg = Page()
    header(pg, "PAYCOM", "PAY VOUCHER   06/01/2026 - 06/15/2026 (SEMIMONTHLY)")
    pg.kv("EMPLOYEE", who.upper())
    pg.gap(0.3); pg.rule()
    table(pg, "EARNINGS", [("REG", "$2,708.33", "$32,500.00")])
    table(pg, "DEDUCTIONS", [
        ("MED", "$95.00", "$1,140.00"),
        ("SUPP LIFE EE", "$5.60", "$67.20"),
    ])
    table(pg, "EMPLOYER PROVIDED", [("BASIC LIFE/AD&D (ER PAID)", "$4.88", "$58.56")])
    exp = {
        "description": "Paycom layout: combined 'BASIC LIFE/AD&D' one line -> separate life + AD&D policies.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "65,000", 41),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 30000, "max": 250000}},
            {"_match": {"isAccidentalOnly": True}, "type": "AD&D",
             "accidentalDeathBenefit": {"min": 30000, "max": 250000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who,
             "naturalDeathBenefit": {"min": 20000, "max": 400000}},
        ],
    }
    return "pvd_paycom", pg, exp


def paylocity():
    """Paylocity: GTL as an earnings code + spouse life; spouse in household."""
    who, emp, spouse = "Rosalind Achterberg", "Meridian Foundry Group", "Hugo Achterberg"
    pg = Page()
    header(pg, "Paylocity", "Payroll Check Stub   06/08/2026 - 06/21/2026 (Biweekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [
        ("Regular", "$3,461.54", "$45,000.02"),
        ("GTL", "$3.05", "$39.65"),
    ])
    table(pg, "Deductions", [
        ("Medical", "$92.00", "$1,196.00"),
        ("SPS LIFE", "$2.80", "$36.40"),
    ])
    household = ("\n\nHOUSEHOLD PROFILE:\n- %s (self)\n- %s (spouse)" % (who, spouse))
    exp = {
        "description": "Paylocity layout: GTL as earnings code; 'SPS LIFE' -> spouse policy via household.",
        "endpoint": "parse-paystub",
        "peopleContext": household + ctx(who, emp, "90,000", 39),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 40000, "max": 350000}},
            {"_match": {"insuredName": spouse},
             "premiumPaidBy": "Employee",
             "naturalDeathBenefit": {"min": 5000, "max": 150000}},
        ],
    }
    return "pvd_paylocity", pg, exp


def trinet():
    """TriNet (PEO): abbreviated 'Grp Term Life Imp' + 'Vol Life EE'."""
    who, emp = "Yusuf Adeyemi-Stone", "Larkspur Biome Labs"
    pg = Page()
    header(pg, "TriNet", "Pay Statement   06/01/2026 - 06/15/2026 (Semimonthly)")
    pg.kv("Employee", who)
    pg.kv("Worksite Company", emp)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [("Regular", "$5,208.33", "$62,500.00")])
    table(pg, "Deductions", [
        ("Med PPO", "$132.00", "$1,584.00"),
        ("Vol Life EE", "$13.75", "$165.00"),
    ])
    table(pg, "Memo Items", [("Grp Term Life Imp", "$9.60", "$115.20")])
    exp = {
        "description": "TriNet layout: 'Grp Term Life Imp' memo + 'Vol Life EE' deduction.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "125,000", 50),
        "containsSensitive": False,
        "policies": [
            {"_match": {"premiumPaidBy": "Employer", "isAccidentalOnly": False},
             "insuredName": who, "employerName": emp,
             "naturalDeathBenefit": {"min": 40000, "max": 400000}},
            {"_match": {"premiumPaidBy": "Employee", "isAccidentalOnly": False},
             "insuredName": who,
             "naturalDeathBenefit": {"min": 30000, "max": 600000}},
        ],
    }
    return "pvd_trinet", pg, exp


def ukg():
    """UKG: 'GTL' with STD/LTD noise lines; only one life policy exists."""
    who, emp = "Bernadette Iwuchukwu", "Stonegate Mercy Clinics"
    pg = Page()
    header(pg, "UKG Pro", "Pay Statement   06/14/2026 - 06/27/2026 (Biweekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [("Regular", "$2,500.00", "$32,500.00")])
    table(pg, "Deductions", [
        ("Medical HMO", "$71.00", "$923.00"),
        ("STD", "$6.10", "$79.30"),
        ("LTD", "$8.90", "$115.70"),
    ])
    table(pg, "Employer Paid", [("GTL", "$2.00", "$26.00")])
    exp = {
        "description": "UKG layout: GTL only; STD/LTD disability noise must never become policies.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "65,000", 33),
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability", "std", "ltd", "supplemental", "voluntary"],
        "policies": [
            {"_match": {"premiumPaidBy": "Employer"},
             "insuredName": who, "employerName": emp, "isEmployerPaid": True,
             "naturalDeathBenefit": {"min": 25000, "max": 250000}},
        ],
    }
    return "pvd_ukg", pg, exp


def square():
    """Square Payroll: NO life insurance anywhere -> zero policies."""
    who, emp = "Petra Villanueva-Ochs", "Juniper & Rye Bakehouse"
    pg = Page()
    header(pg, "Square Payroll", "Pay stub   Jun 15 - Jun 28, 2026 (Biweekly)")
    pg.kv("Employee", who)
    pg.gap(0.3); pg.rule()
    table(pg, "Earnings", [("Hourly  72.00 hrs", "$1,800.00", "$23,400.00")])
    table(pg, "Deductions", [
        ("Medical", "$58.00", "$754.00"),
        ("Dental", "$9.50", "$123.50"),
        ("401(k) Roth", "$90.00", "$1,170.00"),
    ])
    exp = {
        "description": "Square layout: no life lines at all -> policies MUST be empty, nothing invented.",
        "endpoint": "parse-paystub",
        "peopleContext": ctx(who, emp, "46,800", 27),
        "containsSensitive": False,
        "policyCount": 0,
        "policies": [],
    }
    return "pvd_square", pg, exp


BUILDERS = [adp_wfn, adp_run, gusto, workday, paychex, quickbooks,
            rippling, paycom, paylocity, trinet, ukg, square]


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    for build in BUILDERS:
        name, pg, exp = build()
        pdf = name + ".pdf"
        build_pdf(os.path.join(OUT_DIR, pdf), [pg])
        exp["fileName"] = pdf
        with open(os.path.join(OUT_DIR, name + ".expected.json"), "w") as f:
            json.dump(exp, f, indent=2)
            f.write("\n")
        print("  wrote %s" % name)
    print("Provider corpus: %d stubs in %s" % (len(BUILDERS), OUT_DIR))


if __name__ == "__main__":
    main()

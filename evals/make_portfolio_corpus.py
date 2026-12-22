#!/usr/bin/env python3
"""Generate synthetic PORTFOLIO scenarios (evals/corpus/portfolio/).

Portfolio scenarios test the END STATE: several inputs about the same
household go through the real endpoints, the client merge algorithm folds
them, and the final portfolio must be right (no duplicates, no double
counting, exact-beats-estimate).

  same_policy_three_ways : declarations page + premium bill + typed
                           description, all policy 18-B204577 -> ONE policy
                           holding the union of the facts
  employer_dedupe        : benefits confirmation + matching paystub for the
                           same person/employer -> 3 policies, not 5; the
                           printed amounts beat the paystub estimates

The real-household scenario (real_household.scenario.json) is written by
hand against files in iCloud — see README.
"""

import json
import os

from make_corpus import Page, build_pdf, header, money
from make_intake_corpus import DESCRIPTION_GUIDANCE

PORTFOLIO_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "portfolio")
ASSETS = os.path.join(PORTFOLIO_DIR, "assets")


def banner_bill():
    pg = Page()
    header(pg, "BANNER LIFE INSURANCE COMPANY", "A Legal & General America company - Frederick, MD")
    pg.line("PREMIUM NOTICE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "18-B204577")
    pg.kv("Insured:", "David R. Calloway")
    pg.kv("Product:", "OPTerm 20 - Term Life Insurance")
    pg.kv("Payment Frequency:", "Quarterly")
    pg.kv("Quarterly Premium Due:", "$130.50")
    pg.kv("Premium Due Date:", "September 15, 2026")
    pg.gap()
    pg.line("Please remit payment by the due date to keep your coverage in force.", size=9)
    return [pg]


def ironwood_benefits():
    pg = Page()
    header(pg, "IRONWOOD ENERGY SERVICES", "2026 Benefits Enrollment Confirmation")
    pg.kv("Employee:", "Tessa Whitfield")
    pg.kv("Annual Benefits Base Pay:", "$78,000")
    pg.gap(0.5)
    pg.line("Group Life and AD&D benefits are underwritten by Unum Life Insurance Company", size=8.5, lead=11)
    pg.line("of America under Group Policy GL-733920.", size=8.5, lead=15)
    pg.rule()
    pg.line("%-32s %-18s %12s %16s" % ("BENEFIT", "COVERAGE", "VOLUME", "MONTHLY COST"), font="F2", size=8.5, lead=13)
    for r in [("Basic Life", "1 x Annual Pay", "$78,000", "$0.00 Co. Paid"),
              ("Supplemental Employee Life", "2 x Annual Pay", "$156,000", "$12.90"),
              ("Basic AD&D", "1 x Annual Pay", "$78,000", "$0.00 Co. Paid"),
              ("Dental - PPO", "Employee Only", "--", "$7.20")]:
        pg.line("%-32s %-18s %12s %16s" % r, size=8.5, lead=13)
    pg.rule()
    return [pg]


def ironwood_paystub():
    pg = Page()
    header(pg, "IRONWOOD ENERGY SERVICES", "Earnings Statement - Pay Period 06/01/2026 - 06/30/2026 (Monthly)")
    pg.kv("Employee:", "Tessa Whitfield")
    pg.gap(0.3)
    pg.rule()
    pg.line("EARNINGS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("Regular", "$6,500.00", "$39,000.00"), size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("DEDUCTIONS (Employee-Paid)", font="F2", size=9)
    for r in [("Medical - PPO", "$185.00", "$1,110.00"),
              ("Supp Life", "$12.90", "$77.40")]:
        pg.line("%-30s %14s %14s" % r, size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("EMPLOYER CONTRIBUTIONS / TAXABLE BENEFITS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("GTL Imputed Income", "$2.80", "$16.80"), size=8.5, lead=12)
    pg.rule()
    return [pg]


# ------------------------------------------------ adversarial scenario assets

def decl(carrier_line, city, rows, riders=None):
    pg = Page()
    header(pg, carrier_line, city)
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    for k, v in rows:
        pg.kv(k, v)
    if riders:
        pg.gap(0.5)
        pg.line("RIDERS ATTACHED TO THIS POLICY", font="F2", size=10)
        for r in riders:
            pg.line("  " + r)
    return [pg]


def benefits_doc(employer, carrier_line, gnum, unit, rows, dependents=None):
    pg = Page()
    header(pg, employer.upper(), "Benefits Enrollment Confirmation")
    pg.kv("Employee:", rows[0][4])
    pg.kv("Annual Benefits Base Pay:", rows[0][5])
    pg.gap(0.5)
    pg.line("Group Life and AD&D benefits are underwritten by %s" % carrier_line, size=8.5, lead=11)
    pg.line("under Group Policy %s." % gnum, size=8.5, lead=15)
    pg.rule()
    pg.line("%-32s %-18s %12s %16s" % ("BENEFIT", "COVERAGE", "VOLUME", unit + " COST"),
            font="F2", size=8.5, lead=13)
    for name, cvg, vol, cost, _emp, _sal in rows:
        pg.line("%-32s %-18s %12s %16s" % (name, cvg, vol, cost), size=8.5, lead=13)
    pg.rule()
    if dependents:
        pg.line("Covered dependents: %s" % dependents, size=9)
    return [pg]


def paystub_doc(employer, who, period, freq, gross, deductions, contributions):
    pg = Page()
    header(pg, employer.upper(), "Earnings Statement - Pay Period %s (%s)" % (period, freq))
    pg.kv("Employee:", who)
    pg.gap(0.3)
    pg.rule()
    pg.line("EARNINGS", font="F2", size=9)
    pg.line("%-30s %14s %14s" % ("Regular", gross[0], gross[1]), size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("DEDUCTIONS (Employee-Paid)", font="F2", size=9)
    for r in deductions:
        pg.line("%-30s %14s %14s" % r, size=8.5, lead=12)
    pg.gap(0.3)
    pg.line("EMPLOYER CONTRIBUTIONS / TAXABLE BENEFITS", font="F2", size=9)
    for r in contributions:
        pg.line("%-30s %14s %14s" % r, size=8.5, lead=12)
    pg.rule()
    return [pg]


def wl_card(carrier, city, who, pnum, amount, monthly):
    pg = Page()
    pg.line(carrier.upper(), font="F3", size=17, lead=24)
    pg.line(city, font="F1", size=11, lead=16)
    pg.rule(1.5)
    pg.gap(0.5)
    pg.line("WHOLE LIFE POLICY SUMMARY", font="F2", size=15, lead=26)
    from make_corpus import LEFT
    for label, val in [("Policy Number", pnum), ("Insured", who),
                       ("Plan", "Whole Life"), ("Coverage Amount", amount),
                       ("Monthly Premium", monthly)]:
        pg.text_at(LEFT, pg.y, label + ":", "F1", 13)
        pg.text_at(260, pg.y, val, "F2", 13)
        pg.y -= 24
    return [pg]


def to_png(pages, out_path, maxpx=1584):
    import shutil
    import subprocess
    if not shutil.which("sips"):
        return False
    tmp = out_path + ".tmp.pdf"
    build_pdf(tmp, pages)
    r = subprocess.run(["sips", "-s", "format", "png", "--resampleHeightWidthMax",
                        str(maxpx), tmp, "--out", out_path], capture_output=True)
    os.remove(tmp)
    return r.returncode == 0


def build_single_complex():
    """One person, nine real policies, eleven inputs across every format —
    zero-padded numbers, two same-carrier policies that must NOT merge, a UL
    seen as PDF and PNG, and doc+paystub+estimate triple coverage of the same
    employer lines."""
    who = "Viggo Lindqvist-Barrera"
    emp = "Telluride Data Works"
    a = ASSETS
    build_pdf(os.path.join(a, "vlb_banner_term1.pdf"), decl(
        "BANNER LIFE INSURANCE COMPANY", "Frederick, MD",
        [("Policy Number:", "0007306912"), ("Insured:", who), ("Owner:", who),
         ("Plan:", "20 Year Level Term Life Insurance"), ("Face Amount:", "$750,000"),
         ("Issue Date:", "May 2, 2020"), ("Expiry Date:", "May 2, 2040"),
         ("Modal Premium (Monthly):", "$68.40")]))
    pg = Page()
    header(pg, "BANNER LIFE INSURANCE COMPANY", "Frederick, MD")
    pg.line("PREMIUM NOTICE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "7306912")
    pg.kv("Insured:", who)
    pg.kv("Product:", "OPTerm 20 - Term Life Insurance")
    pg.kv("Payment Frequency:", "Quarterly")
    pg.kv("Quarterly Premium Due:", "$205.20")
    build_pdf(os.path.join(a, "vlb_banner_bill1.pdf"), [pg])
    build_pdf(os.path.join(a, "vlb_banner_term2.pdf"), decl(
        "BANNER LIFE INSURANCE COMPANY", "Frederick, MD",
        [("Policy Number:", "TL5529871"), ("Insured:", who), ("Owner:", who),
         ("Plan:", "15 Year Level Term Life Insurance"), ("Face Amount:", "$250,000"),
         ("Issue Date:", "February 11, 2023"), ("Expiry Date:", "February 11, 2038"),
         ("Modal Premium (Monthly):", "$24.10")]))
    pg = Page()
    header(pg, "THE PENN MUTUAL LIFE INSURANCE COMPANY", "Horsham, PA")
    pg.line("ANNUAL STATEMENT - Whole Life", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "4482210")
    pg.kv("Insured:", who)
    pg.kv("Owner:", who)
    pg.gap(0.5)
    pg.rule()
    pg.line("POLICY VALUES AS OF 03/01/2026", font="F2", size=10)
    pg.kv("Death Benefit:", "$100,000.00")
    pg.kv("Cash Surrender Value:", "$22,450.75")
    pg.kv("Policy Loan Balance:", "$4,100.00")
    pg.gap(0.5)
    pg.rule()
    pg.kv("Planned Premium:", "$95.00 payable monthly")
    build_pdf(os.path.join(a, "vlb_pennmutual_stmt.pdf"), [pg])
    build_pdf(os.path.join(a, "vlb_paclife_ul_decl.pdf"), decl(
        "PACIFIC LIFE INSURANCE COMPANY", "Newport Beach, CA",
        [("Policy Number:", "UL7093315"), ("Insured:", who), ("Owner:", who),
         ("Plan:", "Flexible Premium Adjustable Universal Life"),
         ("Specified Amount:", "$400,000"), ("Issue Date:", "September 9, 2021"),
         ("Modal Premium (Monthly):", "$210.00")]))
    to_png(wl_card("Pacific Life Insurance Company", "Newport Beach, CA", who,
                   "UL7093315", "$400,000", "$210.00"),
           os.path.join(a, "vlb_paclife_ul_card.png"))
    build_pdf(os.path.join(a, "vlb_moo_adnd.pdf"), decl(
        "MUTUAL OF OMAHA INSURANCE COMPANY", "Omaha, NE",
        [("Policy Number:", "AD5321180"), ("Insured:", who), ("Owner:", who),
         ("Plan:", "Accidental Death & Dismemberment - accidental injury ONLY,"),
         ("", "no benefit for natural death, illness, or disease"),
         ("Principal Sum:", "$300,000"), ("Monthly Premium:", "$14.20")]))
    build_pdf(os.path.join(a, "vlb_benefits.pdf"), benefits_doc(
        emp, "The Lincoln National Life Insurance Company", "GL-401177", "WEEKLY",
        [("Basic Life", "1 x Annual Pay", "$102,000", "$0.00 Co. Paid", who, "$102,000"),
         ("Supplemental Employee Life", "3 x Annual Pay", "$306,000", "$9.85", who, "$102,000"),
         ("Basic AD&D", "1 x Annual Pay", "$102,000", "$0.00 Co. Paid", who, "$102,000"),
         ("Voluntary AD&D (Employee)", "Flat Amount", "$400,000", "$1.75", who, "$102,000"),
         ("Basic Long-Term Disability", "60% of Pay", "--", "$0.00 Co. Paid", who, "$102,000"),
         ("Dental - PPO", "Employee Only", "--", "$6.10", who, "$102,000")]))
    build_pdf(os.path.join(a, "vlb_paystub.pdf"), paystub_doc(
        emp, who, "06/01/2026 - 06/30/2026", "Monthly", ("$8,500.00", "$51,000.00"),
        [("Medical - PPO", "$240.00", "$1,440.00"),
         ("Supp Life", "$42.68", "$256.08"),
         ("Vol AD&D", "$7.58", "$45.48")],
        [("GTL Imputed Income", "$7.80", "$46.80")]))

    ctx = ("\n\nHOUSEHOLD PROFILE:\n- %s: employee at %s, annual BASE salary $102,000, age 45\n"
           "KNOWN PEOPLE WITH POLICIES: %s.\n"
           "VERIFIED GROUP LIFE CARRIERS (from U.S. DOL Form 5500 filings): %s -> The Lincoln National Life Insurance Company." % (who, emp, who, emp))
    stub_ctx = ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $102,000, age 45. "
                "Use these facts directly — do not re-derive them." % (who, emp))
    base_emp = {"carrier": "Lincoln", "source": "Employer", "employerName": emp}
    return {
        "description": "TOUGH: one person, 9 real policies, 11 inputs. Zero-padded number must still merge; two same-carrier terms must NOT merge; UL seen as PDF+PNG merges; employer lines triple-covered by benefits doc + paystub + estimate must stay single.",
        "peopleContext": ctx,
        "inputs": [
            {"file": "corpus/portfolio/assets/vlb_banner_term1.pdf"},
            {"file": "corpus/portfolio/assets/vlb_banner_bill1.pdf"},
            {"file": "corpus/portfolio/assets/vlb_banner_term2.pdf"},
            {"file": "corpus/portfolio/assets/vlb_pennmutual_stmt.pdf"},
            {"file": "corpus/portfolio/assets/vlb_paclife_ul_decl.pdf"},
            {"file": "corpus/portfolio/assets/vlb_paclife_ul_card.png"},
            {"file": "corpus/portfolio/assets/vlb_moo_adnd.pdf"},
            {"file": "corpus/portfolio/assets/vlb_benefits.pdf"},
            {"file": "corpus/portfolio/assets/vlb_paystub.pdf", "endpoint": "parse-paystub",
             "peopleContext": stub_ctx},
            {"text": "One more: my Banner Life term policy, number 7306912, is for $750,000 - twenty year term from 2020.",
             "endpoint": "parse-policy", "peopleContext": ctx + DESCRIPTION_GUIDANCE},
            {"request": {"person": {"name": who, "employer": emp, "title": "Staff Engineer",
                                    "salary": 102000, "age": 45},
                         "carrierContext": "VERIFIED GROUP LIFE CARRIERS (from U.S. DOL Form 5500 filings): Telluride Data Works -> The Lincoln National Life Insurance Company.",
                         "peopleContext": ""},
             "endpoint": "estimate-benefits"},
        ],
        "expected": {
            "policyCount": 9,
            "uniquePersonalNumbers": True,
            "forbiddenInPolicies": ["disability", "dental"],
            "policies": [
                {"_match": {"policyNumber": "7306912"}, "carrier": "Banner", "type": "Term",
                 "naturalDeathBenefit": {"exact": 750000}, "monthlyPremium": {"min": 66, "max": 70},
                 "issueDate": "2020-05-02", "expirationDate": "2040-05-02"},
                {"_match": {"policyNumber": "TL5529871"}, "carrier": "Banner", "type": "Term",
                 "naturalDeathBenefit": {"exact": 250000}, "monthlyPremium": {"min": 23, "max": 25}},
                {"_match": {"policyNumber": "4482210"}, "carrier": "Penn Mutual", "type": "Whole Life",
                 "naturalDeathBenefit": {"exact": 100000}, "cashValue": {"min": 22000, "max": 23000},
                 "loanBalance": {"exact": 4100}, "monthlyPremium": {"min": 90, "max": 100}},
                {"_match": {"policyNumber": "UL7093315"}, "carrier": "Pacific Life", "type": "Universal",
                 "naturalDeathBenefit": {"exact": 400000}, "monthlyPremium": {"min": 200, "max": 220}},
                {"_match": {"policyNumber": "AD5321180"}, "type": "AD&D",
                 "accidentalDeathBenefit": {"exact": 300000}, "isAccidentalOnly": True,
                 "monthlyPremium": {"min": 13.5, "max": 15}},
                dict(base_emp, _match={"policy_subtype": ["Basic Employee Life", "Basic Life"], "isAccidentalOnly": False},
                     naturalDeathBenefit={"exact": 102000}, premiumPaidBy="Employer"),
                dict(base_emp, _match={"policy_subtype": "Supplemental", "isAccidentalOnly": False},
                     naturalDeathBenefit={"exact": 306000}, premiumPaidBy="Employee"),
                dict(base_emp, _match={"policy_subtype": "Basic AD&D"}, type="AD&D",
                     accidentalDeathBenefit={"exact": 102000}, isAccidentalOnly=True),
                dict(base_emp, _match={"policy_subtype": ["Voluntary AD&D", "Supplemental AD&D"]}, type="AD&D",
                     accidentalDeathBenefit={"exact": 400000}, isAccidentalOnly=True),
            ],
            "personTotals": {who: {"count": 9, "lifeTotal": {"exact": 1908000}}},
        },
    }


def build_big_family():
    """Five people, two employers, nine inputs. Nickname owner ('Rafa'), a W-2
    whose GTL-derived basic must merge with the benefits doc, a child policy
    seen as PNG + description, and a 'Child(ren)' line whose fan-out is a
    known product ambiguity (count asserted as a range)."""
    rafael, lucia = "Rafael Montoya-Reyes", "Lucia Montoya-Reyes"
    diego, sofia, mateo = "Diego Montoya-Reyes", "Sofia Montoya-Reyes", "Mateo Montoya-Reyes"
    emp_r, emp_l = "Northgate Rail Systems", "Harborview Medical Partners"
    a = ASSETS
    build_pdf(os.path.join(a, "fam_rafael_benefits.pdf"), benefits_doc(
        emp_r, "Sun Life Assurance Company of Canada", "GL-118220", "WEEKLY",
        [("Basic Life", "1 x Annual Pay", "$96,000", "$0.00 Co. Paid", rafael, "$96,000"),
         ("Supplemental Employee Life", "2 x Annual Pay", "$192,000", "$6.40", rafael, "$96,000"),
         ("Spouse Life", "Flat Amount", "$40,000", "$2.10", rafael, "$96,000"),
         ("Child Life", "Flat Amount", "$10,000", "$0.60", rafael, "$96,000"),
         ("Basic AD&D", "1 x Annual Pay", "$96,000", "$0.00 Co. Paid", rafael, "$96,000"),
         ("Short-Term Disability", "60% of Pay", "--", "$1.80", rafael, "$96,000")],
        dependents="%s (Spouse), %s (Child), %s (Child), %s (Child)" % (lucia, diego, sofia, mateo)))
    pg = Page()
    pg.line("Form W-2 Wage and Tax Statement - 2025", font="F3", size=13, lead=20)
    pg.rule(1.2)
    pg.kv("a. Employee's social security number:", "000-61-7702", col=300)
    pg.kv("c. Employer's name:", emp_r, col=300)
    pg.kv("e. Employee's name:", rafael, col=300)
    pg.gap(0.4)
    pg.rule()
    pg.kv("Box 1  Wages, tips, other comp:", "$91,400.00", col=300)
    pg.kv("Box 5  Medicare wages and tips:", "$96,000.00", col=300)
    pg.kv("Box 12a:", "C  55.20", col=300)
    build_pdf(os.path.join(a, "fam_rafael_w2.pdf"), [pg])
    build_pdf(os.path.join(a, "fam_lucia_benefits.pdf"), benefits_doc(
        emp_l, "Hartford Life and Accident Insurance Company", "GL-733004", "MONTHLY",
        [("Basic Life", "1 x Annual Pay", "$88,000", "$0.00 Co. Paid", lucia, "$88,000"),
         ("Optional Life - Employee", "2 x Annual Pay", "$176,000", "$18.20", lucia, "$88,000"),
         ("Basic AD&D", "1 x Annual Pay", "$88,000", "$0.00 Co. Paid", lucia, "$88,000"),
         ("Vision", "Employee + Family", "--", "$3.20", lucia, "$88,000")]))
    build_pdf(os.path.join(a, "fam_lucia_paystub.pdf"), paystub_doc(
        emp_l, lucia, "06/15/2026 - 06/28/2026", "Bi-Weekly", ("$3,384.62", "$44,000.06"),
        [("Medical - HMO", "$102.30", "$1,329.90"),
         ("Opt Life", "$8.40", "$109.20")],
        [("Group Term Life (Imputed)", "$1.58", "$20.54")]))
    build_pdf(os.path.join(a, "fam_diego_wl.pdf"), decl(
        "THE GUARDIAN LIFE INSURANCE COMPANY OF AMERICA", "New York, NY",
        [("Policy Number:", "6650918"), ("Insured:", diego),
         ("Owner:", "Rafa Montoya-Reyes"),
         ("Plan:", "Whole Life Paid-Up at 100"), ("Face Amount:", "$50,000"),
         ("Issue Date:", "June 1, 2022"), ("Modal Premium (Monthly):", "$31.50")]))
    to_png(wl_card("Massachusetts Mutual Life Insurance Company", "Springfield, MA",
                   sofia, "S774210", "$25,000", "$18.75"),
           os.path.join(a, "fam_sofia_card.png"))
    with open(os.path.join(a, "fam_lucia_text.txt"), "w") as f:
        f.write("%s - Benefit Elections (text export)\nEmployee: %s   Annual Pay: $88,000\n"
                "Group life underwritten by Hartford Life and Accident Insurance Company.\n\n"
                "* Basic Life: 1 x Annual Pay ($88,000) - Company Paid\n"
                "* Optional Life - Employee: 2 x Annual Pay ($176,000) - $18.20 monthly\n"
                "* Basic AD&D: 1 x Annual Pay ($88,000) - Company Paid\n" % (emp_l, lucia))

    ctx = ("\n\nHOUSEHOLD PROFILE:\n"
           "- %s (self, goes by Rafa): employee at %s, annual BASE salary $96,000, age 42\n"
           "- %s (spouse): employee at %s, annual BASE salary $88,000, age 39\n"
           "- %s (child), %s (child), %s (child)\n"
           "KNOWN PEOPLE WITH POLICIES: %s, %s, %s, %s, %s. Map all insured names to exactly one "
           "of these people if they clearly refer to the same person (ignore case differences, "
           "middle initials, abbreviations, nicknames)." %
           (rafael, emp_r, lucia, emp_l, diego, sofia, mateo, rafael, lucia, diego, sofia, mateo))
    stub_ctx = ("\n\nThis paystub belongs to %s, employed by %s, annual BASE salary $88,000, age 39. "
                "Use these facts directly — do not re-derive them." % (lucia, emp_l))
    w2_ctx = ("\n\nThis W-2 belongs to %s, employed by %s, age 42. "
              "Use these facts directly — do not re-derive them." % (rafael, emp_r))
    return {
        "description": "TOUGH: 5-person family, 2 employers, 9 inputs across pdf/png/text/description/paystub/W-2/estimate. Nickname owner, W-2 GTL merge, child policy via PNG+description, 'Child(ren)' fan-out ambiguity (range).",
        "peopleContext": ctx,
        "inputs": [
            {"file": "corpus/portfolio/assets/fam_rafael_benefits.pdf"},
            {"file": "corpus/portfolio/assets/fam_rafael_w2.pdf", "endpoint": "parse-paystub",
             "peopleContext": w2_ctx},
            {"file": "corpus/portfolio/assets/fam_lucia_benefits.pdf"},
            {"file": "corpus/portfolio/assets/fam_lucia_paystub.pdf", "endpoint": "parse-paystub",
             "peopleContext": stub_ctx},
            {"file": "corpus/portfolio/assets/fam_diego_wl.pdf"},
            {"file": "corpus/portfolio/assets/fam_sofia_card.png"},
            {"file": "corpus/portfolio/assets/fam_lucia_text.txt"},
            {"text": "My daughter Sofia has a whole life policy with MassMutual, number S774210, for twenty-five thousand dollars, about $19 a month.",
             "endpoint": "parse-policy", "peopleContext": ctx + DESCRIPTION_GUIDANCE},
            {"request": {"person": {"name": rafael, "employer": emp_r, "title": "Yard Supervisor",
                                    "salary": 96000, "age": 42},
                         "carrierContext": "VERIFIED GROUP LIFE CARRIERS (from U.S. DOL Form 5500 filings): Northgate Rail Systems -> Sun Life Assurance Company of Canada.",
                         "peopleContext": ""},
             "endpoint": "estimate-benefits"},
        ],
        "expected": {
            "policyCount": {"min": 9, "max": 11},
            "uniquePersonalNumbers": True,
            "forbiddenInPolicies": ["disability", "vision"],
            "policies": [
                {"_match": {"insuredName": rafael, "policy_subtype": ["Basic Employee Life", "Basic Life"], "isAccidentalOnly": False},
                 "carrier": "Sun Life", "naturalDeathBenefit": {"exact": 96000}, "premiumPaidBy": "Employer"},
                {"_match": {"insuredName": rafael, "policy_subtype": "Supplemental", "isAccidentalOnly": False},
                 "naturalDeathBenefit": {"exact": 192000}, "premiumPaidBy": "Employee"},
                {"_match": {"insuredName": rafael, "policy_subtype": "Basic AD&D"},
                 "type": "AD&D", "accidentalDeathBenefit": {"exact": 96000}, "isAccidentalOnly": True},
                {"_match": {"insuredName": lucia, "source": "Employer", "employerName": emp_r},
                 "naturalDeathBenefit": {"exact": 40000}, "premiumPaidBy": "Employee"},
                {"_match": {"insuredName": lucia, "policy_subtype": ["Basic Life", "Basic Employee Life"], "employerName": emp_l},
                 "carrier": "Hartford", "naturalDeathBenefit": {"exact": 88000}, "premiumPaidBy": "Employer"},
                {"_match": {"insuredName": lucia, "policy_subtype": ["Optional", "Supplemental"], "employerName": emp_l},
                 "naturalDeathBenefit": {"exact": 176000}, "monthlyPremium": {"min": 17.5, "max": 19},
                 "premiumPaidBy": "Employee"},
                {"_match": {"insuredName": lucia, "policy_subtype": "Basic AD&D", "employerName": emp_l},
                 "type": "AD&D", "accidentalDeathBenefit": {"exact": 88000}, "isAccidentalOnly": True},
                {"_match": {"policyNumber": "6650918"},
                 "carrier": "Guardian", "type": "Whole Life", "insuredName": diego,
                 "payerName": rafael, "naturalDeathBenefit": {"exact": 50000},
                 "monthlyPremium": {"min": 30, "max": 33}},
                {"_match": {"policyNumber": "S774210"},
                 "carrier": ["MassMutual", "Massachusetts Mutual"], "type": "Whole Life",
                 "insuredName": sofia, "naturalDeathBenefit": {"exact": 25000},
                 "monthlyPremium": {"min": 18, "max": 20}},
            ],
            "personTotals": {
                rafael: {"count": 3, "lifeTotal": {"exact": 288000}},
                lucia: {"count": 4, "lifeTotal": {"exact": 304000}},
                diego: {"count": {"min": 1, "max": 2}, "lifeTotal": {"min": 50000, "max": 60000}},
                sofia: {"count": {"min": 1, "max": 2}, "lifeTotal": {"min": 25000, "max": 35000}},
                mateo: {"count": {"min": 0, "max": 1}, "lifeTotal": {"min": 0, "max": 10000}},
            },
        },
    }


def main():
    os.makedirs(ASSETS, exist_ok=True)
    build_pdf(os.path.join(ASSETS, "banner_bill_18B204577.pdf"), banner_bill())
    build_pdf(os.path.join(ASSETS, "ironwood_benefits.pdf"), ironwood_benefits())
    build_pdf(os.path.join(ASSETS, "ironwood_paystub.pdf"), ironwood_paystub())

    calloway_ctx = "\n\nHOUSEHOLD PROFILE:\n- David R. Calloway (self)\n- Maria E. Calloway (spouse)"
    s1 = {
        "description": "Three inputs, one real policy (18-B204577): decl page + quarterly bill + typed description must merge to a single policy carrying the union of facts.",
        "peopleContext": calloway_ctx,
        "inputs": [
            {"file": "corpus/synthetic/banner_term_decl.pdf", "endpoint": "parse-policy"},
            {"file": "corpus/portfolio/assets/banner_bill_18B204577.pdf", "endpoint": "parse-policy"},
            {"text": ("I also want to mention my Banner Life term policy, number 18-B204577 - "
                      "it's a 20 year term for $500,000 that I started in March 2021."),
             "endpoint": "parse-policy",
             "peopleContext": calloway_ctx + DESCRIPTION_GUIDANCE},
        ],
        "expected": {
            "policyCount": 1,
            "policies": [{
                "_match": {"insuredName": "David Calloway"},
                "carrier": "Banner",
                "type": "Term",
                "policyNumber": "18-B204577",
                "naturalDeathBenefit": {"exact": 500000},
                "monthlyPremium": {"min": 42, "max": 45},
                "issueDate": "2021-03-15",
                "expirationDate": "2041-03-15",
            }],
            "personTotals": {"David Calloway": {"count": 1, "lifeTotal": {"exact": 500000}}},
            "uniquePersonalNumbers": True,
        },
    }

    stub_ctx = ("\n\nThis paystub belongs to Tessa Whitfield, employed by Ironwood Energy Services, "
                "annual BASE salary $78,000, age 40. Use these facts directly — do not re-derive them.")
    s2 = {
        "description": "Benefits confirmation + matching paystub for the same person: portfolio must hold 3 policies (not 5) with the PRINTED amounts beating the paystub estimates.",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: Tessa Whitfield.",
        "inputs": [
            {"file": "corpus/portfolio/assets/ironwood_benefits.pdf", "endpoint": "parse-policy"},
            {"file": "corpus/portfolio/assets/ironwood_paystub.pdf", "endpoint": "parse-paystub",
             "peopleContext": stub_ctx},
        ],
        "expected": {
            "policyCount": 3,
            "policies": [
                {"_match": {"insuredName": "Tessa Whitfield", "policy_subtype": "Basic Life"},
                 "carrier": "Unum", "naturalDeathBenefit": {"exact": 78000},
                 "premiumPaidBy": "Employer", "isAccidentalOnly": False},
                {"_match": {"insuredName": "Tessa Whitfield", "policy_subtype": "Supplemental"},
                 "naturalDeathBenefit": {"exact": 156000}, "monthlyPremium": {"min": 12.3, "max": 13.5},
                 "premiumPaidBy": "Employee", "isAccidentalOnly": False},
                {"_match": {"isAccidentalOnly": True},
                 "accidentalDeathBenefit": {"exact": 78000}, "premiumPaidBy": "Employer"},
            ],
            "personTotals": {"Tessa Whitfield": {"count": 3, "lifeTotal": {"exact": 234000}}},
        },
    }

    scenarios = [("same_policy_three_ways", s1), ("employer_dedupe", s2),
                 ("single_complex", build_single_complex()),
                 ("big_family", build_big_family())]
    for name, sc in scenarios:
        with open(os.path.join(PORTFOLIO_DIR, name + ".scenario.json"), "w") as f:
            json.dump(sc, f, indent=2)
            f.write("\n")
    print("%d synthetic scenarios + assets in %s" % (len(scenarios), PORTFOLIO_DIR))


if __name__ == "__main__":
    main()

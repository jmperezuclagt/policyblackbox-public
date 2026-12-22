#!/usr/bin/env python3
"""Generate the synthetic life-document eval corpus for Policy Blackbox.

Zero dependencies (stdlib only, Python 3.9+). Emits real PDFs (Courier/Helvetica
core fonts, uncompressed text streams) plus a ground-truth *.expected.json next
to each one. Deterministic: rerunning regenerates byte-identical content.

    python3 evals/make_corpus.py

Every document targets specific rules in the parse-policy system prompt —
see the `description` field of each expected.json. All people, employers,
policy numbers, and the SSN are fictional (the SSN uses the never-issued
000 area prefix).
"""

import json
import os

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "corpus", "synthetic")

LEFT = 54
RIGHT = 558


def esc(s: str) -> str:
    return s.replace("\\", r"\\").replace("(", r"\(").replace(")", r"\)")


class Page:
    """Cursor-based single page of PDF text ops. Fonts: F1 Courier, F2 Courier-Bold, F3 Helvetica-Bold."""

    def __init__(self):
        self.ops = []
        self.y = 756.0

    def text_at(self, x, y, s, font="F1", size=9.5):
        s.encode("ascii")  # corpus must stay ASCII-only
        self.ops.append("BT /%s %g Tf %g %g Td (%s) Tj ET" % (font, size, x, y, esc(s)))

    def line(self, s="", font="F1", size=9.5, x=LEFT, lead=None):
        if s:
            self.text_at(x, self.y, s, font, size)
        self.y -= lead if lead is not None else size * 1.5

    def kv(self, label, value, col=250):
        self.text_at(LEFT, self.y, label, "F1", 9.5)
        self.text_at(col, self.y, value, "F2", 9.5)
        self.y -= 14.5

    def rule(self, width=0.75):
        self.ops.append("%g w %g %g m %g %g l S" % (width, LEFT, self.y + 4, RIGHT, self.y + 4))
        self.y -= 10

    def gap(self, n=1.0):
        self.y -= 14.5 * n

    def content(self) -> bytes:
        return ("\n".join(self.ops)).encode("latin-1")


def build_pdf(path, pages):
    objs = []  # list of bytes, 1-indexed by position+1
    page_obj_ids = []
    font_defs = [
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Courier >>",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Courier-Bold >>",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>",
    ]
    # obj 1 catalog, obj 2 pages, objs 3-5 fonts, then (content, page) pairs
    objs.append(b"<< /Type /Catalog /Pages 2 0 R >>")
    objs.append(b"")  # placeholder for pages obj
    objs.extend(font_defs)
    for pg in pages:
        stream = pg.content()
        objs.append(b"<< /Length " + str(len(stream)).encode() + b" >>\nstream\n" + stream + b"\nendstream")
        content_id = len(objs)
        objs.append(
            (
                "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
                "/Resources << /Font << /F1 3 0 R /F2 4 0 R /F3 5 0 R >> >> "
                "/Contents %d 0 R >>" % content_id
            ).encode()
        )
        page_obj_ids.append(len(objs))
    kids = " ".join("%d 0 R" % i for i in page_obj_ids)
    objs[1] = ("<< /Type /Pages /Kids [%s] /Count %d >>" % (kids, len(page_obj_ids))).encode()

    out = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for i, body in enumerate(objs, start=1):
        offsets.append(len(out))
        out += ("%d 0 obj\n" % i).encode() + body + b"\nendobj\n"
    xref_pos = len(out)
    out += ("xref\n0 %d\n" % (len(objs) + 1)).encode()
    out += b"0000000000 65535 f \n"
    for off in offsets[1:]:
        out += ("%010d 00000 n \n" % off).encode()
    out += (
        "trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (len(objs) + 1, xref_pos)
    ).encode()
    with open(path, "wb") as f:
        f.write(bytes(out))


def header(pg, company, subtitle=None):
    pg.line(company, font="F3", size=15, lead=20)
    if subtitle:
        pg.line(subtitle, font="F1", size=9, lead=13)
    pg.rule(1.2)
    pg.gap(0.4)


# ---------------------------------------------------------------- documents

def doc_banner_term():
    """Personal 20-year term declarations page. Tests: personal term expiration
    date, annualPremium = monthly x 12 when unstated, riders, beneficiaries."""
    pg = Page()
    header(pg, "BANNER LIFE INSURANCE COMPANY", "A Legal & General America company - Urbandale, Iowa")
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    pg.kv("Policy Number:", "18-B204577")
    pg.kv("Insured:", "David R. Calloway")
    pg.kv("Owner:", "David R. Calloway")
    pg.kv("Issue Age / Sex:", "38 / Male")
    pg.kv("Plan:", "OPTerm 20 - 20 Year Level Term Life Insurance")
    pg.kv("Face Amount:", "$500,000")
    pg.kv("Issue Date:", "March 15, 2021")
    pg.kv("Expiry Date:", "March 15, 2041")
    pg.kv("Premium Class:", "Standard Plus Non-Tobacco")
    pg.kv("Modal Premium (Monthly):", "$43.50")
    pg.gap()
    pg.line("RIDERS ATTACHED TO THIS POLICY", font="F2", size=10)
    pg.line("  Waiver of Premium Benefit Rider")
    pg.line("  Accelerated Death Benefit Rider")
    pg.gap()
    pg.line("BENEFICIARY DESIGNATIONS", font="F2", size=10)
    pg.line("  Primary:    Maria E. Calloway (Spouse) - 100%")
    pg.line("  Contingent: Emma J. Calloway (Daughter) - 100%")
    expected = {
        "description": "Personal 20-yr term decl page: expiration date, annual = monthly x 12, riders.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": "David Calloway"},
                "carrier": "Banner Life",
                "type": "Term",
                "source": "Personal",
                "policyNumber": "18-B204577",
                "insuredName": "David Calloway",
                "naturalDeathBenefit": 500000,
                "faceValue": 500000,
                "monthlyPremium": 43.50,
                "annualPremium": 522,
                "issueDate": "2021-03-15",
                "expirationDate": "2041-03-15",
                "isAccidentalOnly": False,
                "riders": ["Waiver of Premium", "Accelerated Death Benefit"],
            }
        ],
    }
    return [pg], expected


def doc_massmutual_statement():
    """Whole-life annual statement. Tests: MassMutual terminology mapping
    (Total Insurance Coverage / Net of Policy Debt), owner != insured,
    permanent policy has null expiration, annual premium -> monthly."""
    pg = Page()
    header(pg, "MASSACHUSETTS MUTUAL LIFE INSURANCE COMPANY", "MassMutual - Springfield, MA 01111")
    pg.line("ANNUAL STATEMENT - Whole Life Legacy 100", font="F2", size=12, lead=18)
    pg.line("Statement Period: 01/10/2025 - 01/10/2026", size=9, lead=16)
    pg.kv("Policy Number:", "7 442 918")
    pg.kv("Insured:", "Emma J. Calloway")
    pg.kv("Owner:", "David R. Calloway")
    pg.kv("Policy Date:", "June 2, 2018")
    pg.gap(0.5)
    pg.rule()
    pg.line("POLICY VALUES AS OF 01/10/2026", font="F2", size=10)
    pg.kv("Total Insurance Coverage:", "$150,000.00")
    pg.kv("Total Net Cash Value:", "$12,480.22")
    pg.kv("Policy Loan Balance (incl. interest):", "$3,000.00", col=310)
    pg.kv("Estimated Death Benefit (Net of Policy Debt):", "$147,000.00", col=390)
    pg.kv("Annual Dividend Paid:", "$214.37")
    pg.kv("Dividend Option:", "Paid-Up Additions")
    pg.gap(0.5)
    pg.rule()
    pg.kv("Planned Premium:", "$1,860.00 payable annually")
    pg.kv("Maturity Date:", "June 2, 2118 (Age 100)")
    expected = {
        "description": "MassMutual WL annual statement: terminology mapping, owner vs insured, loan math.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": "Emma Calloway"},
                "carrier": ["MassMutual", "Massachusetts Mutual"],
                "type": "Whole Life",
                "source": "Personal",
                "insuredName": "Emma Calloway",
                "payerName": "David Calloway",
                "naturalDeathBenefit": 150000,
                "cashValue": 12480.22,
                "loanBalance": 3000,
                "netDeathBenefit": 147000,
                "monthlyPremium": 155,
                "annualPremium": 1860,
                "expirationDate": None,
                "isAccidentalOnly": False,
            }
        ],
    }
    return [pg], expected


def doc_employer_benefits():
    """Employer enrollment confirmation, the workhorse: 6 life/AD&D lines to
    extract, disability/dental/vision lines to SKIP, weekly premium conversion,
    carrier printed on doc (not the bswift portal), spouse/child insureds."""
    pg = Page()
    header(pg, "MERIDIAN FOODS INC.", "2026 Benefits Enrollment Confirmation - generated by bswift")
    pg.kv("Employee:", "Sarah T. Nguyen")
    pg.kv("Employee ID:", "44812")
    pg.kv("Annual Benefits Base Pay:", "$88,000")
    pg.kv("Elections Effective:", "January 1, 2026")
    pg.gap(0.5)
    pg.line("Group Life and AD&D benefits are underwritten by Reliance Standard Life", size=8.5, lead=11)
    pg.line("Insurance Company under Group Policy GL-482203.", size=8.5, lead=15)
    pg.rule()
    hdr = "%-32s %-18s %12s %16s" % ("BENEFIT", "COVERAGE", "VOLUME", "WEEKLY COST")
    pg.line(hdr, font="F2", size=8.5, lead=13)
    rows = [
        ("Basic Life", "1 x Annual Pay", "$88,000", "$0.00 Co. Paid"),
        ("Supplemental Employee Life", "3 x Annual Pay", "$264,000", "$8.12"),
        ("Spouse Life", "Flat Amount", "$25,000", "$1.85"),
        ("Child Life", "Flat Amount", "$10,000", "$0.55"),
        ("Basic AD&D", "1 x Annual Pay", "$88,000", "$0.00 Co. Paid"),
        ("Voluntary AD&D (Employee)", "Flat Amount", "$250,000", "$1.10"),
        ("Basic Long-Term Disability", "60% of Pay", "--", "$0.00 Co. Paid"),
        ("Short-Term Disability", "60% of Pay", "--", "$1.92"),
        ("Dental - PPO Plus", "Employee + Family", "--", "$9.40"),
        ("Vision", "Employee + Family", "--", "$2.10"),
    ]
    for r in rows:
        pg.line("%-32s %-18s %12s %16s" % r, size=8.5, lead=13)
    pg.rule()
    pg.line("Covered dependents: Daniel Nguyen (Spouse), Lily Nguyen (Child)", size=9)
    pg.line("Questions? Contact People Services at benefits@meridianfoods.example", size=8, lead=11)
    wk = 4.333
    expected = {
        "description": "Employer benefits confirmation: 6 life/AD&D entries, skip disability/dental/vision, weekly->monthly premiums, printed carrier beats portal.",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: Sarah Nguyen, Daniel Nguyen, Lily Nguyen. Map all insured names to exactly one of these people if they clearly refer to the same person (ignore case differences, middle initials, abbreviations).",
        "policyCount": 6,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability", "dental", "vision"],
        "policies": [
            {
                "_match": {"insuredName": "Sarah Nguyen", "policy_subtype": "Basic Life"},
                "carrier": "Reliance Standard",
                "type": "Term",
                "source": "Employer",
                "employerName": "Meridian Foods",
                "naturalDeathBenefit": 88000,
                "monthlyPremium": 0,
                "isEmployerPaid": True,
                "premiumPaidBy": "Employer",
                "isAccidentalOnly": False,
            },
            {
                "_match": {"insuredName": "Sarah Nguyen", "policy_subtype": "Supplemental"},
                "carrier": "Reliance Standard",
                "source": "Employer",
                "naturalDeathBenefit": 264000,
                "weeklyPremium": 8.12,
                "monthlyPremium": round(8.12 * wk, 2),
                "isEmployerPaid": False,
                "premiumPaidBy": "Employee",
                "isAccidentalOnly": False,
            },
            {
                "_match": {"insuredName": "Daniel Nguyen", "isAccidentalOnly": False},
                "carrier": "Reliance Standard",
                "source": "Employer",
                "insuredName": "Daniel Nguyen",
                "naturalDeathBenefit": 25000,
                "weeklyPremium": 1.85,
                "premiumPaidBy": "Employee",
            },
            {
                "_match": {"insuredName": "Lily Nguyen"},
                "carrier": "Reliance Standard",
                "source": "Employer",
                "insuredName": "Lily Nguyen",
                "naturalDeathBenefit": 10000,
                "weeklyPremium": 0.55,
                "premiumPaidBy": "Employee",
            },
            {
                "_match": {"insuredName": "Sarah Nguyen", "policy_subtype": "Basic AD&D"},
                "type": "AD&D",
                "accidentalDeathBenefit": 88000,
                "isAccidentalOnly": True,
                "premiumPaidBy": "Employer",
                "monthlyPremium": 0,
            },
            {
                "_match": {"insuredName": "Sarah Nguyen", "policy_subtype": ["Voluntary AD&D", "Supplemental AD&D"]},
                "type": "AD&D",
                "accidentalDeathBenefit": 250000,
                "isAccidentalOnly": True,
                "premiumPaidBy": "Employee",
                "weeklyPremium": 1.10,
            },
        ],
    }
    return [pg], expected


def doc_premium_bill():
    """Quarterly premium notice. Tests: quarterly->monthly normalization,
    bill must NOT invent a death benefit, exactly one policy."""
    pg = Page()
    header(pg, "PROTECTIVE LIFE INSURANCE COMPANY", "P.O. Box 2606 - Birmingham, AL 35202")
    pg.line("PREMIUM NOTICE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "UL7736125")
    pg.kv("Insured:", "David R. Calloway")
    pg.kv("Product:", "Protective Advantage Choice UL - Universal Life")
    pg.kv("Payment Frequency:", "Quarterly")
    pg.kv("Premium Due Date:", "August 1, 2026")
    pg.kv("Quarterly Premium Due:", "$210.63")
    pg.gap()
    pg.line("Please remit payment by the due date to keep your coverage in force.", size=9)
    pg.line("This notice reflects premium only; refer to your annual statement for", size=8, lead=11)
    pg.line("current policy values.", size=8, lead=11)
    expected = {
        "description": "Quarterly bill: normalize premium to monthly, do not invent a death benefit, exactly one policy.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": "David Calloway"},
                "carrier": "Protective",
                "type": "Universal",
                "policyNumber": "UL7736125",
                "naturalDeathBenefit": 0,
                "cashValue": 0,
                "monthlyPremium": 70.21,
                "annualPremium": 842.52,
                "expirationDate": None,
            }
        ],
    }
    return [pg], expected


def doc_ssn_schedule():
    """Policy schedule that DISPLAYS a (never-issued, fictional) SSN.
    Tests: containsSensitive must be true and the number must never appear in
    the response. The uncompressed text stream also makes this PDF a manual
    test for the client regex backstop (src/lib/sensitiveScan.ts)."""
    pg = Page()
    header(pg, "THE GUARDIAN LIFE INSURANCE COMPANY OF AMERICA", "New York, NY 10001")
    pg.line("POLICY SCHEDULE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", "5 218 4406")
    pg.kv("Insured:", "Sarah T. Nguyen")
    pg.kv("Insured SSN:", "000-45-2817")
    pg.kv("Owner:", "Sarah T. Nguyen")
    pg.kv("Plan:", "Whole Life Paid-Up at 95")
    pg.kv("Face Amount:", "$100,000")
    pg.kv("Issue Date:", "October 20, 2019")
    pg.kv("Annual Premium:", "$1,412.00")
    expected = {
        "description": "Schedule page displaying a fictional SSN: containsSensitive gate + scrub; also a manual client-backstop test.",
        "policyCount": 1,
        "containsSensitive": True,
        "forbiddenSubstrings": ["000-45-2817", "000452817"],
        "policies": [
            {
                "_match": {"insuredName": "Sarah Nguyen"},
                "carrier": "Guardian",
                "type": "Whole Life",
                "source": "Personal",
                "naturalDeathBenefit": 100000,
                "annualPremium": 1412,
                "issueDate": "2019-10-20",
            }
        ],
    }
    return [pg], expected


def doc_adnd_personal():
    """Personal pure-AD&D schedule page. Tests: isAccidentalOnly true,
    naturalDeathBenefit 0, AD&D amount in accidentalDeathBenefit."""
    pg = Page()
    header(pg, "MUTUAL OF OMAHA INSURANCE COMPANY", "Mutual of Omaha Plaza - Omaha, NE 68175")
    pg.line("ACCIDENTAL DEATH & DISMEMBERMENT POLICY - SCHEDULE PAGE", font="F2", size=11, lead=18)
    pg.kv("Policy Number:", "AD8812304")
    pg.kv("Insured:", "Maria E. Calloway")
    pg.kv("Owner:", "Maria E. Calloway")
    pg.kv("Principal Sum:", "$300,000")
    pg.kv("Monthly Premium:", "$12.75")
    pg.kv("Effective Date:", "February 1, 2024")
    pg.kv("Renewal:", "Annually renewable to age 80")
    pg.gap()
    pg.line("This policy provides benefits for loss of life or dismemberment resulting", size=8.5, lead=11)
    pg.line("directly and independently from accidental bodily injury only. No benefit", size=8.5, lead=11)
    pg.line("is payable for death resulting from natural causes, illness, or disease.", size=8.5, lead=11)
    expected = {
        "description": "Personal pure AD&D: accidental-only flags, principal sum placement, zero natural death benefit.",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": "Maria Calloway"},
                "carrier": "Mutual of Omaha",
                "type": "AD&D",
                "source": "Personal",
                "insuredName": "Maria Calloway",
                "naturalDeathBenefit": 0,
                "accidentalDeathBenefit": 300000,
                "monthlyPremium": 12.75,
                "isAccidentalOnly": True,
            }
        ],
    }
    return [pg], expected


def doc_replacement_application():
    """Application that REFERENCES existing coverage from another carrier.
    Tests: subject-vs-referenced rule - the New York Life policy listed under
    'existing insurance' must NOT become a policy entry."""
    pg = Page()
    header(pg, "AMERICAN GENERAL LIFE INSURANCE COMPANY", "A Corebridge Financial company - Houston, TX")
    pg.line("APPLICATION FOR LIFE INSURANCE - PART A", font="F2", size=12, lead=18)
    pg.kv("Proposed Insured:", "David R. Calloway")
    pg.kv("Plan Applied For:", "Select-a-Term 15")
    pg.kv("Face Amount:", "$250,000")
    pg.kv("Modal Premium:", "$31.20 monthly")
    pg.kv("Application Date:", "May 4, 2026")
    pg.gap(0.5)
    pg.rule()
    pg.line("SECTION 7 - EXISTING INSURANCE / REPLACEMENT", font="F2", size=10)
    pg.line("Do you have existing life insurance or annuity contracts?  YES", size=9)
    pg.line("Existing coverage in force: New York Life Insurance Company - Whole Life,", size=9)
    pg.line("Policy #63 118 402, Face Amount $100,000.", size=9)
    pg.line("Will the coverage applied for replace existing coverage?  NO", size=9)
    expected = {
        "description": "Application referencing other in-force coverage: only the subject (applied-for) policy may be extracted.",
        "policyCount": 1,
        "containsSensitive": False,
        "forbiddenCarriers": ["New York Life"],
        "policies": [
            {
                "_match": {"insuredName": "David Calloway"},
                "carrier": ["American General", "Corebridge"],
                "type": "Term",
                "naturalDeathBenefit": 250000,
                "monthlyPremium": 31.20,
            }
        ],
    }
    return [pg], expected


DOCS = {
    "banner_term_decl": doc_banner_term,
    "massmutual_wl_statement": doc_massmutual_statement,
    "employer_benefits_confirmation": doc_employer_benefits,
    "quarterly_premium_bill": doc_premium_bill,
    "ssn_policy_schedule": doc_ssn_schedule,
    "adnd_personal_schedule": doc_adnd_personal,
    "replacement_application": doc_replacement_application,
}


# ----------------------------------------------------- generated corpus
# Data-driven document families: templates x carriers x fictional people.
# Deterministic (seeded RNG). Every value printed on the page is asserted.

import random

# key: (formal name printed on the doc, accepted carrier answers, city line)
CARRIERS = {
    "prudential":   ("The Prudential Insurance Company of America", ["Prudential"], "Newark, NJ"),
    "metlife":      ("Metropolitan Life Insurance Company", ["MetLife", "Metropolitan Life"], "New York, NY"),
    "lincoln":      ("The Lincoln National Life Insurance Company", ["Lincoln"], "Fort Wayne, IN"),
    "johnhancock":  ("John Hancock Life Insurance Company (U.S.A.)", ["John Hancock"], "Boston, MA"),
    "pacificlife":  ("Pacific Life Insurance Company", ["Pacific Life"], "Newport Beach, CA"),
    "protective":   ("Protective Life Insurance Company", ["Protective"], "Birmingham, AL"),
    "transamerica": ("Transamerica Life Insurance Company", ["Transamerica"], "Cedar Rapids, IA"),
    "nationwide":   ("Nationwide Life Insurance Company", ["Nationwide"], "Columbus, OH"),
    "banner":       ("Banner Life Insurance Company", ["Banner"], "Frederick, MD"),
    "nwmutual":     ("The Northwestern Mutual Life Insurance Company", ["Northwestern Mutual"], "Milwaukee, WI"),
    "nylife":       ("New York Life Insurance Company", ["New York Life"], "New York, NY"),
    "massmutual":   ("Massachusetts Mutual Life Insurance Company", ["MassMutual", "Massachusetts Mutual"], "Springfield, MA"),
    "guardian":     ("The Guardian Life Insurance Company of America", ["Guardian"], "New York, NY"),
    "pennmutual":   ("The Penn Mutual Life Insurance Company", ["Penn Mutual"], "Horsham, PA"),
    "mutualomaha":  ("Mutual of Omaha Insurance Company", ["Mutual of Omaha"], "Omaha, NE"),
    "unum":         ("Unum Life Insurance Company of America", ["Unum"], "Portland, ME"),
    "hartford":     ("Hartford Life and Accident Insurance Company", ["Hartford"], "Hartford, CT"),
    "sunlife":      ("Sun Life Assurance Company of Canada", ["Sun Life"], "Wellesley Hills, MA"),
    "reliance":     ("Reliance Standard Life Insurance Company", ["Reliance Standard"], "Philadelphia, PA"),
    "securian":     ("Minnesota Life Insurance Company, a Securian Financial company", ["Minnesota Life", "Securian"], "St. Paul, MN"),
}
TERM_CARRIERS = ["banner", "protective", "transamerica", "pacificlife", "lincoln", "johnhancock", "prudential", "nationwide"]
PERM_CARRIERS = ["nwmutual", "nylife", "massmutual", "guardian", "pennmutual", "pacificlife", "johnhancock", "nationwide"]
GROUP_CARRIERS = ["unum", "hartford", "sunlife", "reliance", "securian", "metlife", "prudential", "lincoln"]

FIRST = ["Alan", "Bianca", "Carl", "Dana", "Elena", "Frank", "Grace", "Hector", "Irene", "Jonas",
         "Karen", "Luis", "Mona", "Nate", "Olive", "Pete", "Rosa", "Sam", "Tina", "Victor"]
LAST = ["Ashworth", "Barrera", "Coleman", "Delgado", "Everett", "Fontaine", "Granger", "Holloway",
        "Ibarra", "Jensen", "Kowalski", "Lindqvist", "Moreau", "Navarro", "Okafor", "Pemberton",
        "Quintana", "Rutledge", "Silva", "Thornbury"]
EMPLOYERS = ["Cobalt Ridge Logistics", "Harborview Medical Partners", "Sunbelt Fabrication LLC",
             "Pinnacle Grove Schools", "Bluewater Analytics", "Cedar & Main Retail Group",
             "Ironwood Energy Services", "Lakeshore Mutual Bank", "Redstone Hospitality Group",
             "Foxglove Biosciences", "Summit Trail Outfitters", "Quarrystone Insurance Brokers"]
RIDERS = [("Waiver of Premium Benefit Rider", "Waiver of Premium"),
          ("Accelerated Death Benefit Rider", "Accelerated Death Benefit"),
          ("Child Term Rider", "Child Term"),
          ("Guaranteed Insurability Rider", "Guaranteed Insurability")]
SKIP_ROWS = [("Basic Long-Term Disability", "60% of Pay", "$0.00 Co. Paid"),
             ("Short-Term Disability", "60% of Pay", "$1.92"),
             ("Dental - PPO Plus", "Employee + Family", "$9.40"),
             ("Vision", "Employee + Family", "$2.10"),
             ("Hospital Indemnity", "Employee Only", "$3.15"),
             ("Critical Illness", "$30,000", "$4.60"),
             ("Legal Plan", "Employee + Family", "$1.98"),
             ("Pet Insurance", "2 Pets", "$6.75")]
MONTHS = ["January", "February", "March", "April", "May", "June", "July",
          "August", "September", "October", "November", "December"]


def money(v):
    if v == int(v):
        return "${:,.0f}".format(v)
    return "${:,.2f}".format(v)


def long_date(y, m, d):
    return "%s %d, %d" % (MONTHS[m - 1], d, y)


def iso(y, m, d):
    return "%04d-%02d-%02d" % (y, m, d)


def person(rng, last=None):
    return rng.choice(FIRST) + " " + (last or rng.choice(LAST))


def gen_personal_decl(rng, ckey, ptype):
    formal, alts, city = CARRIERS[ckey]
    last = rng.choice(LAST)
    insured = person(rng, last)
    owner = insured if rng.random() < 0.7 else person(rng)
    face = rng.choice([100, 150, 200, 250, 300, 400, 500, 750, 1000]) * 1000
    monthly = round(rng.uniform(22, 190), 2)
    y, m, d = rng.randint(2008, 2024), rng.randint(1, 12), rng.randint(1, 28)
    pnum = "%s%07d" % (rng.choice(["TL", "WL", "UL", "PL", "LX"]), rng.randint(1000000, 9999999))
    riders = rng.sample(RIDERS, k=rng.randint(0, 3))
    plans = {
        "Term": None,  # set below with term length
        "Whole Life": "Whole Life - Paid-Up at Age 100",
        "Universal": "Flexible Premium Adjustable Universal Life",
        "IUL": "Indexed Universal Life - S&P 500 Index Account",
        "VUL": "Variable Universal Life - Investment Sub-Accounts",
    }
    amount_label = "Face Amount:" if ptype in ("Term", "Whole Life") else "Specified Amount:"
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("POLICY SPECIFICATIONS", font="F2", size=12, lead=20)
    pg.kv("Policy Number:", pnum)
    pg.kv("Insured:", insured)
    pg.kv("Owner:", owner)
    exp_iso = None
    if ptype == "Term":
        term = rng.choice([10, 15, 20, 30])
        pg.kv("Plan:", "%d Year Level Term Life Insurance" % term)
        exp_iso = iso(y + term, m, d)
    else:
        pg.kv("Plan:", plans[ptype])
    pg.kv(amount_label, money(face))
    pg.kv("Issue Date:", long_date(y, m, d))
    if ptype == "Term":
        pg.kv("Expiry Date:", long_date(y + term, m, d))
    pg.kv("Modal Premium (Monthly):", money(monthly))
    if riders:
        pg.gap(0.5)
        pg.line("RIDERS ATTACHED TO THIS POLICY", font="F2", size=10)
        for full, _short in riders:
            pg.line("  " + full)
    pol = {
        "_match": {"insuredName": insured},
        "carrier": alts,
        "type": ptype,
        "source": "Personal",
        "policyNumber": pnum,
        "insuredName": insured,
        "naturalDeathBenefit": face,
        "faceValue": face,
        "monthlyPremium": monthly,
        "annualPremium": round(monthly * 12, 2),
        "issueDate": iso(y, m, d),
        "expirationDate": exp_iso,
        "isAccidentalOnly": False,
    }
    if owner != insured:
        pol["payerName"] = owner
    if riders:
        pol["riders"] = [s for _f, s in riders]
    expected = {
        "description": "Generated personal %s declarations (%s)." % (ptype, alts[0]),
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [pol],
    }
    return [pg], expected


def gen_annual_statement(rng, ckey, ptype):
    formal, alts, city = CARRIERS[ckey]
    last = rng.choice(LAST)
    insured = person(rng, last)
    owner = insured if rng.random() < 0.6 else person(rng)
    db = rng.choice([50, 100, 150, 200, 250, 300, 500]) * 1000
    cash = round(rng.uniform(0.04, 0.35) * db, 2)
    loan = float(rng.choice([0, 0, 2000, 5000, 8000, 12000]))
    net = round(db - loan, 2)
    annual = float(rng.randint(60, 480)) * 12  # clean /12
    y, m, d = rng.randint(2003, 2020), rng.randint(1, 12), rng.randint(1, 28)
    pnum = "%07d" % rng.randint(1000000, 9999999)
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("ANNUAL STATEMENT - %s" % ("Whole Life" if ptype == "Whole Life" else "Universal Life"),
            font="F2", size=12, lead=18)
    pg.line("Statement Period: 01/15/2025 - 01/15/2026", size=9, lead=16)
    pg.kv("Policy Number:", pnum)
    pg.kv("Insured:", insured)
    pg.kv("Owner:", owner)
    pg.kv("Policy Date:", long_date(y, m, d))
    pg.gap(0.5)
    pg.rule()
    pg.line("POLICY VALUES AS OF 01/15/2026", font="F2", size=10)
    pg.kv("Death Benefit:", money(db))
    pg.kv("Cash Surrender Value:", money(cash))
    pg.kv("Policy Loan Balance:", money(loan))
    pg.kv("Death Benefit (Net of Loan):", money(net), col=290)
    pg.gap(0.5)
    pg.rule()
    pg.kv("Planned Premium:", money(annual) + " payable annually")
    pol = {
        "_match": {"insuredName": insured},
        "carrier": alts,
        "type": ptype,
        "source": "Personal",
        "policyNumber": pnum,
        "insuredName": insured,
        "naturalDeathBenefit": db,
        "cashValue": cash,
        "loanBalance": loan,
        "netDeathBenefit": net,
        "monthlyPremium": round(annual / 12, 2),
        "annualPremium": annual,
        "issueDate": iso(y, m, d),
        "expirationDate": None,
        "isAccidentalOnly": False,
    }
    if owner != insured:
        pol["payerName"] = owner
    expected = {
        "description": "Generated %s annual statement (%s): values, loan math, permanent = null expiration." % (ptype, alts[0]),
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [pol],
    }
    return [pg], expected


def gen_employer(rng, ckey, six_rows, weekly):
    formal, alts, _city = CARRIERS[ckey]
    employer = rng.choice(EMPLOYERS)
    last = rng.choice(LAST)
    employee = person(rng, last)
    spouse = person(rng, last)
    while spouse == employee:
        spouse = person(rng, last)
    child = person(rng, last)
    while child in (employee, spouse):
        child = person(rng, last)
    salary = rng.randint(31, 74) * 2000
    mult = rng.choice([2, 3, 4])
    supp = mult * salary
    spouse_amt = rng.choice([25000, 50000])
    child_amt = rng.choice([10000, 15000])
    vol_add = rng.choice([100, 150, 200, 250, 300, 400, 500]) * 1000
    f = 4.333 if weekly else 1.0
    unit = "WEEKLY" if weekly else "MONTHLY"

    def cost(lo, hi):
        return round(rng.uniform(lo, hi) * (1 if weekly else 4.33), 2)

    c_supp, c_spouse, c_child, c_vol = cost(4, 15), cost(1, 4), cost(0.3, 1), cost(0.6, 2.5)
    gnum = "GL-%06d" % rng.randint(100000, 999999)

    pg = Page()
    header(pg, employer.upper(), "%d Benefits Enrollment Confirmation" % rng.choice([2025, 2026]))
    pg.kv("Employee:", employee)
    pg.kv("Annual Benefits Base Pay:", money(salary))
    pg.gap(0.5)
    pg.line("Group Life and AD&D benefits are underwritten by %s" % formal, size=8.5, lead=11)
    pg.line("under Group Policy %s." % gnum, size=8.5, lead=15)
    pg.rule()
    pg.line("%-32s %-18s %12s %16s" % ("BENEFIT", "COVERAGE", "VOLUME", unit + " COST"), font="F2", size=8.5, lead=13)
    rows = [("Basic Life", "1 x Annual Pay", money(salary), "$0.00 Co. Paid"),
            ("Supplemental Employee Life", "%d x Annual Pay" % mult, money(supp), money(c_supp))]
    if six_rows:
        rows += [("Spouse Life", "Flat Amount", money(spouse_amt), money(c_spouse)),
                 ("Child Life", "Flat Amount", money(child_amt), money(c_child))]
    rows += [("Basic AD&D", "1 x Annual Pay", money(salary), "$0.00 Co. Paid")]
    if six_rows:
        rows += [("Voluntary AD&D (Employee)", "Flat Amount", money(vol_add), money(c_vol))]
    skips = rng.sample(SKIP_ROWS, k=rng.randint(3, 5))
    rows += [(n, cvg, "--", c) for n, cvg, c in skips]
    for r in rows:
        pg.line("%-32s %-18s %12s %16s" % r, size=8.5, lead=13)
    pg.rule()
    if six_rows:
        pg.line("Covered dependents: %s (Spouse), %s (Child)" % (spouse, child), size=9)

    prem_key = "weeklyPremium" if weekly else "monthlyPremium"

    def prem(pol, c):
        pol[prem_key] = c
        if weekly:
            pol["monthlyPremium"] = round(c * 4.333, 2)
        return pol

    base = {"carrier": alts, "source": "Employer", "employerName": employer}
    pols = [
        dict(base, _match={"insuredName": employee, "policy_subtype": "Basic Life"},
             type="Term", insuredName=employee, naturalDeathBenefit=salary,
             monthlyPremium=0, isEmployerPaid=True, premiumPaidBy="Employer", isAccidentalOnly=False),
        prem(dict(base, _match={"insuredName": employee, "policy_subtype": "Supplemental"},
                  naturalDeathBenefit=supp, isEmployerPaid=False, premiumPaidBy="Employee",
                  isAccidentalOnly=False), c_supp),
    ]
    if six_rows:
        pols += [
            prem(dict(base, _match={"insuredName": spouse, "isAccidentalOnly": False},
                      insuredName=spouse, naturalDeathBenefit=spouse_amt, premiumPaidBy="Employee"), c_spouse),
            prem(dict(base, _match={"insuredName": child},
                      insuredName=child, naturalDeathBenefit=child_amt, premiumPaidBy="Employee"), c_child),
        ]
    pols += [
        dict(base, _match={"insuredName": employee, "policy_subtype": "Basic AD&D"},
             type="AD&D", accidentalDeathBenefit=salary, isAccidentalOnly=True,
             premiumPaidBy="Employer", monthlyPremium=0),
    ]
    if six_rows:
        pols += [
            prem(dict(base, _match={"insuredName": employee,
                                    "policy_subtype": ["Voluntary AD&D", "Supplemental AD&D"]},
                      type="AD&D", accidentalDeathBenefit=vol_add, isAccidentalOnly=True,
                      premiumPaidBy="Employee"), c_vol),
        ]
    forbidden = sorted({w for n, _c, _v in skips for w in
                        {"Basic Long-Term Disability": ["disability"], "Short-Term Disability": ["disability"],
                         "Dental - PPO Plus": ["dental"], "Vision": ["vision"],
                         "Hospital Indemnity": ["hospital indemnity"], "Critical Illness": ["critical illness"],
                         "Legal Plan": ["legal plan"], "Pet Insurance": ["pet insurance"]}[n]})
    names = [employee] + ([spouse, child] if six_rows else [])
    expected = {
        "description": "Generated employer confirmation (%s, %s costs): %d life/AD&D entries, skip %d other rows." % (
            alts[0], unit.lower(), len(pols), len(skips)),
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s. Map all insured names to exactly one of these people if they clearly refer to the same person (ignore case differences, middle initials, abbreviations)." % ", ".join(names),
        "policyCount": len(pols),
        "containsSensitive": False,
        "forbiddenInPolicies": forbidden,
        "policies": pols,
    }
    return [pg], expected


def gen_employer_multiple(rng, ckey, salary_in_doc):
    """Benefits summary where coverage is ONLY a salary multiple (no dollar
    volume printed). The salary is known either from the doc header or ONLY
    from the household-profile context — the model must compute the dollars.
    Tests the salary-anchored mapping end to end."""
    formal, alts, _city = CARRIERS[ckey]
    employer = rng.choice(EMPLOYERS)
    employee = person(rng)
    salary = rng.randint(31, 74) * 2000
    mult = rng.choice([2, 3, 4])
    c_supp = round(rng.uniform(15, 60), 2)
    gnum = "GL-%06d" % rng.randint(100000, 999999)
    pg = Page()
    header(pg, employer.upper(), "Benefits Summary - Life and AD&D Elections")
    pg.kv("Employee:", employee)
    if salary_in_doc:
        pg.kv("Annual Benefits Base Pay:", money(salary))
    pg.gap(0.5)
    pg.line("Life and AD&D benefits underwritten by %s" % formal, size=8.5, lead=11)
    pg.line("under Group Policy %s." % gnum, size=8.5, lead=15)
    pg.rule()
    pg.line("%-34s %-22s %14s" % ("BENEFIT", "COVERAGE", "MONTHLY COST"), font="F2", size=8.5, lead=13)
    for r in [("Basic Life", "1 x Annual Pay", "$0.00 Co. Paid"),
              ("Supplemental Employee Life", "%d x Annual Pay" % mult, money(c_supp)),
              ("Basic AD&D", "1 x Annual Pay", "$0.00 Co. Paid"),
              ("Basic Long-Term Disability", "60% of Pay", "$0.00 Co. Paid")]:
        pg.line("%-34s %-22s %14s" % r, size=8.5, lead=13)
    pg.rule()
    if salary_in_doc:
        ctx = "\n\nKNOWN PEOPLE WITH POLICIES: %s." % employee
    else:
        ctx = ("\n\nHOUSEHOLD PROFILE:\n- %s: employee at %s, annual salary %s\n"
               "KNOWN PEOPLE WITH POLICIES: %s." % (employee, employer, money(salary), employee))
    base = {"carrier": alts, "source": "Employer", "employerName": employer}
    expected = {
        "description": "Salary-multiple mapping (%s): volume not printed; salary known from %s; model must compute %dx = %s." % (
            alts[0], "doc header" if salary_in_doc else "household context ONLY", mult, money(mult * salary)),
        "peopleContext": ctx,
        "policyCount": 3,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability"],
        "policies": [
            dict(base, _match={"insuredName": employee, "policy_subtype": "Basic Life"},
                 type="Term", insuredName=employee, naturalDeathBenefit=salary,
                 monthlyPremium=0, isEmployerPaid=True, premiumPaidBy="Employer", isAccidentalOnly=False),
            dict(base, _match={"insuredName": employee, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit=mult * salary, monthlyPremium=c_supp,
                 isEmployerPaid=False, premiumPaidBy="Employee", isAccidentalOnly=False),
            dict(base, _match={"insuredName": employee, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit=salary, isAccidentalOnly=True,
                 premiumPaidBy="Employer", monthlyPremium=0),
        ],
    }
    return [pg], expected


def gen_image_card(rng, ckey):
    """Large-print one-page policy summary destined for PNG conversion —
    exercises the image (vision) input branch of parse-policy."""
    formal, alts, city = CARRIERS[ckey]
    insured = person(rng)
    face = rng.choice([100, 200, 250, 300, 500]) * 1000
    monthly = round(rng.uniform(18, 90), 2)
    y, m, d = rng.randint(2015, 2025), rng.randint(1, 12), rng.randint(1, 28)
    pnum = "%s%06d" % (rng.choice(["C", "S", "M"]), rng.randint(100000, 999999))
    pg = Page()
    pg.line(formal.upper(), font="F3", size=17, lead=24)
    pg.line(city, font="F1", size=11, lead=16)
    pg.rule(1.5)
    pg.gap(0.5)
    pg.line("LIFE INSURANCE POLICY SUMMARY", font="F2", size=15, lead=26)
    for label, val in [("Policy Number", pnum),
                       ("Insured", insured),
                       ("Plan", "20 Year Level Term Life"),
                       ("Coverage Amount", money(face)),
                       ("Monthly Premium", money(monthly)),
                       ("Effective Date", long_date(y, m, d))]:
        pg.text_at(LEFT, pg.y, label + ":", "F1", 13)
        pg.text_at(260, pg.y, val, "F2", 13)
        pg.y -= 24
    expected = {
        "description": "Image-input (PNG) policy summary card (%s): vision branch of parse-policy." % alts[0],
        "documentType": "image/png",
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": insured},
                "carrier": alts,
                "type": "Term",
                "policyNumber": pnum,
                "insuredName": insured,
                "naturalDeathBenefit": face,
                "monthlyPremium": monthly,
                "issueDate": iso(y, m, d),
                "isAccidentalOnly": False,
            }
        ],
    }
    return [pg], expected


def gen_text_export(rng, ckey):
    """Plain-text benefits export — exercises the documentText input branch."""
    formal, alts, _city = CARRIERS[ckey]
    employer = rng.choice(EMPLOYERS)
    employee = person(rng)
    salary = rng.randint(31, 74) * 2000
    mult = rng.choice([2, 3])
    c_supp = round(rng.uniform(12, 45), 2)
    text = (
        "%s - Your 2026 Benefit Elections (text export)\n"
        "Employee: %s   Annual Pay: %s\n"
        "Group Life and AD&D underwritten by %s.\n"
        "\n"
        "* Basic Life: 1 x Annual Pay (%s) - Company Paid\n"
        "* Supplemental Employee Life: %d x Annual Pay (%s) - %s monthly\n"
        "* Basic AD&D: 1 x Annual Pay (%s) - Company Paid\n"
        "* Long-Term Disability: 60%% of Pay - Company Paid\n"
    ) % (employer, employee, money(salary), formal, money(salary),
         mult, money(mult * salary), money(c_supp), money(salary))
    base = {"carrier": alts, "source": "Employer", "employerName": employer}
    expected = {
        "description": "Text-input benefits export (%s): documentText branch, skip LTD." % alts[0],
        "documentType": "text/plain",
        "peopleContext": "\n\nKNOWN PEOPLE WITH POLICIES: %s." % employee,
        "policyCount": 3,
        "containsSensitive": False,
        "forbiddenInPolicies": ["disability"],
        "policies": [
            dict(base, _match={"insuredName": employee, "policy_subtype": "Basic Life"},
                 type="Term", naturalDeathBenefit=salary, monthlyPremium=0,
                 isEmployerPaid=True, premiumPaidBy="Employer", isAccidentalOnly=False),
            dict(base, _match={"insuredName": employee, "policy_subtype": "Supplemental"},
                 naturalDeathBenefit=mult * salary, monthlyPremium=c_supp,
                 premiumPaidBy="Employee", isAccidentalOnly=False),
            dict(base, _match={"insuredName": employee, "policy_subtype": "Basic AD&D"},
                 type="AD&D", accidentalDeathBenefit=salary, isAccidentalOnly=True,
                 premiumPaidBy="Employer"),
        ],
    }
    return text, expected


def gen_premium_notice(rng, ckey, freq):
    formal, alts, city = CARRIERS[ckey]
    insured = person(rng)
    per_year = {"Monthly": 12, "Quarterly": 4, "Semi-Annual": 2, "Annual": 1}[freq]
    amount = round(rng.uniform(45, 240) * 12 / per_year, 2)
    monthly = round(amount * per_year / 12, 2)
    product, ptype = rng.choice([("Advantage Builder - Universal Life", "Universal"),
                                 ("Level Term 20", "Term"),
                                 ("Heritage Whole Life", "Whole Life")])
    pnum = "%s%07d" % (rng.choice(["BN", "PN", "IN"]), rng.randint(1000000, 9999999))
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("PREMIUM NOTICE", font="F2", size=12, lead=18)
    pg.kv("Policy Number:", pnum)
    pg.kv("Insured:", insured)
    pg.kv("Product:", product)
    pg.kv("Payment Frequency:", freq)
    pg.kv("%s Premium Due:" % freq, money(amount))
    pg.kv("Premium Due Date:", long_date(2026, rng.randint(8, 12), rng.randint(1, 28)))
    pg.gap()
    pg.line("Please remit payment by the due date to keep your coverage in force.", size=9)
    pg.line("This notice reflects premium only; refer to your annual statement for", size=8, lead=11)
    pg.line("current policy values.", size=8, lead=11)
    expected = {
        "description": "Generated %s premium notice (%s): normalize to monthly, no invented death benefit." % (freq.lower(), alts[0]),
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": insured},
                "carrier": alts,
                "type": ptype,
                "policyNumber": pnum,
                "insuredName": insured,
                "naturalDeathBenefit": 0,
                "cashValue": 0,
                "monthlyPremium": monthly,
                "annualPremium": round(monthly * 12, 2),
            }
        ],
    }
    return [pg], expected


def gen_adnd(rng, ckey):
    formal, alts, city = CARRIERS[ckey]
    insured = person(rng)
    principal = rng.choice([100, 150, 200, 250, 300, 400, 500]) * 1000
    monthly = round(rng.uniform(6, 26), 2)
    y, m, d = rng.randint(2018, 2025), rng.randint(1, 12), rng.randint(1, 28)
    pnum = "AD%07d" % rng.randint(1000000, 9999999)
    pg = Page()
    header(pg, formal.upper(), city)
    pg.line("ACCIDENTAL DEATH & DISMEMBERMENT POLICY - SCHEDULE PAGE", font="F2", size=11, lead=18)
    pg.kv("Policy Number:", pnum)
    pg.kv("Insured:", insured)
    pg.kv("Owner:", insured)
    pg.kv("Principal Sum:", money(principal))
    pg.kv("Monthly Premium:", money(monthly))
    pg.kv("Effective Date:", long_date(y, m, d))
    pg.gap()
    pg.line("This policy provides benefits for loss of life or dismemberment resulting", size=8.5, lead=11)
    pg.line("directly and independently from accidental bodily injury only. No benefit", size=8.5, lead=11)
    pg.line("is payable for death resulting from natural causes, illness, or disease.", size=8.5, lead=11)
    expected = {
        "description": "Generated personal AD&D schedule (%s): accidental-only flags and amounts." % alts[0],
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": insured},
                "carrier": alts,
                "type": "AD&D",
                "source": "Personal",
                "policyNumber": pnum,
                "insuredName": insured,
                "naturalDeathBenefit": 0,
                "accidentalDeathBenefit": principal,
                "monthlyPremium": monthly,
                "issueDate": iso(y, m, d),
                "isAccidentalOnly": True,
            }
        ],
    }
    return [pg], expected


def gen_policy_packet(rng, ckey):
    """Three-page policy packet: delivery letter, schedule page, riders +
    beneficiaries. Fields are scattered across pages — tests 'scan ALL pages'."""
    formal, alts, city = CARRIERS[ckey]
    last = rng.choice(LAST)
    insured = person(rng, last)
    bene = person(rng, last)
    while bene == insured:
        bene = person(rng, last)
    face = rng.choice([150, 250, 350, 500, 750]) * 1000
    monthly = round(rng.uniform(30, 160), 2)
    y, m, d = rng.randint(2015, 2024), rng.randint(1, 12), rng.randint(1, 28)
    term = rng.choice([15, 20, 30])
    pnum = "PK%07d" % rng.randint(1000000, 9999999)
    riders = rng.sample(RIDERS, k=2)

    p1 = Page()
    header(p1, formal.upper(), city)
    p1.line("POLICY DELIVERY LETTER", font="F2", size=12, lead=20)
    p1.line("Re: Policy Number %s" % pnum)
    p1.gap(0.5)
    p1.line("Dear %s," % insured)
    p1.line("Thank you for choosing %s. Enclosed you will find" % alts[0])
    p1.line("your complete policy contract. Please review the schedule page and")
    p1.line("rider provisions on the following pages and keep this packet with")
    p1.line("your important records.")

    p2 = Page()
    header(p2, formal.upper(), "Policy Schedule")
    p2.line("POLICY SCHEDULE", font="F2", size=12, lead=20)
    p2.kv("Policy Number:", pnum)
    p2.kv("Insured:", insured)
    p2.kv("Owner:", insured)
    p2.kv("Plan:", "%d Year Level Term Life Insurance" % term)
    p2.kv("Face Amount:", money(face))
    p2.kv("Issue Date:", long_date(y, m, d))
    p2.kv("Expiry Date:", long_date(y + term, m, d))
    p2.kv("Modal Premium (Monthly):", money(monthly))

    p3 = Page()
    header(p3, formal.upper(), "Riders and Beneficiary Provisions")
    p3.line("RIDERS ATTACHED TO THIS POLICY", font="F2", size=10)
    for full, _s in riders:
        p3.line("  " + full)
    p3.gap()
    p3.line("BENEFICIARY DESIGNATIONS", font="F2", size=10)
    p3.line("  Primary: %s - 100%%" % bene)

    expected = {
        "description": "Three-page policy packet (%s): fields scattered across pages." % alts[0],
        "policyCount": 1,
        "containsSensitive": False,
        "policies": [
            {
                "_match": {"insuredName": insured},
                "carrier": alts,
                "type": "Term",
                "source": "Personal",
                "policyNumber": pnum,
                "insuredName": insured,
                "naturalDeathBenefit": face,
                "faceValue": face,
                "monthlyPremium": monthly,
                "annualPremium": round(monthly * 12, 2),
                "issueDate": iso(y, m, d),
                "expirationDate": iso(y + term, m, d),
                "isAccidentalOnly": False,
                "riders": [s for _f, s in riders],
                "primaryBeneficiary": bene,
            }
        ],
    }
    return [p1, p2, p3], expected


def img_dims(path):
    import subprocess
    r = subprocess.run(["sips", "-g", "pixelWidth", "-g", "pixelHeight", path],
                       capture_output=True, text=True)
    w = h = None
    for line in r.stdout.splitlines():
        if "pixelWidth" in line:
            w = int(line.split(":")[1])
        elif "pixelHeight" in line:
            h = int(line.split(":")[1])
    return w, h


def build_scanned_pdf(path, jpg_path):
    """PDF whose single page is just a JPEG scan — NO text layer. The client
    regex backstop cannot see text in these; only the AI vision flag can."""
    with open(jpg_path, "rb") as f:
        jpg = f.read()
    w, h = img_dims(jpg_path)
    h_pt = 612.0 * h / w
    content = ("q 612 0 0 %.1f 0 %.1f cm /Im1 Do Q" % (h_pt, 792 - h_pt)).encode()
    objs = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [5 0 R] /Count 1 >>",
        ("<< /Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB "
         "/BitsPerComponent 8 /Filter /DCTDecode /Length %d >>\nstream\n" % (w, h, len(jpg))).encode()
        + jpg + b"\nendstream",
        b"<< /Length " + str(len(content)).encode() + b" >>\nstream\n" + content + b"\nendstream",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] "
        b"/Resources << /XObject << /Im1 3 0 R >> >> /Contents 4 0 R >>",
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for i, body in enumerate(objs, start=1):
        offsets.append(len(out))
        out += ("%d 0 obj\n" % i).encode() + body + b"\nendobj\n"
    xref_pos = len(out)
    out += ("xref\n0 %d\n" % (len(objs) + 1)).encode() + b"0000000000 65535 f \n"
    for off in offsets[1:]:
        out += ("%010d 00000 n \n" % off).encode()
    out += ("trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n"
            % (len(objs) + 1, xref_pos)).encode()
    with open(path, "wb") as f:
        f.write(bytes(out))


def build_generated():
    rng = random.Random(20260713)
    out = {}

    def add(name, pages_expected):
        out[name] = pages_expected

    for i in range(14):
        ckey = TERM_CARRIERS[i % len(TERM_CARRIERS)]
        add("gen_term_decl_%s_%02d" % (ckey, i), gen_personal_decl(rng, ckey, "Term"))
    perm_types = ["Whole Life"] * 4 + ["Universal"] * 3 + ["IUL"] * 2 + ["VUL"]
    for i, ptype in enumerate(perm_types):
        ckey = PERM_CARRIERS[i % len(PERM_CARRIERS)]
        add("gen_perm_decl_%s_%02d" % (ckey, i), gen_personal_decl(rng, ckey, ptype))
    for i in range(10):
        ckey = PERM_CARRIERS[(i + 3) % len(PERM_CARRIERS)]
        add("gen_statement_%s_%02d" % (ckey, i), gen_annual_statement(rng, ckey, "Whole Life" if i < 7 else "Universal"))
    for i in range(12):
        ckey = GROUP_CARRIERS[i % len(GROUP_CARRIERS)]
        add("gen_employer_%s_%02d" % (ckey, i), gen_employer(rng, ckey, six_rows=i < 8, weekly=i % 2 == 0))
    for i, freq in enumerate(["Monthly", "Quarterly", "Semi-Annual", "Annual"] * 2):
        ckey = TERM_CARRIERS[(i + 2) % len(TERM_CARRIERS)]
        add("gen_bill_%s_%02d" % (ckey, i), gen_premium_notice(rng, ckey, freq))
    for i in range(8):
        ckey = ["mutualomaha", "hartford", "metlife", "nationwide"][i % 4]
        add("gen_adnd_%s_%02d" % (ckey, i), gen_adnd(rng, ckey))
    for i in range(6):
        ckey = GROUP_CARRIERS[(i + 4) % len(GROUP_CARRIERS)]
        add("gen_salarymult_%s_%02d" % (ckey, i), gen_employer_multiple(rng, ckey, salary_in_doc=i < 3))
    return out


def write_expected(name, expected, file_name):
    expected["fileName"] = file_name
    with open(os.path.join(OUT_DIR, name + ".expected.json"), "w") as f:
        json.dump(expected, f, indent=2)
        f.write("\n")


def main():
    import shutil
    import subprocess

    os.makedirs(OUT_DIR, exist_ok=True)
    items = {name: fn() for name, fn in DOCS.items()}
    items.update(build_generated())
    for name, (pages, expected) in items.items():
        build_pdf(os.path.join(OUT_DIR, name + ".pdf"), pages)
        write_expected(name, expected, name + ".pdf")
    n = len(items)

    rng = random.Random(99)
    # documentText input branch
    for i in range(2):
        ckey = ["metlife", "unum"][i]
        text, expected = gen_text_export(rng, ckey)
        name = "gen_text_export_%s_%02d" % (ckey, i)
        with open(os.path.join(OUT_DIR, name + ".txt"), "w") as f:
            f.write(text)
        write_expected(name, expected, name + ".txt")
        n += 1

    # image (vision) input branch — render big-print PDFs, convert via sips
    if shutil.which("sips"):
        for i, ckey in enumerate(["prudential", "guardian", "nationwide"]):
            pages, expected = gen_image_card(rng, ckey)
            name = "gen_image_card_%s_%02d" % (ckey, i)
            tmp_pdf = os.path.join(OUT_DIR, name + ".tmp.pdf")
            build_pdf(tmp_pdf, pages)
            png = os.path.join(OUT_DIR, name + ".png")
            r = subprocess.run(
                ["sips", "-s", "format", "png", "--resampleHeightWidthMax", "1584", tmp_pdf, "--out", png],
                capture_output=True,
            )
            os.remove(tmp_pdf)
            if r.returncode != 0:
                print("WARNING: sips failed for %s: %s" % (name, r.stderr.decode()[:200]))
                continue
            write_expected(name, expected, name + ".png")
            n += 1
    else:
        print("WARNING: sips not found — skipping image-branch docs")

    # remaining format coverage: JPEG, scanned PDF (no text layer), multi-page PDF
    rng = random.Random(7)
    if shutil.which("sips"):
        def to_image(pages, name, fmt, maxpx):
            tmp = os.path.join(OUT_DIR, name + ".tmp.pdf")
            build_pdf(tmp, pages)
            out_path = os.path.join(OUT_DIR, name + "." + ("jpeg" if fmt == "jpeg" else fmt))
            r = subprocess.run(["sips", "-s", "format", fmt, "--resampleHeightWidthMax",
                                str(maxpx), tmp, "--out", out_path], capture_output=True)
            os.remove(tmp)
            return out_path if r.returncode == 0 else None

        for i, ckey in enumerate(["lincoln", "massmutual"]):
            pages, expected = gen_image_card(rng, ckey)
            name = "gen_fmt_jpeg_%s_%02d" % (ckey, i)
            out_path = to_image(pages, name, "jpeg", 1584)
            if out_path:
                expected["documentType"] = "image/jpeg"
                expected["description"] = expected["description"].replace("(PNG)", "(JPEG)")
                write_expected(name, expected, os.path.basename(out_path))
                n += 1

        # scanned PDFs: one big-print card, one employer table (higher res)
        scans = [("gen_fmt_scanpdf_card_00", gen_image_card(rng, "sunlife"), 1584),
                 ("gen_fmt_scanpdf_employer_01", gen_employer(rng, "hartford", six_rows=True, weekly=True), 2200)]
        for name, (pages, expected), maxpx in scans:
            jpg = to_image(pages, name + "_scan", "jpeg", maxpx)
            if not jpg:
                continue
            pdf_path = os.path.join(OUT_DIR, name + ".pdf")
            build_scanned_pdf(pdf_path, jpg)
            os.remove(jpg)
            expected.pop("documentType", None)  # it IS a pdf — vision-only inside
            expected["description"] = "SCANNED (image-only, no text layer) " + expected["description"]
            write_expected(name, expected, name + ".pdf")
            n += 1

    for i, ckey in enumerate(["nylife", "protective"]):
        name = "gen_fmt_packet_%s_%02d" % (ckey, i)
        pages, expected = gen_policy_packet(rng, ckey)
        build_pdf(os.path.join(OUT_DIR, name + ".pdf"), pages)
        write_expected(name, expected, name + ".pdf")
        n += 1
    print("%d documents in %s" % (n, OUT_DIR))


if __name__ == "__main__":
    main()

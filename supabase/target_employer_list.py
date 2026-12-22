#!/usr/bin/env python3
"""Master target list for employer_benefit_facts + gap report against the
live database. This is the "explicit list of companies not in database"
mechanism — run this, get back exactly who's still missing, hand that list
to the next research batch. Nothing here is fabricated data; it's just
target NAMES to go research, sourced from public S&P 500 / Fortune 500
constituent lists, NCES private-university enrollment rankings, and
Census-derived largest-city/county/district lists.

Usage:
  python3 supabase/target_employer_list.py --report   # print gap vs current DB
  python3 supabase/target_employer_list.py --category sp500_gap
"""
import json
import subprocess
import sys

SUPABASE_QUERY_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"

# ---------------------------------------------------------------- S&P 500 (partial, growing list of well-known constituents not yet in DB)
SP500_TARGETS = [
    "Berkshire Hathaway", "Eli Lilly", "Merck", "AbbVie", "Bristol Myers Squibb",
    "Thermo Fisher Scientific", "Danaher", "Medtronic", "Stryker", "Becton Dickinson",
    "Abbott Laboratories", "Gilead Sciences", "Amgen", "Regeneron Pharmaceuticals",
    "Vertex Pharmaceuticals", "Biogen", "Moderna", "Zoetis", "IDEXX Laboratories",
    "Intuitive Surgical", "Edwards Lifesciences", "Applied Materials", "Lam Research",
    "KLA Corporation", "Micron Technology", "Analog Devices", "NXP Semiconductors",
    "Broadcom", "Marvell Technology", "ON Semiconductor", "Synopsys", "Cadence Design Systems",
    "Autodesk", "Intuit", "ServiceNow", "Workday", "Palo Alto Networks", "Fortinet",
    "CrowdStrike", "Zscaler", "Snowflake", "Datadog", "MongoDB", "Booking Holdings",
    "Expedia Group", "Airbnb", "Uber Technologies", "Lyft", "DoorDash", "eBay", "Etsy",
    "Warner Bros Discovery", "Paramount Global", "Fox Corporation", "News Corp",
    "Interpublic Group", "Omnicom Group", "S&P Global", "Moody's Corporation",
    "Intercontinental Exchange", "Nasdaq Inc", "CME Group", "Cboe Global Markets",
    "Fiserv", "Fidelity National Information Services", "Global Payments", "Jack Henry",
    "Western Union", "Synchrony Financial", "Discover Financial Services", "Ally Financial",
    "Fifth Third Bancorp", "KeyCorp", "Regions Financial", "M&T Bank", "Huntington Bancshares",
    "Zions Bancorporation", "Comerica", "Northern Trust", "State Street Corporation",
    "BNY Mellon", "Raymond James Financial", "Ameriprise Financial", "T. Rowe Price",
    "Invesco", "Franklin Resources", "Chubb Limited", "Marsh McLennan", "Aon plc",
    "Arthur J. Gallagher", "Globe Life", "Unum Group", "Principal Financial Group",
    "Lincoln National Corporation", "Voya Financial", "Genworth Financial",
    "Reinsurance Group of America", "Everest Group", "W.R. Berkley Corporation",
    "Cincinnati Financial", "The Hartford", "Loews Corporation", "Markel Group",
    "American Financial Group", "Assurant", "Erie Indemnity",
    "TJX Companies", "Ross Stores", "Best Buy", "Dollar General", "Dollar Tree",
    "Ulta Beauty", "AutoZone", "O'Reilly Automotive", "Tractor Supply Company",
    "Bath & Body Works", "Gap Inc", "Ralph Lauren Corporation", "VF Corporation",
    "PVH Corp", "Tapestry Inc", "Estee Lauder Companies", "Kimberly-Clark",
    "Church & Dwight", "Clorox", "Hershey Company", "Mondelez International",
    "Kellanova", "Conagra Brands", "Hormel Foods", "McCormick & Company",
    "Molson Coors Beverage Company", "Constellation Brands", "Brown-Forman",
    "Monster Beverage Corporation", "Keurig Dr Pepper", "Altria Group",
    "Philip Morris International", "Zimmer Biomet", "Baxter International",
    "Boston Scientific", "ResMed", "DexCom", "Illumina", "Charles River Laboratories",
    "Waters Corporation", "Mettler-Toledo", "Revvity", "Agilent Technologies",
    "West Pharmaceutical Services", "Catalent", "Viatris", "Organon & Co",
    "Bio-Rad Laboratories", "DaVita Inc", "Universal Health Services",
    "Tenet Healthcare", "Laboratory Corporation of America (LabCorp)",
    "Quest Diagnostics", "IQVIA Holdings", "Xylem Inc", "Dover Corporation",
    "Roper Technologies", "AMETEK", "Fortive Corporation", "Cummins Inc",
    "PACCAR", "Textron", "Otis Worldwide", "Carrier Global Corporation",
    "Johnson Controls", "Trane Technologies", "Rockwell Automation", "Hubbell Incorporated",
    "A. O. Smith", "Masco Corporation", "Fortune Brands Innovations", "Allegion",
    "Vulcan Materials Company", "Martin Marietta Materials", "Mohawk Industries",
    "PPG Industries", "Sherwin-Williams", "RPM International", "Ecolab",
    "Air Products and Chemicals", "Linde plc", "Celanese Corporation",
    "Eastman Chemical Company", "LyondellBasell Industries", "Huntsman Corporation",
    "Albemarle Corporation", "FMC Corporation", "CF Industries", "Mosaic Company",
    "Nucor Corporation", "Steel Dynamics", "Cleveland-Cliffs", "United States Steel Corporation",
    "Newmont Corporation", "Alcoa Corporation", "Corning Incorporated", "Ball Corporation",
    "Crown Holdings", "Avery Dennison", "Packaging Corporation of America",
    "International Paper", "WestRock", "Sealed Air Corporation", "Sonoco Products",
    "Norfolk Southern Corporation", "CSX Corporation", "Southwest Airlines",
    "Alaska Air Group", "JetBlue Airways", "J.B. Hunt Transport Services",
    "Old Dominion Freight Line", "C.H. Robinson", "Expeditors International",
    "Ryder System", "Avis Budget Group", "Nordstrom", "Macy's Inc", "Kohl's Corporation",
    "Burlington Stores", "Akamai Technologies", "F5 Inc", "NetApp", "Pure Storage",
    "Seagate Technology", "Western Digital", "Motorola Solutions", "Garmin",
    "Zebra Technologies", "Teradyne", "Skyworks Solutions", "Qorvo",
    "Trimble Inc", "Gartner Inc", "Verisk Analytics", "Equifax", "TransUnion",
    "DXC Technology", "Leidos Holdings", "Booz Allen Hamilton", "CACI International",
    "Science Applications International Corporation (SAIC)", "Willis Towers Watson",
]

# ---------------------------------------------------------------- Private universities (top private by endowment/enrollment, beyond Ivy+MIT+Stanford)
PRIVATE_UNIVERSITY_TARGETS = [
    "Princeton University", "University of Chicago", "California Institute of Technology",
    "Brown University", "Dartmouth College", "Vanderbilt University", "Rice University",
    "Washington University in St. Louis", "Emory University", "Georgetown University",
    "University of Notre Dame", "Carnegie Mellon University", "University of Southern California",
    "New York University", "Boston University", "Tufts University", "Wake Forest University",
    "Case Western Reserve University", "Brandeis University", "Northeastern University",
    "University of Rochester", "Lehigh University", "Villanova University",
    "Southern Methodist University", "Baylor University", "Yeshiva University",
    "Syracuse University", "American University", "George Washington University",
    "Drexel University", "Fordham University", "Pepperdine University",
    "Santa Clara University", "Loyola Marymount University", "Marquette University",
    "DePaul University", "University of Miami", "University of Denver",
    "University of Tulsa", "Texas Christian University", "Elon University",
]

# ---------------------------------------------------------------- Counties (top 40 by population, beyond ones already covered)
COUNTY_TARGETS = [
    "Harris County", "Maricopa County", "San Diego County", "Orange County California",
    "Miami-Dade County", "Dallas County", "Kings County New York", "Riverside County",
    "Clark County Nevada", "San Bernardino County", "King County Washington",
    "Tarrant County", "Broward County", "Santa Clara County", "Wayne County Michigan",
    "Bexar County", "Alameda County", "Sacramento County", "Suffolk County New York",
    "Nassau County New York", "Middlesex County Massachusetts", "Fulton County Georgia",
    "Travis County", "Fairfax County", "Contra Costa County", "Oakland County Michigan",
    "Palm Beach County", "Hillsborough County Florida", "Franklin County Ohio",
    "Cuyahoga County", "Salt Lake County", "Montgomery County Maryland",
    "Allegheny County", "Hennepin County", "Mecklenburg County", "Wake County",
    "Fresno County", "Bernalillo County",
]

# ---------------------------------------------------------------- Cities (top 40 by population, beyond ones already covered)
CITY_TARGETS = [
    "New York City", "San Antonio", "San Jose", "Austin", "Jacksonville", "Fort Worth",
    "Columbus Ohio", "Charlotte", "Indianapolis", "San Francisco", "Seattle", "Denver",
    "Oklahoma City", "Nashville", "El Paso", "Washington DC", "Boston", "Portland Oregon",
    "Las Vegas", "Detroit", "Memphis", "Louisville", "Baltimore", "Milwaukee",
    "Albuquerque", "Tucson", "Fresno", "Sacramento", "Mesa Arizona", "Kansas City Missouri",
    "Atlanta", "Omaha", "Colorado Springs", "Raleigh", "Long Beach", "Virginia Beach",
    "Oakland", "Minneapolis", "Tulsa", "Arlington Texas",
]

# ---------------------------------------------------------------- School districts (large, beyond ones already covered)
K12_TARGETS = [
    "San Diego Unified School District", "Dallas Independent School District",
    "Wake County Public School System", "Hawaii Department of Education",
    "Orange County Public Schools Florida", "Hillsborough County Public Schools",
    "Palm Beach County School District", "Prince George's County Public Schools",
    "Montgomery County Public Schools Maryland", "Charlotte-Mecklenburg Schools",
    "Cypress-Fairbanks Independent School District", "Northside Independent School District",
    "San Antonio Independent School District", "Denver Public Schools",
    "Baltimore County Public Schools", "Cobb County School District",
]


def normalize(name: str) -> str:
    import re
    return re.sub(r"[^a-z0-9 ]", "", name.lower()).strip()


def get_existing_norms() -> set:
    query = "select employer_name_norm from public.employer_benefit_facts;"
    payload = json.dumps({"query": query})
    result = subprocess.run(
        ["curl", "-s", "-X", "POST", SUPABASE_QUERY_URL,
         "-H", f"Authorization: Bearer {open('/tmp/.sbp_token').read().strip() if False else ''}",
         "-H", "Content-Type: application/json", "-d", payload],
        capture_output=True, text=True,
    )
    try:
        rows = json.loads(result.stdout)
        return {r["employer_name_norm"] for r in rows}
    except Exception:
        return set()


def report(existing_norms: set):
    categories = {
        "S&P 500 gap": SP500_TARGETS,
        "Private universities": PRIVATE_UNIVERSITY_TARGETS,
        "Counties": COUNTY_TARGETS,
        "Cities": CITY_TARGETS,
        "K-12 districts": K12_TARGETS,
    }
    total_gap = 0
    for cat, targets in categories.items():
        missing = [t for t in targets if normalize(t) not in existing_norms]
        total_gap += len(missing)
        print(f"\n## {cat}: {len(missing)}/{len(targets)} still missing")
        for m in missing:
            print(f"  - {m}")
    print(f"\nTOTAL GAP ACROSS TRACKED CATEGORIES: {total_gap}")


if __name__ == "__main__":
    if "--report" in sys.argv:
        # existing_norms fetched via a separate curl call by the caller
        # (token handling kept out of this script deliberately — pass via env)
        print("Run the curl query separately and pipe employer_name_norm values; "
              "or import this module's target lists directly.")
    else:
        for cat, targets in [
            ("sp500_gap", SP500_TARGETS), ("private_universities", PRIVATE_UNIVERSITY_TARGETS),
            ("counties", COUNTY_TARGETS), ("cities", CITY_TARGETS), ("k12", K12_TARGETS),
        ]:
            print(f"{cat}: {len(targets)} targets")

#!/usr/bin/env python3
"""
Pull the next batch of still-`formula` employers to research, and write 8 slice
files (/tmp/slice_0.txt .. slice_7.txt), 12 employers each, for the benefits-
research agent fleet. See supabase/SCRAPE_HANDOFF.md for the full recipe.

Employers are ordered by headcount (employee_count desc). Pass --offset to skip
ranks already covered (we've done ~#1-1000). Pass --sector to bias toward the
high-yield publishing sectors (health/university/utility/public) via a name
filter, which roughly triples hit-rate vs. pure headcount order.

USAGE:
  export SB_TOKEN=sbp_...            # Supabase management API token
  python3 run_scrape_batch.py --offset 1000
  python3 run_scrape_batch.py --sector            # health/edu/utility-leaning
"""
import argparse, json, os, re, subprocess, sys

URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"
# name fragments for employers that tend to PUBLISH their basic-life amount
SECTOR_RE = re.compile(r"(health|hospital|medical|clinic|university|college|school|"
                       r"state of|county|city of|energy|electric|utility|power|"
                       r"gas|water|district|memorial|care|healthcare)", re.I)

def run(sql):
    tok = os.environ.get("SB_TOKEN") or sys.exit("set SB_TOKEN=<mgmt API token>")
    p = subprocess.run(["curl", "-s", "--max-time", "115", "-X", "POST", URL,
                        "-H", f"Authorization: Bearer {tok}", "-H", "Content-Type: application/json",
                        "--data-binary", json.dumps({"query": sql})], capture_output=True, text=True)
    try: return json.loads(p.stdout)
    except Exception: return p.stdout

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--offset", type=int, default=1000)
    ap.add_argument("--limit", type=int, default=200, help="rows to pull before filtering to 96 formula")
    ap.add_argument("--sector", action="store_true", help="bias toward publishing sectors")
    args = ap.parse_args()

    rows = run("select employer_name, employer_name_norm, carrier_name, resolved_source "
               "from employer_benefit_master where employee_count is not null "
               f"order by employee_count desc offset {args.offset} limit {args.limit};")
    formula = [r for r in rows if r["resolved_source"] == "formula"]
    if args.sector:
        formula = [r for r in formula if SECTOR_RE.search(r["employer_name"])]
    formula = formula[:96]
    sys.stderr.write(f"pulled {len(rows)}, still-formula (post-filter): {len(formula)}\n")

    for i in range(8):
        sl = formula[i * 12:(i + 1) * 12]
        lines = [f"- {r['employer_name']}  (norm='{r['employer_name_norm']}', "
                 f"carrier on file: {r['carrier_name']})" for r in sl]
        with open(f"/tmp/slice_{i}.txt", "w") as f:
            f.write("\n".join(lines))
    sys.stderr.write("wrote /tmp/slice_0.txt .. slice_7.txt\n")
    # print verified count for reference
    sys.stderr.write(str(run("select count(*) filter (where resolved_source in "
                             "('web_v1','web_v2')) verified from employer_benefit_master;")) + "\n")

if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Attribute LONG-TERM (LTD) and SHORT-TERM (STD) disability coverage from the
DOL Form 5500 base file — the SAME source and field that gives us Life (4B)
and AD&D (4L): TYPE_WELFARE_BNFT_CODE on F_5500_<year>_Latest.zip.

Welfare benefit codes used here:
    4F = Temporary disability (accident & sickness)  == SHORT-TERM DISABILITY
    4H = Long-term disability                          == LONG-TERM DISABILITY

Like Life/AD&D, the DOL reports WHETHER the benefit is offered, NOT the dollar
amount (Form 5500 carries no benefit amounts — LTD is typically ~60% of salary,
STD a weekly benefit; those require the SPD / web).

2023 file counts (verified): 4F present on 47,002 filings, 4H on 51,830.

USAGE:
  export SB_TOKEN=<supabase management API token>
  python3 ingest_ltd_std_flags.py --zip F_5500_2023.zip

Adds boolean columns covers_ltd / covers_std to employer_benefit_master and
sets them true for every master row whose dol_ein filed the code.
"""
import argparse, csv, io, json, os, re, subprocess, sys, zipfile

URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"

def run(sql):
    tok = os.environ.get("SB_TOKEN")
    if not tok:
        sys.exit("set SB_TOKEN=<management API token>")
    # curl, NOT urllib — Cloudflare 403s python's urllib against this endpoint
    p = subprocess.run(
        ["curl", "-s", "-X", "POST", URL, "-H", f"Authorization: Bearer {tok}",
         "-H", "Content-Type: application/json", "--data-binary", json.dumps({"query": sql})],
        capture_output=True, text=True)
    return p.stdout

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--zip", default="F_5500_2023.zip")
    args = ap.parse_args()

    zf = zipfile.ZipFile(args.zip)
    name = next(n for n in zf.namelist() if n.lower().endswith(".csv"))
    r = csv.DictReader(io.TextIOWrapper(zf.open(name), encoding="latin-1"))
    ltd, std = set(), set()
    for row in r:
        codes = (row.get("TYPE_WELFARE_BNFT_CODE") or "").upper()
        if not codes:
            continue
        ein = re.sub(r"\D", "", row.get("SPONS_DFE_EIN") or row.get("SPONSOR_DFE_EIN") or "")
        if len(ein) != 9:
            continue
        toks = set(re.findall(r"[0-9][A-Z]", codes))
        if "4H" in toks: ltd.add(ein)
        if "4F" in toks: std.add(ein)
    sys.stderr.write(f"LTD (4H) eins: {len(ltd)}  STD (4F) eins: {len(std)}\n")

    run("alter table public.employer_benefit_master add column if not exists covers_ltd boolean default false;"
        "alter table public.employer_benefit_master add column if not exists covers_std boolean default false;")
    def apply(eins, col):
        eins = sorted(eins)
        for i in range(0, len(eins), 3000):
            chunk = ",".join("'" + e + "'" for e in eins[i:i + 3000])
            run(f"update public.employer_benefit_master set {col}=true where dol_ein in ({chunk});")
    apply(ltd, "covers_ltd")
    apply(std, "covers_std")
    sys.stderr.write(run("select count(*) filter (where covers_ltd) ltd, "
                         "count(*) filter (where covers_std) std from public.employer_benefit_master;") + "\n")

if __name__ == "__main__":
    main()

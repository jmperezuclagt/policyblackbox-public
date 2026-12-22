#!/usr/bin/env python3
"""
EFAST2 Form 5500 AD&D + life indicator ingest.

The welfare benefit TYPE is on the BASE Form 5500, field TYPE_WELFARE_BNFT_CODE
-- a concatenated string of 2-char plan-feature codes, e.g. "4A4B4D4L". The codes
we care about:
    4B = Life insurance
    4L = Death benefits incl. travel accident, NOT life  ==  AD&D / accidental death
(AD&D is NOT on Schedule A Part 1 -- that's broker data. It's here, on the base form.)

This reads F_5500_<year>_Latest.zip, flags each employer EIN for life (4B) and
AD&D (4L), and emits an UPDATE that sets employer_carriers.covers_add=true for
every EIN whose filing reported code 4L. Free, bulk, no scraping.

USAGE (files already downloaded are reused):
  python3 ingest_efast2_schedule_a.py --year 2023
  # produces add_flags.csv (audit) + add_flags.sql (apply via the mgmt API)

Then apply add_flags.sql, then pull covers_add into the master by dol_ein.
"""
import argparse, csv, io, os, re, sys, urllib.request, zipfile

BASE = "https://askebsa.dol.gov/FOIA%20Files/{year}/Latest/F_5500_{year}_Latest.zip"
UA = "Mozilla/5.0 (PolicyBlackbox EFAST2 ingest)"

def get_zip(year, dest):
    path = os.path.join(dest, f"F_5500_{year}.zip")
    if os.path.exists(path):
        sys.stderr.write(f"reusing {path}\n"); return path
    url = BASE.format(year=year)
    sys.stderr.write(f"downloading {url}\n")
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=180) as r, open(path, "wb") as f:
        while True:
            b = r.read(1 << 20)
            if not b: break
            f.write(b)
    return path

def rows(zippath):
    zf = zipfile.ZipFile(zippath)
    name = next(n for n in zf.namelist() if n.lower().endswith(".csv"))
    return csv.DictReader(io.TextIOWrapper(zf.open(name), encoding="latin-1"))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--year", default="2023")
    ap.add_argument("--dest", default=".")
    ap.add_argument("--out", default="add_flags.csv")
    ap.add_argument("--sql", default="add_flags.sql")
    args = ap.parse_args()

    zp = get_zip(args.year, args.dest)
    per_ein = {}   # ein -> {life, add, name}
    n = 0
    for row in rows(zp):
        codes = (row.get("TYPE_WELFARE_BNFT_CODE") or "").upper()
        if not codes:
            continue
        ein = re.sub(r"\D", "", row.get("SPONS_DFE_EIN") or row.get("SPONSOR_DFE_EIN") or "")
        if len(ein) != 9:
            continue
        toks = set(re.findall(r"[0-9][A-Z]", codes))   # split "4A4B4L" -> {4A,4B,4L}
        life = "4B" in toks
        add  = "4L" in toks
        if not (life or add):
            continue
        cur = per_ein.setdefault(ein, {"life": False, "add": False,
                                       "name": row.get("SPONSOR_DFE_NAME") or row.get("SPONS_DFE_NAME") or ""})
        cur["life"] |= life; cur["add"] |= add
        n += 1

    with open(args.out, "w", newline="") as f:
        w = csv.writer(f); w.writerow(["ein", "employer_name", "covers_life", "covers_add"])
        for ein, v in per_ein.items():
            w.writerow([ein, v["name"], int(v["life"]), int(v["add"])])

    add_eins = [e for e, v in per_ein.items() if v["add"]]
    with open(args.sql, "w") as f:
        f.write("ALTER TABLE public.employer_carriers ADD COLUMN IF NOT EXISTS covers_add boolean DEFAULT false;\n")
        for i in range(0, len(add_eins), 2000):
            chunk = ",".join("'" + e + "'" for e in add_eins[i:i+2000])
            f.write(f"UPDATE public.employer_carriers SET covers_add=true WHERE ein IN ({chunk});\n")
    sys.stderr.write(f"done: {len(per_ein)} employers with welfare codes, "
                     f"{len(add_eins)} report AD&D (code 4L) -> {args.out}, {args.sql}\n")

if __name__ == "__main__":
    main()

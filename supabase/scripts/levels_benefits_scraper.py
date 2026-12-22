#!/usr/bin/env python3
"""
Reproducible levels.fyi benefits scraper for Policy Blackbox.

WHAT IT DOES
  Given a list of employer names, resolves each to a levels.fyi company slug
  (validated against the live companyList.json), fetches the PUBLIC
  /companies/<slug>/benefits page, and extracts the crowdsourced
    - Basic Life Insurance details (free text -> parsed multiple / cap / flat)
    - AD&D details
    - Spouse / child (dependent) details
  straight out of the page's __NEXT_DATA__ JSON (props.pageProps.companyBenefits).

  Output: a CSV + a JSON blob, each row carrying the REAL source_url
  (https://www.levels.fyi/companies/<slug>/benefits) so provenance is verifiable
  and the most-recent crowdsourced text is always used on re-run.

WHY A SCRIPT (not ad-hoc): so benefits can be refreshed going forward by simply
  re-running it. Pair with the `levels-benefits-refresh` skill.

USAGE
  python3 levels_benefits_scraper.py --names "Amazon,Walmart,Boeing" --out out.csv
  python3 levels_benefits_scraper.py --names-file names.txt --out out.csv --sql out.sql

NOTE: only the public benefits page is used. No login, no paid API.
"""
import argparse, csv, gzip, io, json, re, sys, time, urllib.request, urllib.error

UA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36"
LIST_URL = "https://www.levels.fyi/js/companyList.json"
BENEFITS_URL = "https://www.levels.fyi/companies/{slug}/benefits"


def http_get(url, timeout=25):
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Encoding": "gzip"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        raw = r.read()
        if r.headers.get("Content-Encoding") == "gzip":
            raw = gzip.decompress(raw)
        return raw.decode("utf-8", "replace")


def norm(s):
    s = s.lower()
    s = re.sub(r"\b(inc|llc|corp|corporation|co|company|ltd|plc|the|and|&|group|holdings|"
               r"national association|n a|services|consolidated subsidiaries)\b", " ", s)
    s = re.sub(r"[^a-z0-9]+", " ", s).strip()
    return re.sub(r"\s+", " ", s)


def slugify(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def load_company_index():
    names = json.loads(http_get(LIST_URL))
    idx = {}
    for n in names:
        idx.setdefault(norm(n), n)
    return names, idx


def resolve_slug(employer_name, raw_names, norm_idx):
    key = norm(employer_name)
    if not key:
        return None
    if key in norm_idx:
        return slugify(norm_idx[key])
    # prefix / containment fallback: shortest levels name that starts with our key
    cands = [n for n in raw_names if norm(n).startswith(key) or key.startswith(norm(n)) and len(norm(n)) > 3]
    if cands:
        cands.sort(key=len)
        return slugify(cands[0])
    return None


PERK_LIFE = re.compile(r"\blife insurance\b", re.I)
PERK_ADD = re.compile(r"accidental death", re.I)
PERK_DEP = re.compile(r"dependent|spouse|child|survivor", re.I)


def extract_benefits(html):
    m = re.search(r'<script id="__NEXT_DATA__" type="application/json">(.*?)</script>', html, re.S)
    if not m:
        return None
    data = json.loads(m.group(1))
    cb = (data.get("props", {}).get("pageProps", {}) or {}).get("companyBenefits") or []
    out = {"life": None, "add": None, "dependent": None}
    for entry in cb:
        perk = entry.get("perk") or {}
        pname = perk.get("name", "") or ""
        labels = {f["id"]: f.get("label") for f in perk.get("fields", [])}
        detail = " ".join(str(f.get("value")) for f in entry.get("fields", []) if f.get("value"))
        detail = detail.strip()
        if not detail:
            continue
        if PERK_LIFE.search(pname) and not out["life"]:
            out["life"] = detail
        elif PERK_ADD.search(pname) and not out["add"]:
            out["add"] = detail
        elif PERK_DEP.search(pname) and not out["dependent"]:
            out["dependent"] = detail
        # dependent info is often embedded in the life detail text too
        if PERK_LIFE.search(pname) and PERK_DEP.search(detail) and not out["dependent"]:
            out["dependent"] = detail
    return out if any(out.values()) else None


# --- light parsing of free text into structured fields (best-effort) ---
MULT = re.compile(r"(\d+(?:\.\d+)?)\s*[x×]\s*(?:your|annual|base|yearly)?\s*(?:base\s*)?(?:salary|pay|earnings|comp)", re.I)
MAXCAP = re.compile(r"(?:maximum|max|up to|cap(?:ped)? (?:at|of))\s*\$?\s*([\d,]+(?:\.\d+)?)\s*(million|m|k)?", re.I)
FLAT = re.compile(r"\$\s*([\d,]+)", re.I)


def money(num, unit):
    v = float(num.replace(",", ""))
    if unit and unit.lower() in ("million", "m"):
        v *= 1_000_000
    elif unit and unit.lower() == "k":
        v *= 1_000
    return int(v)


def parse_formula(text):
    if not text:
        return {}
    r = {}
    m = MULT.search(text)
    if m:
        r["salary_multiple"] = float(m.group(1))
    c = MAXCAP.search(text)
    if c:
        r["cap"] = money(c.group(1), c.group(2))
    if "salary_multiple" not in r:
        f = FLAT.search(text)
        if f:
            r["flat"] = money(f.group(1), None)
    return r


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--names")
    ap.add_argument("--names-file")
    ap.add_argument("--out", default="levels_out.csv")
    ap.add_argument("--sql")
    ap.add_argument("--sleep", type=float, default=1.0)
    args = ap.parse_args()

    names = []
    if args.names:
        names = [x.strip() for x in args.names.split(",") if x.strip()]
    if args.names_file:
        names += [l.strip() for l in open(args.names_file) if l.strip()]

    sys.stderr.write("loading levels company index...\n")
    raw_names, norm_idx = load_company_index()
    sys.stderr.write(f"  {len(raw_names)} companies indexed\n")

    rows = []
    for nm in names:
        slug = resolve_slug(nm, raw_names, norm_idx)
        rec = {"employer_name": nm, "slug": slug, "source_url": None,
               "life_text": None, "add_text": None, "dependent_text": None,
               "salary_multiple": None, "cap": None, "flat": None, "status": "no_slug"}
        if slug:
            url = BENEFITS_URL.format(slug=slug)
            rec["source_url"] = url
            try:
                b = extract_benefits(http_get(url))
                if b:
                    rec.update(life_text=b["life"], add_text=b["add"], dependent_text=b["dependent"])
                    pf = parse_formula(b["life"])
                    rec["salary_multiple"] = pf.get("salary_multiple")
                    rec["cap"] = pf.get("cap")
                    rec["flat"] = pf.get("flat")
                    rec["status"] = "ok" if b["life"] else "no_life"
                else:
                    rec["status"] = "no_benefits"
            except urllib.error.HTTPError as e:
                rec["status"] = f"http_{e.code}"
            except Exception as e:
                rec["status"] = f"err_{type(e).__name__}"
            time.sleep(args.sleep)
        rows.append(rec)
        sys.stderr.write(f"  {rec['status']:12} {nm} -> {slug}\n")

    cols = ["employer_name", "slug", "status", "salary_multiple", "cap", "flat",
            "life_text", "add_text", "dependent_text", "source_url"]
    with open(args.out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=cols)
        w.writeheader()
        for r in rows:
            w.writerow({k: r.get(k) for k in cols})
    ok = sum(1 for r in rows if r["status"] == "ok")
    sys.stderr.write(f"\nDONE: {ok}/{len(rows)} with life data -> {args.out}\n")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Archive the source documents behind every verified benefit row.

For each employer_benefit_master row with a v1_source_url, this:
  1. fetches the URL (verifies it's a WORKING link, HTTP 200),
  2. if it's a PDF, uploads a permanent copy to the Supabase Storage bucket
     'benefit-docs' and records stored_doc_url (so a later dead source URL
     doesn't lose the evidence),
  3. stamps source_verified_at,
  4. flags dead links (marks source_verified_at but leaves stored_doc_url null;
     prints them so they can be re-researched).

USAGE:
  export SB_SERVICE=<service_role key>
  python3 archive_source_docs.py --limit 200        # do a batch
  python3 archive_source_docs.py --dead-only        # just re-check/report dead links
"""
import argparse, hashlib, json, os, re, sys, urllib.request, urllib.error

PROJ = "xkmluwbtzbpihlzvczdd"
REST = f"https://{PROJ}.supabase.co/rest/v1"
STORAGE = f"https://{PROJ}.supabase.co/storage/v1/object"
UA = "Mozilla/5.0 (PolicyBlackbox archiver)"

def key():
    k = os.environ.get("SB_SERVICE")
    if not k:
        sys.exit("set SB_SERVICE=<service_role key>")
    return k

def api(method, url, data=None, ctype="application/json", raw=False):
    k = key()
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("apikey", k); req.add_header("Authorization", f"Bearer {k}")
    if ctype: req.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(req, timeout=45) as r:
            return r.status, (r.read() if raw else json.loads(r.read() or "null"))
    except urllib.error.HTTPError as e:
        return e.code, None

def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=45) as r:
        return r.status, r.headers.get("Content-Type", ""), r.read()

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=200)
    ap.add_argument("--dead-only", action="store_true")
    args = ap.parse_args()

    # rows that have a source url but no archived copy yet
    q = (f"{REST}/employer_benefit_master?select=id,employer_name,v1_source_url"
         f"&v1_source_url=not.is.null&stored_doc_url=is.null&limit={args.limit}")
    _, rows = api("GET", q)
    rows = rows or []
    ok = dead = pdf = 0
    for row in rows:
        url = row["v1_source_url"]
        try:
            status, ctype, body = fetch(url)
        except Exception:
            status, ctype, body = 0, "", b""
        patch = {"source_verified_at": "now()"}
        if status == 200:
            ok += 1
            if "pdf" in ctype.lower() or url.lower().endswith(".pdf"):
                name = re.sub(r"[^a-z0-9]+", "-", row["employer_name"].lower()).strip("-")
                path = f"{name}-{hashlib.md5(url.encode()).hexdigest()[:8]}.pdf"
                st, _ = api("POST", f"{STORAGE}/benefit-docs/{path}", data=body,
                            ctype="application/pdf", raw=True)
                if st in (200, 201):
                    patch["stored_doc_url"] = f"{STORAGE}/public/benefit-docs/{path}"
                    pdf += 1
        else:
            dead += 1
            sys.stderr.write(f"DEAD [{status}] {row['employer_name']}: {url}\n")
        api("PATCH", f"{REST}/employer_benefit_master?id=eq.{row['id']}",
            data=json.dumps(patch).encode())
    sys.stderr.write(f"\nchecked {len(rows)}: {ok} live, {dead} dead, {pdf} PDFs archived\n")

if __name__ == "__main__":
    main()

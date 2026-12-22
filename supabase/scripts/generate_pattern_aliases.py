#!/usr/bin/env python3
"""
Generate employer aliases SYSTEMATICALLY from the master table, so nickname/
abbreviation searches resolve even when trigram similarity fails.

WHY: pure trigram is wrong for nicknames — "georgia tech" scores only 0.36 vs
"Georgia Institute of Technology" (LOWER than "Kia Georgia" 0.50), so the fuzzy
match ranks the wrong employer. Aliases bridge the gap that trigram can't.

Patterns generated (alias_norm -> canonical employer_name_norm):
  - "<X> institute of technology" -> "<X> tech"     (georgia tech, florida tech)
  - "<X> state university"        -> "<X> state"     (arizona state, ohio state)
  - "university of <X ...>"       -> "u<initials>"   (ucla, usc, uc)
  - "the <X>"                     -> "<X>"            (strip leading "the")
  - 2-4 significant-word uni/college/corp names -> initialism (gsu, mit-style)

SAFETY (this is how bad aliases are avoided): an alias is inserted ONLY if it
maps to EXACTLY ONE canonical, is not itself an existing employer name, and is
not already an alias. Re-runnable (ON CONFLICT DO NOTHING).

USAGE:
  export SB_TOKEN=<supabase management API token>
  python3 generate_pattern_aliases.py [--dry-run]
"""
import argparse, collections, json, re, subprocess, sys, os

URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"
STOP = {"of", "the", "and", "for", "at", "in", "a", "an", "&"}

# Curated university SYSTEMS: campuses share a systemwide life/AD&D plan, so every
# campus nickname rolls up to the system canonical. Pattern rules can't derive
# these (a campus name shares no reliable string pattern with the system), so we
# encode the known families here. Only inserted when the canonical exists in the
# DB and the alias isn't already a distinct employer (the same safety gate below).
# Extend this as new systems get benefit rows — it's the auditable, free layer.
KNOWN_SYSTEMS = {
    "university of california": [
        "ucla", "uc los angeles", "ucsd", "uc san diego", "uci", "uc irvine",
        "ucb", "uc berkeley", "ucsf", "uc san francisco", "ucsb", "uc santa barbara",
        "ucd", "uc davis", "ucr", "uc riverside", "ucsc", "uc santa cruz",
        "uc merced", "uc system", "university of california system",
    ],
    "california state university": [
        "csu", "cal state", "csula", "cal state la", "csulb", "cal state long beach",
        "csuf", "cal state fullerton", "csun", "cal state northridge",
        "sjsu", "san jose state", "sfsu", "san francisco state", "csu system",
    ],
    "state university of new york": [
        "suny", "suny system", "suny buffalo", "suny albany", "suny stony brook",
        "stony brook", "suny binghamton",
    ],
    "the texas a&m university system": [
        "texas am", "texas a m", "tamu", "texas a&m", "a&m",
    ],
    "university of texas system": [
        "ut system", "ut austin", "ut dallas", "ut arlington", "ut san antonio",
        "utd", "uta",
    ],
}

def run(sql):
    tok = os.environ.get("SB_TOKEN") or sys.exit("set SB_TOKEN=<mgmt API token>")
    p = subprocess.run(["curl", "-s", "-X", "POST", URL, "-H", f"Authorization: Bearer {tok}",
                        "-H", "Content-Type: application/json", "--data-binary", json.dumps({"query": sql})],
                       capture_output=True, text=True)
    try: return json.loads(p.stdout)
    except Exception: return p.stdout

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    norms = {r["employer_name_norm"] for r in run("select employer_name_norm from employer_benefit_master;")}
    have = {r["alias_norm"] for r in run("select alias_norm from employer_benefit_aliases;")}

    gen = collections.defaultdict(set)
    def add(alias, canon):
        alias = re.sub(r"\s+", " ", alias).strip()
        if len(alias) >= 2 and alias != canon:
            gen[alias].add(canon)

    for n in norms:
        words = n.split()
        m = re.match(r"^(.*) institute of technology$", n)
        if m: add(m.group(1) + " tech", n)
        m = re.match(r"^(.*) state university$", n)
        if m: add(m.group(1) + " state", n)
        m = re.match(r"^university of (.+)$", n)
        if m:
            rest = [w for w in m.group(1).split() if w not in STOP]
            if 1 <= len(rest) <= 3: add("u" + "".join(w[0] for w in rest), n)
        if n.startswith("the "): add(n[4:], n)
        sig = [w for w in words if w not in STOP and len(w) > 1]
        if 2 <= len(sig) <= 4 and any(k in n for k in ("university", "institute", "college", "corporation")):
            ac = "".join(w[0] for w in sig)
            if len(ac) >= 2: add(ac, n)

    # Curated system rollups — only when the system canonical actually exists.
    for canon, aliases in KNOWN_SYSTEMS.items():
        if canon in norms:
            for a in aliases:
                add(a, canon)

    safe = {a: list(c)[0] for a, c in gen.items() if len(c) == 1 and a not in norms and a not in have}
    sys.stderr.write(f"generated {len(gen)} candidates, {len(safe)} safe & unique\n")
    if args.dry_run:
        for a in sorted(safe)[:40]: sys.stderr.write(f"  {a!r} -> {safe[a]}\n")
        return
    items = list(safe.items())
    for i in range(0, len(items), 500):
        vals = ",".join("('%s','%s','auto-generated pattern alias')" %
                        (a.replace("'", "''"), c.replace("'", "''")) for a, c in items[i:i + 500])
        run("insert into employer_benefit_aliases (alias_norm,canonical_norm,note) values "
            + vals + " on conflict (alias_norm) do nothing;")
    sys.stderr.write("done: " + str(run("select count(*) from employer_benefit_aliases;")) + "\n")

if __name__ == "__main__":
    main()

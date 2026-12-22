#!/usr/bin/env bash
# Mac Mini — one command: kill stuck sprint, install all scripts, verify token, start turbo.
# Run:  bash macmini_bootstrap.sh
# Or:   curl -fsSL 'https://raw.githubusercontent.com/jmperezuclagt/policyblackbox/main/supabase/scripts/macmini_bootstrap.sh' | bash
set -euo pipefail

REPO="${REPO:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/policyblackbox}"
export REPO
SCRIPTS="$REPO/supabase/scripts"
OUT="$REPO/supabase/chrome_agent_out"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "$SCRIPTS")"

echo "== Mac Mini SPD turbo bootstrap =="
echo "REPO=$REPO"

if [[ ! -d "$REPO" ]]; then
  echo "ERROR: repo not found at $REPO"
  exit 1
fi
mkdir -p "$SCRIPTS" "$OUT"

echo "== 1) Stop stuck sprint =="
pkill -f spd_sprint_watchdog 2>/dev/null || true
pkill -f spd_3day_orchestrator 2>/dev/null || true
pkill -f spd_master_scraper 2>/dev/null || true
pkill -f turbo_slice 2>/dev/null || true
sleep 2
rm -f "$OUT/spd_sprint.lock"

echo "== 2) Load token =="
ENV_FILE="$REPO/.env.local"
if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: missing $ENV_FILE — create it with SUPABASE_MGMT_TOKEN=sbp_..."
  exit 1
fi
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a
unset SB_TOKEN 2>/dev/null || true
export SB_TOKEN="${SUPABASE_MGMT_TOKEN:-${SB_TOKEN:-}}"
if [[ -z "$SB_TOKEN" ]]; then
  echo "ERROR: SUPABASE_MGMT_TOKEN not set in .env.local"
  exit 1
fi

echo "== 3) Verify Supabase token =="
TOKEN_CHECK="$(curl -s --max-time 30 -X POST \
  "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query" \
  -H "Authorization: Bearer $SB_TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary '{"query":"select 1 as ok"}' || true)"
if [[ "$TOKEN_CHECK" != *'"ok":1'* && "$TOKEN_CHECK" != *'"ok": 1'* ]]; then
  echo "ERROR: token check failed: $TOKEN_CHECK"
  exit 1
fi
echo "token OK"

QUEUE="$(curl -s --max-time 60 -X POST \
  "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query" \
  -H "Authorization: Bearer $SB_TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary '{"query":"select count(*) filter (where coalesce(scrape_attempted,false))::int as attempted, count(*) filter (where not coalesce(scrape_attempted,false))::int as remaining from employer_benefit_master where (resolved_source in ('\''formula'\'','\''no_data'\'') or resolved_source is null)"}')"
echo "queue before start: $QUEUE"

install_from_repo_or_embed() {
  local name="$1"
  local dest="$2"
  if [[ -f "$HERE/$name" && "$HERE" != "$SCRIPTS" ]]; then
    cp "$HERE/$name" "$dest"
    echo "  copied $name from repo"
    return
  fi
  if [[ -f "$SCRIPTS/$name" && "$name" != "$(basename "$dest")" ]]; then
    cp "$SCRIPTS/$name" "$dest"
    echo "  copied existing $name"
    return
  fi
  echo "  embedding $name"
  case "$name" in
    claim_ranked_batch_standalone.py)
      cat > "$dest" << 'PYEOF'
#!/usr/bin/env python3
from __future__ import annotations
import argparse, json, os, subprocess, sys, time
from pathlib import Path
SB_URL = "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query"
def load_env_local():
    p = Path(__file__).resolve().parent.parent.parent / ".env.local"
    if not p.exists(): return
    for line in p.read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k,v=line.split("=",1); os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))
def sb_token(): return os.environ.get("SB_TOKEN") or os.environ.get("SUPABASE_MGMT_TOKEN")
def _sb_query(sql, tok):
    p = subprocess.run(["curl","-s","--max-time","115","-X","POST",SB_URL,"-H",f"Authorization: Bearer {tok}","-H","Content-Type: application/json","--data-binary",json.dumps({"query":sql})], capture_output=True, text=True)
    try: return json.loads(p.stdout)
    except Exception: sys.exit(f"bad API: {p.stdout[:400]}")
def pull_unverified_master(limit, high_likelihood_only, *, require_headcount=True, skip_attempted=True):
    tok = sb_token()
    if not tok: sys.exit("set SB_TOKEN")
    clauses = ["(resolved_source in ('formula','no_data') or resolved_source is null)"]
    if skip_attempted: clauses.append("coalesce(scrape_attempted, false) = false")
    if require_headcount: clauses.append("employee_count is not null")
    if high_likelihood_only: clauses.append("coverage_likelihood_tier = 'high'")
    where = "where " + " and ".join(clauses)
    page, out, offset = min(int(limit), 200), [], 0
    while len(out) < int(limit):
        take = min(page, int(limit)-len(out))
        sql = ("select id, employer_name, employer_name_norm, carrier_name, employee_count, state, resolved_source, coverage_likelihood_tier "
               f"from employer_benefit_master {where} order by employee_count desc nulls last, id asc offset {offset} limit {take}")
        data = _sb_query(sql, tok)
        if not isinstance(data, list): sys.exit(f"bad response: {data}")
        if not data: break
        for r in data:
            out.append({"id":r.get("id"),"employer_name":r.get("employer_name"),"carrier_name":r.get("carrier_name"),
                "employee_count":r.get("employee_count"),"state":r.get("state"),"resolved_source":r.get("resolved_source"),
                "coverage_likelihood_tier":r.get("coverage_likelihood_tier"),"candidate_url":None,"queue":"master_unverified","needs_rediscover":True})
        offset += len(data)
        if len(data) < take: break
    return out
def mark_scrape_attempted(ids, tok):
    ids = [int(i) for i in ids if i is not None]
    for i in range(0, len(ids), 150):
        chunk = ids[i:i+150]; id_list = ",".join(str(x) for x in chunk)
        _sb_query(f"update employer_benefit_master set scrape_attempted=true where id in ({id_list});", tok)
        time.sleep(0.15)
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--total", type=int, default=200)
    ap.add_argument("--workers", type=int, default=5)
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--high-likelihood-only", action="store_true")
    ap.add_argument("--include-null-headcount", action="store_true")
    args = ap.parse_args()
    load_env_local(); tok = sb_token()
    if not tok: sys.exit("set SUPABASE_MGMT_TOKEN")
    rows = pull_unverified_master(args.total, args.high_likelihood_only, require_headcount=not args.include_null_headcount)
    if not rows: print("0"); return
    out_dir = Path(args.out_dir); out_dir.mkdir(parents=True, exist_ok=True)
    for p in out_dir.glob("slice_*.jsonl"): p.unlink()
    workers = max(1, args.workers)
    buckets = [[] for _ in range(workers)]
    for i,r in enumerate(rows): buckets[i % workers].append(r)
    for i,bucket in enumerate(buckets):
        path = out_dir / f"slice_{i}.jsonl"
        with open(path,"w",encoding="utf-8") as f:
            for r in bucket: f.write(json.dumps(r, ensure_ascii=False)+"\n")
        print(f"wrote {path} ({len(bucket)} rows)", file=sys.stderr)
    mark_scrape_attempted([r["id"] for r in rows if r.get("id") is not None], tok)
    print(f"claimed {len(rows)}; top={rows[0].get('employee_count')} {rows[0].get('employer_name')}", file=sys.stderr)
    print(len(rows))
if __name__ == "__main__": main()
PYEOF
      ;;
    turbo_slice.py)
      cat > "$dest" << 'PYEOF'
#!/usr/bin/env python3
from __future__ import annotations
import argparse, json, sys
from pathlib import Path
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True); ap.add_argument("--out", required=True)
    args = ap.parse_args()
    inp, out = Path(args.input), Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    n = 0
    with out.open("a", encoding="utf-8") as ofh, inp.open() as ifh:
        for line in ifh:
            if not line.strip(): continue
            r = json.loads(line)
            ofh.write(json.dumps({**{k:v for k,v in r.items() if k!="page_text_preview"},
                "status":"no_url","recovery_path":None,"final_url":None,"text_chars":0,
                "heuristic":None,"llm":None,"resolved_life":None,"resolved_source":None,
                "carrier_guess":None}, ensure_ascii=False)+"\n")
            n += 1
    sys.stderr.write(f"turbo_slice wrote {n} rows\n")
if __name__ == "__main__": main()
PYEOF
      ;;
    spd_3day_orchestrator.py)
      cat > "$dest" << 'PYEOF'
#!/usr/bin/env python3
from __future__ import annotations
import fcntl, os, subprocess, sys, time
from pathlib import Path
HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "chrome_agent_out"
SLICES = OUT / "slices"
LOCK_PATH = OUT / "spd_sprint.lock"
def env_int(name, default):
    try: return int(os.environ.get(name) or default)
    except ValueError: return default
def acquire_lock():
    OUT.mkdir(parents=True, exist_ok=True)
    fh = open(LOCK_PATH, "w")
    try: fcntl.flock(fh, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError: sys.exit(f"another sprint holds {LOCK_PATH}")
    fh.write(str(os.getpid())+"\n"); fh.flush(); return fh
def main():
    lock_fh = acquire_lock()
    total, workers = env_int("TOTAL", 400), env_int("WORKERS", 10)
    concurrency = env_int("CONCURRENCY", 2)
    delay = float(os.environ.get("DELAY") or "0.5")
    job_postings = os.environ.get("JOB_POSTINGS", "0") == "1"
    rediscover = os.environ.get("SPD_REDISCOVER", "0") == "1"
    include_null = os.environ.get("INCLUDE_NULL_HEADCOUNT", "1") == "1"
    turbo = os.environ.get("SPD_TURBO_FAST", "1") == "1"
    SLICES.mkdir(parents=True, exist_ok=True)
    master = OUT / "spd_ranked_master.jsonl"; master.touch(exist_ok=True)
    env = os.environ.copy(); wave = 0
    try:
        while True:
            wave += 1
            print(f"\n======== wave {wave}: claim {total} / {workers} workers turbo={turbo} ========", flush=True)
            cmd = [sys.executable, str(HERE / "claim_ranked_batch.py"), "--total", str(total), "--workers", str(workers), "--out-dir", str(SLICES)]
            if include_null: cmd.append("--include-null-headcount")
            claim = subprocess.run(cmd, cwd=str(HERE), env=env, capture_output=True, text=True)
            if claim.stderr: sys.stderr.write(claim.stderr)
            if claim.returncode != 0: time.sleep(60); continue
            claimed = int((claim.stdout or "0").strip().splitlines()[-1])
            if claimed <= 0: print("queue empty — done", flush=True); break
            print(f"claimed {claimed} employers", flush=True)
            procs = []
            for i in range(workers):
                sp = SLICES / f"slice_{i}.jsonl"
                if not sp.exists() or sp.stat().st_size == 0: continue
                wo, wl = OUT / f"spd_ranked_w{i}.jsonl", OUT / f"spd_ranked_w{i}.log"
                wo.write_text("")
                if turbo:
                    run = [sys.executable, str(HERE / "turbo_slice.py"), "--input", str(sp), "--out", str(wo)]
                else:
                    run = [sys.executable, str(HERE / "spd_master_scraper.py"), "--input", str(sp), "--concurrency", str(concurrency),
                           "--per-domain-delay", str(delay), "--out", str(wo), "--archive-dir", str(OUT / "spd_archive"), "--resume"]
                    if rediscover: run.append("--rediscover")
                    if job_postings: run.append("--job-postings")
                lf = open(wl, "w"); p = subprocess.Popen(run, cwd=str(HERE), env=env, stdout=lf, stderr=subprocess.STDOUT)
                procs.append(p); print(f"  worker {i} pid={p.pid}", flush=True)
            print(f"waiting on {len(procs)} workers…", flush=True)
            for p in procs: p.wait()
            with master.open("a") as mfh:
                for i in range(workers):
                    w = OUT / f"spd_ranked_w{i}.jsonl"
                    if w.exists() and w.stat().st_size > 0:
                        t = w.read_text(); mfh.write(t if t.endswith("\n") else t+"\n"); w.rename(OUT / f"spd_ranked_w{i}_wave{wave}.jsonl")
            print(f"wave {wave} done master_lines={sum(1 for _ in master.open())}", flush=True)
    finally:
        try: fcntl.flock(lock_fh, fcntl.LOCK_UN); lock_fh.close()
        except Exception: pass
if __name__ == "__main__":
    ep = HERE.parent.parent / ".env.local"
    if ep.exists():
        for line in ep.read_text().splitlines():
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                k,v=line.split("=",1); os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))
    if not os.environ.get("SB_TOKEN") and os.environ.get("SUPABASE_MGMT_TOKEN"):
        os.environ["SB_TOKEN"] = os.environ["SUPABASE_MGMT_TOKEN"]
    main()
PYEOF
      ;;
    spd_sprint_watchdog.sh)
      cat > "$dest" << 'SHEOF'
#!/usr/bin/env bash
set -uo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
OUT="$(cd ../chrome_agent_out && pwd)"
mkdir -p "$OUT"
LOG="$OUT/spd_ranked_runner.out"
echo $$ > "$OUT/spd_sprint_watchdog.pid"
if [[ -f "$ROOT/.env.local" ]]; then set -a; source "$ROOT/.env.local"; set +a; fi
unset SB_TOKEN 2>/dev/null || true
export SB_TOKEN="${SUPABASE_MGMT_TOKEN:-${SB_TOKEN:-}}"
export TOTAL="${TOTAL:-400}"
export WORKERS="${WORKERS:-10}"
export SPD_TURBO_FAST="${SPD_TURBO_FAST:-1}"
export JOB_POSTINGS="${JOB_POSTINGS:-0}"
export SPD_REDISCOVER="${SPD_REDISCOVER:-0}"
export INCLUDE_NULL_HEADCOUNT="${INCLUDE_NULL_HEADCOUNT:-1}"
while true; do
  echo "=== $(date) watchdog WORKERS=$WORKERS TURBO=$SPD_TURBO_FAST ===" >> "$LOG"
  if command -v caffeinate >/dev/null 2>&1; then
    caffeinate -dims python3 -u spd_3day_orchestrator.py >> "$LOG" 2>&1
  else
    python3 -u spd_3day_orchestrator.py >> "$LOG" 2>&1
  fi
  echo "=== $(date) orchestrator exited — restart 20s ===" >> "$LOG"
  sleep 20
done
SHEOF
      ;;
  esac
}

echo "== 4) Install scripts =="
install_from_repo_or_embed "claim_ranked_batch_standalone.py" "$SCRIPTS/claim_ranked_batch.py"
install_from_repo_or_embed "turbo_slice.py" "$SCRIPTS/turbo_slice.py"
install_from_repo_or_embed "spd_3day_orchestrator.py" "$SCRIPTS/spd_3day_orchestrator.py"
install_from_repo_or_embed "spd_sprint_watchdog.sh" "$SCRIPTS/spd_sprint_watchdog.sh"
chmod +x "$SCRIPTS/turbo_slice.py" "$SCRIPTS/spd_3day_orchestrator.py" "$SCRIPTS/spd_sprint_watchdog.sh" "$SCRIPTS/claim_ranked_batch.py"

echo "== 5) Start watchdog in background =="
cd "$SCRIPTS"
nohup bash spd_sprint_watchdog.sh >> "$OUT/spd_ranked_runner.out" 2>&1 &
WD_PID=$!
echo "watchdog pid=$WD_PID"
sleep 20

echo "== 6) Log tail =="
tail -20 "$OUT/spd_ranked_runner.out"

if grep -q "wave 1 done" "$OUT/spd_ranked_runner.out" 2>/dev/null; then
  echo ""
  echo "SUCCESS: wave 1 completed. Sprint is running."
elif grep -q "waiting on" "$OUT/spd_ranked_runner.out" 2>/dev/null; then
  echo ""
  echo "WARN: still on 'waiting on workers' — check log above."
else
  echo ""
  echo "Check log: tail -f $OUT/spd_ranked_runner.out"
fi

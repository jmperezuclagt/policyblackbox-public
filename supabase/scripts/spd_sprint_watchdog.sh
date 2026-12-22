#!/usr/bin/env bash
# Keep the 3-day orchestrator alive. Restart if it exits.
set -uo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
OUT="$(cd ../chrome_agent_out && pwd)"
mkdir -p "$OUT"
LOG="$OUT/spd_ranked_runner.out"
PIDFILE="$OUT/spd_sprint_watchdog.pid"
echo $$ > "$PIDFILE"

# Always load secrets here so nohup/screen jobs don't lose the token.
if [[ -f "$ROOT/.env.local" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env.local"
  set +a
fi
export SB_TOKEN="${SUPABASE_MGMT_TOKEN:-${SB_TOKEN:-}}"

export TOTAL="${TOTAL:-240}"
export WORKERS="${WORKERS:-12}"
export CONCURRENCY="${CONCURRENCY:-2}"
export DELAY="${DELAY:-1.0}"
export JOB_POSTINGS="${JOB_POSTINGS:-1}"
export SPD_SEARCH_LIMIT="${SPD_SEARCH_LIMIT:-4}"

while true; do
  echo "=== $(date) watchdog WORKERS=$WORKERS JOB_POSTINGS=$JOB_POSTINGS ===" >> "$LOG"
  if command -v caffeinate >/dev/null 2>&1; then
    caffeinate -dims python3 -u spd_3day_orchestrator.py >> "$LOG" 2>&1
  else
    python3 -u spd_3day_orchestrator.py >> "$LOG" 2>&1
  fi
  rc=$?
  echo "=== $(date) orchestrator exited rc=$rc — restart in 20s ===" >> "$LOG"
  sleep 20
done

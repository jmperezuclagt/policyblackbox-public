#!/usr/bin/env bash
# 3-day sprint — ~450k ranked employers.
# Need ≈ 450000/(3*24) ≈ 6250 employers/hour.
#
# 25 workers × 4 concurrency = 100 browser slots (Mac Mini class RAM).
# Search: Brave → Google → Bing → Wikipedia. Job postings ON (tier ≤3 tags).
# Uses spd_sprint_watchdog.sh → lock + caffeinate + auto-restart.
# Keep Mac plugged in + awake. Log: ../chrome_agent_out/spd_ranked_runner.out
#
# Start in background:
#   screen -dmS spd_sprint ./run_spd_3day.sh
set -uo pipefail
cd "$(dirname "$0")"
export TOTAL="${TOTAL:-500}"
export WORKERS="${WORKERS:-25}"
export CONCURRENCY="${CONCURRENCY:-4}"
export DELAY="${DELAY:-0.8}"
export MAX_WAVES="${MAX_WAVES:-0}"
export JOB_POSTINGS="${JOB_POSTINGS:-1}"
export SPD_SEARCH_LIMIT="${SPD_SEARCH_LIMIT:-4}"
echo "3-DAY SPRINT $(date): TOTAL=$TOTAL WORKERS=$WORKERS CONCURRENCY=$CONCURRENCY DELAY=$DELAY JOB_POSTINGS=$JOB_POSTINGS"
exec ./spd_sprint_watchdog.sh

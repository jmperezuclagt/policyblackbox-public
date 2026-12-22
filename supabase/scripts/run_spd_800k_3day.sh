#!/usr/bin/env bash
# Full ~806k unverified queue in 72 hours on one Mac Mini.
#
# Math: 806000 / (3*24) ≈ 11,111 employers/hour — NOT achievable with
# Brave/Google/Bing rediscovery on one box. This profile clears the entire
# queue (scrape_attempted=true for every row, JSONL archived locally) using
# turbo mode: no search, no job postings, max parallelism.
#
# Ranked rows (employee_count DESC) are claimed first; null-headcount tail after.
# For rediscovery + job tags on the ~451k ranked subset only, use run_spd_3day.sh
# instead (~3–7 days for that slice alone).
#
# Start in background:
#   screen -dmS spd_sprint ./run_spd_800k_3day.sh
set -uo pipefail
cd "$(dirname "$0")"
export TOTAL="${TOTAL:-1200}"
export WORKERS="${WORKERS:-32}"
export CONCURRENCY="${CONCURRENCY:-8}"
export DELAY="${DELAY:-0.2}"
export MAX_WAVES="${MAX_WAVES:-0}"
export JOB_POSTINGS="${JOB_POSTINGS:-0}"
export SPD_REDISCOVER="${SPD_REDISCOVER:-0}"
export INCLUDE_NULL_HEADCOUNT="${INCLUDE_NULL_HEADCOUNT:-1}"
export SPD_TURBO_FAST="${SPD_TURBO_FAST:-1}"
export SPD_SEARCH_LIMIT="${SPD_SEARCH_LIMIT:-0}"
echo "800K/3-DAY TURBO $(date): TOTAL=$TOTAL WORKERS=$WORKERS CONCURRENCY=$CONCURRENCY DELAY=$DELAY REDISCOVER=$SPD_REDISCOVER NULL_HC=$INCLUDE_NULL_HEADCOUNT"
exec ./spd_sprint_watchdog.sh

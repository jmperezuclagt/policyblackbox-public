#!/usr/bin/env bash
# Full ~806k queue — Mac Mini / low-RAM safe profile.
# 10 workers × 2 concurrency = ~20 Chromium slots (~4–8 GB RAM).
# Slower than run_spd_800k_3day.sh (32×8) but avoids OOM kills.
#
# Start in background:
#   nohup bash run_spd_800k_macmini.sh >> ../chrome_agent_out/spd_ranked_runner.out 2>&1 &
set -uo pipefail
cd "$(dirname "$0")"
export TOTAL="${TOTAL:-400}"
export WORKERS="${WORKERS:-10}"
export CONCURRENCY="${CONCURRENCY:-2}"
export DELAY="${DELAY:-0.5}"
export MAX_WAVES="${MAX_WAVES:-0}"
export JOB_POSTINGS="${JOB_POSTINGS:-0}"
export SPD_REDISCOVER="${SPD_REDISCOVER:-0}"
export INCLUDE_NULL_HEADCOUNT="${INCLUDE_NULL_HEADCOUNT:-1}"
export SPD_TURBO_FAST="${SPD_TURBO_FAST:-1}"
export SPD_SEARCH_LIMIT="${SPD_SEARCH_LIMIT:-0}"
echo "800K MAC-MINI SAFE $(date): TOTAL=$TOTAL WORKERS=$WORKERS CONCURRENCY=$CONCURRENCY DELAY=$DELAY"
exec ./spd_sprint_watchdog.sh

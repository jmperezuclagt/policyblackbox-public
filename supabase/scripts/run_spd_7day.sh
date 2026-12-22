#!/usr/bin/env bash
# 7-day sprint for ~450k ranked unverified employers.
#
# Math: 450000 / (7*24) ≈ 2680 employers/hour needed.
# Config below ≈ 15–20× browser slots vs early 5×3 setup, job-postings OFF
# (second pass later). Search order: Brave → Google → Bing → Wikipedia.
#
# Keep Mac awake / plugged in. Progress: ../chrome_agent_out/spd_ranked_runner.out
set -uo pipefail
cd "$(dirname "$0")"
export TOTAL="${TOTAL:-400}"
export WORKERS="${WORKERS:-20}"
export CONCURRENCY="${CONCURRENCY:-3}"
export DELAY="${DELAY:-1.2}"
export MAX_WAVES="${MAX_WAVES:-0}"
export JOB_POSTINGS="${JOB_POSTINGS:-0}"   # 0=faster (recommended for 7-day)
export SPD_SEARCH_LIMIT="${SPD_SEARCH_LIMIT:-4}"

echo "7-DAY SPRINT: TOTAL=$TOTAL WORKERS=$WORKERS CONCURRENCY=$CONCURRENCY DELAY=$DELAY JOB_POSTINGS=$JOB_POSTINGS"
exec ./spd_sprint_watchdog.sh

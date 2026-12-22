#!/usr/bin/env bash
# One-shot Mac Mini sprint start (16 GB safe: 10 workers × 2).
set -euo pipefail
cd "$(dirname "$0")"
pkill -f spd_sprint_watchdog 2>/dev/null || true
pkill -f spd_3day_orchestrator 2>/dev/null || true
pkill -f spd_master_scraper 2>/dev/null || true
rm -f ../chrome_agent_out/spd_sprint.lock
export TOTAL=400 WORKERS=10 CONCURRENCY=2 DELAY=0.5
export JOB_POSTINGS=0 SPD_REDISCOVER=0 INCLUDE_NULL_HEADCOUNT=1
nohup bash spd_sprint_watchdog.sh >> ../chrome_agent_out/spd_ranked_runner.out 2>&1 &
echo "started pid=$!"
sleep 8
tail -12 ../chrome_agent_out/spd_ranked_runner.out

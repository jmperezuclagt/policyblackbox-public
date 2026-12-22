#!/usr/bin/env bash
# Continuously scrape unverified employer_benefit_master rows largest → smallest
# by employee_count. Census has no named-employer list (~6M is aggregate-only);
# this uses the ~451k ranked unverified headcount universe in master.
#
# Usage:
#   ./run_spd_ranked_all.sh              # default batch 40
#   ./run_spd_ranked_all.sh 80           # batch size
#   MAX_BATCHES=10 ./run_spd_ranked_all.sh 40
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
OUT="$ROOT/supabase/chrome_agent_out"
BATCH="${1:-40}"
MAX_BATCHES="${MAX_BATCHES:-0}"  # 0 = run until queue empty
CONCURRENCY="${CONCURRENCY:-3}"
DELAY="${DELAY:-2.5}"

mkdir -p "$OUT/spd_archive"
touch "$OUT/spd_ranked_master.jsonl"
set -a
# shellcheck disable=SC1091
source "$ROOT/.env.local"
set +a
export SB_TOKEN="${SB_TOKEN:-$SUPABASE_MGMT_TOKEN}"

n=0
while true; do
  n=$((n + 1))
  if [[ "$MAX_BATCHES" != "0" && "$n" -gt "$MAX_BATCHES" ]]; then
    echo "hit MAX_BATCHES=$MAX_BATCHES — stopping"
    break
  fi
  echo ""
  echo "======== ranked batch $n (limit=$BATCH, largest→smallest) ========"
  before=$(wc -l < "$OUT/spd_ranked_master.jsonl" | tr -d ' ')
  python3 spd_master_scraper.py \
    --from-master-unverified \
    --rediscover \
    --job-postings \
    --limit "$BATCH" \
    --concurrency "$CONCURRENCY" \
    --per-domain-delay "$DELAY" \
    --out "$OUT/spd_ranked_master.jsonl" \
    --archive-dir "$OUT/spd_archive" \
    --resume \
    >> "$OUT/spd_ranked_master.log" 2>&1 || {
      echo "batch $n exited non-zero — see $OUT/spd_ranked_master.log"
      sleep 30
      continue
    }
  after=$(wc -l < "$OUT/spd_ranked_master.jsonl" 2>/dev/null || echo 0)
  added=$((after - before))
  echo "batch $n done: +$added rows (total $after). log: $OUT/spd_ranked_master.log"
  if [[ "$added" -eq 0 ]]; then
    echo "queue empty (no new rows) — finished ranked sweep"
    break
  fi
done

#!/usr/bin/env bash
# Ranked scrape: claim largest→smallest, run WORKERS scrapers in parallel.
#
# Defaults:
#   TOTAL=200  WORKERS=5  CONCURRENCY=3
# 7-day sprint (via run_spd_7day.sh):
#   TOTAL=400 WORKERS=20 CONCURRENCY=3 JOB_POSTINGS=0  → ~60 browser slots
#
# Usage:
#   ./run_spd_ranked_parallel.sh
#   ./run_spd_7day.sh
#   TOTAL=400 WORKERS=20 JOB_POSTINGS=0 ./run_spd_ranked_parallel.sh
set -uo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
OUT="$ROOT/supabase/chrome_agent_out"
SLICES="$OUT/slices"
TOTAL="${TOTAL:-200}"
WORKERS="${WORKERS:-5}"
CONCURRENCY="${CONCURRENCY:-3}"
DELAY="${DELAY:-2.0}"
MAX_WAVES="${MAX_WAVES:-0}"  # 0 = until queue empty
JOB_POSTINGS="${JOB_POSTINGS:-1}"  # 0 skips career-tag pass (much faster)
echo $$ > "$OUT/spd_ranked_runner.pid"

mkdir -p "$OUT/spd_archive" "$SLICES"
touch "$OUT/spd_ranked_master.jsonl"
set -a
# shellcheck disable=SC1091
source "$ROOT/.env.local"
set +a
export SB_TOKEN="${SB_TOKEN:-$SUPABASE_MGMT_TOKEN}"

wave=0
while true; do
  wave=$((wave + 1))
  if [[ "$MAX_WAVES" != "0" && "$wave" -gt "$MAX_WAVES" ]]; then
    echo "hit MAX_WAVES=$MAX_WAVES — stopping"
    break
  fi

  echo ""
  echo "======== wave $wave: claim $TOTAL across $WORKERS workers ========"
  claim_out=$(mktemp)
  if ! python3 claim_ranked_batch.py \
      --total "$TOTAL" \
      --workers "$WORKERS" \
      --out-dir "$SLICES" >"$claim_out" 2>>"$OUT/spd_ranked_runner.out"; then
    echo "claim failed — retry in 60s"
    sleep 60
    continue
  fi
  claimed=$(tail -1 "$claim_out" | tr -d '[:space:]')
  rm -f "$claim_out"
  if [[ -z "$claimed" || "$claimed" == "0" ]]; then
    echo "queue empty — finished ranked parallel sweep"
    break
  fi
  echo "claimed $claimed employers"

  pids=()
  for i in $(seq 0 $((WORKERS - 1))); do
    slice="$SLICES/slice_${i}.jsonl"
    [[ -f "$slice" ]] || continue
    lines=$(wc -l < "$slice" | tr -d ' ')
    [[ "$lines" -gt 0 ]] || continue
    worker_out="$OUT/spd_ranked_w${i}.jsonl"
    worker_log="$OUT/spd_ranked_w${i}.log"
    : > "$worker_out"
    : > "$worker_log"
    echo "  worker $i: $lines rows → $worker_out"
    JP_ARG=""
    if [[ "$JOB_POSTINGS" == "1" ]]; then
      JP_ARG="--job-postings"
    fi
    # shellcheck disable=SC2086
    python3 spd_master_scraper.py \
      --input "$slice" \
      --rediscover \
      $JP_ARG \
      --concurrency "$CONCURRENCY" \
      --per-domain-delay "$DELAY" \
      --out "$worker_out" \
      --archive-dir "$OUT/spd_archive" \
      --resume \
      >> "$worker_log" 2>&1 &
    pids+=($!)
  done

  echo "waiting on ${#pids[@]} workers: ${pids[*]}"
  fail=0
  for pid in "${pids[@]}"; do
    if ! wait "$pid"; then
      echo "worker pid $pid failed"
      fail=1
    fi
  done

  # Append each worker's wave output into the master jsonl, then rotate worker files.
  for i in $(seq 0 $((WORKERS - 1))); do
    w="$OUT/spd_ranked_w${i}.jsonl"
    [[ -s "$w" ]] || continue
    cat "$w" >> "$OUT/spd_ranked_master.jsonl"
    mv "$w" "$OUT/spd_ranked_w${i}_wave${wave}.jsonl"
  done

  total=$(wc -l < "$OUT/spd_ranked_master.jsonl" | tr -d ' ')
  echo "wave $wave done (fail=$fail). merged total lines=$total"
  date
done

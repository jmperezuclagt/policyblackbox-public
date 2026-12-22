#!/usr/bin/env bash
# Run all three chrome-agent queues with sensible defaults.
# Usage: ./run_all_queues.sh [limit_per_queue]
set -euo pipefail
cd "$(dirname "$0")"
LIMIT="${1:-25}"
OUT=../../chrome_agent_out
Q=../../chrome_agent_queues

python3 classify_manifest_urls.py --workers 20
python3 prioritize_placeholders.py

python3 chrome_benefit_agent.py \
  --input "$Q/http_404.jsonl" --out "$OUT/404_results.jsonl" \
  --mode 404 --limit "$LIMIT" --resume --concurrency 2

python3 chrome_benefit_agent.py \
  --input "$Q/http_403.jsonl" --out "$OUT/403_results.jsonl" \
  --mode 403 --limit "$LIMIT" --resume --concurrency 2

python3 chrome_benefit_agent.py \
  --input "$Q/placeholder_priority.jsonl" --out "$OUT/placeholder_results.jsonl" \
  --mode placeholder --limit "$LIMIT" --resume --concurrency 2

echo "Done. Results under $OUT"

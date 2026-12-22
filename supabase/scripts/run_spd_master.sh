#!/usr/bin/env bash
# Build + run the best SPD scraper queues.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
INV="$ROOT/source_inventories"
OUT="$ROOT/chrome_agent_out"
LIMIT="${1:-40}"

mkdir -p "$OUT/spd_archive"

echo "== Multi-employer database links =="
python3 spd_master_scraper.py \
  --links-csv "$INV/policyblackbox_links.csv" \
  --multi-employer-only \
  --prefer-pdf \
  --out "$OUT/spd_databases.jsonl" \
  --archive-dir "$OUT/spd_archive" \
  --resume --concurrency 3 --per-domain-delay 2.5

echo "== PDF-first pass over all known links (limit $LIMIT) =="
python3 spd_master_scraper.py \
  --links-csv "$INV/policyblackbox_links.csv" \
  --prefer-pdf \
  --out "$OUT/spd_all_links.jsonl" \
  --archive-dir "$OUT/spd_archive" \
  --limit "$LIMIT" \
  --resume --concurrency 4 --per-domain-delay 2.5

echo "Done. See $OUT/spd_*.jsonl"

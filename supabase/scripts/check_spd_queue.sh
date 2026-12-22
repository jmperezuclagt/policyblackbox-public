#!/usr/bin/env bash
# Quick queue stats (run from repo root or anywhere with .env.local).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
if [[ -f "$ROOT/.env.local" ]]; then set -a; source "$ROOT/.env.local"; set +a; fi
export SB_TOKEN="${SUPABASE_MGMT_TOKEN:-${SB_TOKEN:-}}"
curl -s --max-time 60 -X POST \
  "https://api.supabase.com/v1/projects/xkmluwbtzbpihlzvczdd/database/query" \
  -H "Authorization: Bearer $SB_TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary '{"query":"select count(*) filter (where coalesce(scrape_attempted,false))::int as attempted, count(*) filter (where not coalesce(scrape_attempted,false))::int as remaining, count(*)::int as total from employer_benefit_master where (resolved_source in ('\''formula'\'','\''no_data'\'') or resolved_source is null)"}'

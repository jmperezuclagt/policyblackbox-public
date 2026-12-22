#!/usr/bin/env bash
# Thin wrapper — use macmini_bootstrap.sh (same dir).
exec bash "$(dirname "$0")/macmini_bootstrap.sh" "$@"

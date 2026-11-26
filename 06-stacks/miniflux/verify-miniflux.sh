#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?Usage: $0 <feeds.example.com> [target-ip]}"
TARGET_IP="${2:-}"
CURL_OPTS=()
if [ -n "$TARGET_IP" ]; then
  CURL_OPTS=(--resolve "$HOST:443:$TARGET_IP")
fi

echo "=== Miniflux healthcheck endpoint ==="
curl -fsS "${CURL_OPTS[@]}" "https://$HOST/healthcheck"
echo
docker compose ps

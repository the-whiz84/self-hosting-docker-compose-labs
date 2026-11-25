#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?Usage: $0 <feeds.your-domain.example>}"

echo "=== Miniflux healthcheck endpoint ==="
curl -fsS "https://$HOST/healthcheck"
echo
docker compose ps

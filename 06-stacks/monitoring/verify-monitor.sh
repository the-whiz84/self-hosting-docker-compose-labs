#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?Usage: $0 <status.your-domain.example>}"

echo "=== Uptime Kuma tailnet status check ==="
curl -fsSI "https://$HOST:8443" | head -n 5
docker compose ps

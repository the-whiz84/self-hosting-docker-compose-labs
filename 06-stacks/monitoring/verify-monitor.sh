#!/usr/bin/env bash
set -euo pipefail

# Example: ./verify-monitor.sh lab-host.pony-chimera.ts.net
HOST="${1:?Usage: $0 <host.your-tailnet.ts.net>}"

echo "=== Uptime Kuma tailnet status check ==="
curl -fsSI "https://$HOST:9443" | head -n 5
docker compose ps

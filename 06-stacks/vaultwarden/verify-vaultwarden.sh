#!/usr/bin/env bash
set -euo pipefail

# Example: ./verify-vaultwarden.sh lab-host.pony-chimera.ts.net
HOST="${1:?Usage: $0 <host.your-tailnet.ts.net>}"

echo "=== Vaultwarden /alive check over tailnet ==="
curl -fsS "https://$HOST:8443/alive"
echo
docker compose ps

#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?Usage: $0 <vault.your-domain.example>}"

echo "=== Vaultwarden /alive check over tailnet ==="
curl -fsS "https://$HOST:8443/alive"
echo
docker compose ps

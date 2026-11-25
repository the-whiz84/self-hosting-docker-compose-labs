#!/usr/bin/env bash
set -euo pipefail

# Example: ./tailnet-tls-check.sh lab-host.pony-chimera.ts.net 8443
HOST="${1:?Usage: $0 <host.your-tailnet.ts.net> [port]}"
PORT="${2:-8443}"

echo "=== Request or renew Tailscale Let's Encrypt cert ==="
sudo tailscale cert "$HOST"

echo "=== Verify trusted TLS served on tailnet port $PORT ==="
echo | openssl s_client -servername "$HOST" \
  -connect "$HOST:$PORT" 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates

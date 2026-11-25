#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?Usage: $0 <private-host.your-domain.example>}"
PORT="${2:-8443}"

echo "=== Verify trusted TLS on tailnet-only service ==="
echo | openssl s_client -servername "$HOST" \
  -connect "$HOST:$PORT" 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates

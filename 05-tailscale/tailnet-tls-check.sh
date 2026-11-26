#!/usr/bin/env bash
set -euo pipefail

# Example: ./tailnet-tls-check.sh lab-host.pony-chimera.ts.net 8443
HOST="${1:?Usage: $0 <host.your-tailnet.ts.net> [port]}"
PORT="${2:-8443}"

echo "=== Request or renew Tailscale Let's Encrypt cert ==="
# Write to a temp dir so no private key lands in the lab folder.
TMP="$(mktemp -d)"
trap 'sudo rm -rf "$TMP"' EXIT
sudo tailscale cert --cert-file "$TMP/ts.crt" \
  --key-file "$TMP/ts.key" "$HOST"

echo "=== Verify trusted TLS served on tailnet port $PORT ==="
echo | openssl s_client -servername "$HOST" \
  -connect "$HOST:$PORT" 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates

echo "=== Strict curl (no -k) must verify the chain ==="
curl -sS -o /dev/null \
  -w "HTTP %{http_code} ssl_verify=%{ssl_verify_result}\n" \
  "https://$HOST:$PORT/"

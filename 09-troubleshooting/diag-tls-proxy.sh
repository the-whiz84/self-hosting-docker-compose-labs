#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:?Usage: $0 <host.your-domain.example>}"

echo "=== 1. DNS resolution ==="
dig +short "$DOMAIN"

echo "=== 2. Host ports 80/443 listening ==="
ss -tlnp | grep -E ':(80|443)\b' || true

echo "=== 3. TLS certificate check ==="
echo | openssl s_client -servername "$DOMAIN" \
  -connect "$DOMAIN:443" 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates || true

echo "=== 4. HTTP response headers ==="
curl -sSI "https://$DOMAIN" | head -n 10 || true

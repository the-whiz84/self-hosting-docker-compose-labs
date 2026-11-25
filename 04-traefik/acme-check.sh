#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:?Usage: $0 <whoami.your-domain.example>}"

echo "=== Verify acme.json permissions (must be 600) ==="
stat -c '%a %n' /srv/data/traefik/acme.json

echo "=== Inspect served TLS certificate ==="
echo | openssl s_client -servername "$DOMAIN" \
  -connect "$DOMAIN:443" 2>/dev/null \
  | openssl x509 -noout -issuer -subject -dates

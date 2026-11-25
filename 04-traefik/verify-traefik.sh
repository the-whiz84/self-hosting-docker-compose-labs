#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:?Usage: $0 <whoami.your-domain.example>}"

echo "=== HTTP -> HTTPS redirect check ==="
curl -sI "http://$DOMAIN" | grep -iE '^(HTTP/|location:)'

echo "=== HTTPS + Security Headers check ==="
curl -skI "https://$DOMAIN" | grep -iE \
  '^(HTTP/|strict-transport|x-content-type|x-frame)'

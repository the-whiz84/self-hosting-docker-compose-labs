#!/usr/bin/env bash
set -euo pipefail

NEW_IP="${1:?Usage: $0 <new-host-ip> <your-domain.example>}"
DOMAIN="${2:?Usage: $0 <new-host-ip> <your-domain.example>}"

echo "=== Smoke-test target host before flipping DNS ==="
curl -fsSI --resolve "$DOMAIN:443:$NEW_IP" "https://$DOMAIN" \
  | head -n 10

echo "=== Verify current public DNS TTL before cutover ==="
dig +noall +answer "$DOMAIN"

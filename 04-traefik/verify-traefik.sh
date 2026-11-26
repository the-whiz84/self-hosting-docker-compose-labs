#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:?Usage: $0 <whoami.domain.example> [target-ip]}"
TARGET="${2:-}"
RESOLVE=()
if [[ -n "$TARGET" ]]; then
  RESOLVE=(--resolve "$DOMAIN:80:$TARGET"
           --resolve "$DOMAIN:443:$TARGET")
fi

echo "=== HTTP -> HTTPS redirect check ==="
curl -sI "${RESOLVE[@]}" "http://$DOMAIN" \
  | grep -iE '^(HTTP/|location:)'

echo "=== HTTPS + Security Headers check ==="
curl -skI "${RESOLVE[@]}" "https://$DOMAIN" | grep -iE \
  '^(HTTP/|strict-transport|x-content-type|x-frame)'

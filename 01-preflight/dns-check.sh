#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${1:?Usage: $0 <your-domain.example>}"

echo "=== A Record ($DOMAIN) ==="
dig +short A "$DOMAIN"

echo "=== AAAA Record ($DOMAIN) ==="
dig +short AAAA "$DOMAIN"

echo "=== Wildcard Test (whoami.$DOMAIN) ==="
dig +short A "whoami.$DOMAIN"

echo "=== Local Resolver Status ==="
resolvectl status | sed -n '1,20p'

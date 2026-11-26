#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Publicly bound listening ports ==="
sudo ss -tlnp | awk '$4 ~ /^(0\.0\.0\.0|\*|\[::\]):/'

echo "=== 2. Secret file permissions (expect 600) ==="
sudo find /srv/stacks /srv/data/traefik /etc/restic \
  \( -name '.env' -o -name 'acme.json' -o -name '*.env' \) \
  -exec stat -c '%a %U:%G %n' {} + 2>/dev/null || true

echo "=== 3. Containers running as root? ==="
docker ps --format '{{.Names}}' | while read -r c; do
  u="$(docker inspect "$c" --format '{{.Config.User}}')"
  printf "%-26s user=%s\n" "$c" "${u:-root(default)}"
done

echo "=== 4. Tailscale node status ==="
tailscale status --self --peers=false

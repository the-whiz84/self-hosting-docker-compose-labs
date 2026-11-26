#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Stop and remove optional Dozzle stack ==="
if [ -d /srv/stacks/dozzle ]; then
  docker compose -f /srv/stacks/dozzle/compose.yaml down
fi

echo "=== 2. Reconcile Traefik without dashboard router ==="
cd /srv/stacks/traefik
docker compose -f compose.yaml -f compose-private.yaml up -d
rm -f /srv/stacks/traefik/compose-dashboard.yaml

echo "=== 3. Confirm active containers ==="
docker ps --format 'table {{.Names}}\t{{.Status}}'

#!/usr/bin/env bash
set -euo pipefail

echo "=== Traefik recent error/warn logs ==="
docker logs --tail 50 traefik 2>&1 \
  | grep -iE 'error|warn|acme|router' || true

echo "=== Containers attached to proxy network ==="
docker network inspect proxy \
  --format '{{range .Containers}}{{.Name}} {{end}}'
echo

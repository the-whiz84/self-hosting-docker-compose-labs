#!/usr/bin/env bash
set -euo pipefail

echo "=== Verify proxy network exists ==="
docker network inspect proxy \
  --format '{{.Name}} (internal={{.Internal}})'

echo "=== Verify cache service responds ==="
docker compose -f network-demo.yaml exec -T cache \
  valkey-cli ping

echo "=== Verify internal network blocks outbound routing ==="
CID="$(docker compose -f network-demo.yaml ps -q cache)"
FMT='{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}'
INT_NET="$(docker inspect -f "$FMT" "$CID")"
docker network inspect "$INT_NET" \
  --format '{{.Name}} (internal={{.Internal}})'
docker compose -f network-demo.yaml exec -T cache \
  sh -c 'nc -zw2 1.1.1.1 53 && echo REACHABLE || echo BLOCKED'

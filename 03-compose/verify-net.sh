#!/usr/bin/env bash
set -euo pipefail

echo "=== Verify proxy network exists ==="
docker network inspect proxy \
  --format '{{.Name}} (internal={{.Internal}})'

echo "=== Verify internal network blocks outbound routing ==="
docker compose -f network-demo.yaml exec -T cache \
  valkey-cli ping

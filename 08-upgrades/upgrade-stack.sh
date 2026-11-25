#!/usr/bin/env bash
set -euo pipefail

STACK_DIR="${1:?Usage: $0 /srv/stacks/<stack>}"
cd "$STACK_DIR"

echo "=== 1. Validate compose config ==="
docker compose config -q

echo "=== 2. Pull pinned images ==="
docker compose pull

echo "=== 3. Recreate containers ==="
docker compose up -d

echo "=== 4. Verify container health ==="
docker compose ps

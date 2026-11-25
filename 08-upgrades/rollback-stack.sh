#!/usr/bin/env bash
set -euo pipefail

STACK_DIR="${1:?Usage: $0 /srv/stacks/<stack>}"
PREV_COMMIT="${2:-HEAD~1}"
cd "$STACK_DIR"

echo "=== Revert compose.yaml to $PREV_COMMIT ==="
git checkout "$PREV_COMMIT" -- compose.yaml

echo "=== Pull previous pinned image and recreate ==="
docker compose pull
docker compose up -d
docker compose ps

#!/usr/bin/env bash
set -euo pipefail

CONTAINER="${1:?Usage: $0 <container-name>}"

echo "=== Exit code, OOM status, and restart count ==="
FMT='Status={{.State.Status}} Exit={{.State.ExitCode}} '
FMT+='OOM={{.State.OOMKilled}} Restarts={{.RestartCount}}'
docker inspect "$CONTAINER" --format "$FMT"

echo "=== Recent container logs ==="
docker logs --tail 40 "$CONTAINER"

echo "=== Kernel OOM messages (if any) ==="
sudo dmesg -T | grep -i 'killed process' | tail -n 5 || true

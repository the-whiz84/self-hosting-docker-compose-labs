#!/usr/bin/env bash
set -euo pipefail

CONTAINER="${1:?Usage: $0 <container-name>}"

echo "=== Container mounts ==="
FMT='{{range .Mounts}}{{.Type}} {{.Source}} -> '
FMT+='{{.Destination}} (rw={{.RW}}){{"\n"}}{{end}}'
docker inspect "$CONTAINER" --format "$FMT"

echo "=== Host /srv/data ownership ==="
stat -c '%U:%G %a %n' /srv/data/* 2>/dev/null || true

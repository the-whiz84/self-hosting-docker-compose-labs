#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-/tmp/restic-restore-drill}"
rm -rf "$TARGET"
mkdir -p "$TARGET"

echo "=== Restore latest snapshot to $TARGET ==="
restic restore latest --target "$TARGET"

echo "=== Verify restored stack files and DB dump ==="
ls -lh "$TARGET/srv/backups/staging"
test -s "$TARGET/srv/backups/staging/miniflux.pg.dump"

echo "=== Verify Restic repository integrity (read 5% data) ==="
restic check --read-data-subset=5%

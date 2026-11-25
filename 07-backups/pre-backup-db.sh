#!/usr/bin/env bash
set -euo pipefail

STAGE_DIR="/srv/backups/staging"
mkdir -p "$STAGE_DIR"

echo "=== Consistent PostgreSQL dump (Miniflux) ==="
docker compose -f /srv/stacks/miniflux/compose.yaml \
  exec -T db \
  pg_dump -U miniflux -Fc miniflux \
  > "$STAGE_DIR/miniflux.pg.dump"

test -s "$STAGE_DIR/miniflux.pg.dump"

if [ -f /srv/data/vaultwarden/db.sqlite3 ]; then
  echo "=== Consistent SQLite online backup (Vaultwarden) ==="
  sqlite3 /srv/data/vaultwarden/db.sqlite3 \
    ".backup '$STAGE_DIR/vaultwarden.sqlite3'"
  test -s "$STAGE_DIR/vaultwarden.sqlite3"
fi

ls -lh "$STAGE_DIR"

#!/usr/bin/env bash
set -euo pipefail

# Expects RESTIC_REPOSITORY and RESTIC_PASSWORD in environment.
/usr/local/bin/pre-backup-db.sh

restic backup \
  --tag selfhost-nightly \
  --exclude '/srv/data/miniflux-pg' \
  --exclude '/srv/data/postgres' \
  /srv/stacks \
  /srv/backups/staging \
  /srv/data/traefik

restic forget \
  --keep-daily 7 \
  --keep-weekly 4 \
  --keep-monthly 6 \
  --prune

restic snapshots --latest 3

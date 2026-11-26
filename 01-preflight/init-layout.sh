#!/usr/bin/env bash
set -euo pipefail

OPS_USER="${OPS_USER:-${SUDO_USER:-$USER}}"

sudo install -d -m 0750 -o "$OPS_USER" -g "$OPS_USER" \
  /srv/stacks \
  /srv/data \
  /srv/backups \
  /srv/backups/staging

sudo install -d -m 0750 -o "$OPS_USER" -g "$OPS_USER" \
  /srv/stacks/traefik \
  /srv/stacks/traefik/dynamic \
  /srv/data/traefik

ls -ld /srv/stacks /srv/data /srv/backups /srv/backups/staging

#!/usr/bin/env bash
set -euo pipefail

OPS_USER="${OPS_USER:-ops}"

if ! id "$OPS_USER" >/dev/null 2>&1; then
  sudo adduser --disabled-password --gecos "" "$OPS_USER"
  sudo usermod --append --groups sudo "$OPS_USER"
fi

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

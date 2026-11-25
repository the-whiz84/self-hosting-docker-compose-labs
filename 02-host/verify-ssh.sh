#!/usr/bin/env bash
set -euo pipefail

echo "=== Validate sshd syntax ==="
sudo sshd -t

echo "=== Effective SSH security settings ==="
sudo sshd -T | grep -E \
  '^(permitrootlogin|passwordauthentication|allowusers)'

echo "=== Unattended upgrades timer ==="
systemctl is-enabled apt-daily-upgrade.timer

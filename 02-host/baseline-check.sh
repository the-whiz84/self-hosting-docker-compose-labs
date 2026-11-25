#!/usr/bin/env bash
set -euo pipefail

echo "=== Time sync ==="
timedatectl status | grep -E 'Local time|System clock|NTP service'

echo "=== Memory & Swap ==="
free -h

echo "=== Journald disk usage ==="
journalctl --disk-usage

echo "=== Failed systemd units ==="
systemctl --failed --no-pager

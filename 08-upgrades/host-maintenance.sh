#!/usr/bin/env bash
set -euo pipefail

echo "=== Apply Ubuntu 26.04 LTS security updates ==="
sudo apt-get update
sudo apt-get upgrade -y

echo "=== Docker disk usage BEFORE safe prune ==="
docker system df

# Safe: prunes unused images only (never touches data volumes).
docker image prune -af --filter "until=168h"

echo "=== Reboot required? ==="
if [ -f /var/run/reboot-required ]; then
  cat /var/run/reboot-required
else
  echo "No reboot required."
fi

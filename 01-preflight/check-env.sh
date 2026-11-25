#!/usr/bin/env bash
set -euo pipefail

echo "=== OS Release ==="
. /etc/os-release
printf "OS: %s (%s)\n" "$PRETTY_NAME" "$VERSION_CODENAME"

echo "=== Kernel & Architecture ==="
printf "Kernel: %s | Arch: %s\n" "$(uname -r)" "$(uname -m)"

echo "=== Memory ==="
free -h

echo "=== Root Disk ==="
df -h /

echo "=== Listening TCP/UDP Ports ==="
ss -tulpn

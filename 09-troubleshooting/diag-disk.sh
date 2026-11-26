#!/usr/bin/env bash
set -euo pipefail

echo "=== Filesystem space ==="
df -h / /srv 2>/dev/null || df -h /

echo "=== Inode usage ==="
df -i /

echo "=== Largest dirs under containerd, docker, and /srv ==="
sudo du -xhd1 /var/lib/containerd /var/lib/docker /srv \
  2>/dev/null | sort -h

echo "=== Docker usage summary ==="
docker system df

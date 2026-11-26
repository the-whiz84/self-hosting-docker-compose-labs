#!/usr/bin/env bash
set -euo pipefail

echo "=== Listening sockets (check for unintended 0.0.0.0 binds) ==="
sudo ss -tulpn

echo "=== DOCKER-USER iptables chain ==="
sudo iptables -S DOCKER-USER || true

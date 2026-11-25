#!/usr/bin/env bash
set -euo pipefail

TS_IP="$(tailscale ip -4)"
echo "Tailscale IP: $TS_IP"

echo "=== Confirm private port 8443 binds ONLY to Tailscale IP ==="
ss -tlnp | grep ':8443' || true

echo "=== Verify Tailscale ping works ==="
tailscale status --self

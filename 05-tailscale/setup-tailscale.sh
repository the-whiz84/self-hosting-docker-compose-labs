#!/usr/bin/env bash
set -euo pipefail

# Prerequisite: declare tag:server under tagOwners in Tailscale
# Admin Console -> Access controls before advertising tags.
curl -fsSL https://tailscale.com/install.sh | sh

echo "=== Join tailnet as tagged server (key expiry disabled) ==="
# Optional: add --hostname=<name> to set the MagicDNS host name.
sudo tailscale up --advertise-tags=tag:server

echo "=== Verify Tailscale IPv4 and MagicDNS (*.ts.net) FQDN ==="
tailscale ip -4
tailscale status --peers=false

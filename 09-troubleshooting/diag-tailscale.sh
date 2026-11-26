#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Tailscale NAT & DERP latency check ==="
tailscale netcheck

echo "=== 2. Peer connection mode (direct vs relay) ==="
tailscale status

echo "=== 3. MagicDNS vs. public DNS (DoH) check ==="
TS_FQDN="$(tailscale status --peers=false | awk 'NR==1 {print $3}')"
tailscale dns status | sed -n '/MagicDNS:/,/Search Domains:/p'
if [ -n "$TS_FQDN" ]; then
  M_IP="$(dig +short @100.100.100.100 "$TS_FQDN")"
  P_IP="$(dig +short @1.1.1.1 "$TS_FQDN")"
  echo "MagicDNS @100.100.100.100 -> ${M_IP:-NXDOMAIN}"
  echo "Public   @1.1.1.1         -> ${P_IP:-NXDOMAIN (DoH fails)}"
fi

echo "=== 4. UFW status ==="
sudo ufw status verbose

#!/usr/bin/env bash
set -euo pipefail

# Usage: ./verify-isolation.sh <host.your-tailnet.ts.net> [lan-ip]
TS_FQDN="${1:?Usage: $0 <host.your-tailnet.ts.net> [lan-ip]}"
PUB_IP="${2:-$(ip -4 route get 1.1.1.1 | awk '{print $7; exit}')}"
TS_IP="$(tailscale ip -4)"
echo "Tailscale IP: $TS_IP"
echo "LAN/public IP: $PUB_IP"

echo "=== Private ports 8443/9443 must bind ONLY to $TS_IP ==="
ss -tln | grep -E ':(8443|9443)\s'

echo "=== Tailnet request must answer (expect 200) ==="
curl -fsS -o /dev/null -w "%{http_code}\n" "https://$TS_FQDN:8443/"

echo "=== LAN/public request must be refused ==="
if curl -sk -m 5 -o /dev/null "https://$PUB_IP:8443/"; then
  echo "FAIL: :8443 answers on $PUB_IP"
  exit 1
fi
echo "PASS: :8443 refused on $PUB_IP"

echo "=== Tailscale self status ==="
tailscale status --peers=false

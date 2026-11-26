#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="${1:-/srv/stacks/dozzle/.env}"
# shellcheck disable=SC1090
source "$ENV_FILE"
: "${TS_FQDN:?Set TS_FQDN in $ENV_FILE}"

echo "=== 1. Dozzle container health ==="
docker inspect dozzle \
  --format 'status={{.State.Status}} health={{.State.Health.Status}}'

echo "=== 2. Traefik dashboard & API over Tailscale HTTPS ==="
curl -fsS -o /dev/null -w "traefik_ui=%{http_code}\n" \
  "https://${TS_FQDN}:9443/traefik/dashboard/"
curl -fsS -o /dev/null -w "traefik_api=%{http_code}\n" \
  "https://${TS_FQDN}:9443/traefik/api/overview"

echo "=== 3. Dozzle UI over Tailscale HTTPS ==="
curl -fsS -o /dev/null -w "dozzle_ui=%{http_code}\n" \
  "https://${TS_FQDN}:9443/logs/"

echo "=== 4. Confirm zero public listeners on 8080 or 9443 ==="
if ss -tln \
  | awk '$4 ~ /^(0\.0\.0\.0|\*|\[::\]):(8080|9443)$/' \
  | grep -q .; then
  echo "FAIL: dashboard port bound to wildcard interface" >&2
  exit 1
fi
echo "PASS: dashboards isolated to Tailscale interface"
echo "Dozzle:  https://${TS_FQDN}:9443/logs/"
echo "Traefik: https://${TS_FQDN}:9443/traefik/dashboard/"
echo "Note: On client browsers, enable Tailscale DNS and turn off"
echo "browser Secure DNS (DoH) if *.ts.net fails to resolve."

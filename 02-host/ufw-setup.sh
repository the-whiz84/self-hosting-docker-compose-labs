#!/usr/bin/env bash
set -euo pipefail

# Configure baseline UFW host policy.
# Keep SSH open until Tailscale access is verified in Chapter 5.
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp comment "SSH (restrict to tailscale0 in Ch 5)"
sudo ufw allow 80/tcp comment "Traefik HTTP ACME redirect"
sudo ufw allow 443/tcp comment "Traefik HTTPS"
sudo ufw --force enable
sudo ufw status verbose

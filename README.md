# Self-Hosting with Docker Compose: Companion Labs

Build and Operate a Private Linux Home Server with Ubuntu 26.04 LTS, Traefik, Tailscale, and Automated Backups. Working scripts, configurations, and environment templates for *Self-Hosting with Docker Compose* by Radu Chiriac.

Book hub, release updates, and errata: [https://the-whiz.dev/shdc](https://the-whiz.dev/shdc)

## Quick start

Clone the repository and check out the release tag matching your edition (`v1.0` once published):

```bash
git clone https://github.com/the-whiz84/self-hosting-docker-compose-labs.git
cd self-hosting-docker-compose-labs
git checkout v1.0
```

Each stack directory that needs secrets or host settings includes a visible `env.template` file (kept outside `.env*` gitignore rules so it is always visible and safe to track). Before running `docker compose` in a lab directory, copy `env.template` to `.env`, replace every placeholder value, and restrict permissions:

```bash
cp env.template .env
chmod 600 .env
# Edit .env and replace all placeholder values before starting the stack
```

For Chapter 7 Restic backups, copy `07-backups/restic-env.template` to `/etc/restic/restic.env` with `chmod 600` and replace the placeholder credentials.

## Tailscale tailnet setup for readers

Chapters 5 through 10 isolate SSH and private web apps on a Tailscale WireGuard mesh (`tailnet`). Example configurations in this repository use the book's lab tailnet, `pony-chimera.ts.net`. Create your own free tailnet and substitute your assigned `*.ts.net` domain in `.env` files as follows:

1. **Create a free Tailscale account.** Open `https://login.tailscale.com/start` and sign up with GitHub, Google, Microsoft, Apple, or an OIDC provider. Tailscale Personal is free for single-admin homelabs.
2. **Connect your admin workstation first.** Install the Tailscale client on your laptop or desktop and sign in so at least one admin device is on your tailnet before you restrict server SSH in Chapter 5.
3. **Enable MagicDNS and HTTPS certificates.** In the Tailscale Admin Console (`https://login.tailscale.com/admin/dns`), confirm **MagicDNS** is enabled, copy your assigned **Tailnet name** (for example, `your-tailnet.ts.net`), and click **Enable HTTPS** under **HTTPS Certificates** so `tailscaled` and Traefik v3 can provision trusted Let's Encrypt certificates for `<server-hostname>.<your-tailnet>.ts.net`.
4. **Declare `tagOwners` before joining the server.** Open **Access controls** (`https://login.tailscale.com/admin/acls`) and add the `tagOwners` block from `05-tailscale/policy.hujson` (`tag:server` and `tag:admin`) before running `sudo tailscale up --advertise-tags=tag:server`. Tagged server nodes automatically disable 180-day node key expiry.
5. **Set your server `.env` values.** After connecting your Ubuntu 26.04.1 LTS host in `05-tailscale/setup-tailscale.sh`, run `tailscale ip -4` and `tailscale status` to get your server IPv4 and `<hostname>.<your-tailnet>.ts.net` FQDN. Copy `env.template` to `.env` (`cp env.template .env && chmod 600 .env`) in `05-tailscale/`, `06-stacks/vaultwarden/`, and `06-stacks/monitoring/`, then replace `lab-host.pony-chimera.ts.net` and `TAILSCALE_IP` with your own values.

## Pinned software versions

| Component | Pinned Version | Official Docs |
| :-- | :-- | :-- |
| Host OS | Ubuntu 26.04.1 LTS ("Resolute Raccoon") | https://ubuntu.com/about/release-cycle |
| Container Engine | Docker Engine `29.10.0` | https://docs.docker.com/engine/release-notes/29/ |
| Compose CLI Plugin | Docker Compose `v5.8.0` (`docker compose`) | https://docs.docker.com/compose/releases/release-notes/ |
| Reverse Proxy & ACME TLS | Traefik `v3.7.19` (`traefik:v3.7.19`) | https://doc.traefik.io/traefik/ |
| Private Overlay Mesh | Tailscale `v1.104.6` | https://tailscale.com/changelog |
| Encrypted Backups | Restic `v0.20.0` | https://restic.readthedocs.io/en/stable/ |
| Relational Database | PostgreSQL `18.7` (`postgres:18.7-alpine`) | https://www.postgresql.org/support/versioning/ |
| In-Memory Cache | Valkey `9.2.0` (`valkey/valkey:9.2.0-alpine`) | https://valkey.io/documentation/ |
| Optional Reference App A (Ch 6.2) | Miniflux `v2.3.5` (`miniflux/miniflux:2.3.5`) | https://miniflux.app/docs/ |
| Optional Reference App B (Ch 6.3) | Vaultwarden `v1.37.5` (`vaultwarden/server:1.37.5`) | https://github.com/dani-garcia/vaultwarden/wiki |
| Optional Reference App C (Ch 6.4) | Uptime Kuma `v2.5.1` (`louislam/uptime-kuma:2.5.1`) | https://github.com/louislam/uptime-kuma/wiki |
| Diagnostic Test Service (Ch 4) | Traefik `whoami` (`traefik/whoami:v1.11`) | https://github.com/traefik/whoami |

## Chapter lab directories

| Lab | Chapter | Files | Expected Result |
| :-- | :-- | :-- | :-- |
| `01-preflight` | Ch 1 | `check-env.sh`, `dns-check.sh`, `init-layout.sh` | Confirms Ubuntu 26.04.1 LTS, resolves test DNS records, creates `/srv/{stacks,data,backups}` with `750` permissions |
| `02-host` | Ch 2 | `99-ops-ssh.conf`, `verify-ssh.sh`, `install-docker.sh`, `daemon.json`, `ufw-setup.sh`, `verify-ports.sh`, `baseline-check.sh` | Key-only SSH verified, Docker Engine `29.10.0` + Compose `v5.8.0` active, `DOCKER-USER` blocks unpublished container exposure, `systemctl --failed` empty |
| `03-compose` | Ch 3 | `compose.yaml`, `env.template`, `network-demo.yaml`, `verify-net.sh`, `storage-check.sh`, `healthcheck-demo.yaml` | `docker compose config` passes, `internal: true` isolates DB network, bind-mount UID/GID matches non-root user, `service_healthy` gates startup cleanly |
| `04-traefik` | Ch 4 | `traefik.yaml`, `compose.yaml`, `verify-traefik.sh`, `dynamic/tls.yaml`, `acme-check.sh`, `dynamic/middlewares.yaml`, `debug-traefik.sh` | `traefik:v3.7.19` redirects HTTP→HTTPS, issues valid Let's Encrypt staging then production cert (`acme.json` `600`), serves `whoami` with HSTS headers |
| `05-tailscale` | Ch 5 | `setup-tailscale.sh`, `traefik.yaml`, `compose-private.yaml`, `env.template`, `verify-isolation.sh`, `policy.hujson`, `tailnet-tls-check.sh` | Node joins tailnet (`pony-chimera.ts.net` in book labs) with key expiry disabled, private entrypoints (`:8443`, `:9443`) answer on Tailscale IP and refuse public IP, ACL tags isolate SSH, valid `*.ts.net` HTTPS verified |
| `06-stacks` | Ch 6 | `data-tier/{compose.yaml,env.template,verify-db.sh}`, `miniflux/{compose.yaml,env.template,verify-miniflux.sh}`, `vaultwarden/{compose.yaml,env.template,verify-vaultwarden.sh}`, `monitoring/{compose.yaml,env.template,verify-monitor.sh}` | PostgreSQL `18.7` (`/var/lib/postgresql` mount) + Valkey `9.2.0` healthy; Miniflux `v2.3.5` serves public HTTPS; Vaultwarden `v1.37.5` (`:8443`) + Uptime Kuma `v2.5.1` (`:9443`) serve tailnet-only `*.ts.net` HTTPS |
| `07-backups` | Ch 7 | `pre-backup-db.sh`, `restic-backup.sh`, `restic-env.template`, `restic-backup.service`, `restic-backup.timer`, `restore-drill.sh` | Consistent DB dumps succeed, Restic `v0.20.0` creates encrypted snapshot + prunes cleanly, systemd timer scheduled, clean-target restore drill verifies database row counts and app login |
| `08-upgrades` | Ch 8 | `pin-digests.sh`, `upgrade-stack.sh`, `rollback-stack.sh`, `host-maintenance.sh` | Digests pinned, 6-step upgrade succeeds cleanly, simulated rollback restores pre-upgrade state, safe host prune reclaims unused images without touching data volumes |
| `09-troubleshooting` | Ch 9 | `diag-container.sh`, `diag-tls-proxy.sh`, `diag-disk.sh`, `diag-tailscale.sh` | Each diagnostic script isolates injected faults (OOM/permission error, wrong Traefik network/port, disk runaway, DERP/DNS issue) cleanly |
| `10-audit` | Ch 10 | `security-audit.sh`, `migrate-checklist.sh` | Final audit prints clean pass summary across listening ports, secret file modes (`600`), Traefik opt-in isolation, and Tailscale posture; migration cutover checklist verified |

## License

Companion scripts, configuration files, and templates in this repository are licensed under the MIT License; see [LICENSE](LICENSE). Book prose and diagrams remain Copyright 2026 Radu Chiriac, all rights reserved.

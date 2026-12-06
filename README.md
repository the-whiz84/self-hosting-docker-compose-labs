# Self-Hosting with Docker Compose: Companion Labs

Build and Operate a Private Linux Home Server with Ubuntu 26.04 LTS, Traefik, Tailscale, and Automated Backups. Working scripts, configurations, and environment templates for *Self-Hosting with Docker Compose* by Radu Chiriac.

Book hub, release updates, and errata: [https://the-whiz.dev/shdc](https://the-whiz.dev/shdc)

Get the book: [Amazon (Kindle & paperback)](https://www.amazon.com/dp/B0GYVDX8NT?maas=maas_adg_A08D2C81532DA4D36C12B39C7B626770_afap_abs&ref_=aa_maas&tag=maas)

Lab errata & release alerts: [buttondown.com/the-whiz](https://buttondown.com/the-whiz)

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

## Free SSL certificates with Let's Encrypt

Chapter 4 issues free, automatically renewed 90-day TLS certificates from Let's Encrypt via Traefik v3. Choose the ACME challenge that matches your network topology:

1. **Public VPS with ports 80 and 443 open (ACME HTTP-01 — zero API tokens).** Point your domain's `A` / `AAAA` records directly to your server's public IP (disable proxy mode if using Cloudflare), replace `ops@example.com` and `whoami.example.com` in `04-traefik/`, and keep `httpChallenge.entryPoint: web` in `04-traefik/traefik.yaml`. Always run your first request against the Let's Encrypt **staging** `caServer` so configuration errors never burn production weekly rate limits. Once `acme-check.sh` shows the staging issuer, remove `caServer`, reset `acme.json` (`truncate -s 0 /srv/data/traefik/acme.json && chmod 600 /srv/data/traefik/acme.json`), and recreate Traefik to issue your trusted production certificate.
2. **Home server, private LAN, or CGNAT (ACME DNS-01 via free Cloudflare DNS — zero port forwarding).** Delegate your domain's DNS to Cloudflare's free tier, open `https://dash.cloudflare.com/profile/api-tokens`, and create a custom API token with a single permission: **Zone → DNS → Edit** scoped to your domain only. Store the token in `/srv/stacks/traefik/.env` (`chmod 600`) as `CF_DNS_API_TOKEN=<token>`, mount `env_file: [.env]` on Traefik, and replace `httpChallenge` with `dnsChallenge` (`provider: cloudflare`, `resolvers: ["1.1.1.1:53", "1.0.0.1:53"]`). Traefik proves domain ownership with a temporary `_acme-challenge` TXT record and obtains free host or wildcard certificates without opening port 80.
3. **No custom domain yet (Chapter 5 Tailscale `*.ts.net`).** If you only need private HTTPS for personal services, skip buying a domain and use Tailscale Personal's built-in Let's Encrypt HTTPS certificates (`<host>.<your-tailnet>.ts.net`) via Traefik v3's native `tailscale` resolver (Chapter 5.4).

## Tailscale tailnet setup for readers

Chapters 5 through 11 isolate SSH and private web apps on a Tailscale WireGuard mesh (`tailnet`). Example configurations in this repository use the book's lab tailnet, `pony-chimera.ts.net`. Create your own free tailnet and substitute your assigned `*.ts.net` domain in `.env` files as follows:

1. **Create a free Tailscale account.** Open `https://login.tailscale.com/start` and sign up with GitHub, Google, Microsoft, Apple, or an OIDC provider. Tailscale Personal is free for single-admin homelabs.
2. **Connect your admin workstation first.** Install the Tailscale client on your laptop or desktop and sign in so at least one admin device is on your tailnet before you restrict server SSH in Chapter 5.
3. **Enable MagicDNS and HTTPS certificates.** In the Tailscale Admin Console (`https://login.tailscale.com/admin/dns`), confirm **MagicDNS** is enabled, copy your assigned **Tailnet name** (for example, `your-tailnet.ts.net`), and click **Enable HTTPS** under **HTTPS Certificates** so `tailscaled` and Traefik v3 can provision trusted Let's Encrypt certificates for `<server-hostname>.<your-tailnet>.ts.net`.
4. **Declare `tagOwners` before joining the server.** Open **Access controls** (`https://login.tailscale.com/admin/acls`) and add the `tagOwners` block from `05-tailscale/policy.hujson` (`tag:server` and `tag:admin`) before running `sudo tailscale up --advertise-tags=tag:server`. Tagged server nodes automatically disable 180-day node key expiry.
5. **Set your server `.env` values.** After connecting your Ubuntu 26.04.1 LTS host in `05-tailscale/setup-tailscale.sh`, run `tailscale ip -4` and `tailscale status --peers=false` to get your server IPv4 and `<hostname>.<your-tailnet>.ts.net` FQDN. For Chapter 5, append the `TAILSCALE_IP` and `TS_FQDN` lines from `05-tailscale/env.template` to the existing `/srv/stacks/traefik/.env` (keep `chmod 600`), copy `05-tailscale/compose-private.yaml` next to the Chapter 4 `compose.yaml`, and start Traefik with `docker compose -f compose.yaml -f compose-private.yaml up -d`. For Chapter 6 (and optional Chapter 11), copy `env.template` to `.env` (`cp env.template .env && chmod 600 .env`) in `06-stacks/vaultwarden/`, `06-stacks/monitoring/`, and `11-dashboard/dozzle/`. In every file, replace `lab-host.pony-chimera.ts.net` and `TAILSCALE_IP` with your own values.
6. **Client DNS & browser `ERR_NAME_NOT_RESOLVED` fix (`*.ts.net`).** Tailscale `*.ts.net` `A`/`AAAA` records exist **only** inside Tailscale's private MagicDNS (`100.100.100.100`) and return `NXDOMAIN` on public resolvers (`1.1.1.1`, `8.8.8.8`, Quad9). If `https://<hostname>.<your-tailnet>.ts.net:8443` or `:9443` fails in your laptop/desktop browser with `ERR_NAME_NOT_RESOLVED`:
   - **Check OS Tailscale DNS first:** On macOS, use the official Tailscale GUI app (App Store or standalone `.pkg` — the Homebrew CLI formula lacks the macOS Network Extension needed for Split DNS), open **Tailscale menu → Settings… → DNS**, and ensure **Use Tailscale DNS** is enabled. Verify in Terminal with `dig +short @100.100.100.100 <hostname>.<your-tailnet>.ts.net` and `scutil --dns | grep -A4 ts.net` (if another VPN or encrypted DNS profile overrides `ts.net`, pause it or flush macOS DNS with `sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder`).
   - **Fix browser Secure DNS (DNS-over-HTTPS) across modern browsers:** All modern browsers ship built-in Secure DNS / DoH options that query public resolvers (`1.1.1.1`, `8.8.8.8`, Quad9) directly over HTTPS, bypassing OS Split DNS for `*.ts.net`. If `curl -fsSI https://<hostname>.<your-tailnet>.ts.net:8443/` works in Terminal while your browser shows `ERR_NAME_NOT_RESOLVED` / *Server Not Found*:
     - **Chromium browsers (Chrome, Brave, Edge, Helium, Vivaldi, Arc):** Open `chrome://settings/security`, scroll to **Use secure DNS**, toggle it **Off** (or set to OS default), then open `chrome://net-internals/#dns` and click **Clear host cache**.
     - **Firefox:** Open `about:preferences#privacy`, scroll to **DNS over HTTPS**, and either add `ts.net` under **Manage Exceptions** (keeps DoH active for all other sites) or select **Off**.
     - **Safari (macOS / iOS):** If **iCloud Private Relay** or a system DoH profile interferes with local `ts.net` resolution, verify **Use Tailscale DNS** is active in the Tailscale app or temporarily pause Private Relay for that network.
     - **Keep public DoH enabled everywhere:** Add `<tailscale-ipv4> <hostname>.<your-tailnet>.ts.net` to your workstation's `/etc/hosts` (browsers check `/etc/hosts` before issuing DoH queries), or use Chapter 4's Cloudflare DNS-01 certificate with an unproxied `A` record pointing `app.yourdomain.example` to your server's `100.x.y.z` Tailscale IP (resolves globally over public DoH while staying unreachable off-tailnet).

## Pinned software versions

| Component | Pinned Version | Official Docs URL |
| :-- | :-- | :-- |
| Host OS | Ubuntu 26.04.1 LTS ("Resolute Raccoon") | https://ubuntu.com/about/release-cycle |
| Container Engine | Docker Engine `29.10.1` | https://docs.docker.com/engine/release-notes/29/ |
| Compose CLI Plugin | Docker Compose `v5.8.0` (`docker compose`) | https://docs.docker.com/compose/releases/release-notes/ |
| Reverse Proxy & ACME TLS | Traefik `v3.7.19` (`traefik:v3.7.19`) | https://doc.traefik.io/traefik/ |
| Private Overlay Mesh | Tailscale `v1.104.7` (official `install.sh` APT package) | https://tailscale.com/changelog |
| Encrypted Backups | Restic `v0.20.0` | https://restic.readthedocs.io/en/stable/ |
| Relational Database | PostgreSQL `18.7` (`postgres:18.7-alpine`) | https://www.postgresql.org/support/versioning/ |
| In-Memory Cache | Valkey `9.2.0` (`valkey/valkey:9.2.0-alpine`) | https://valkey.io/documentation/ |
| Optional Reference App A (Ch 6.2) | Miniflux `v2.3.5` (`miniflux/miniflux:2.3.5`) | https://miniflux.app/docs/ |
| Optional Reference App B (Ch 6.3) | Vaultwarden `v1.37.5` (`vaultwarden/server:1.37.5`) | https://github.com/dani-garcia/vaultwarden/wiki |
| Optional Reference App C (Ch 6.4) | Uptime Kuma `v2.5.1` (`louislam/uptime-kuma:2.5.1-rootless`) | https://github.com/louislam/uptime-kuma/wiki |
| Optional Container & Log UI (Ch 11) | Dozzle `v11.5.0` (`amir20/dozzle:v11.5.0`) | https://dozzle.dev/ |
| Diagnostic Test Service (Ch 4) | Traefik `whoami` (`traefik/whoami:v1.11`) | https://github.com/traefik/whoami |

### Secondary & Comparison Versions Referenced in Manuscript

| Component | Version | Context | Official Docs / Source URL |
| :-- | :-- | :-- | :-- |
| SQLite CLI (Ubuntu APT) | `sqlite3` `3.46.1` | Ch 7 `.backup` & `PRAGMA integrity_check` | https://www.sqlite.org/changes.html |
| Ubuntu APT Restic (avoided) | `restic` `0.18.1` | Ch 7.2 contrast vs. pinned `v0.20.0` release binary | https://packages.ubuntu.com/resolute/restic |
| Valkey Patch Upgrade Target | `valkey/valkey:9.2.1-alpine` | Ch 8.1–8.3 upgrade and rollback walkthrough | https://valkey.io/documentation/ |
| Docker Socket Proxy (optional) | `Tecnativa/docker-socket-proxy` `v0.6.0` | Ch 4.2 & Ch 11.3 HTTP-level socket filter option | https://github.com/Tecnativa/docker-socket-proxy/releases/tag/v0.6.0 |
| Portainer CE (comparison) | `2.45.4` LTS | Ch 11.1 container UI comparison table | https://github.com/portainer/portainer/releases |
| Arcane (comparison) | `v3.1.1` | Ch 11.1 container UI comparison table | https://github.com/getarcaneapp/arcane/releases |
| Dockge (comparison) | `1.5.0` | Ch 11.1 container UI comparison table | https://github.com/louislam/dockge/releases |

## Chapter lab directories

| Lab | Chapter | Files | Expected Result |
| :-- | :-- | :-- | :-- |
| `01-preflight` | Ch 1 | `check-env.sh`, `dns-check.sh`, `init-layout.sh` | Confirms Ubuntu 26.04.1 LTS, resolves test DNS records, creates `/srv/{stacks,data,backups}` with `750` permissions |
| `02-host` | Ch 2 | `99-ops-ssh.conf`, `verify-ssh.sh`, `install-docker.sh`, `daemon.json`, `ufw-setup.sh`, `verify-ports.sh`, `baseline-check.sh` | Key-only SSH verified, Docker Engine `29.10.1` + Compose `v5.8.0` active, UFW enabled and `DOCKER-USER` chain + listening sockets verified, `systemctl --failed` empty |
| `03-compose` | Ch 3 | `compose.yaml`, `env.template`, `network-demo.yaml`, `verify-net.sh`, `storage-check.sh`, `healthcheck-demo.yaml` | `docker compose config` passes, `internal: true` isolates DB network, bind-mount UID/GID matches non-root user, `service_healthy` gates startup cleanly |
| `04-traefik` | Ch 4 | `traefik.yaml`, `compose.yaml`, `verify-traefik.sh`, `dynamic/tls.yaml`, `acme-check.sh`, `dynamic/middlewares.yaml`, `debug-traefik.sh` | `traefik:v3.7.19` redirects HTTP→HTTPS (`308`), issues valid Let's Encrypt staging then production cert (`acme.json` `600`), serves `whoami` with HSTS headers |
| `05-tailscale` | Ch 5 | `setup-tailscale.sh`, `traefik.yaml`, `compose-private.yaml`, `env.template`, `verify-isolation.sh`, `policy.hujson`, `tailnet-tls-check.sh` | Node joins tailnet (`pony-chimera.ts.net` in book labs) with key expiry disabled, private entrypoints (`:8443`, `:9443`) answer on Tailscale IP and refuse public IP, ACL tags isolate SSH, valid `*.ts.net` HTTPS verified |
| `06-stacks` | Ch 6 | `data-tier/{compose.yaml,env.template,verify-db.sh}`, `miniflux/{compose.yaml,env.template,verify-miniflux.sh}`, `vaultwarden/{compose.yaml,env.template,verify-vaultwarden.sh}`, `monitoring/{compose.yaml,env.template,verify-monitor.sh}` | PostgreSQL `18.7` (`/var/lib/postgresql` mount) + Valkey `9.2.0` healthy; Miniflux `v2.3.5` serves public HTTPS; Vaultwarden `v1.37.5` (`:8443`) + Uptime Kuma `v2.5.1-rootless` (`:9443`) serve tailnet-only `*.ts.net` HTTPS |
| `07-backups` | Ch 7 | `pre-backup-db.sh`, `restic-backup.sh`, `restic-env.template`, `restic-backup.service`, `restic-backup.timer`, `restore-drill.sh` | Consistent DB dumps succeed, Restic `v0.20.0` creates encrypted snapshot + prunes cleanly, systemd timer scheduled, clean-target restore drill verifies database row counts and app login |
| `08-upgrades` | Ch 8 | `pin-digests.sh`, `upgrade-stack.sh`, `rollback-stack.sh`, `host-maintenance.sh` | Digests pinned, 6-step upgrade succeeds cleanly, simulated rollback restores pre-upgrade state, safe host prune reclaims unused images without touching data volumes |
| `09-troubleshooting` | Ch 9 | `diag-container.sh`, `diag-tls-proxy.sh`, `diag-disk.sh`, `diag-tailscale.sh` | Each diagnostic script isolates injected faults (OOM/permission error, wrong Traefik network/port, disk runaway, DERP/DNS issue) cleanly |
| `10-audit` | Ch 10 | `security-audit.sh`, `migrate-checklist.sh` | Final audit prints clean pass summary across listening ports, secret file modes (`600`), Traefik opt-in isolation, and Tailscale posture; migration cutover checklist verified |
| `11-dashboard` | Ch 11 (Optional) | `traefik.yaml`, `compose-dashboard.yaml`, `dozzle/{compose.yaml,env.template}`, `verify-dashboard.sh`, `teardown-dashboard.sh` | Traefik v3 dashboard (`/traefik/dashboard/`) + Dozzle `v11.5.0` (`/logs/`) serve tailnet-only HTTPS on `:9443` with actions/shell disabled; teardown cleanly restores headless mode |

## License

Companion scripts, configuration files, and templates in this repository are licensed under the MIT License; see [LICENSE](LICENSE). Book prose and diagrams remain Copyright 2026 Radu Chiriac, all rights reserved.

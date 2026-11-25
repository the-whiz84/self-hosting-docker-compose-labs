#!/usr/bin/env bash
set -euo pipefail

echo "=== PostgreSQL 18.7 readiness & PGDATA path ==="
docker compose exec -T postgres pg_isready
docker compose exec -T postgres printenv PGDATA

echo "=== Valkey 9.2.0 ping ==="
docker compose exec -T valkey valkey-cli ping

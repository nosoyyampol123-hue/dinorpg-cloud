#!/usr/bin/env bash
set -e

cd /app/ed-be

yarn migration
yarn seed || true

PORT=8081 node dist/main.js &
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
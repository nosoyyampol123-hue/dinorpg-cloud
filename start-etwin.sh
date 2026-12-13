#!/usr/bin/env bash
set -e

cat > /app/Eternaltwin/eternaltwin.local.toml <<EOF
[backend]
listen = "0.0.0.0:${PORT:-50320}"
secret = "${ETWIN_SECRET:-cambia_este_secreto_largo}"
clock = "System"
mailer = "Mock"
store = "Postgres"
oauth_client = "Mock"

[frontend]
port = 50321
uri = "${ETWIN_PUBLIC_URL}"

[postgres]
host = "${PG_HOST}"
port = ${PG_PORT:-5432}
name = "${PG_DATABASE:-eternaltwin}"
user = "${PG_USER}"
password = "${PG_PASSWORD}"

[scrypt]
max_time = "100ms"
max_mem_frac = 0.05

[opentelemetry]
enabled = false

[seed.user.dino]
username = "dino"
password = "dino"
id = "43f8c954-3841-47f9-96dc-b3f29a0063b3"

[seed.app.dinorpg]
display_name = "DinoRPG"
uri = "${DINORPG_PUBLIC_URL}/"
oauth_callback = "${DINORPG_PUBLIC_URL}/authentication"
event_stream_uri = "${DINORPG_PUBLIC_URL}/api/v1/eternaltwin/events"
secret = "${ETWIN_CLIENT_SECRET:-dev_secret}"
allowed_scopes = "forum:write"

[seed.forum_section.main_es]
display_name = "Foro principal (es-SP)"
locale = "es-SP"

[seed.forum_section.drpg_main]
display_name = "[DinoRPG] Jurassic Park"
locale = "fr-FR"
EOF

cd /app/Eternaltwin
yarn run eternaltwin db sync
exec yarn run eternaltwin start
#!/bin/bash
# Builds what is checked out here and starts it. Run as root, for example after
# `git pull`. The database is updated before the new server starts.
set -euo pipefail
cd "$(dirname "$0")"
conf=${CONF_DIR:-/etc/fit-persona}
set -a; . "$conf/stack.env"; . "$conf/secrets.env"; set +a

# The sign-in service's own keys. Made once, so people stay signed in.
[ -f "$conf/keys.env" ] || (umask 077; python3 make_keys.py "https://$SITE/auth/v1" > "$conf/keys.new" && mv "$conf/keys.new" "$conf/keys.env")
. "$conf/keys.env"

# The sign-in service gets its own database role and schema.
PGPASSWORD=$DB_PASSWORD psql -qX -v ON_ERROR_STOP=1 -v password="$AUTH_DB_PASSWORD" \
  "host=$DB_HOST user=postgres dbname=postgres" -f auth_schema.sql

web=${WEB_DIR:-/opt/fit-persona/web}
if [ -z "${SKIP_BUILD:-}" ]; then
  # One at a time, to stay within the memory of a small server.
  docker build -q -t fit-persona-server -f ../../server/Dockerfile ../..
  rm -rf "$web.new"
  docker build -q -f web.Dockerfile --output "$web.new" ../..
  # The folder itself stays, because the running server has it mounted.
  mkdir -p "$web"
  find "$web" -mindepth 1 -delete
  cp -a "$web.new/." "$web/"
  rm -rf "$web.new"
fi
# The server in the container is not root.
chmod -R a+rX "$web"

(umask 077; cat > "$conf/compose.env" <<EOF
SITE='$SITE'
OWNER_EMAIL='$OWNER_EMAIL'
WEB_DIR='$web'
DATABASE_URL='postgres://postgres:$DB_PASSWORD@$DB_HOST:5432/postgres'
AUTH_DATABASE_URL='postgres://auth_admin:$AUTH_DB_PASSWORD@$DB_HOST:5432/postgres?search_path=auth&sslmode=${AUTH_SSLMODE:-require}'
JWT_SECRET='$JWT_SECRET'
JWT_KEYS='$JWT_KEYS'
AUTH_ADMIN_KEY='$AUTH_ADMIN_KEY'
SMTP_HOST='$SMTP_HOST'
SMTP_PORT='$SMTP_PORT'
SMTP_USER='$SMTP_USER'
SMTP_PASS='$SMTP_PASS'
EOF
)
docker compose --env-file "$conf/compose.env" up -d --remove-orphans
docker image prune -f >/dev/null
echo "Fit Persona is starting at https://$SITE/app/"

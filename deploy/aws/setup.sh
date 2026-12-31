#!/bin/bash
# Runs once, as root, when the EC2 server starts for the first time. It expects
# /etc/fit-persona/stack.env, which stack.yml writes. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")"
set -a; . /etc/fit-persona/stack.env; set +a
export DEBIAN_FRONTEND=noninteractive HOME=/root

apt-get update -q
apt-get install -yq docker.io docker-buildx docker-compose-v2 postgresql-client python3-cryptography jq
command -v aws >/dev/null || snap install aws-cli --classic
export PATH=$PATH:/snap/bin

# Building the app needs more memory than a small server has.
if [ ! -f /swapfile ]; then
  fallocate -l 4G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile >/dev/null
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
  swapon /swapfile
fi

# The database password and the email key, from Secrets Manager.
secret() { aws secretsmanager get-secret-value --region "$REGION" --secret-id "$1" --query SecretString --output text; }
umask 077
db_password=$(secret "$DB_SECRET" | jq -r .password)
mail=$(secret "$MAIL_SECRET")
smtp_pass=$(jq -r .secret <<<"$mail" | python3 smtp_password.py "$REGION")
cat > /etc/fit-persona/secrets.env <<EOF
DB_PASSWORD='$db_password'
SMTP_USER='$(jq -r .id <<<"$mail")'
SMTP_PASS='$smtp_pass'
SMTP_HOST=email-smtp.$REGION.amazonaws.com
SMTP_PORT=587
EOF
umask 022

./deploy.sh

# Once a day: finish account deletions and forget old deletion markers.
cat > /etc/systemd/system/fit-persona-purge.service <<EOF
[Unit]
Description=Fit Persona daily clean-up
[Service]
Type=oneshot
WorkingDirectory=$PWD
ExecStart=/usr/bin/docker compose --env-file /etc/fit-persona/compose.env run --rm purge
EOF
cat > /etc/systemd/system/fit-persona-purge.timer <<EOF
[Timer]
OnCalendar=*-*-* 08:10:00
Persistent=true
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
systemctl enable --now fit-persona-purge.timer

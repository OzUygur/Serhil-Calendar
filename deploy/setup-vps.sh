#!/usr/bin/env bash
# One-time setup of a fresh Ubuntu 22.04/24.04 VPS (e.g. Hostinger KVM 2) for Kalindar.
#
#   sudo bash /opt/kalindar/deploy/setup-vps.sh takvim.example.com you@example.com
#
# Installs Docker, firewall (ufw), fail2ban and automatic security updates,
# writes deploy/.env with a random JWT secret, builds and starts the stack
# (Caddy gets a Let's Encrypt certificate automatically) and schedules a
# nightly database backup. Safe to run again.
set -euo pipefail

DOMAIN="${1:-}"
EMAIL="${2:-}"
if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
  echo "Usage: sudo bash $0 <domain> <email>   e.g. takvim.example.com you@example.com" >&2
  exit 1
fi
[ "$(id -u)" -eq 0 ] || { echo "Run as root (sudo)." >&2; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
DEPLOY_DIR=$(pwd)

echo "==> System packages and security updates"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get upgrade -yq
apt-get install -yq ca-certificates curl openssl ufw fail2ban unattended-upgrades dnsutils
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "==> Docker"
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker

echo "==> Swap (helps the one-off Flutter web build)"
if ! swapon --show | grep -q .; then
  fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

echo "==> Firewall: SSH, HTTP, HTTPS only"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 443/udp
ufw --force enable
systemctl enable --now fail2ban

echo "==> Configuration (deploy/.env)"
if [ ! -f .env ]; then
  cat > .env <<ENV
DOMAIN=$DOMAIN
ACME_EMAIL=$EMAIL
JWT_SECRET=$(openssl rand -hex 32)
ALLOW_REGISTRATION=true
ENV
  chmod 600 .env
else
  sed -i "s|^DOMAIN=.*|DOMAIN=$DOMAIN|; s|^ACME_EMAIL=.*|ACME_EMAIL=$EMAIL|" .env
fi
mkdir -p data
chown -R 10001:10001 data

echo "==> DNS check"
PUBLIC_IP=$(curl -fsS4 https://api.ipify.org || true)
DNS_IP=$(dig +short A "$DOMAIN" | tail -1)
if [ -n "$PUBLIC_IP" ] && [ "$PUBLIC_IP" != "$DNS_IP" ]; then
  echo "!! $DOMAIN points to '${DNS_IP:-nothing}', but this server is $PUBLIC_IP."
  echo "!! Add an A record ($DOMAIN -> $PUBLIC_IP) in Hostinger hPanel > Domains > DNS, wait a few minutes,"
  echo "!! then run:  cd $DEPLOY_DIR && docker compose restart web"
fi

echo "==> Build and start (the first build takes ~5-10 minutes)"
docker compose up -d --build

echo "==> Nightly backup at 03:30"
cat > /etc/cron.d/kalindar-backup <<CRON
30 3 * * * root $DEPLOY_DIR/backup.sh >> /var/log/kalindar-backup.log 2>&1
CRON

sleep 5
docker compose ps
echo
echo "Done. Open https://$DOMAIN  (health check: https://$DOMAIN/api/health)"
echo "After you have registered your accounts you can close sign-ups:"
echo "  set ALLOW_REGISTRATION=false in $DEPLOY_DIR/.env, then: docker compose up -d"

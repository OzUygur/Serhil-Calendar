#!/usr/bin/env bash
# Consistent online backup of the SQLite database, kept for 14 days.
# Cron (installed by setup-vps.sh):  30 3 * * *  /opt/kalindar/deploy/backup.sh
set -euo pipefail
cd "$(dirname "$0")"
docker compose exec -T api mkdir -p /data/backups
stamp=$(date +%Y-%m-%d_%H%M)
docker compose exec -T api sqlite3 /data/kalindar.db ".backup '/data/backups/kalindar-$stamp.db'"
gzip -f "data/backups/kalindar-$stamp.db"
find data/backups -name 'kalindar-*.db.gz' -mtime +14 -delete
echo "backup: data/backups/kalindar-$stamp.db.gz"

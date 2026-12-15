#!/usr/bin/env bash
# Rebuild and restart after you upload new code (git pull or rsync).
set -euo pipefail
cd "$(dirname "$0")"
./backup.sh || true
if [ -d ../.git ]; then git -C .. pull --ff-only; fi
docker compose up -d --build
docker image prune -f >/dev/null
docker compose ps

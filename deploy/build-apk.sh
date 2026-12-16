#!/usr/bin/env bash
# Builds the Android app (APK) on the server and puts it on the website, where
# the in-app "Install the app" button offers it to Android users:
#   https://<DOMAIN>/download/serhil-calendar.apk
# Usage (from the deploy folder):  bash build-apk.sh
# The first run takes 15-25 minutes (downloads the Android SDK); later runs are faster.
set -euo pipefail
cd "$(dirname "$0")"
DOMAIN=$(grep -E '^DOMAIN=' .env | cut -d= -f2- | tr -d '"' || true)
if [ -z "$DOMAIN" ]; then echo "DOMAIN is missing in deploy/.env"; exit 1; fi
mkdir -p downloads android-signing

docker build -f Dockerfile.apk -t serhil-apk-builder .
docker run --rm \
  -e KALINDAR_API="https://$DOMAIN" \
  -v "$(cd .. && pwd)":/src \
  -v serhil-apk-gradle:/root/.gradle \
  serhil-apk-builder bash /src/deploy/apk-inside.sh

echo "Download link: https://$DOMAIN/download/serhil-calendar.apk"

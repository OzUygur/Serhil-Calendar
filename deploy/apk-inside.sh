#!/usr/bin/env bash
# Runs inside the builder container (see build-apk.sh). /src = the project.
set -euo pipefail
KS=/src/deploy/android-signing

# One signing key for all future builds, created on first run. Keep the folder:
# phones only accept an update that is signed with the same key.
if [ ! -f "$KS/upload.jks" ]; then
  mkdir -p "$KS"
  PASS=$(head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 24)
  keytool -genkeypair -keystore "$KS/upload.jks" -storetype PKCS12 -alias serhil \
    -storepass "$PASS" -keypass "$PASS" -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Serhil Calendar" >/dev/null
  printf 'storePassword=%s\nkeyPassword=%s\nkeyAlias=serhil\n' "$PASS" "$PASS" > "$KS/signing.properties"
  chmod 600 "$KS/upload.jks" "$KS/signing.properties"
  echo "New signing key: deploy/android-signing (keep a backup of this folder)."
fi

# Build from a clean copy so the project folder stays untouched.
tar -C /src --exclude=./build --exclude=./.dart_tool --exclude=./deploy/downloads --exclude=./deploy/android-signing -cf - . | tar -C /work -xf -
{ cat "$KS/signing.properties"; echo "storeFile=$KS/upload.jks"; } > /work/android/key.properties

cd /work
flutter pub get
flutter build apk --release --dart-define=KALINDAR_API="$KALINDAR_API" --build-number="$(date +%s | cut -c1-9)"
install -D -m 644 build/app/outputs/flutter-apk/app-release.apk /src/deploy/downloads/serhil-calendar.apk
echo "APK ready: deploy/downloads/serhil-calendar.apk"

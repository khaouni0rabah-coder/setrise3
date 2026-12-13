#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

restore_base64() {
  local payload="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  python3 - "$payload" "$target" <<'PYEOF'
import base64, pathlib, sys
payload = pathlib.Path(sys.argv[1]).read_text()
pathlib.Path(sys.argv[2]).write_bytes(base64.b64decode(payload))
PYEOF
}

# Restore launcher artwork from the repository's text-safe payloads.
restore_base64 tool/android_binaries/ic_launcher-mdpi.png.b64 android/app/src/main/res/mipmap-mdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-hdpi.png.b64 android/app/src/main/res/mipmap-hdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xhdpi.png.b64 android/app/src/main/res/mipmap-xhdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xxhdpi.png.b64 android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xxxhdpi.png.b64 android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png

# The previously bundled wrapper bootstrap was Gradle 2.10. Fetch the official
# Gradle 9.9.4 wrapper JAR and verify it against Gradle's published checksum.
wrapper_url="https://services.gradle.org/distributions/gradle-9.9.4-wrapper.jar"
wrapper_sha256="621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8"
tmp_wrapper="$(mktemp)"
trap 'rm -f "$tmp_wrapper"' EXIT
if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required to fetch the official Gradle 9.9.4 wrapper JAR." >&2
  exit 1
fi
curl --proto '=https' --tlsv1.2 --fail --location --retry 3 --retry-delay 1 --connect-timeout 15 \
  "$wrapper_url" --output "$tmp_wrapper"
if command -v sha256sum >/dev/null 2>&1; then
  printf '%s  %s\n' "$wrapper_sha256" "$tmp_wrapper" | sha256sum --check --status
elif command -v shasum >/dev/null 2>&1; then
  actual="$(shasum -a 256 "$tmp_wrapper" | awk '{print $1}')"
  [[ "$actual" == "$wrapper_sha256" ]] || {
    echo "Gradle wrapper JAR checksum mismatch." >&2
    exit 1
  }
else
  echo "sha256sum or shasum is required to verify the Gradle wrapper JAR." >&2
  exit 1
fi
if command -v jar >/dev/null 2>&1; then
  jar tf "$tmp_wrapper" | grep -qx 'org/gradle/wrapper/GradleWrapperMain.class'
elif command -v unzip >/dev/null 2>&1; then
  unzip -Z1 "$tmp_wrapper" | grep -qx 'org/gradle/wrapper/GradleWrapperMain.class'
else
  echo "jar or unzip is required to validate the Gradle wrapper JAR contents." >&2
  exit 1
fi
mkdir -p android/gradle/wrapper
install -m 0644 "$tmp_wrapper" android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew

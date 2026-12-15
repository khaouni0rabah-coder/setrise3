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

# Gradle does not publish gradle-wrapper.jar as a standalone download (only its
# .sha256), so .../gradle-9.9.4-wrapper.jar returns 404. Instead download the
# official Gradle 9.9.4 distribution, verify its published checksum, and let
# that Gradle generate the wrapper JAR in an empty directory. The bundled
# base64 payload is the ancient Gradle 2.10 bootstrap and must not be used.
gradle_version="9.9.4"
distribution_url="https://services.gradle.org/distributions/gradle-${gradle_version}-bin.zip"
distribution_sha256="b2e9488498a2495d12f499d55c9a16fc48b1961ef051d384e13276e333de9f9b"
wrapper_sha256="621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8"

verify_sha256() {
  # Portable: macOS and Linux ship different sha256sum/shasum variants,
  # so compute the digest with Python's hashlib instead.
  local expected="$1" file="$2"
  python3 - "$expected" "$file" <<'PYEOF'
import hashlib, sys
expected, path = sys.argv[1].lower(), sys.argv[2]
h = hashlib.sha256()
with open(path, "rb") as f:
    for chunk in iter(lambda: f.read(1 << 20), b""):
        h.update(chunk)
actual = h.hexdigest()
if actual != expected:
    sys.stderr.write("SHA-256 mismatch for %s\n  expected %s\n  actual   %s\n" % (path, expected, actual))
    sys.exit(1)
PYEOF
}

command -v curl >/dev/null 2>&1 || { echo "curl is required." >&2; exit 1; }
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
curl --proto '=https' --tlsv1.2 --fail --location --retry 3 --retry-delay 1 --connect-timeout 15 \
  "$distribution_url" --output "$work_dir/gradle.zip"
verify_sha256 "$distribution_sha256" "$work_dir/gradle.zip"
python3 - "$work_dir/gradle.zip" "$work_dir" <<'PYEOF'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])
PYEOF
# Python zipfile drops the executable bit, so restore it before running Gradle.
chmod +x "$work_dir/gradle-${gradle_version}/bin/gradle"
mkdir -p "$work_dir/wrapper-gen"
# Gradle 9 refuses to run in a directory without a settings file, even for
# the built-in `wrapper` task, so create an empty one.
: > "$work_dir/wrapper-gen/settings.gradle"
(cd "$work_dir/wrapper-gen" && "$work_dir/gradle-${gradle_version}/bin/gradle" --no-daemon -q wrapper \
  --gradle-version "$gradle_version" \
  --gradle-distribution-sha256-sum "$distribution_sha256")
generated_jar="$work_dir/wrapper-gen/gradle/wrapper/gradle-wrapper.jar"
verify_sha256 "$wrapper_sha256" "$generated_jar"
mkdir -p android/gradle/wrapper
install -m 0644 "$generated_jar" android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew

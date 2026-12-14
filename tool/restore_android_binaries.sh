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

# استعادة أيقونات التطبيق من ملفات Base64 الموجودة بالمستودع.
restore_base64 tool/android_binaries/ic_launcher-mdpi.png.b64 android/app/src/main/res/mipmap-mdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-hdpi.png.b64 android/app/src/main/res/mipmap-hdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xhdpi.png.b64 android/app/src/main/res/mipmap-xhdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xxhdpi.png.b64 android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png
restore_base64 tool/android_binaries/ic_launcher-xxxhdpi.png.b64 android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png

# Gradle لا يوفر gradle-wrapper.jar كتحميل مستقل؛ الرابط القديم كان يعطي 404.
# ننزّل توزيعة Gradle الرسمية، نتحقق من بصمتها، ثم ننشئ منها ملف Wrapper.
gradle_version="9.9.4"
distribution_url="https://services.gradle.org/distributions/gradle-${gradle_version}-bin.zip"
distribution_sha256="b2e9488498a2495d12f499d55c9a16fc48b1961ef051d384e13276e333de9f9b"
wrapper_sha256="621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8"

verify_sha256() {
  local expected="$1" file="$2"
  if command -v sha256sum >/dev/null 2>&1; then
    printf '%s  %s\n' "$expected" "$file" | sha256sum --check --status
  elif command -v shasum >/dev/null 2>&1; then
    [[ "$(shasum -a 256 "$file" | awk '{print $1}')" == "$expected" ]]
  else
    echo "تحتاج إلى sha256sum أو shasum للتحقق من الملف." >&2
    return 1
  fi
}

command -v curl >/dev/null 2>&1 || {
  echo "curl مطلوب لتنزيل Gradle." >&2
  exit 1
}

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

curl --proto '=https' --tlsv1.2 --fail --location --retry 3 --retry-delay 1 --connect-timeout 15 \
  "$distribution_url" --output "$work_dir/gradle.zip"

verify_sha256 "$distribution_sha256" "$work_dir/gradle.zip"

python3 - "$work_dir/gradle.zip" "$work_dir" <<'PYEOF'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])
PYEOF

mkdir -p "$work_dir/wrapper-gen"

(
  cd "$work_dir/wrapper-gen"
  "$work_dir/gradle-${gradle_version}/bin/gradle" --no-daemon -q wrapper \
    --gradle-version "$gradle_version" \
    --gradle-distribution-sha256-sum "$distribution_sha256"
)

generated_jar="$work_dir/wrapper-gen/gradle/wrapper/gradle-wrapper.jar"
verify_sha256 "$wrapper_sha256" "$generated_jar"

mkdir -p android/gradle/wrapper
install -m 0644 "$generated_jar" android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew

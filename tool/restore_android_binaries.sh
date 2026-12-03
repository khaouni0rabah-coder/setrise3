#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
restore() {
  local payload="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  python3 - "$payload" "$target" <<'PYEOF'
import base64, pathlib, sys
payload = pathlib.Path(sys.argv[1]).read_text()
pathlib.Path(sys.argv[2]).write_bytes(base64.b64decode(payload))
PYEOF
}
restore tool/android_binaries/ic_launcher-mdpi.png.b64 android/app/src/main/res/mipmap-mdpi/ic_launcher.png
restore tool/android_binaries/ic_launcher-hdpi.png.b64 android/app/src/main/res/mipmap-hdpi/ic_launcher.png
restore tool/android_binaries/ic_launcher-xhdpi.png.b64 android/app/src/main/res/mipmap-xhdpi/ic_launcher.png
restore tool/android_binaries/ic_launcher-xxhdpi.png.b64 android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png
restore tool/android_binaries/ic_launcher-xxxhdpi.png.b64 android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png
restore tool/android_binaries/gradle-wrapper.jar.b64 android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew

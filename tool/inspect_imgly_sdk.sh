#!/usr/bin/env bash
# Read-only inspection of the IMG.LY Flutter packages. It does NOT touch the
# app's pubspec.yaml or Gradle files: it resolves the packages in a throwaway
# project and saves their real source so the API can be read, not guessed.
set -uo pipefail

ROOT="${CM_BUILD_DIR:-$(pwd)}"
OUT="$ROOT/build/imgly-review"
WORK="$(mktemp -d)"
mkdir -p "$OUT"

{
  echo "== flutter / dart =="
  flutter --version 2>&1
  echo
  echo "== Gradle / AGP / Kotlin used by the app =="
  grep -E "distributionUrl" "$ROOT/android/gradle/wrapper/gradle-wrapper.properties" || true
  grep -E "com.android.application|org.jetbrains.kotlin.android" "$ROOT/android/settings.gradle.kts" || true
} > "$OUT/environment.txt" 2>&1

cd "$WORK" || exit 1
cat > pubspec.yaml <<'YAML'
name: imgly_probe
publish_to: none
environment:
  sdk: ">=3.8.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
  video_editor_sdk: ^3.3.0
YAML

flutter pub get > "$OUT/pub-get.log" 2>&1
PUB_STATUS=$?
echo "flutter pub get exit code: $PUB_STATUS" | tee -a "$OUT/pub-get.log"
[ -f pubspec.lock ] && cp pubspec.lock "$OUT/probe-pubspec.lock"

if [ "$PUB_STATUS" -ne 0 ]; then
  echo "pub get failed; see pub-get.log" > "$OUT/summary.txt"
  exit 0
fi

# Locate the resolved packages through package_config.json (no guessing of
# the pub cache location).
python3 -I - "$WORK" "$OUT" <<'PY'
import json, os, shutil, sys, tarfile
work, out = sys.argv[1], sys.argv[2]
cfg = json.load(open(os.path.join(work, ".dart_tool", "package_config.json")))
wanted = {"video_editor_sdk", "imgly_sdk"}
lines = []
for pkg in cfg["packages"]:
    if pkg["name"] in wanted:
        uri = pkg["rootUri"]
        path = uri[len("file://"):] if uri.startswith("file://") else os.path.normpath(
            os.path.join(work, ".dart_tool", uri))
        lines.append(f'{pkg["name"]}\t{path}')
        shutil.copytree(path, os.path.join(out, pkg["name"]), dirs_exist_ok=True)
open(os.path.join(out, "packages.txt"), "w").write("\n".join(lines) + "\n")
with tarfile.open(os.path.join(out, "imgly-packages.tar.gz"), "w:gz") as tar:
    for name in wanted:
        d = os.path.join(out, name)
        if os.path.isdir(d):
            tar.add(d, arcname=name)
PY

{
  echo "== packages =="; cat "$OUT/packages.txt"
  echo; echo "== sizes =="; du -sh "$OUT"/video_editor_sdk "$OUT"/imgly_sdk 2>/dev/null
  echo; echo "== android/ files of the plugin =="
  find "$OUT/video_editor_sdk/android" -type f 2>/dev/null | sed "s#$OUT/##"
  echo; echo "== API lines =="
  grep -rn "openEditor\|unlockWithLicense\|class VideoEditorResult\|class VESDK" \
    "$OUT/video_editor_sdk/lib" "$OUT/imgly_sdk/lib" 2>/dev/null | sed "s#$OUT/##" | head -60
} > "$OUT/summary.txt" 2>&1

# Keep artifacts small: the tarball already holds the sources.
rm -rf "$OUT/video_editor_sdk" "$OUT/imgly_sdk"
exit 0

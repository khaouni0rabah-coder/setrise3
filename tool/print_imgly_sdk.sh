#!/usr/bin/env bash
# Prints the real source of the IMG.LY Flutter packages into the build log
# (run after `flutter pub get`). Read-only: nothing in the project changes.
set -uo pipefail
ROOT="${CM_BUILD_DIR:-$(pwd)}"
CFG="$ROOT/.dart_tool/package_config.json"
[ -f "$CFG" ] || { echo "package_config.json not found: run flutter pub get first"; exit 0; }

python3 -I - "$CFG" <<'PY'
import json, os, sys
cfg_path = sys.argv[1]
cfg = json.load(open(cfg_path))
base = os.path.dirname(cfg_path)

def root_of(pkg):
    uri = pkg["rootUri"]
    if uri.startswith("file://"):
        return uri[len("file://"):]
    return os.path.normpath(os.path.join(base, uri))

def show(title, path, limit=None):
    print(f"\n=== {title} ===")
    try:
        with open(path, errors="replace") as f:
            for i, line in enumerate(f, 1):
                if limit and i > limit:
                    print(f"... (cut at {limit} lines)")
                    break
                print(line.rstrip("\n"))
    except OSError as e:
        print(f"(cannot read: {e})")

pkgs = {p["name"]: root_of(p) for p in cfg["packages"] if p["name"] in ("video_editor_sdk", "imgly_sdk", "imgly_editor")}
print("packages:", pkgs)

for name, root in pkgs.items():
    print(f"\n##### {name} ({root}) #####")
    for dirpath, _, files in os.walk(root):
        for fn in sorted(files):
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, root)
            if rel.startswith(("android/", "lib/", "README", "pubspec.yaml", "CHANGELOG")) \
               and "/build/" not in rel and "example/" not in rel:
                print("file:", name + "/" + rel)

ves = pkgs.get("video_editor_sdk")
if ves:
    for rel in ("pubspec.yaml", "android/build.gradle", "android/src/main/AndroidManifest.xml"):
        show(f"video_editor_sdk/{rel}", os.path.join(ves, rel))
    for dirpath, _, files in os.walk(os.path.join(ves, "lib")):
        for fn in sorted(files):
            if fn.endswith(".dart"):
                full = os.path.join(dirpath, fn)
                text = open(full, errors="replace").read()
                if "openEditor" in text or "unlockWithLicense" in text:
                    show("video_editor_sdk/" + os.path.relpath(full, ves), full, 250)

for name, root in pkgs.items():
    for dirpath, _, files in os.walk(os.path.join(root, "lib")):
        for fn in sorted(files):
            if fn.endswith(".dart"):
                full = os.path.join(dirpath, fn)
                text = open(full, errors="replace").read()
                if "class VideoEditorResult" in text or "class SerializationFile" in text:
                    show(f"{name}/" + os.path.relpath(full, root), full, 200)

# --- extra: imgly_sdk android files and the CE.SDK plugin (imgly_editor) ---
isdk = pkgs.get("imgly_sdk")
if isdk:
    for rel in ("android/build.gradle", "android/settings.gradle", "android/gradle.properties"):
        show(f"imgly_sdk/{rel}", os.path.join(isdk, rel))

ied = pkgs.get("imgly_editor")
if ied:
    show("imgly_editor/pubspec.yaml", os.path.join(ied, "pubspec.yaml"), 80)
    show("imgly_editor/README.md", os.path.join(ied, "README.md"), 220)
    for rel in ("android/build.gradle", "android/build.gradle.kts", "android/src/main/AndroidManifest.xml"):
        p_ = os.path.join(ied, rel)
        if os.path.exists(p_):
            show(f"imgly_editor/{rel}", p_, 150)
    for dirpath, _, files in os.walk(os.path.join(ied, "lib")):
        for fn in sorted(files):
            if fn.endswith(".dart"):
                full = os.path.join(dirpath, fn)
                text = open(full, errors="replace").read()
                if "openEditor" in text or "EditorPreset" in text or "EditorSettings" in text:
                    show("imgly_editor/" + os.path.relpath(full, ied), full, 200)

PY
exit 0

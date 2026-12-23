#!/usr/bin/env bash
# Download, verify, review and install the official Tencent Cloud UGSV Flutter
# package (TAVMagicFlutter). The SDK is never committed: one of its .aar files
# is ~119 MB, above GitHub's 100 MB file limit.
#
# Usage:
#   bash tool/prepare_tencent_ugsv.sh review          # small review files only
#   bash tool/prepare_tencent_ugsv.sh install         # review + install the SDK
#   bash tool/prepare_tencent_ugsv.sh extract [DEST]  # safe full extraction
#
# install puts the COMPLETE plugin (native .aar files included) in
# packages/tencent_ugsv and the Android resources in
# android/app/src/main/assets/resource. Both are git-ignored.
#
# Environment overrides:
#   TENCENT_UGSV_URL          archive URL (a file:// URL works for testing)
#   TENCENT_UGSV_SHA256       if set, the archive must match this SHA-256
#   TENCENT_UGSV_CACHE        cache dir (default .codemagic-cache/tencent-ugsv)
#   TENCENT_UGSV_REVIEW       review output dir (default build/tencent-ugsv-review)
#   TENCENT_UGSV_PACKAGE_DIR  plugin destination (default packages/tencent_ugsv)
#   TENCENT_UGSV_ASSETS_DIR   Android assets dir (default android/app/src/main/assets)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HELPER="$ROOT/tool/tencent_ugsv_zip_tool.py"

DEFAULT_URL="https://mediacloud-76607.gzc.vod.tencent-cloud.com/TAVMagic/uikit/download/lastest/flutter/TAVMagicFlutter_lastest.zip"
URL="${TENCENT_UGSV_URL:-$DEFAULT_URL}"
CACHE_DIR="${TENCENT_UGSV_CACHE:-$ROOT/.codemagic-cache/tencent-ugsv}"
REVIEW_DIR="${TENCENT_UGSV_REVIEW:-$ROOT/build/tencent-ugsv-review}"
PKG_DIR="${TENCENT_UGSV_PACKAGE_DIR:-$ROOT/packages/tencent_ugsv}"
ASSETS_DIR="${TENCENT_UGSV_ASSETS_DIR:-$ROOT/android/app/src/main/assets}"
ZIP="$CACHE_DIR/TAVMagicFlutter.zip"
WORK=""

MODE="${1:-review}"
case "$MODE" in
  review|extract|install) ;;
  *) echo "usage: $0 [review|install|extract [DEST]]" >&2; exit 2 ;;
esac

command -v python3 >/dev/null || { echo "ERROR: python3 is required" >&2; exit 1; }
command -v curl >/dev/null || { echo "ERROR: curl is required" >&2; exit 1; }
[ -f "$HELPER" ] || { echo "ERROR: missing $HELPER" >&2; exit 1; }

cleanup() {
  if [ -n "$WORK" ]; then rm -rf "$WORK"; fi
}
trap cleanup EXIT

mkdir -p "$CACHE_DIR"

sha256_of() {
  python3 -I - "$1" <<'PY'
import hashlib, sys
h = hashlib.sha256()
with open(sys.argv[1], "rb") as f:
    for c in iter(lambda: f.read(1 << 20), b""):
        h.update(c)
print(h.hexdigest())
PY
}

zip_ok() { python3 -I "$HELPER" verify "$1" >/dev/null 2>&1; }

install_sdk() {
  local f need plugin_dir res_src plugin_pubspec
  local match_count=0

  WORK="$(mktemp -d "$CACHE_DIR/work.XXXXXX")"
  echo "Extracting the complete archive to a temporary directory"
  python3 -I "$HELPER" extract "$ZIP" "$WORK"

  # Tencent's documentation says TAVMagicCutFlutter/Flutter, but the real
  # archive layout may differ, so find the plugin by the name in its pubspec.
  while IFS= read -r f; do
    case "$f" in */example/*) continue ;; esac
    if grep -Eq '^name:[[:space:]]*tavmagic_cut_flutter[[:space:]]*$' "$f"; then
      plugin_pubspec="$f"
      match_count=$((match_count + 1))
    fi
  done < <(find "$WORK" -type f -name pubspec.yaml -not -path '*/__MACOSX/*' | sort)

  if [ "$match_count" -ne 1 ]; then
    echo "ERROR: expected exactly one pubspec.yaml named tavmagic_cut_flutter, found $match_count" >&2
    echo "pubspec.yaml files in the archive:" >&2
    find "$WORK" -type f -name pubspec.yaml -not -path '*/__MACOSX/*' | sed "s|^$WORK/||" >&2
    exit 1
  fi
  plugin_dir="$(dirname "$plugin_pubspec")"
  echo "Plugin root in archive: ${plugin_dir#"$WORK"/}"

  for need in lib/tavmgic_cut_kit_flutter.dart android/build.gradle android/src/main/AndroidManifest.xml; do
    [ -f "$plugin_dir/$need" ] || { echo "ERROR: plugin is missing $need" >&2; exit 1; }
  done
  if ! ls "$plugin_dir"/android/libs/*.aar >/dev/null 2>&1; then
    echo "ERROR: no .aar files in android/libs, the native SDK is missing" >&2
    exit 1
  fi

  rm -rf "$PKG_DIR"
  mkdir -p "$PKG_DIR"
  cp -a "$plugin_dir/." "$PKG_DIR/"
  echo "Installed plugin -> ${PKG_DIR#"$ROOT"/}"
  # AGP rejects the vendor's fileTree(*.aar); declare the .aar files via flatDir.
  python3 -I "$ROOT/tool/tencent_ugsv_patch_gradle.py" "$PKG_DIR" || exit 1
  ls -l "$PKG_DIR"/android/libs

  res_src="$(find "$WORK" -type d -ipath '*/Resource/Android/resource' -not -path '*/__MACOSX/*' | sort | sed -n '1p')"
  if [ -z "$res_src" ]; then
    echo "ERROR: Resource/Android/resource not found. Directories found under Resource:" >&2
    find "$WORK" -maxdepth 6 -type d -ipath '*/Resource/*' -not -path '*/__MACOSX/*' | sed "s|^$WORK/||" | sed -n '1,40p' >&2
    exit 1
  fi
  mkdir -p "$ASSETS_DIR"
  rm -rf "$ASSETS_DIR/resource"
  cp -a "$res_src" "$ASSETS_DIR/resource"
  echo "Installed Android resources -> ${ASSETS_DIR#"$ROOT"/}/resource ($(du -sh "$ASSETS_DIR/resource" | cut -f1))"
}

# ---- 1. download, or reuse the cache -------------------------------------
if [ -f "$ZIP" ] && zip_ok "$ZIP"; then
  echo "Using cached archive: $ZIP ($(wc -c < "$ZIP") bytes)"
else
  [ -f "$ZIP" ] && echo "Cached archive is invalid, downloading again" && rm -f "$ZIP"
  echo "Downloading Tencent UGSV package"
  echo "  from: $URL"
  PART="$ZIP.part"
  rm -f "$PART"
  if ! curl --fail --location --silent --show-error \
        --retry 5 --retry-delay 10 --retry-connrefused \
        --connect-timeout 30 --max-time 3000 \
        --output "$PART" "$URL"; then
    rm -f "$PART"
    echo "ERROR: download failed. The URL may have moved; check the official" >&2
    echo "       Tencent documentation and set TENCENT_UGSV_URL if needed." >&2
    exit 1
  fi
  [ -s "$PART" ] || { rm -f "$PART"; echo "ERROR: downloaded file is empty" >&2; exit 1; }
  mv "$PART" "$ZIP"
fi

# ---- 2. verify integrity, paths and (optionally) the pinned checksum -----
echo "Verifying archive"
python3 -I "$HELPER" verify "$ZIP" || { rm -f "$ZIP"; exit 1; }

ACTUAL_SHA="$(sha256_of "$ZIP")"
echo "Archive SHA-256: $ACTUAL_SHA"
if [ -n "${TENCENT_UGSV_SHA256:-}" ]; then
  EXPECTED="$(printf '%s' "$TENCENT_UGSV_SHA256" | tr 'A-F' 'a-f')"
  if [ "$ACTUAL_SHA" != "$EXPECTED" ]; then
    echo "ERROR: SHA-256 mismatch (expected $EXPECTED)" >&2
    rm -f "$ZIP"
    exit 1
  fi
  echo "SHA-256 matches the pinned value"
else
  echo "NOTE: TENCENT_UGSV_SHA256 is not set; pin the value above once reviewed."
fi

# ---- 3. act ----------------------------------------------------------------
case "$MODE" in
  review)
    rm -rf "$REVIEW_DIR"
    python3 -I "$HELPER" review "$ZIP" "$REVIEW_DIR"
    ls -l "$REVIEW_DIR"
    ;;
  extract)
    DEST="${2:-$CACHE_DIR/extracted}"
    rm -rf "$DEST"
    python3 -I "$HELPER" extract "$ZIP" "$DEST"
    ;;
  install)
    rm -rf "$REVIEW_DIR"
    python3 -I "$HELPER" review "$ZIP" "$REVIEW_DIR"
    install_sdk
    echo "Tencent UGSV SDK installed."
    ;;
esac

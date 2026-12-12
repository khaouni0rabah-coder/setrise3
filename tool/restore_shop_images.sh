#!/usr/bin/env bash
# Restores shop product images from base64 payloads in tool/shop_images/.
# The JPGs are stored as .b64 text because they were pushed via a text-only
# snapshot; run this before building (Codemagic does it automatically).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/images/shop
for payload in tool/shop_images/*.jpg.b64; do
  name="$(basename "$payload" .b64)"
  base64 -d "$payload" > "assets/images/shop/$name"
  echo "restored assets/images/shop/$name"
done

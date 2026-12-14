#!/usr/bin/env bash
# استعادة صور منتجات المتجر من ملفات Base64.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p assets/images/shop

for payload in tool/shop_images/*.jpg.b64; do
  name="$(basename "$payload" .b64)"
  base64 -d "$payload" > "assets/images/shop/$name"
  echo "تم استعادة assets/images/shop/$name"
done

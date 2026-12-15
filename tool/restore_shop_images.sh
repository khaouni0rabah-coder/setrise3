#!/usr/bin/env bash
# Restores shop product images from base64 payloads in tool/shop_images/.
# The JPGs are stored as .b64 text because they were pushed via a text-only
# snapshot; run this before building (Codemagic does it automatically).
# Decoding uses Python so it behaves the same on macOS and Linux
# (BSD `base64` does not accept `base64 -d <file>`).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/images/shop
shopt -s nullglob
for payload in tool/shop_images/*.jpg.b64; do
  name="$(basename "$payload" .b64)"
  python3 - "$payload" "assets/images/shop/$name" <<'PYEOF'
import base64, pathlib, sys
data = pathlib.Path(sys.argv[1]).read_text()
pathlib.Path(sys.argv[2]).write_bytes(base64.b64decode(data))
PYEOF
  echo "restored assets/images/shop/$name"
done

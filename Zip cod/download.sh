#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
curl -L -o TXLiteAVSDK_Player_Android_latest.zip \
  https://liteav.sdk.qcloud.com/download/latest/TXLiteAVSDK_Player_Android_latest.zip
if [ ! -d Player_Flutter ]; then
  git clone https://github.com/LiteAVSDK/Player_Flutter.git
fi
echo "Done: TXLiteAVSDK_Player_Android_latest.zip + Player_Flutter/"

#!/usr/bin/env python3
"""Build-time patch: let Tencent's editor/recorder pick music from the phone.

Replaces MusicSelector.java of the downloaded plugin (packages/tencent_ugsv)
with tool/tencent_patches/MusicSelector.java. Fails loudly if the plugin layout
is not the one we inspected, instead of building a half patched app.
"""
import pathlib
import sys

root = pathlib.Path(__file__).resolve().parent.parent
pkg = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / "packages" / "tencent_ugsv"
rel = ("android/src/main/java/com/yunxiao/tavmagic/flutterkit/tavmgic_cut_flutter/"
       "impl/music/MusicSelector.java")
target = pkg / rel
patch = root / "tool" / "tencent_patches" / "MusicSelector.java"

if not target.is_file():
    sys.exit(f"ERROR: {target} not found; plugin layout changed, patch not applied")
if not patch.is_file():
    sys.exit(f"ERROR: {patch} not found")

orig = target.read_text(encoding="utf-8")
for marker in ("class MusicSelector", "onSelectMusicResult", "launch(int requestCode)"):
    if marker not in orig:
        sys.exit(f"ERROR: unexpected MusicSelector.java (missing '{marker}'); patch not applied")

new = patch.read_text(encoding="utf-8")
if "ACTION_OPEN_DOCUMENT" in orig:
    print("MusicSelector already patched")
    sys.exit(0)

backup = target.with_suffix(".java.orig")
if not backup.exists():
    backup.write_text(orig, encoding="utf-8")
target.write_text(new, encoding="utf-8")
print(f"Patched {rel}")

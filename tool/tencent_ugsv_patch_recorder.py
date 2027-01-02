#!/usr/bin/env python3
"""Build-time patch for Tencent's recorder screen (TUIVideoRecordActivity).

1. Adds a gallery button on the left of the record button. It opens Tencent's own
   media selector (videos only) and sends the chosen video straight to the
   editor, the same way a finished recording is sent.
2. Lowers the minimum recording length (Tencent's default is 6 seconds).

Every text we change must be found exactly once. If the plugin is not the one we
inspected, the script stops with an error and changes nothing.
"""
import pathlib
import sys

# Tune here (milliseconds). Tencent's defaults: min 6000, max 60000.
MIN_DURATION_MS = 1000
MAX_DURATION_MS = 60000

root = pathlib.Path(__file__).resolve().parent.parent
pkg = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / "packages" / "tencent_ugsv"
src = pkg / "android" / "src" / "main"
java_rel = ("java/com/yunxiao/tavmagic/flutterkit/tavmgic_cut_flutter/ui/record/"
            "TUIVideoRecordActivity.java")
java_file = src / java_rel
layout_file = src / "res" / "layout" / "tavmagic_layout_video_record.xml"
MARK = "SetRise patch: gallery button"


def find_once(primary, name):
    if primary.is_file():
        return primary
    found = list(pkg.rglob(name))
    if len(found) == 1:
        return found[0]
    sys.exit(f"ERROR: {name}: expected exactly one file, found {len(found)}; patch not applied")


def replace_once(text, old, new, label):
    n = text.count(old)
    if n != 1:
        sys.exit(f"ERROR: '{label}' found {n} times (expected 1); plugin changed, patch not applied")
    return text.replace(old, new)


java_file = find_once(java_file, "TUIVideoRecordActivity.java")
layout_file = find_once(layout_file, "tavmagic_layout_video_record.xml")
java = java_file.read_text(encoding="utf-8")
xml = layout_file.read_text(encoding="utf-8")

if MARK in java:
    print("Recorder already patched")
    sys.exit(0)

# ---- layout ---------------------------------------------------------------
xml = replace_once(
    xml,
    'app:constraint_referenced_ids="gp_option_bar,gp_more_option,iv_delete_clip,iv_close" />',
    'app:constraint_referenced_ids="gp_option_bar,gp_more_option,iv_delete_clip,iv_close,iv_gallery" />',
    "gp_took group")
xml = replace_once(
    xml,
    'app:constraint_referenced_ids="gp_option_bar,iv_delete_clip,iv_close" />',
    'app:constraint_referenced_ids="gp_option_bar,iv_delete_clip,iv_close,iv_gallery" />',
    "gp_idle group")
xml = replace_once(
    xml,
    'app:constraint_referenced_ids="record_button,iv_delete_clip" />',
    'app:constraint_referenced_ids="record_button,iv_delete_clip,iv_gallery" />',
    "gp_bottom group")
gallery_view = '''    <!-- SetRise patch: gallery button -->
    <ImageView
        android:id="@+id/iv_gallery"
        android:layout_width="46dp"
        android:layout_height="46dp"
        android:alpha="0.85"
        android:background="@drawable/tavmagic_selector_record_video_music_button_background"
        android:padding="10dp"
        android:src="@android:drawable/ic_menu_gallery"
        app:layout_constraintBottom_toBottomOf="@+id/record_button"
        app:layout_constraintEnd_toStartOf="@+id/record_button"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintTop_toTopOf="@+id/record_button" />

'''
speed_tag = "    <com.tencent.qcloud.ugckit.module.record.RecordSpeedLayout"
xml = replace_once(xml, speed_tag, gallery_view + speed_tag, "RecordSpeedLayout")

# ---- java -----------------------------------------------------------------
java = replace_once(
    java,
    "    private Group mBottomGroup;\n",
    "    private Group mBottomGroup;\n    private ImageView mIvGallery; // " + MARK + "\n",
    "mBottomGroup field")
java = replace_once(
    java,
    "        mBottomGroup = findViewById(R.id.gp_bottom);\n",
    "        mBottomGroup = findViewById(R.id.gp_bottom);\n"
    "        mIvGallery = findViewById(R.id.iv_gallery);\n"
    "        mIvGallery.setOnClickListener(v -> {\n"
    "            MediaSelectorOptions galleryOptions = MediaSelectorOptions.forSingleSelection();\n"
    "            galleryOptions.mediaCategory = MediaCategory.VIDEO;\n"
    "            galleryOptions.showAllCategoryItem = false;\n"
    "            mMediaSelectorProvider.launchMediaSelector(2, galleryOptions);\n"
    "        });\n",
    "gp_bottom lookup")
java = replace_once(
    java,
    "        mMediaSelectorProvider.registerCallback((requestCode, result, args) -> {\n",
    "        mMediaSelectorProvider.registerCallback((requestCode, result, args) -> {\n"
    "            if (requestCode == 2) {\n"
    "                if (result == null || result.getPathList() == null\n"
    "                        || result.getPathList().isEmpty()) {\n"
    "                    return;\n"
    "                }\n"
    "                TAVFlutterEditActivity.start(TUIVideoRecordActivity.this, result,\n"
    "                        mEditOption, mCurProcessor);\n"
    "                finish();\n"
    "                return;\n"
    "            }\n",
    "media selector callback")
java = replace_once(
    java,
    "UGCKitRecordConfig.getInstance().mMinDuration = 6 * 1000;",
    f"UGCKitRecordConfig.getInstance().mMinDuration = {MIN_DURATION_MS};",
    "mMinDuration")
java = replace_once(
    java,
    "UGCKitRecordConfig.getInstance().mMaxDuration = 60 * 1000;",
    f"UGCKitRecordConfig.getInstance().mMaxDuration = {MAX_DURATION_MS};",
    "mMaxDuration")

# ---- write (only after every replacement succeeded) -------------------------
for path, text, original in ((java_file, java, None), (layout_file, xml, None)):
    backup = path.with_name(path.name + ".orig")
    if not backup.exists():
        backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
    path.write_text(text, encoding="utf-8")
print(f"Patched {java_file.relative_to(pkg)}")
print(f"Patched {layout_file.relative_to(pkg)}")

#!/usr/bin/env python3
"""Safe helper for the Tencent UGSV (TAVMagicFlutter) archive.

Modes (all read the archive with zipfile; nothing is extracted unless `extract`):

  verify  ZIP                      integrity check + path-safety check
  review  ZIP OUT_DIR              write archive-paths.txt, source-files.txt,
                                   archive-info.txt and tencent-ugsv-review.tar.gz
  extract ZIP DEST                 safe extraction of the COMPLETE archive
                                   (binaries included) into DEST

Run with `python3 -I` so the interpreter ignores the current directory.

The review bundle is only for reading. It deliberately leaves out large and
binary files. It is NOT the SDK the app builds with: `extract` keeps every file.
"""
import hashlib
import io
import os
import posixpath
import stat
import sys
import tarfile
import time
import zipfile

TEXT_EXTENSIONS = {
    ".dart", ".yaml", ".yml", ".md", ".txt", ".json", ".gradle", ".kts",
    ".kt", ".java", ".xml", ".properties", ".pro", ".cfg", ".toml",
    ".swift", ".h", ".m", ".mm", ".podspec", ".plist", ".cmake", ".sh",
    ".gitignore", ".lock",
}
IMPORTANT_NAMES = {
    "pubspec.yaml", "pubspec.lock", "readme", "readme.md", "changelog.md",
    "license", "build.gradle", "build.gradle.kts", "settings.gradle",
    "settings.gradle.kts", "androidmanifest.xml", "podfile", "proguard-rules.pro",
}
BINARY_EXTENSIONS = {
    ".so", ".a", ".aar", ".jar", ".dylib", ".framework", ".xcframework",
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".mp4", ".mov", ".mp3", ".aac",
    ".wav", ".ttf", ".otf", ".bin", ".dat", ".zip", ".model", ".bundle",
}
MAX_REVIEW_FILE_BYTES = 512 * 1024
MAX_REVIEW_TOTAL_BYTES = 40 * 1024 * 1024


def fail(msg):
    print(f"ERROR: {msg}", file=sys.stderr)
    sys.exit(1)


def human(n):
    for unit in ("B", "KB", "MB", "GB"):
        if n < 1024 or unit == "GB":
            return f"{n:.1f} {unit}" if unit != "B" else f"{n} B"
        n /= 1024


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def unsafe_reason(info):
    name = info.filename
    if "\\" in name:
        return "backslash in path"
    if name.startswith("/") or (len(name) > 1 and name[1] == ":"):
        return "absolute path"
    if "\x00" in name:
        return "NUL byte in path"
    parts = name.split("/")
    if ".." in parts:
        return "parent-directory component"
    mode = info.external_attr >> 16
    if mode and stat.S_ISLNK(mode):
        return "symbolic link"
    return None


def open_zip(path):
    try:
        zf = zipfile.ZipFile(path)
    except (zipfile.BadZipFile, OSError) as e:
        fail(f"not a readable zip archive: {e}")
    bad = zf.testzip()
    if bad is not None:
        fail(f"corrupt member in archive (CRC mismatch): {bad}")
    problems = []
    for info in zf.infolist():
        why = unsafe_reason(info)
        if why:
            problems.append(f"{info.filename!r}: {why}")
    if problems:
        shown = "\n  ".join(problems[:20])
        fail(f"{len(problems)} unsafe path(s) in archive, refusing to continue:\n  {shown}")
    return zf


def mode_verify(zip_path):
    zf = open_zip(zip_path)
    n_files = sum(1 for i in zf.infolist() if not i.is_dir())
    print(f"OK: {n_files} files, integrity and paths verified")


def is_review_candidate(info):
    if info.is_dir():
        return False
    name = info.filename
    base = posixpath.basename(name).lower()
    ext = posixpath.splitext(base)[1]
    if ext in BINARY_EXTENSIONS:
        return False
    if info.file_size > MAX_REVIEW_FILE_BYTES:
        return False
    return base in IMPORTANT_NAMES or ext in TEXT_EXTENSIONS


def looks_binary(data):
    return b"\x00" in data[:4096]


def mode_review(zip_path, out_dir):
    zf = open_zip(zip_path)
    os.makedirs(out_dir, exist_ok=True)
    infos = zf.infolist()
    files = [i for i in infos if not i.is_dir()]

    with open(os.path.join(out_dir, "archive-paths.txt"), "w", encoding="utf-8") as f:
        for i in sorted(files, key=lambda x: x.filename):
            f.write(f"{i.file_size:>12}  {i.filename}\n")

    selected, skipped_big, skipped_binary = [], [], []
    for i in sorted(files, key=lambda x: x.filename):
        base = posixpath.basename(i.filename).lower()
        ext = posixpath.splitext(base)[1]
        if ext in BINARY_EXTENSIONS:
            skipped_binary.append(i)
        elif is_review_candidate(i):
            selected.append(i)
        elif (base in IMPORTANT_NAMES or ext in TEXT_EXTENSIONS) and i.file_size > MAX_REVIEW_FILE_BYTES:
            skipped_big.append(i)

    tar_path = os.path.join(out_dir, "tencent-ugsv-review.tar.gz")
    included, total = [], 0
    with tarfile.open(tar_path, "w:gz") as tar:
        for i in selected:
            if total + i.file_size > MAX_REVIEW_TOTAL_BYTES:
                skipped_big.append(i)
                continue
            data = zf.read(i)
            if looks_binary(data):
                skipped_binary.append(i)
                continue
            ti = tarfile.TarInfo(name="review/" + i.filename)
            ti.size = len(data)
            ti.mtime = int(time.mktime(i.date_time + (0, 0, -1)))
            ti.mode = 0o644
            tar.addfile(ti, io.BytesIO(data))
            included.append(i)
            total += len(data)

    with open(os.path.join(out_dir, "source-files.txt"), "w", encoding="utf-8") as f:
        for i in included:
            f.write(f"{i.file_size:>12}  {i.filename}\n")

    by_ext = {}
    for i in files:
        ext = posixpath.splitext(i.filename)[1].lower() or "(none)"
        c, s = by_ext.get(ext, (0, 0))
        by_ext[ext] = (c + 1, s + i.file_size)

    top_dirs = sorted({i.filename.split("/")[0] for i in infos if i.filename.split("/")[0]})
    with open(os.path.join(out_dir, "archive-info.txt"), "w", encoding="utf-8") as f:
        f.write(f"archive: {os.path.basename(zip_path)}\n")
        f.write(f"archive size: {human(os.path.getsize(zip_path))}\n")
        f.write(f"archive sha256: {sha256_file(zip_path)}\n")
        f.write(f"files in archive: {len(files)}\n")
        f.write(f"uncompressed size: {human(sum(i.file_size for i in files))}\n")
        f.write(f"top-level entries: {', '.join(top_dirs)}\n\n")
        f.write(f"review bundle: {len(included)} text files, {human(total)} uncompressed, "
                f"{human(os.path.getsize(tar_path))} compressed\n")
        f.write(f"left out of review bundle: {len(skipped_binary)} binary, "
                f"{len(skipped_big)} too large (they are still in the archive and in `extract`)\n\n")
        f.write("files by extension (count, bytes):\n")
        for ext, (c, s) in sorted(by_ext.items(), key=lambda kv: -kv[1][1])[:40]:
            f.write(f"  {ext:<14}{c:>8}  {human(s):>10}\n")
        if skipped_big:
            f.write("\nlarge text files skipped from review:\n")
            for i in skipped_big[:50]:
                f.write(f"  {human(i.file_size):>10}  {i.filename}\n")
        hints = [i.filename for i in files
                 if posixpath.basename(i.filename).lower() == "pubspec.yaml"]
        f.write("\npubspec.yaml files found:\n")
        for h in hints[:50]:
            f.write(f"  {h}\n")

    print(f"review written to {out_dir}: {len(included)} text files in bundle, "
          f"{len(skipped_binary)} binary and {len(skipped_big)} large files left out")


def mode_extract(zip_path, dest):
    zf = open_zip(zip_path)
    os.makedirs(dest, exist_ok=True)
    dest_real = os.path.realpath(dest)
    count = 0
    for info in zf.infolist():
        target = os.path.realpath(os.path.join(dest_real, *info.filename.split("/")))
        if target != dest_real and not target.startswith(dest_real + os.sep):
            fail(f"path escapes destination: {info.filename!r}")
        if info.is_dir():
            os.makedirs(target, exist_ok=True)
            continue
        os.makedirs(os.path.dirname(target), exist_ok=True)
        with zf.open(info) as src, open(target, "wb") as dst:
            while True:
                chunk = src.read(1024 * 1024)
                if not chunk:
                    break
                dst.write(chunk)
        mode = info.external_attr >> 16
        if mode & 0o111:
            os.chmod(target, 0o755)
        count += 1
    print(f"extracted {count} files to {dest}")


def main(argv):
    if len(argv) < 3:
        fail(__doc__)
    mode = argv[1]
    if mode == "verify" and len(argv) == 3:
        mode_verify(argv[2])
    elif mode == "review" and len(argv) == 4:
        mode_review(argv[2], argv[3])
    elif mode == "extract" and len(argv) == 4:
        mode_extract(argv[2], argv[3])
    else:
        fail(__doc__)


if __name__ == "__main__":
    main(sys.argv)

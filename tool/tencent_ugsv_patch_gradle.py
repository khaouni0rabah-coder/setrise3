#!/usr/bin/env python3
"""Patch the Tencent plugin's android/build.gradle so a modern AGP accepts it.

Problem: the vendor file declares its native SDK with

    implementation fileTree(dir: './libs', include: ['*.jar', '*.aar'])

AGP refuses a library that depends on local .aar files through fileTree/files
("Direct local .aar file dependencies are not supported when building an AAR").

Fix: keep the .jar files in the fileTree, and declare every .aar from libs/ as a
normal dependency resolved from a flatDir repository that points at that same
folder. Nothing is copied or renamed; the vendor binaries are untouched.

Usage: tencent_ugsv_patch_gradle.py <plugin_dir>   (the folder holding android/)
Exits non-zero, without writing anything, if the file does not look as expected.
"""
import pathlib
import re
import sys

MARKER = "SETRISE-PATCH"

FILETREE = re.compile(
    r"^([ \t]*)implementation[ \t]+fileTree\(dir:[ \t]*'\./libs',[ \t]*"
    r"include:[ \t]*\['\*\.jar',[ \t]*'\*\.aar'\]\)[ \t]*$",
    re.M,
)
ALLPROJECTS = re.compile(
    r"^rootProject\.allprojects[ \t]*\{[ \t]*\n([ \t]*)repositories[ \t]*\{[ \t]*\n",
    re.M,
)


def fail(msg: str) -> None:
    print(f"ERROR: {msg}", file=sys.stderr)
    sys.exit(1)


def main() -> None:
    if len(sys.argv) != 2:
        fail("usage: tencent_ugsv_patch_gradle.py <plugin_dir>")
    android = pathlib.Path(sys.argv[1]) / "android"
    gradle = android / "build.gradle"
    libs = android / "libs"
    if not gradle.is_file():
        fail(f"missing {gradle}")
    aars = sorted(p.stem for p in libs.glob("*.aar"))
    if not aars:
        fail(f"no .aar files in {libs}")

    text = gradle.read_text(encoding="utf-8")
    if MARKER in text:
        print("build.gradle already patched, nothing to do")
        return

    if len(FILETREE.findall(text)) != 1:
        fail("expected exactly one \"implementation fileTree(... '*.aar')\" line in "
             "android/build.gradle; the vendor file changed, update this patch")
    if len(ALLPROJECTS.findall(text)) != 1:
        fail("expected exactly one \"rootProject.allprojects { repositories {\" block "
             "in android/build.gradle; the vendor file changed, update this patch")

    def deps(m: "re.Match[str]") -> str:
        ind = m.group(1)
        lines = [
            f"{ind}// {MARKER}: .aar files are declared from a flatDir repository,",
            f"{ind}// because AGP rejects local .aar files declared through fileTree.",
            f"{ind}implementation fileTree(dir: './libs', include: ['*.jar'])",
        ]
        lines += [f"{ind}implementation(name: '{a}', ext: 'aar')" for a in aars]
        return "\n".join(lines)

    text = FILETREE.sub(deps, text, count=1)

    def repos(m: "re.Match[str]") -> str:
        ind = m.group(1)
        return (
            f"// {MARKER}: folder holding the vendor .aar files\n"
            "def setriseTencentAarDir = new File(projectDir, 'libs')\n\n"
            + m.group(0)
            + f"{ind}    flatDir {{ dirs setriseTencentAarDir }}\n"
        )

    text = ALLPROJECTS.sub(repos, text, count=1)

    gradle.with_name("build.gradle.orig").write_text(
        gradle.read_text(encoding="utf-8"), encoding="utf-8"
    )
    gradle.write_text(text, encoding="utf-8")
    print(f"Patched {gradle} ({len(aars)} .aar files declared via flatDir)")


if __name__ == "__main__":
    main()

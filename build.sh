#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="${1:-$PWD/build}"
app="$out/JerboaFocus.app"
export MACOSX_DEPLOYMENT_TARGET=14.0
export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-$out/cache}"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/"
cp LICENSE Assets/*.icns Assets/*.png "$app/Contents/Resources/"
swiftc -O -file-prefix-map "$PWD=." Sources/*.swift -o "$app/Contents/MacOS/JerboaFocus"
strip -x "$app/Contents/MacOS/JerboaFocus"
codesign --force --sign - "$app"
codesign --verify --strict "$app"

#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=14.0
export CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-$PWD/build/cache}"
out="$PWD/build/tests"
mkdir -p "$out"
for suite in Test BondTest LanguageTest WalkTest; do
    swiftc Sources/{Core,Language,Friendship,Movement}.swift "Tests/$suite.swift" -o "$out/$suite"
    "$out/$suite"
done

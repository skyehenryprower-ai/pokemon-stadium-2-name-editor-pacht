#!/usr/bin/env bash
# Build the upstream rental-editor overlay against this repository's own decompilation.
# The user's ROM stays local; only the BPS patch is copied back.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
VERSION="${VERSION:-us}"
UPSTREAM="$ROOT/vendor/stadium2-rental-editor"
ROM="$ROOT/baseroms/$VERSION/baserom.z64"
EXPECTED_US_SHA1="d8343e69a7dc63b869cf6361d87cde64444281d3"

if [[ "$VERSION" != "us" ]]; then
    echo "The rental-editor release currently supports VERSION=us only." >&2
    exit 2
fi

if ! command -v rsync >/dev/null 2>&1; then
    echo "rsync is required. Install it in your Linux/WSL environment." >&2
    exit 2
fi

if [[ ! -f "$UPSTREAM/tools/mod/wsl_build.sh" ]]; then
    echo "Initializing the pinned rental-editor submodule..."
    git -C "$ROOT" submodule update --init vendor/stadium2-rental-editor
fi

if [[ ! -f "$UPSTREAM/tools/mod/wsl_build.sh" ]]; then
    echo "The upstream submodule is missing. Clone this repository with submodules enabled." >&2
    exit 2
fi

if [[ ! -f "$ROOT/Makefile" ]]; then
    echo "Run this from a checkout of the project; Makefile was not found." >&2
    exit 2
fi

if [[ ! -f "$ROM" ]]; then
    echo "Missing your own clean USA ROM: $ROM" >&2
    echo "Place your legally obtained NP3E revision 0 .z64 file there." >&2
    exit 2
fi

actual_sha1="$(sha1sum "$ROM" | awk '{print $1}')"
if [[ "$actual_sha1" != "$EXPECTED_US_SHA1" ]]; then
    echo "The ROM does not match the clean USA revision 0 required by the patch." >&2
    echo "Expected SHA-1: $EXPECTED_US_SHA1" >&2
    echo "Found:          $actual_sha1" >&2
    exit 2
fi

BUILD_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/stadium2-rental-editor.XXXXXX")"
cleanup() {
    status=$?
    if [[ $status -eq 0 ]]; then
        rm -rf "$BUILD_ROOT"
    else
        echo "Build workspace kept for diagnosis: $BUILD_ROOT" >&2
    fi
}
trap cleanup EXIT

mkdir -p "$BUILD_ROOT"
rsync -a --exclude='/.git' "$UPSTREAM/" "$BUILD_ROOT/"
rm -rf "$BUILD_ROOT/decomp"
mkdir -p "$BUILD_ROOT/decomp"

# Use this branch's source as the base game, while keeping the upstream overlay
# and its build tools pinned and unchanged.
rsync -a --delete \
    --exclude='/.git/' \
    --exclude='/vendor/' \
    --exclude='/build/' \
    --exclude='/asm/' \
    --exclude='/mod/' \
    --exclude='/tools/mod/' \
    --exclude='/baseroms/*/baserom.z64' \
    --exclude='/.venv/' \
    --exclude='/assets/' \
    --exclude='/expected/' \
    --exclude='/.splat/' \
    --exclude='/linker_scripts/*/auto/' \
    --exclude='/lib/ultralib/build/' \
    --exclude='/tools/vtxdis' \
    --exclude='__pycache__/' \
    --exclude='*.o' \
    "$ROOT/" "$BUILD_ROOT/decomp/"

mkdir -p "$BUILD_ROOT/baseroms/$VERSION"
cp "$ROM" "$BUILD_ROOT/baseroms/$VERSION/baserom.z64"

echo "Building the project's stock ROM in a temporary workspace..."
VERSION="$VERSION" bash "$BUILD_ROOT/tools/mod/wsl_build.sh" init

echo "Building the rental-editor overlay and BPS patch..."
VERSION="$VERSION" bash "$BUILD_ROOT/tools/mod/wsl_build.sh" mod

PATCH="$BUILD_ROOT/build/stadium2-rental-editor-$VERSION.bps"
if [[ ! -s "$PATCH" ]]; then
    echo "Build finished without producing the expected BPS patch: $PATCH" >&2
    exit 1
fi

mkdir -p "$ROOT/build"
cp "$PATCH" "$ROOT/build/stadium2-rental-editor-$VERSION.bps"
echo "Done: $ROOT/build/stadium2-rental-editor-$VERSION.bps"
echo "Apply this BPS patch to your own matching USA ROM to make a test copy."

#!/bin/bash
# Prepare godot/: stock Godot 3.3.4-stable + this repository's additions (overlay/) + the small edits to stock files (patches/).
# usage: ./setup.sh [godot-3.3.4-stable.tar.gz]   (without the argument the tarball is downloaded from GitHub)
set -eu
cd "$(dirname "$0")"
[ ! -e godot ] || { echo "godot/ already exists; remove it first to start again" >&2; exit 1; }
TAR=${1:-}
if [ -z "$TAR" ]; then
    TAR=dl/godot-3.3.4-stable.tar.gz
    mkdir -p dl
    [ -f "$TAR" ] || curl -L -o "$TAR" https://github.com/godotengine/godot/archive/refs/tags/3.3.4-stable.tar.gz
fi
mkdir godot
tar xzf "$TAR" -C godot --strip-components=1
[ -f godot/platform/server/detect.py ] || { echo "that does not look like the Godot source" >&2; exit 1; }
patch -d godot -p1 < patches/0001-stock-godot-edits.patch
cp -r overlay/. godot/
cp godot/platform/server/logo.png godot/platform/sf3500/logo.png   # the platform needs a logo file; reuse stock Godot's
echo "godot/ ready. Build with ./build.sh sf3500 (handheld) or ./build.sh host (PC, for tests)"

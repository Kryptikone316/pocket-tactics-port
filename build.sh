#!/bin/sh
# SPDX-License-Identifier: MIT
# Builds pockettactics.mipsel: stock Godot 3.5.3-stable (downloaded, or give the tarball) + the spine (software renderer,
# sf3500 platform), then stages the package (see package.sh).
#
#   SF3500_TC=/path/to/toolchain/host PYTHON=/path/to/python3-with-scons [GODOT_TARBALL=godot-3.5.3-stable.tar.gz] ./build.sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
: "${SF3500_TC:?Set SF3500_TC to the SF3500 MIPS toolchain host directory}"
export SF3500_TC
[ -f spine/setup.sh ] || git submodule update --init spine
cd spine
rm -rf godot build-tools
./setup.sh 3.5.3 ${GODOT_TARBALL:+"$GODOT_TARBALL"}
./build.sh sf3500
cd ..
SPINE=$PWD/spine ./package.sh

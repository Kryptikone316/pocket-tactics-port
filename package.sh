#!/bin/bash
# Stage the framework-only package (no game data) in package/: "Pocket Tactics.sh" + pockettactics/
# usage: ./package.sh   (after building the engine in spine/, as build.sh does; SF3500_TC as for the build)
set -e
cd "$(dirname "$0")"
: "${SF3500_TC:?set SF3500_TC to the toolchain root}"
SPINE=${SPINE:-$PWD/spine}
OUT=$PWD/package
BIN=${BIN:-$SPINE/godot/bin/godot_sf3500.sf3500.opt.mips}
rm -rf "${OUT:?}/pockettactics" "${OUT:?}/Pocket Tactics.sh"
mkdir -p "$OUT/pockettactics/gamedata" "$OUT/pockettactics/licenses"
"$SF3500_TC/bin/mips-mti-linux-gnu-strip" -o "$OUT/pockettactics/pockettactics.mipsel" "$BIN"
cp package-src/run.sh "$OUT/pockettactics/run.sh"; chmod +x "$OUT/pockettactics/run.sh"
cp package-src/game.ini package-src/README.txt package-src/NOTICE.md package-src/boxart.png "$OUT/pockettactics/"
cp package-src/pockettactics-help.png "$OUT/pockettactics/"
cp package-src/gamedata-README.txt "$OUT/pockettactics/gamedata/README.txt"
cp "$SPINE/godot/LICENSE.txt" "$OUT/pockettactics/licenses/Godot-LICENSE.txt"
cp "$SPINE/godot/COPYRIGHT.txt" "$OUT/pockettactics/licenses/Godot-COPYRIGHT.txt"
cp package-src/LICENSE "$OUT/pockettactics/licenses/Port-LICENSE.txt"
cp package-src/licenses/font8x8.txt "$OUT/pockettactics/licenses/font8x8.txt"
printf '#!/bin/sh\nset -eu\nexec /mnt/sdcard/roms/ports/pockettactics/run.sh "$@"\n' > "$OUT/Pocket Tactics.sh"
chmod +x "$OUT/Pocket Tactics.sh"
# the package must never hold game data
if find "$OUT" \( -name '*.pck' -o -name '*.x86_64' \) | grep -q .; then echo "game data found in the package" >&2; exit 1; fi
ls -la "$OUT/pockettactics"

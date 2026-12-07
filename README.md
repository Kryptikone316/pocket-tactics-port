# Pocket Tactics runner for the Datafrog SF3500

An unofficial, fan-made way to run **Pocket Tactics** (Team Potato, GBJAM 8, 2020) on the Datafrog SF3500 handheld
(32-bit little-endian MIPS, TreeFrogUI). It is not made, approved or endorsed by the game's makers.

**This repository holds no game files.** Pocket Tactics is a Godot 3 game; the game file (`pocket_tactics.pck`) is the
player's own download from https://team-potato.itch.io/pocket-tactics. What is here is the *engine side*: Godot 3.3.4
itself, with two additions that let it run on a device that has no GPU and no GL, plus the launcher around it. The
game runs unmodified.

## What the additions are
Everything is applied on top of a stock `godot-3.3.4-stable` source tree (`overlay/` is copied in, `patches/` edits three
stock files by a few lines).

- `overlay/drivers/sw/`: a **software 2D renderer** (`RasterizerSW`). It implements Godot's rasterizer interfaces for the
  canvas only (rects, nine-patches, lines, polygons, circles, multimeshes for CPUParticles2D, clip rects, nearest
  sampling, the GLES2 backend's pixel snapping rule) and draws into an RGB565 frame. Not supported: 3D, lights, shaders,
  filtering, skeletons.
- `overlay/platform/sf3500/`: a **platform** (`platform=sf3500`) with the OS class, a mixer-to-device audio driver, the
  pad, and `launcher_menu.cpp`, the settings screen shown before the game starts. `glue/` talks to the device's display,
  sound and pad drivers (derived from TreeFrogUI's SF3000 patches).
- `package-src/`: `run.sh`, notices, the help image shown when the game file is missing, fan-made box art.
- `tools/`, `testproj/`: development aids (see `docs/DEV-NOTES.md`).

## Settings screen
Before the game starts: **Start game / Display (Fast or Sharp) / Sound (On or Off) / Exit**. The choices are kept in
`settings.ini` (plain `key=value` with comments, editable by hand). Fast = a 256x144 frame that the display hardware
scales up (lighter on the CPU, slightly soft edges); Sharp = 640x480 with an exact 3x zoom of the 160x144 game.
Sound Off does not start the sound driver at all.

## Building
```
./setup.sh [godot-3.3.4-stable.tar.gz]     # unpacks stock Godot into godot/, applies the patch and the overlay
SF3500_TC=<Codescape MIPS toolchain root> PYTHON=<python3 with SCons> ./build.sh sf3500
SF3500_TC=... ./package.sh                  # package/: "Pocket Tactics.sh" + pockettactics/ (no game data)
./build.sh host                             # native x86-64 build of the same platform, for tests
```
The toolchain is gcc 6.3 (Codescape MTI) against a glibc 2.20 sysroot, as on the device. The binary must stay PIE and
link `libatomic` dynamically (non-PIE crashes on this glibc).

## Using the package
Copy `Pocket Tactics.sh` and `pockettactics/` to `roms/ports/` on the card, put `pocket_tactics.pck` in
`pockettactics/gamedata/` (see `package-src/gamedata-README.txt`), start "Pocket Tactics". If the file is missing the
standard help screen with a QR code to the download page is shown.

## Licence
The additions in this repository are MIT (`LICENSE`). Godot is MIT (Copyright Juan Linietsky, Ariel Manzur and Godot
Engine contributors) and is downloaded unmodified apart from `patches/`. The 8x8 font (`font8x8_basic`) is public
domain. The game itself has no published licence and is not part of this repository or of the package.

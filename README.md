# Pocket Tactics runner for the Datafrog SF3500

An unofficial, fan-made way to run **Pocket Tactics** (Team Potato, GBJAM 8, 2020) on the Datafrog SF3500 handheld
(32-bit little-endian MIPS, TreeFrogUI). It is not made, approved or endorsed by the game's makers.

**This repository holds no game files.** Pocket Tactics is a Godot 3 game; the game file (`pocket_tactics.pck`) is the
player's own download from https://team-potato.itch.io/pocket-tactics. What is here is the *engine side*: Godot 3.5.3
itself (the game's file was made with 3.3.4; the newer engine opens it), with two additions that let it run on a device
that has no GPU and no GL, plus the launcher around it. The game runs unmodified.

## What the additions are
The engine work is in the separate **spine** repository,
[godot3-sf3500-spine](https://github.com/Kryptikone316/godot3-sf3500-spine), pulled in here as `spine/` (the same code the
Diver Down and Dome Romantik ports use). It is applied on top of a stock `godot-3.5.3-stable` source tree:

- a **software 2D renderer** (`RasterizerSW`): rects, nine-patches, lines, polygons, circles, multimeshes for CPUParticles2D,
  clip rects, nearest sampling, the GLES2 backend's pixel snapping rule, drawn into an RGB565 frame. Not supported: 3D,
  lights, shaders, filtering, skeletons.
- a **platform** (`platform=sf3500`) with the OS class, a mixer-to-device audio driver, the pad, and the settings screen shown
  before the game starts. It talks to the device's display, sound and pad drivers (derived from TreeFrogUI's SF3000 patches).

This repository only holds what is specific to Pocket Tactics, in `package-src/`: `run.sh`, `game.ini` (settings screen text
and the Fast frame size), notices, the help image shown when the game file is missing, fan-made box art. `docs/DEV-NOTES.md`
has device and renderer notes from the first version of this port.

## Settings screen
Before the game starts: **Start game / Display (Fast or Sharp) / Sound (On or Off) / Exit**. The choices are kept in
`settings.ini` (plain `key=value` with comments, editable by hand). Fast = a 256x144 frame that the display hardware
scales up (lighter on the CPU, slightly soft edges); Sharp = 640x480 with an exact 3x zoom of the 160x144 game.
Sound Off does not start the sound driver at all.

## Building
```
git clone --recurse-submodules https://github.com/Kryptikone316/pocket-tactics-port
SF3500_TC=<Codescape MIPS toolchain root> PYTHON=<python3 with SCons> ./build.sh    # builds the engine in spine/ and stages package/
```
`GODOT_TARBALL=<godot-3.5.3-stable.tar.gz>` uses a tarball you already have (it is checked against a pinned SHA-256). The result is
`package/`: "Pocket Tactics.sh" + pockettactics/ (no game data). For a native PC build used in tests, see the spine's `build.sh host`.
The toolchain is gcc 6.3 (Codescape MTI) against a glibc 2.20 sysroot, as on the device. The binary must stay PIE and
link `libatomic` dynamically (non-PIE crashes on this glibc).

## Using the package
Copy `Pocket Tactics.sh` and `pockettactics/` to `roms/ports/` on the card, put `pocket_tactics.pck` in
`pockettactics/gamedata/` (see `package-src/gamedata-README.txt`), start "Pocket Tactics". If the file is missing the
standard help screen with a QR code to the download page is shown.

## Licence
The additions in this repository are MIT (`LICENSE`). Godot is MIT (Copyright Juan Linietsky, Ariel Manzur and Godot
Engine contributors) and is downloaded unmodified apart from the spine's `patches/`. The 8x8 font (`font8x8_basic`) is public
domain. The game itself has no published licence and is not part of this repository or of the package.

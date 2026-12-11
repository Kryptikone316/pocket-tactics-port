# Pocket Tactics runner (SF3500) - notices

This package contains no part of the game Pocket Tactics. It runs the game file you provide yourself.

## What is in here
- `pockettactics.mipsel`: the Godot Engine 3.5.3 (stable) with two additions for the Datafrog SF3500:
  a software 2D renderer (`drivers/sw/`) and a platform layer (`platform/sf3500/`). Godot is MIT licensed
  (Copyright (c) 2014-present Godot Engine contributors; Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur);
  its licence and third-party notices (FreeType, libpng, zlib, PCRE2, stb_vorbis, and others) are in `licenses/`.
- The platform layer's display, sound and pad glue is derived from TreeFrogUI's SF3000 patches, distributed under
  GPL-compatible terms.
- The additions by AthruZ (Kryptikone316) are under the MIT licence (`licenses/Port-LICENSE.txt`).
- The settings screen uses the 8x8 bitmap font `font8x8_basic` by Daniel Hepper, public domain (`licenses/font8x8.txt`).
- Box art `boxart.png` is fan-made artwork that uses no game assets.

## Not in here
The game (code, art, music) belongs to its authors (Team Potato and contributors, see the itch.io page). It carries no
published licence, so it is not distributed with this port; download it from its authors' page.

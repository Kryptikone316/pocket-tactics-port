# Development notes

## Device facts that shaped the design
- HiChip HC16xx, MIPS32r2 74Kc hard float, ~170 MB RAM (about 150 MB usable per process), no GPU. Memory bandwidth is only
  ~100-125 MB/s, so frame size matters more than anything: the 256x144 "Fast" frame is about 3x cheaper to blit and
  present than the 640x480 "Sharp" one.
- Pixel work on the device is about 20-25x slower than on a PC. Measured: float mul-add 7 ns, `floorf` 67 ns,
  `clock_gettime` ~400 ns, a pointer chase through 2500 scattered heap objects ~266 ns each.
- The display driver (`driver_sf3500.so`) must be initialised display, then pad, then audio. Audio is a ring buffer
  with a SCHED_FIFO consumer, 48 kHz, 480-frame chunks; Godot's mixer thread is capped at about half a core.
- Pad is a shared word written by the front-end (`/tmp/joy_key`); buttons become Godot joypad buttons
  (A=1 accept, B=0 cancel, X=3, Y=2, L1=4, R1=5, SELECT=8, START=11, D-pad 12-15). SELECT+START quits.

## Renderer notes
- Textures are kept as RGBA8; LA8/L8/RGB8/RGBA8 convert on a fast path. Render targets are RGBA8 buffers.
- Triangles use a scanline fill with analytic spans and plane-equation attributes (`PT_SELFTEST=1` compares it with the
  original per-pixel routine on random triangles: untextured output is bit-identical). 1:1 integer rects have their own
  fast path (also self-tested bit-identical to the general path).
- Vertices that are NaN or beyond +-1e5 make the whole primitive drop (a GPU discards them too). This was added while
  chasing a flicker of the 1-pixel Line2D bars; the flicker was gone afterwards on the device.
- Never take the cost of an item that is off screen: items with more than a few commands are culled as a whole.

## Test setup (no device needed)
`./build.sh host` makes a native build of the same platform. Environment hooks (all optional, development only):
`PT_SHOTS=ms,ms,...` screenshots, `PT_PAD="ms:hexmask,..."` scripted pad (`tools/padscript.py` writes the list),
`PT_FPS`, `PT_PERF`, `PT_MEMLOG`, `PT_BENCH`, `PT_NOAUDIO`, `PT_FRAME=WxH`, `PT_SELFTEST`, `PT_NOMENU`,
`PT_MENU_SHOT=file.ppm`, `PT_CAPTURE` (hold L1+R1 to save a burst of frames to `capture/`; `tools/capture2png.py`
turns it into PNGs). `tools/fakedriver.c` is a stand-in for the device's display/sound driver so the MIPS binary can run
under qemu-user (`TF_DRIVER=...`). `tools/pckx.py` lists and extracts a pck, `tools/sheet.py` builds a contact sheet.
`run.sh` turns on the timing/memory lines when an empty file named `debug` is in the port folder.

## Things that went wrong once
- Skipping the audio driver's initialisation left a null driver and a crash: `PT_NOAUDIO` uses Godot's dummy driver.
- A non-PIE link made a PLT that glibc 2.20's loader could not resolve (segfault at start).
- Initialising audio before the display locked the device.

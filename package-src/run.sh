#!/bin/sh
set -u

PORT_DIR=/mnt/sdcard/roms/ports/pockettactics
# The game file is NOT part of this port: gamedata/pocket_tactics.pck, from the free Linux download on
# https://team-potato.itch.io/pocket-tactics (see README.txt). If it is missing, the usual help screen is shown.
if ! /mnt/sdcard/cubegm/port_check.sh \
    pockettactics \
    https://team-potato.itch.io/pocket-tactics \
    /mnt/sdcard/frogui/port-help/pockettactics.png \
    "$PORT_DIR" gamedata/pocket_tactics.pck; then exit 0; fi
rm -f /mnt/sdcard/cubegm/port_error.txt
cd "$PORT_DIR"
export LD_LIBRARY_PATH=/mnt/sdcard/cubegm/lib:/mnt/sdcard/cubegm/usr/lib:${LD_LIBRARY_PATH:-}
PCK="$PORT_DIR/gamedata/pocket_tactics.pck"

# Display mode and sound are chosen on the settings screen the program shows before the game starts; they are kept in
# settings.ini next to this script (plain key=value lines, can be edited by hand).

# Saved games and settings go here (the game keeps them under "Pocket Tactics" in the data folder).
mkdir -p "$PORT_DIR/save"
export XDG_DATA_HOME="$PORT_DIR/save"
export XDG_CONFIG_HOME="$PORT_DIR/save"
export HOME="$PORT_DIR/save"

# The engine renders in software and hands frames to the device display driver, the sound goes
# through the device sound driver; there is no SDL, GL or X11 involved.

# Diagnostics are off unless a file named "debug" is in this folder: then the log gets frame timing, memory and
# a micro benchmark, and is pushed to the card every second so that it survives a lock-up of the device.
SYNCER=
stop_syncer() { [ -n "$SYNCER" ] && kill "$SYNCER" 2>/dev/null; return 0; }
if [ -f "$PORT_DIR/debug" ]; then
    export PT_MEMLOG=1
    export PT_BENCH=1
    export PT_CAPTURE=1
    ( while :; do sync; sleep 1; done ) &
    SYNCER=$!
    # also when the front end ends this script: the loop must not outlive it
    trap stop_syncer EXIT
    trap 'exit 143' TERM HUP INT
fi

# Output goes to log.txt in the port folder, with an exit code line.
[ -f log.txt ] && cp log.txt log.prev.txt
: > log.txt
rc=0
"$PORT_DIR/pockettactics.mipsel" --main-pack "$PCK" < /dev/null >> log.txt 2>&1 || rc=$?
echo "EXIT CODE: $rc" >> log.txt
stop_syncer
sync
exit "$rc"

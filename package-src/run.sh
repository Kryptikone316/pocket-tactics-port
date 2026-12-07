#!/bin/sh
set -u

PORT_DIR=/mnt/sdcard/roms/ports/pockettactics
cd "$PORT_DIR"
rm -f /mnt/sdcard/cubegm/port_error.txt
export LD_LIBRARY_PATH=/mnt/sdcard/cubegm/lib:/mnt/sdcard/cubegm/usr/lib:${LD_LIBRARY_PATH:-}

# The game data is NOT part of this port. Put the game's own pck in gamedata/ (see README.txt):
#   pocket_tactics.pck  from the free Linux download on https://team-potato.itch.io/pocket-tactics
#   PocketTactics.pck   from the PortMaster Pocket Tactics port
PCK=
for f in "$PORT_DIR/gamedata/pocket_tactics.pck" "$PORT_DIR/gamedata/PocketTactics.pck" \
         "$PORT_DIR/pocket_tactics.pck" "$PORT_DIR/PocketTactics.pck"; do
    if [ -f "$f" ]; then PCK=$f; break; fi
done
if [ -z "$PCK" ]; then
    # same "game data missing" help screen the other ports use
    if [ -x /mnt/sdcard/cubegm/port_check.sh ]; then
        /mnt/sdcard/cubegm/port_check.sh pockettactics \
            https://team-potato.itch.io/pocket-tactics \
            /mnt/sdcard/frogui/port-help/pockettactics.png \
            "$PORT_DIR/gamedata" pocket_tactics.pck
    fi
    echo "Pocket Tactics: game data (pocket_tactics.pck) not found in $PORT_DIR/gamedata" > log.txt
    exit 0
fi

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
if [ -f "$PORT_DIR/debug" ]; then
    export PT_MEMLOG=1
    export PT_BENCH=1
    export PT_CAPTURE=1
    ( while :; do sync; sleep 1; done ) &
    SYNCER=$!
fi

# Output goes to log.txt in the port folder, with an exit code line.
[ -f log.txt ] && cp log.txt log.prev.txt
: > log.txt
rc=0
"$PORT_DIR/pockettactics.mipsel" --main-pack "$PCK" < /dev/null >> log.txt 2>&1 || rc=$?
echo "EXIT CODE: $rc" >> log.txt
[ -n "$SYNCER" ] && kill "$SYNCER" 2>/dev/null
sync
exit "$rc"

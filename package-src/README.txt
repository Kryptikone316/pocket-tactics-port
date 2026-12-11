Pocket Tactics - runner for the Datafrog SF3500
================================================

Pocket Tactics is a GameBoy-styled tactics game by Team Potato (GBJAM 8, 2020):
https://team-potato.itch.io/pocket-tactics   Source: https://gitlab.com/team-potato/pocket_tactics

This port contains NO game data. It is only the engine side: a build of the open source Godot 3.5.3
engine for this handheld (no GPU here, so it draws in software), plus the launcher. You supply the game:

1. Download pocket-tactics-linux.zip from the itch.io page above (free).
2. Copy pocket_tactics.pck out of it into  roms/ports/pockettactics/gamedata/  on the card.
3. Start "Pocket Tactics" from the Ports list.

Settings screen
  Before the game starts a small screen asks how to run it (A selects, the D-pad moves, START plays):
    Start game          go on to the game
    Display: Fast/Sharp Fast = a small 256x144 frame that the display hardware scales up: lighter on the CPU, slightly
                        soft edges (first-run default).  Sharp = 640x480 frame with an exact 3x zoom: pixel-exact.
    Sound: On/Off       Off does not start the sound driver at all
    Exit                leave without starting
  The choices are saved in settings.ini next to this file (plain key=value lines with comments; editing it by hand
  works too). Set show_menu=no in it to skip the screen; hold SELECT while the game starts to bring it back.

Controls
  D-pad      move the cursor / menu
  A          accept (select, attack, talk)
  B          cancel (back, change the active character on the map)
  START      pause menu
  SELECT     back
  SELECT + START together: leave the game at once

Files this port writes (in its own folder): save/ (game settings and progress), log.txt (last run), log.prev.txt.
Diagnostics: create an empty file named "debug" in this folder to get timing, memory and benchmark lines in log.txt (it is also synced to the card every second).

Known upstream issue (not caused by this port): after beating the enemy side, units that cannot reach the well can leave a level stuck.

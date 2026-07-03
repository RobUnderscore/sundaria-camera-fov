#!/usr/bin/env bash
# Build DoS-Tool.asi and assemble a releasable zip (ASI loader + tool + instructions).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

# 1) build the tool
"$HERE/build.sh"

ASI="$HERE/build/DoS-Tool.asi"
LOADER="$HERE/vendor/winmm.dll"
[[ -f "$ASI" ]] || { echo "!! build produced no DoS-Tool.asi"; exit 1; }
[[ -f "$LOADER" ]] || { echo "!! missing vendor/winmm.dll (Ultimate ASI Loader)"; exit 1; }

# 2) stage
STAGE="$HERE/dist/DoS-Tool"
rm -rf "$HERE/dist"; mkdir -p "$STAGE"
cp "$LOADER" "$STAGE/winmm.dll"
cp "$ASI"    "$STAGE/DoS-Tool.asi"
cp "$HERE/LICENSE" "$STAGE/LICENSE.txt"

cat > "$STAGE/INSTALL.txt" <<'TXT'
DoS-Tool - camera enhancement overlay for Dungeons of Sundaria
==============================================================
In-game menu (press INSERT) to change the third-person camera:
  * FOV override
  * Camera distance override (zoom further out/in)
  * Disable camera collision (no zoom-in at walls)
Client-side only; it changes your own camera, nothing else. No anti-cheat.

INSTALL
-------
Find the game folder: Steam > Dungeons of Sundaria > Manage > Browse local files,
then open  Archon\Binaries\Win64\
Copy BOTH  winmm.dll  and  DoS-Tool.asi  into that folder.

WINDOWS: launch the game, load into a dungeon, press INSERT.

LINUX / STEAM DECK (Proton): also set Steam > Properties > Launch Options:
    WINEDLLOVERRIDES="winmm=n,b" %command%
then launch, load in, press INSERT.

UNINSTALL: delete winmm.dll and DoS-Tool.asi (and remove the launch option on Linux).

winmm.dll is Ultimate ASI Loader (ThirteenAG, MIT). If you already run another ASI
loader / proxy, just drop DoS-Tool.asi into your plugins folder instead.
TXT

# 3) zip
OUT="$HERE/dist/DoS-Tool.zip"
( cd "$HERE/dist" && zip -rq "DoS-Tool.zip" "DoS-Tool" )
echo ">> Release: $OUT"
unzip -l "$OUT"

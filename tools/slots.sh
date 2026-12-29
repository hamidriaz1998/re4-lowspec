#!/usr/bin/env bash
# usage: slots.sh NN    leaves only save slot NN (plus the system file) in the live save folder, for tests.
#        slots.sh real  puts back your own saves from before the tests.
cd "$(dirname "$0")"; . ./env.sh; need SAVE_DIR SAVE_BACKUP
L=$SAVE_DIR B=$SAVE_BACKUP U=$TEST_SAVES
pgrep -x re4.exe >/dev/null && { echo "game is running, not touching saves"; exit 1; }
[ -d "$L" ] && [ -s "$B/data00-1.bin" ] || { echo "live folder or backup missing"; exit 1; }
if [ "$1" = real ]; then src=("$B"/*.bin); else src=("$B/data00-1.bin" "$U/data0${1}slot.bin"); fi
for f in "${src[@]}"; do [ -s "$f" ] || { echo "missing $f"; exit 1; }; done
mkdir -p ../backup
P=$(mktemp -d "$PWD/../backup/live-before-swap-XXXX"); mv "$L"/*.bin "$P"/ && cp -p "${src[@]}" "$L"/ && ls "$L" | tr '\n' ' '

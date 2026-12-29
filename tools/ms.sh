#!/usr/bin/env bash
# Prints the hidden game's average frame time in ms over 6 seconds.
cd "$(dirname "$0")"; . ./env.sh; f=$(mktemp "$T/ms.XXXX")
echo 'print(LAB.n, os.clock())' > "$f"
a=$(bash lab.sh "$f"); sleep 6; b=$(bash lab.sh "$f"); rm -f "$f"
echo "$a $b" | awk '$3>$1{printf "%.1f", ($4-$2)*1000/($3-$1)}'
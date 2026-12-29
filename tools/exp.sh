#!/usr/bin/env bash
# usage: exp.sh FILE   each line is: name | lua to switch on | lua to switch off
cd "$(dirname "$0")"; . ./env.sh
ms() { echo 'print(LAB.n, os.clock())' > $T/c.lua; a=$(bash lab.sh $T/c.lua); sleep 2.5; b=$(bash lab.sh $T/c.lua); echo "$a $b" | awk '{printf "%.1f", ($4-$2)*1000/($3-$1)}'; }
run() { echo "$1" > $T/x.lua; bash lab.sh $T/x.lua; }
while IFS='|' read -r name on off <&3 || [ -n "$name" ]; do
  [ -z "$name" ] && continue
  base=$(ms); msg=$(run "$on"); sleep 1.5; v=$(ms)
  [ -n "${SHOT:-}" ] && bash keys.sh "$T/exp-$(echo $name).png"
  msg2=$(run "$off"); sleep 1.5
  echo "$name base=$base now=$v $msg $msg2"
done 3< "$1"
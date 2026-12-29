#!/usr/bin/env bash
# usage: exp2.sh FILE   like exp.sh, but reports GPU time per batch
cd "$(dirname "$0")"; . ./env.sh; need GAME_DIR; Q="$GAME_DIR/queue.json"
run() { echo "$1" > $T/x.lua; bash lab.sh $T/x.lua | tr '\n' ' '; }
sleep 3; echo "baseline: $(python3 -I slots.py "$Q")"
while IFS='|' read -r name on off <&3 || [ -n "$name" ]; do
  msg=$(run "$on"); sleep 4.5; r=$(python3 -I slots.py "$Q"); m2=$(run "$off"); sleep 1.2
  echo "$name: $r  $msg$m2"
done 3< "$1"
sleep 4; echo "baseline again: $(python3 -I slots.py "$Q")"
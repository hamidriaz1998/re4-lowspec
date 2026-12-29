#!/usr/bin/env bash
# usage: lab.sh FILE.lua   runs Lua inside the hidden game and prints its output
. "$(dirname "$0")/env.sh"; need GAME_DIR; D="$GAME_DIR/reframework/data"
seq=$(date +%s%N | cut -c6-15)
jq -n --argjson s "$seq" --rawfile c "$1" '{seq:$s,code:$c}' > "$D/lab_cmd.tmp" && mv "$D/lab_cmd.tmp" "$D/lab_cmd.json"
for i in $(seq 1 60); do
  sleep 0.2
  [ "$(jq -r .seq "$D/lab_out.json" 2>/dev/null)" = "$seq" ] && { jq -r '(.out[]?), (if .ok then empty else "ERROR " + .err end)' "$D/lab_out.json"; exit; }
done
echo "no reply from game"
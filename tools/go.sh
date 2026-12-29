#!/usr/bin/env bash
# usage: go.sh LABEL "INI_KEY=VALUE ..." "ENV=VALUE ..."
# Restarts the hidden game with temporary settings, loads slot 15 (castle gate) and measures it.
cd "$(dirname "$0")"; . ./env.sh
need GAME_DIR; G=$GAME_DIR; I="$G/local_config.ini"
Y=$BOTTLE_DIR/bottle.yml
label=$1
pkill -x re4.exe; for i in $(seq 1 30); do pgrep -x re4.exe >/dev/null || break; sleep 1; done; sleep 4
cp -p "$Y" $T/bottle.yml.orig
trap 'cp -p $T/bottle.yml.orig "$Y"' EXIT
cp ../backup/local_config.ini "$I"
for kv in $2; do sed -i "s/^${kv%%=*}=.*/$kv/" "$I"; grep "^${kv%%=*}=" "$I"; done
for kv in $3; do sed -i "s|^Environment_Variables:|&\n    ${kv%%=*}: '${kv#*=}'|" "$Y"; done
for kv in ${4:-}; do sed -i "s/^    ${kv%%=*}: .*/    ${kv%%=*}: ${kv#*=}/" "$Y"; done
bash launch-hidden.sh; sleep 78
k=(Insert:0.3:1 Return:0.3:6 space:0.2:3 s:0.15:1.2 space:0.2:4)
for i in 1 2 3 4 5 6; do k+=(Prior:0.15:0.6); done
for i in $(seq 1 15); do k+=(s:0.12:0.45); done
bash keys.sh $T/$label-load.png "${k[@]}"
bash keys.sh $T/$label-x.png space:0.2:75
bash lab.sh inventory.lua > /dev/null; bash lab.sh lab-setup.lua
echo "$label: $(bash ms.sh) ms, again $(bash ms.sh) ms"
bash keys.sh $T/$label.png
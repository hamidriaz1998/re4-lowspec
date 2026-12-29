#!/usr/bin/env bash
# usage: spot.sh SLOT LABEL   restarts the hidden game with the current settings, loads save SLOT (two digits)
# and leaves it ready to measure. Only that save is in the live folder; "slots.sh real" puts yours back.
cd "$(dirname "$0")"; . ./env.sh; slot=$1 label=$2
pkill -x re4.exe; for i in $(seq 1 30); do pgrep -x re4.exe >/dev/null || break; sleep 1; done; sleep 3
bash slots.sh $slot >/dev/null || exit 1
bash launch-hidden.sh; t0=$(date +%s); el() { echo $(($(date +%s)-t0)); }
state() { timeout 6 bash lab.sh $T/state.lua 2>/dev/null; }
until [[ $(state) == *ui1001* ]] || [ $(el) -gt 150 ]; do sleep 1; done; echo "menu at $(el)s"
[ $(el) -gt 150 ] && { echo "menu never appeared"; exit 1; }
DISPLAY=:77 xdotool mousemove 1915 1075
bash keys.sh $T/$label-load.png Insert:0.3:1 Return:0.3:6 space:0.2:3 space:0.2:3
# With one save in the folder the list shows it on row 3 (slot 2), row 5 (slot 15) or row 1 (slot 16).
case $slot in 02) y=552 ;; 16) y=300 ;; *) y=797 ;; esac
for try in 1 2 3; do
  DISPLAY=:77 xdotool mousemove 1100 $((y-8)); sleep 0.5; DISPLAY=:77 xdotool mousemove 1105 $y; sleep 0.7
  bash keys.sh $T/$label-x.png space:0.2:3
  [[ $(state) == *ui1030* ]] || break
done
t1=$(date +%s); until [[ $(state) == *ui2041* ]] || [ $(($(date +%s)-t1)) -gt 60 ]; do sleep 1; done
[[ $(state) == PLAYER=true* ]] || { echo "save $slot did not load"; exit 1; }
echo "in game at $(el)s"; sleep 20
bash lab.sh inventory.lua >/dev/null; bash lab.sh lab-setup.lua >/dev/null
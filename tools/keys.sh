#!/usr/bin/env bash
# usage: keys.sh OUT.png KEY[:hold[:wait]]...   sends held keys to the hidden game, then takes a screenshot
export DISPLAY=:77
out=$1; shift
for k in "$@"; do
  IFS=: read -r key hold wait <<<"$k"
  xdotool keydown "$key"; sleep "${hold:-0.2}"; xdotool keyup "$key"; sleep "${wait:-1.5}"
done
timeout 15 oma-use bg --session re4 shot --out "$out" >/dev/null
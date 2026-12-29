#!/usr/bin/env bash
# usage: sky.sh LABEL [frames]   measures brightness of a patch of open sky over time
export XDG_RUNTIME_DIR=/run/user/$(id -u)/oma-use-bg-re4 WAYLAND_DISPLAY=wayland-1
for i in $(seq 1 "${2:-40}"); do
  grim -g "1000,60 550x230" -t ppm - 2>/dev/null | magick ppm:- -colorspace Gray -format '%[fx:mean*255]\n' info:
done | awk -v l="$1" '{v[NR]=$1;s+=$1; if(NR>1){d=$1-v[NR-1]; if(d<0)d=-d; ds+=d; if(d>m)m=d}} END{a=s/NR; for(i=1;i<=NR;i++)q+=(v[i]-a)^2; printf "%s: n=%d mean=%.2f sd=%.3f avg_step=%.3f max_step=%.3f\n",l,NR,a,sqrt(q/NR),ds/(NR-1),m; for(i=1;i<=NR;i++)printf "%.1f ",v[i]; print ""}'
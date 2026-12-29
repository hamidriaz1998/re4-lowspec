#!/usr/bin/env bash
# Starts RE4 on a private X server inside the hidden oma-use session "re4", muted.
cd "$(dirname "$0")"; . ./env.sh; set -u
bg_runtime=/run/user/$(id -u)/oma-use-bg-re4
if ! [ -S /tmp/.X11-unix/X77 ]; then
  XDG_RUNTIME_DIR=$bg_runtime WAYLAND_DISPLAY=wayland-1 \
    setsid Xwayland :77 -geometry 1920x1080 -ac >$T/xwayland.log 2>&1 &
  sleep 3
fi
[ -S /tmp/.X11-unix/X77 ] || { echo "private X server did not start"; cat $T/xwayland.log; exit 1; }
DISPLAY=:77 PULSE_SERVER=none setsid flatpak run --env=DISPLAY=:77 --env=PULSE_SERVER=none \
  --command=bottles-cli com.usebottles.bottles run -b re4 -p 'Resident Evil 4: Remake' \
  >$T/game.log 2>&1 &
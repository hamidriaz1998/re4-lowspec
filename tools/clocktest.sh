#!/usr/bin/env bash
# Run as root. Measures the hidden game under several clock settings, then restores everything.
# usage: clocktest.sh USER SCRIPT_DIR
user=$1; dir=$2
dev=/sys/class/drm/card1/device
orig=$(cat $dev/power_dpm_force_performance_level)
restore() {
  echo manual > $dev/power_dpm_force_performance_level
  echo r > $dev/pp_od_clk_voltage; echo c > $dev/pp_od_clk_voltage
  echo "$orig" > $dev/power_dpm_force_performance_level
} 2>/dev/null
trap restore EXIT
trap 'exit 1' INT TERM HUP

w() { echo "$1" > "$dev/$2" || echo "  write '$1' to $2 refused"; }
# renoir prints its fabric levels slowest first but takes them fastest first: writing 0 means 1200 MHz.
fclk() { sed -n 's/.*: \([0-9]*\)Mhz \*.*/\1/p' $dev/pp_dpm_fclk; }
measure() {
  sleep 6
  echo "== $1: $(runuser -u "$user" -- bash "$dir/ms.sh") ms"
  runuser -u "$user" -- python3 -I "$dir/gpu-metrics.py" | grep '^v2' | tail -4 | sed -E 's/ avg.*cur/ cur/; s/core=\(([0-9]+).*\) thr/core=\1 thr/'
}
fabric() { w manual power_dpm_force_performance_level; w 0 pp_dpm_fclk; sleep 2; echo "fabric now: $(fclk) MHz"; [ "$(fclk)" -gt 800 ] || { echo "fabric did not go up, stopping"; exit 1; }; }
cap() { w manual power_dpm_force_performance_level; w "s 1 $1" pp_od_clk_voltage; w c pp_od_clk_voltage; }

echo "original level: $orig"; cat $dev/pp_od_clk_voltage
measure "1 original"
fabric; measure "2 fabric 1200"
cap 1600; measure "3 fabric 1200, GPU max 1600"
restore; measure "4 original again"
echo "restored level: $(cat $dev/power_dpm_force_performance_level)"; cat $dev/pp_od_clk_voltage
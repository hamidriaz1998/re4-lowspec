#!/usr/bin/env bash
# Root helper for RE4 tests. Reads one fixed word from the control file:
#   stock | clocks | quit
# clocks = memory link 1200 MHz + GPU cap 1600 MHz.
# Restores everything on exit, after 4 hours, or after 20 s at 92 C or more in clocks mode.
main() {
  # Not local: the EXIT trap runs after main returns and still needs these.
  CTL=/tmp/re4-lowspec/power.mode D=/sys/class/drm/card1/device
  mode=stock want= hot=0 n=0 T= t= table= S= F= L=
  for h in /sys/class/hwmon/hwmon*; do [ "$(cat $h/name)" = k10temp ] && T=$h/temp1_input; done
  [ -n "$T" ] || { echo "no temperature sensor, stopping"; return 1; }
  modprobe ryzen_smu || echo "ryzen_smu did not load"
  table=$(ryzenadj -i 2>&1); echo "$table"
  lim() { echo "$table" | awk -F'|' -v k="$1" '{x=$2; gsub(/^ +| +$/,"",x)} x==k{printf "%d", $3*1000}'; }
  S=$(lim "STAPM LIMIT"); F=$(lim "PPT LIMIT FAST"); L=$(lim "PPT LIMIT SLOW")
  echo "original limits mW: stapm=$S fast=$F slow=$L"
  max() { [ "$1" -gt "$2" ] && echo "$1" || echo "$2"; }
  can_power() { [ "${S:-0}" -ge 5000 ] && [ "${F:-0}" -ge 5000 ] && [ "${L:-0}" -ge 5000 ]; }
  power_on() { can_power || { echo "limits unreadable, power left alone"; return; }
    ryzenadj --stapm-limit=$(max $S 25000) --fast-limit=$(max $F 30000) --slow-limit=$(max $L 25000) 2>&1; }
  power_off() { can_power && ryzenadj --stapm-limit=$S --fast-limit=$F --slow-limit=$L 2>&1; }
  clocks_on() { echo manual > $D/power_dpm_force_performance_level; echo 0 > $D/pp_dpm_fclk
    echo "s 1 1600" > $D/pp_od_clk_voltage; echo c > $D/pp_od_clk_voltage; }
  clocks_off() { echo manual > $D/power_dpm_force_performance_level; echo r > $D/pp_od_clk_voltage
    echo c > $D/pp_od_clk_voltage; echo auto > $D/power_dpm_force_performance_level; }
  restore() { [ -d "$D" ] || { echo "RESTORE FAILED: no device path"; return; }; clocks_off; power_off; echo "restored: $(cat $D/power_dpm_force_performance_level)"; }
  trap restore EXIT; trap 'exit 0' INT TERM HUP
  echo "helper ready"
  while [ $SECONDS -lt 14400 ]; do
    want=; [ -f $CTL ] && [ ! -L $CTL ] && read -r -n 10 want < $CTL
    case $want in stock|clocks|quit) ;; *) want=$mode ;; esac
    [ $want = quit ] && return 0
    t=$(( $(cat $T) / 1000 )); [ $mode != stock ] && [ $t -ge 92 ] && hot=$((hot+1)) || hot=0
    [ $hot -ge 10 ] && { echo "TOO HOT ($t C), stopping"; return 1; }
    if [ $want != $mode ]; then
      clocks_off; power_off
      case $want in clocks) clocks_on ;; power) power_on ;; both) clocks_on; power_on ;; esac
      mode=$want; n=0; echo "mode $mode"
    fi
    n=$((n+1))
    if [ $((n % 5)) = 0 ] && [ $mode != stock ]; then
      case $mode in power|both) power_on >/dev/null ;; esac
      echo "$(date +%T) $mode ${t}C fclk $(grep -F '*' $D/pp_dpm_fclk | tr -d '\n') sclk $(grep -F '*' $D/pp_dpm_sclk | tr -d '\n')"
    fi
    sleep 2
  done
}
main; exit
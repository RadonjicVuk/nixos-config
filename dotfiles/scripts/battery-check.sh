#!/usr/bin/env bash
# Low battery notifications: run every minute by the battery-warning timer (home/scripts.nix).
# 20% normal notice, 10% and 5% critical (they stay on screen until dismissed).

bat=""
for b in /sys/class/power_supply/BAT*; do bat="$b"; break; done
[ -e "$bat/capacity" ] || exit 0

cap=$(cat "$bat/capacity")
status=$(cat "$bat/status")
state="${XDG_RUNTIME_DIR:-/tmp}/battery-warning-level"
last=$(cat "$state" 2>/dev/null || echo 100)

# Charging / full: reset, so the warnings fire again next time
if [ "$status" != "Discharging" ]; then
  echo 100 > "$state"
  exit 0
fi

if [ "$cap" -le 5 ] && [ "$last" -gt 5 ]; then
  notify-send -u critical "BATTERY $cap%" "Plug in now. The laptop will turn off soon."
  echo 5 > "$state"
elif [ "$cap" -le 10 ] && [ "$last" -gt 10 ]; then
  notify-send -u critical "BATTERY $cap%" "Battery is very low. Plug in."
  echo 10 > "$state"
elif [ "$cap" -le 20 ] && [ "$last" -gt 20 ]; then
  notify-send "BATTERY $cap%" "Battery is getting low."
  echo 20 > "$state"
fi

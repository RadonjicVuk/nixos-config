#!/usr/bin/env bash
# Low battery handling: run every minute by the battery-warning timer (home/scripts.nix).
#  - 20% or less on battery: switch to the power-saver profile (once), remembering the old one
#  - plugged in again: switch back to the old profile
#  - notifications at 20% (normal), 10% and 5% (critical, they stay until dismissed)

bat=""
for b in /sys/class/power_supply/BAT*; do bat="$b"; break; done
[ -e "$bat/capacity" ] || exit 0

cap=$(cat "$bat/capacity")
status=$(cat "$bat/status")
dir="${XDG_RUNTIME_DIR:-/tmp}"
state="$dir/battery-warning-level"
saver="$dir/battery-saver-previous"   # exists while power saver is on because of us
last=$(cat "$state" 2>/dev/null || echo 100)

# Charging / full: reset the warnings, and undo power saver if we switched it on
if [ "$status" != "Discharging" ]; then
  echo 100 > "$state"
  if [ -e "$saver" ]; then
    prev=$(cat "$saver")
    rm -f "$saver"
    # only if it's still on power saver (you may have changed it yourself meanwhile)
    if [ "$(powerprofilesctl get 2>/dev/null)" = power-saver ] && [ "$prev" != power-saver ]; then
      powerprofilesctl set "$prev" 2>/dev/null &&
        notify-send "POWER SAVER OFF" "Charging: back to $prev."
    fi
  fi
  exit 0
fi

# 20% or less: power saver on (once per discharge)
extra=""
if [ "$cap" -le 20 ] && [ ! -e "$saver" ]; then
  prev=$(powerprofilesctl get 2>/dev/null || echo balanced)
  if [ "$prev" = power-saver ] || powerprofilesctl set power-saver 2>/dev/null; then
    echo "$prev" > "$saver"
    [ "$prev" = power-saver ] || extra=" Power saver is on."
  fi
fi

if [ "$cap" -le 5 ] && [ "$last" -gt 5 ]; then
  notify-send -u critical "BATTERY $cap%" "Plug in now. The laptop will turn off soon.$extra"
  echo 5 > "$state"
elif [ "$cap" -le 10 ] && [ "$last" -gt 10 ]; then
  notify-send -u critical "BATTERY $cap%" "Battery is very low. Plug in.$extra"
  echo 10 > "$state"
elif [ "$cap" -le 20 ] && [ "$last" -gt 20 ]; then
  notify-send "BATTERY $cap%" "Battery is getting low.$extra"
  echo 20 > "$state"
elif [ -n "$extra" ]; then
  notify-send "POWER SAVER ON" "Battery at $cap%.$extra"
fi

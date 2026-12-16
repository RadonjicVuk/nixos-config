#!/usr/bin/env bash
# Notification history menu (ALT+SHIFT+N): newest first; picking one copies its text.
# mako keeps the history in memory only, so it starts empty after logout/reboot.

list=$(makoctl history -j | jq -r '.[] | "\(.app_name // "?" | ascii_upcase)  \(.summary // "")  \(.body // "" | gsub("\n"; " "))"')
if [ -z "$list" ]; then
  notify-send "NOTIFICATIONS" "History is empty."
  exit 0
fi
choice=$(printf '%s\n' "$list" | fuzzel --dmenu --prompt 'history > ' --width 90 --lines 15) || exit 0
printf '%s' "$choice" | wl-copy

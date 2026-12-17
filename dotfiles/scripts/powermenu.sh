#!/usr/bin/env bash
# Power menu in fuzzel (ALT+Escape): suspend / reboot / shutdown.

choice=$(printf 'suspend\nreboot\nshutdown\n' | fuzzel --dmenu --prompt 'power > ' --lines 3 --width 24) || exit 0
case "$choice" in
  suspend)  systemctl suspend ;;
  reboot)   systemctl reboot ;;
  shutdown) systemctl poweroff ;;
esac

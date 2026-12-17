#!/usr/bin/env bash
# Keybinds list for the ALT+K scratchpad: read live from Hyprland, so it always matches
# hyprland.lua. Only binds with a `description` are listed, in config order.

# shellcheck disable=SC2016
filter='
  def bit(n): ((.modmask / n | floor) % 2) == 1;
  def mods: [ (if bit(64) then "SUPER" else empty end), (if bit(4) then "CTRL" else empty end),
              (if bit(8) then "ALT" else empty end), (if bit(1) then "SHIFT" else empty end) ];
  def key: ({ "grave": "`", "equal": "=", "Escape": "Esc", "Delete": "Del", "left": "arrows",
              "mouse:272": "left drag", "mouse:273": "right drag", "mouse_down": "wheel" }[.key]) // .key;
  .[] | select(.has_description) | ((mods + [key]) | join(" + ")) + "\t" + .description'
{
  printf '\033[1mKEYBINDS\033[0m\n\n'
  hyprctl binds -j | jq -r "$filter"
  printf 'SUPER + Space\tSwitch keyboard layout (US / LA / CY)\n'
  printf 'Fn + Esc\tFn lock: F1-F12 as real F-keys\n'
} | awk -F '\t' 'NF == 2 { printf "  \033[1m%-22s\033[0m %s\n", $1, $2; next } { print }'

#!/usr/bin/env bash
# Apply a palette change: rebuild, then reload Hyprland, the bar and notifications.

set -e
# build as you; only the final "activate" step asks for sudo
nixos-rebuild switch --flake "$HOME/nixos-config#x1" --sudo
hyprctl reload
systemctl --user restart waybar swayosd
makoctl reload || true

# SLAB palette — the ONE place colours are defined.
# vuk.nix uses it directly, and generates ~/.config/hypr/palette.lua (Hyprland)
# and ~/.config/waybar/colors.css (Waybar) from it. Change a colour here + rebuild.
{
  bg      = "#0f0e12";  # canvas
  surface = "#18171c";  # hover / raised
  rule    = "#2a2930";  # inactive borders, separators
  edge    = "#3a3940";  # bar block borders
  dim     = "#4a4950";  # empty / disabled
  muted   = "#8a8a8f";  # secondary text
  light   = "#c6c6ca";  # normal text on dark
  fg      = "#f1f2f2";  # primary text, active border
  accent  = "#ff5f1f";  # focus / alert only
}

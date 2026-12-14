# CELL TOWER palette: colours taken from dotfiles/wallpapers/a-cell-tower.png.
# The wallpaper uses 4 colours: ink #281c14, cream #faf0bb, sky #6c9ab2, red #bd5636.
# The in-between shades are ink mixed toward cream, so everything stays warm.
# Select it in home/vuk.nix (the `c = import ...` line).
{
  bg      = "#281c14";  # ink (wallpaper)
  surface = "#35291e";  # ink + 6% cream
  rule    = "#453a2b";  # ink + 14% cream: inactive borders, separators
  edge    = "#564b39";  # ink + 22% cream: bar block borders
  dim     = "#6b6049";  # ink + 32% cream: empty / disabled
  muted   = "#6c9ab2";  # sky (wallpaper): secondary text
  light   = "#ccc196";  # ink + 78% cream: normal text
  fg      = "#faf0bb";  # cream (wallpaper): primary text, active border
  accent  = "#bd5636";  # red (wallpaper): focus / alerts only

  # 16 terminal colours (kitty) — warm, all readable on bg.
  # Programs use these for syntax highlighting, errors, git diffs, etc.
  term = {
    color0 = "#281c14";  color8  = "#83775d";  # black / grey (comments)
    color1 = "#d0623f";  color9  = "#e47e5a";  # red (errors; a bit brighter than the accent)
    color2 = "#9aa56f";  color10 = "#b4bf88";  # green
    color3 = "#d8b56a";  color11 = "#ead08c";  # yellow
    color4 = "#6c9ab2";  color12 = "#90b8cc";  # blue (sky)
    color5 = "#b98a96";  color13 = "#d0a6b1";  # magenta
    color6 = "#80aca3";  color14 = "#a0c6be";  # cyan
    color7 = "#ccc196";  color15 = "#faf0bb";  # white / cream
  };
}

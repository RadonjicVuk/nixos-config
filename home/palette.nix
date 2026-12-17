# The colour palette (CHERRY): colours taken from dotfiles/wallpapers/found-my-cherry-tree.jpg.
# Dark bark, pale petals, the cool slate of the blurred background, and the blossom pink.
# The in-between shades are bark mixed toward petal.
# Everything (Hyprland, bar, kitty, fuzzel, mako, zathura, lock screen, pop-ups) is coloured
# from this file. After changing a colour, run `theme-reload`.
{
  bg      = "#131714";  # bark (photo)
  surface = "#202321";  # bark + 6% petal
  rule    = "#323431";  # bark + 14% petal: inactive borders, separators
  edge    = "#434442";  # bark + 22% petal: bar block borders
  dim     = "#5e5d5b";  # bark + 34% petal: empty / disabled
  muted   = "#8e9ea2";  # slate (photo background): secondary text
  light   = "#c3bbbc";  # bark + 80% petal: normal text
  fg      = "#efe4e6";  # petal (photo): primary text, active border
  accent  = "#d4898d";  # blossom (in-focus flowers): focus / alerts

  # 16 terminal colours (kitty), all readable on bg
  term = {
    color0 = "#131714";  color8  = "#6d7672";  # black / grey (comments)
    color1 = "#d0767a";  color9  = "#e3959a";  # red (errors)
    color2 = "#8fa58a";  color10 = "#aabda4";  # green (moss)
    color3 = "#ccb991";  color11 = "#e0cfa8";  # yellow (stamens)
    color4 = "#8aa4b8";  color12 = "#a8bdcc";  # blue (sky)
    color5 = "#c58fa8";  color13 = "#dbaac0";  # magenta (blossom)
    color6 = "#86aaa6";  color14 = "#a4c3bf";  # cyan
    color7 = "#c3bbbc";  color15 = "#efe4e6";  # white / petal
  };
}

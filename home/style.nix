# Colour helpers shared by the home/*.nix modules. Not a module: home/vuk.nix calls it
# with the chosen palette and opacity and hands the result to every module as `style`.
{ lib, palette, opacity }:
let
  c = palette;

  # Same opacity as a 2-digit hex alpha for fuzzel's RRGGBBAA colours ("0.85" -> "d9")
  alphaHex = lib.toLower (lib.fixedWidthString 2 "0"
    (lib.toHexString (builtins.floor ((builtins.fromJSON opacity) * 255 + 0.5))));

  # Colours only (the optional `term` set is kitty's 16 terminal colours)
  colors = lib.filterAttrs (_: v: builtins.isString v) c;

  # SLAB's terminal colours, used when a palette has no `term` set
  slabTerm = {
    color0 = "#0f0e12";  color8  = "#4a4950";
    color1 = "#ff5f1f";  color9  = "#ff7a45";
    color2 = "#a8b5a2";  color10 = "#c2cfbc";
    color3 = "#d6c38b";  color11 = "#e8d7a3";
    color4 = "#8a9bb0";  color12 = "#a6b6c9";
    color5 = "#a593a8";  color13 = "#bfadc2";
    color6 = "#8fb0ab";  color14 = "#abc9c4";
    color7 = "#c6c6ca";  color15 = "#f1f2f2";
  };

  hex = color: lib.removePrefix "#" color;      # "#0f0e12" -> "0f0e12"
in
{
  inherit c opacity alphaHex colors hex;
  term = c.term or slabTerm;

  rgb = color: "rgb(${hex color})";             # hyprlock colour format
  # "#ff5f1f" + "0.35" -> "rgba(255,95,31,0.35)"  (zathura)
  rgba = color: alpha:
    let h = hex color; byte = i: toString (lib.fromHexString (builtins.substring i 2 h));
    in "rgba(${byte 0},${byte 2},${byte 4},${alpha})";

  # Palette as GTK CSS colours (@bg, @fg, @accent ...), shared by waybar and the OSD
  paletteCss = ''
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "@define-color ${name} ${value};") colors)}
    @define-color bg_alpha alpha(@bg, ${opacity});
  '';

  # Waybar label: bold LABEL in fg + smaller value (value colour comes from the CSS)
  label = name: value:
    "<span weight='bold' foreground='${c.fg}'>${name}</span> <span size='small'>${value}</span>";
}

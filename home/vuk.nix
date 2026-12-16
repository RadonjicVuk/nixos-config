# Home Manager entry point for vuk. The config is split by topic:
#   theme.nix     cursor, fonts, GTK/Qt dark look, colour files generated from the palette
#   terminal.nix  bash, kitty, yazi, pager, terminal tools
#   desktop.nix   bar, launcher, notifications, lock screen, pop-ups, menus, live dotfiles
#   apps.nix      apps, PDF reader, default apps, standard folders
#   scripts.nix   the shell scripts in dotfiles/scripts (+ the battery timer)
# Colour helpers live in style.nix; every module gets them as `style`.
{ lib, ... }:
let
  # ---- THEME: pick ONE palette file. Everything (Hyprland, bar, kitty, fuzzel,
  # mako, zathura, lock screen, pop-ups) is coloured from it. Then run `theme-reload`.
  #   ./palette.nix        SLAB (original monochrome + orange)
  #   ./palette-tower.nix  CELL TOWER (from a-cell-tower.png)
  #   ./palette-cherry.nix CHERRY (from found-my-cherry-tree.jpg)
  palette = import ./palette-cherry.nix;

  # How see-through kitty, the bar, fuzzel and the pop-ups are: 1.0 = solid, 0.0 = invisible
  opacity = "0.85";
in
{
  imports = [
    ./theme.nix
    ./terminal.nix
    ./desktop.nix
    ./apps.nix
    ./scripts.nix
  ];

  _module.args.style = import ./style.nix { inherit lib palette opacity; };

  home.username = "vuk";
  home.homeDirectory = "/home/vuk";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user.name = "Vuk";
    settings.user.email = "97301572+RadonjicVuk@users.noreply.github.com";
  };
}

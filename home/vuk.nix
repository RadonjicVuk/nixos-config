{ config, osConfig, pkgs, ... }:
{
  home.username = "vuk";
  home.homeDirectory = "/home/vuk";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
  programs.bash.enable = true;

  programs.git = {
    enable = true;
    settings.user.name = "Vuk";
    settings.user.email = "97301572+RadonjicVuk@users.noreply.github.com";
  };

  # Terminal
  programs.kitty.enable = true;

  # Status bar, started automatically with Hyprland
  programs.waybar = {
    enable = true;
    systemd.enable = true;
  };

  # Terminal file manager
  programs.lf = {
    enable = true;
    settings = {
      hidden = true;
      icons = true;
      drawbox = true;
    };
  };

  # Notifications
  services.mako.enable = true;

  # Authentication agent
  services.hyprpolkitagent.enable = true;

  # Link config to dotfiles
  xdg.configFile."hypr/hyprland.lua".source = config.lib.file.mkOutOfStoreSymlink "/home/vuk/nixos-config/dotfiles/hypr/hyprland.lua";
  xdg.configFile."hypr/hyprpaper.conf".source = config.lib.file.mkOutOfStoreSymlink "/home/vuk/nixos-config/dotfiles/hypr/hyprpaper.conf";
  
  home.packages = with pkgs; [
    firefox        # browser
    wofi           # app launcher
    nautilus       # file manager
    pavucontrol    # volume control
    wl-clipboard   # copy/paste from the terminal
    grim slurp     # screenshots
    hyprpaper      # wallpaper
    claude-desktop
    btop fastfetch
  ];
}

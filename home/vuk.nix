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

  # Notifications
  services.mako.enable = true;

  # Authentication agent
  services.hyprpolkitagent.enable = true;

  # Link hyprland config to dotfiles
  xdg.configFile."hypr/hyprland.lua".source = config.lib.file.mkOutOfStoreSymlink "/home/vuk/nixos-config/dotfiles/hypr/hyprland.lua";
  xdg.configFile."hypr/host.lua".source = config.lib.file.mkOutOfStoreSymlink "/home/vuk/nixos-config/dotfiles/hypr/host-${osConfig.networking.hostName}.lua";

  home.packages = with pkgs; [
    firefox        # browser
    wofi           # app launcher
    nautilus       # file manager
    pavucontrol    # volume control
    wl-clipboard   # copy/paste from the terminal
    grim slurp     # screenshots
    claude-desktop
    btop fastfetch
  ];
}

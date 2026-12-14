{ config, osConfig, lib, pkgs, ... }:
let
  # SLAB palette: single source in ./palette.nix
  c = import ./palette.nix;
  hex = color: lib.removePrefix "#" color;      # "#0f0e12" -> "0f0e12"
  rgb = color: "rgb(${hex color})";             # hyprlock colour format

  repo = "${config.home.homeDirectory}/nixos-config";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/dotfiles/${path}";
in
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

  # --- Fonts ---
  fonts.fontconfig.enable = true;

  # --- Cursor ---
  home.pointerCursor = {
    enable = true;
    package = pkgs.posy-cursors;
    name = "Posy_Cursor";
    size = 24;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  # --- Terminal ---
  programs.kitty = {
    enable = true;
    font = {
      name = "IBM Plex Mono";
      size = 13;
    };
    settings = {
      window_padding_width = 6;
      hide_window_decorations = "yes";
      confirm_os_window_close = 0;
      enable_audio_bell = "no";
      cursor_shape = "block";
      cursor_blink_interval = 0;

      background = c.bg;
      foreground = c.fg;
      cursor = c.accent;
      cursor_text_color = c.bg;
      selection_background = c.fg;
      selection_foreground = c.bg;
      url_color = c.muted;

      # Mostly grey, muted hues so syntax highlighting still works; red = signal orange
      color0  = c.bg;       color8  = c.dim;
      color1  = c.accent;   color9  = "#ff7a45";
      color2  = "#a8b5a2";  color10 = "#c2cfbc";
      color3  = "#d6c38b";  color11 = "#e8d7a3";
      color4  = "#8a9bb0";  color12 = "#a6b6c9";
      color5  = "#a593a8";  color13 = "#bfadc2";
      color6  = "#8fb0ab";  color14 = "#abc9c4";
      color7  = c.light;    color15 = c.fg;
    };
  };

  # --- Status bar (config lives in dotfiles/waybar, edited live) ---
  programs.waybar = {
    enable = true;
    systemd.enable = true;
  };
  # If waybar crashes, wait 3 s before restarting so systemd never hits its
  # "5 failures in 10 s" limit and gives up (the logout crash-loop).
  systemd.user.services.waybar.Service.RestartSec = 3;

  # --- Launcher ---
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "IBM Plex Mono:size=13";
        prompt = ''"> "'';
        terminal = "kitty";
        launch-prefix = "uwsm app --";   # apps start as their own systemd unit, not as fuzzel/Hyprland children
        icons-enabled = "no";
        width = 48;
        lines = 12;
        horizontal-pad = 12;
        vertical-pad = 8;
        inner-pad = 6;
      };
      border = {
        width = 1;
        radius = 0;
      };
      colors = {
        background      = "${hex c.bg}ff";
        text            = "${hex c.muted}ff";
        prompt          = "${hex c.fg}ff";
        input           = "${hex c.fg}ff";
        match           = "${hex c.accent}ff";
        selection       = "${hex c.fg}ff";
        selection-text  = "${hex c.bg}ff";
        selection-match = "${hex c.accent}ff";
        border          = "${hex c.fg}ff";
      };
    };
  };

  # --- Notifications (ALT+F12 focus mode toggles do-not-disturb) ---
  services.mako = {
    enable = true;
    settings = {
      font = "IBM Plex Mono 12";
      background-color = c.bg;
      text-color = c.fg;
      border-color = c.fg;
      border-size = 1;
      border-radius = 0;
      padding = "8,10";
      margin = "6";
      width = 420;
      anchor = "top-right";
      default-timeout = 4000;
      max-visible = 3;
      icons = false;

      "mode=do-not-disturb" = { invisible = 1; };
      "mode=do-not-disturb urgency=critical" = { invisible = 0; };
      "urgency=critical" = {
        border-color = c.accent;
        default-timeout = 0;
      };
    };
  };

  # --- Clipboard history (ALT+SHIFT+V) ---
  services.cliphist.enable = true;

  # --- PDF / datasheet reader (Ctrl+R toggles dark recolouring) ---
  programs.zathura = {
    enable = true;
    options = {
      font = "IBM Plex Mono 12";
      selection-clipboard = "clipboard";
      default-bg = c.bg;
      default-fg = c.fg;
      statusbar-bg = c.bg;
      statusbar-fg = c.muted;
      inputbar-bg = c.bg;
      inputbar-fg = c.fg;
      notification-bg = c.bg;
      notification-fg = c.fg;
      notification-error-bg = c.accent;
      notification-error-fg = c.bg;
      completion-bg = c.surface;
      completion-fg = c.muted;
      completion-highlight-bg = c.fg;
      completion-highlight-fg = c.bg;
      highlight-color = "rgba(255,95,31,0.35)";
      highlight-active-color = "rgba(241,242,242,0.35)";
      recolor-lightcolor = c.bg;
      recolor-darkcolor = c.fg;
    };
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

  # Authentication agent
  services.hyprpolkitagent.enable = true;

  # --- Lock screen: locks when the lid closes (no idle lock, no auto-suspend) ---
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      background = [ { color = (rgb c.bg); } ];
      label = [
        {
          text = "$TIME";
          font_family = "IBM Plex Mono";
          font_size = 72;
          color = (rgb c.fg);
          position = "0, 120";
          halign = "center";
          valign = "center";
        }
        {
          text = "LOCKED";
          font_family = "IBM Plex Mono";
          font_size = 13;
          color = (rgb c.muted);
          position = "0, 50";
          halign = "center";
          valign = "center";
        }
      ];
      input-field = [
        {
          size = "320, 44";
          position = "0, -20";
          halign = "center";
          valign = "center";
          rounding = 0;
          outline_thickness = 1;
          outer_color = (rgb c.fg);
          inner_color = (rgb c.bg);
          font_color = (rgb c.fg);
          font_family = "IBM Plex Mono";
          check_color = (rgb c.muted);
          fail_color = (rgb c.accent);
          fail_text = "WRONG PASSWORD";
          placeholder_text = "PASSWORD";
          dots_rounding = 0;
          fade_on_empty = false;
        }
      ];
    };
  };

  # Lock before sleep. Lid close = sleep (NixOS default), so lid close = lock.
  # No listeners = nothing happens on idle.
  # Safety guard: only active once hosts/x1/default.nix has
  # `security.pam.services.hyprlock = { };` (without it hyprlock can't check your password).
  services.hypridle = {
    enable = osConfig.security.pam.services ? hyprlock;
    settings.general = {
      lock_cmd = "pidof hyprlock || hyprlock";
      before_sleep_cmd = "loginctl lock-session";
    };
  };
  
  # --- App theme: dark, matching SLAB ---
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";              # dark version of the standard GTK theme
      package = pkgs.gnome-themes-extra;
    };
    font = { name = "IBM Plex Sans"; size = 11; };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  # GTK4/libadwaita apps (Nautilus) ignore the theme and read this instead
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # Qt apps (KiCad, some others) follow the same dark look
  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "adwaita-dark";
  };

  # --- Live dotfiles (edit without rebuilding) ---
  xdg.configFile."hypr/hyprland.lua".source  = link "hypr/hyprland.lua";
  xdg.configFile."hypr/hyprpaper.conf".source = link "hypr/hyprpaper.conf";
  xdg.configFile."waybar/config.jsonc".source = link "waybar/config.jsonc";
  xdg.configFile."waybar/style.css".source    = link "waybar/style.css";

  # --- Generated from palette.nix (read by the live dotfiles above) ---
  xdg.configFile."hypr/palette.lua".text = ''
    -- Generated from home/palette.nix by home-manager. Do not edit; change palette.nix.
    return {
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "  ${name} = \"${hex value}\",") c)}
    }
  '';
  xdg.configFile."waybar/colors.css".text = ''
    /* Generated from home/palette.nix by home-manager. Do not edit; change palette.nix. */
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "@define-color ${name} ${value};") c)}
  '';

  # --- Session environment (UWSM loads this at login for EVERY app and service) ---
  xdg.configFile."uwsm/env".text = ''
    # Electron apps can't detect the GNOME keyring on Hyprland; tell Claude desktop to use it
    export CLAUDE_PASSWORD_STORE=gnome-libsecret
  '';

  home.packages = with pkgs; [
    firefox        # browser
    nautilus       # file manager
    pavucontrol    # volume control
    wl-clipboard   # copy/paste from the terminal
    grim slurp     # screenshots
    hyprpaper      # wallpaper
    libnotify      # notify-send (pomodoro, focus mode)
    playerctl      # media keys
    libqalculate   # qalc (ALT+= calculator)
    tio            # serial monitor (ALT+U)
    ibm-plex       # SLAB font
    claude-desktop
    btop fastfetch

    # Apps
    spotify        # music
    # editor; told to use the GNOME keyring (it can't detect it on Hyprland)
    # .fhs = runs VS Code in a "normal Linux" layout so extensions (Copilot) find OpenSSL etc.
    (vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; }).fhs
    vesktop        # chat
    zapzap         # WhatsApp (WhatsApp Web wrapper; no official Linux app)
  ];
}

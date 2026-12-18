# Desktop: bar, launcher, notifications, lock screen, pop-ups, Wi-Fi/Bluetooth menus,
# session environment, and the live dotfiles (edited in ~/nixos-config/dotfiles, no rebuild)
{ config, osConfig, pkgs, style, ... }:
let
  inherit (style) c alphaHex hex rgb label;

  # Notification sound: dotfiles/sounds/notification.ogg in the repo (played from there,
  # so swapping the file needs no rebuild). No file = silent.
  # --volume: 1.0 = the file's own loudness, relative to your current volume
  notifySound = "exec ${pkgs.pipewire}/bin/pw-play --volume 0.1 ${repo}/dotfiles/sounds/notification.ogg";

  repo = "${config.home.homeDirectory}/nixos-config";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/dotfiles/${path}";
in
{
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
        background      = "${hex c.bg}${alphaHex}";   # see-through (opacity at the top)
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
      max-history = 50;   # remember the last 50 dismissed notifications (ALT+SHIFT+N)
      icons = false;
      on-notify = notifySound;   # play the sound when a notification appears

      # Focus mode: hidden and silent, except critical ones (shown, with sound)
      "mode=do-not-disturb" = { invisible = 1; on-notify = "none"; };
      "mode=do-not-disturb urgency=critical" = { invisible = 0; on-notify = notifySound; };
      "urgency=critical" = {
        border-color = c.accent;
        default-timeout = 0;
      };
    };
  };

  # --- Clipboard history (ALT+SHIFT+V) ---
  services.cliphist.enable = true;

  # Authentication agent
  services.hyprpolkitagent.enable = true;

  # --- Lock screen: locks when the lid closes (no idle lock, no auto-suspend) ---
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      # Fingerprint works alongside the password box: touch the sensor OR type the password
      auth.fingerprint = {
        enabled = true;
        ready_message = "OR TOUCH THE SENSOR";
        present_message = "SCANNING";
      };
      # Blurred, darkened screenshot of the desktop behind the lock (palette colour until it's ready)
      background = [ {
        path = "screenshot";
        color = (rgb c.bg);
        blur_passes = 3;
        blur_size = 7;
        brightness = 0.6;
        contrast = 0.9;
        vibrancy = 0.1;
      } ];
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
        {
          text = "$FPRINTPROMPT";   # fingerprint status, under the password box
          font_family = "IBM Plex Mono";
          font_size = 11;
          color = (rgb c.muted);
          position = "0, -70";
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

  # --- Volume / brightness / Caps Lock pop-up (OSD) ---
  # Style: dotfiles/swayosd/style.css (live; colours from the generated colors.css next to it)
  services.swayosd = {
    enable = true;
    topMargin = 0.85;   # near the bottom of the screen (0.5 = centre)
    stylePath = "${config.xdg.configHome}/swayosd/style.css";
  };
  xdg.configFile."swayosd/config.toml".text = ''
    [server]
    show_percentage = true
  '';

  # --- Live dotfiles (edit without rebuilding) ---
  xdg.configFile."hypr/hyprland.lua".source  = link "hypr/hyprland.lua";
  xdg.configFile."hypr/hyprpaper.conf".source = link "hypr/hyprpaper.conf";
  xdg.configFile."waybar/config.jsonc".source = link "waybar/config.jsonc";
  xdg.configFile."waybar/style.css".source    = link "waybar/style.css";
  xdg.configFile."swayosd/style.css".source = link "swayosd/style.css";   # restart swayosd after edits
  # Wi-Fi menu (ALT+W / click NET): networkmanager_dmenu shown in fuzzel
  xdg.configFile."networkmanager-dmenu/config.ini".source = link "networkmanager-dmenu/config.ini";

  # Password window for networks that need a login NetworkManager hasn't saved (eduroam
  # and other WPA-Enterprise Wi-Fi, VPNs, a wrong saved password). Hyprland has no such
  # helper of its own, so without this those connections just fail. nm-applet runs in the
  # background only: the bar has no tray, so it shows no icon; ALT+W stays the Wi-Fi menu.
  systemd.user.services.nm-applet = {
    Unit = {
      Description = "NetworkManager password prompts (nm-applet)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # --- eww: drop-down panels (calendar: click the clock). Widgets and look are live
  # dotfiles in dotfiles/eww; the colours are generated from the palette (theme.nix).
  programs.eww = {
    enable = true;
    systemd.enable = true;   # eww daemon runs with the desktop session
  };
  xdg.configFile."eww/eww.yuck".source = link "eww/eww.yuck";
  xdg.configFile."eww/eww.scss".source = link "eww/eww.scss";

  # Bar label formats, coloured from the palette. dotfiles/waybar/config.jsonc pulls
  # this in with "include"; a "format" set there would override these, so it has none.
  xdg.configFile."waybar/labels.jsonc".text = builtins.toJSON {
    clock = {
      format = "<span size='small' foreground='${c.muted}'>{0:%a %d.%m}</span>  {0:%H:%M}";
      calendar.format = {
        weeks = "<span foreground='${c.dim}'>{}</span>";
        today = "<span background='${c.fg}' foreground='${c.bg}'> {} </span>";
      };
    };
    # Waybar drops the matching format-<lang> text into the {} slot of "format"
    "hyprland/language" = {
      format          = label "KB" "{}";
      format-en       = "US";
      format-sr-latin = "LA";
      format-sr       = "CY";
    };
    memory.format      = label "RAM"  "{used:0.1f}G";
    temperature.format = label "TEMP" "{temperatureC}°";
    backlight.format   = label "BRI"  "{percent}%";
    pulseaudio = {
      format       = label "VOL" "{volume}%";
      format-muted = label "VOL" "MUTE";
    };
    network = {
      format-wifi         = label "NET" "{essid}";
      format-ethernet     = label "NET" "ETH";
      format-disconnected = label "NET" "OFF";
    };
    battery = {
      format          = label "BAT" "{capacity}%";
      format-charging = label "CHG" "{capacity}%";
      format-plugged  = label "AC"  "{capacity}%";
    };
  };

  # --- Session environment (UWSM loads this at login for EVERY app and service) ---
  xdg.configFile."uwsm/env".text = ''
    # Electron apps can't detect the GNOME keyring on Hyprland; tell Claude desktop to use it
    export CLAUDE_PASSWORD_STORE=gnome-libsecret
  '';

  home.packages = with pkgs; [
    networkmanager_dmenu   # Wi-Fi menu in fuzzel (ALT+W)
    bzmenu                 # Bluetooth menu in fuzzel (ALT+SHIFT+B)
    pavucontrol    # volume control
    wl-clipboard   # copy/paste from the terminal
    grim slurp     # screenshots
    hyprpicker     # freezes the screen while you pick a screenshot region (Print)
    hyprpaper      # wallpaper
    libnotify      # notify-send (pomodoro, focus mode)
    playerctl      # media keys
  ];
}

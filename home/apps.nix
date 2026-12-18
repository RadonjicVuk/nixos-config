# Apps, PDF reader, default apps, standard folders
{ config, lib, pkgs, style, ... }:
let
  inherit (style) c rgba;
in
{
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
      highlight-color = rgba c.accent "0.35";
      highlight-active-color = rgba c.fg "0.35";
      recolor-lightcolor = c.bg;
      recolor-darkcolor = c.fg;
    };
  };

  # --- Standard folders: Desktop, Documents, Downloads, Music, Pictures, Projects, Public, Templates, Videos ---
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  # --- VS Code settings: a live dotfile (dotfiles/vscode/settings.json), so they're in git
  # and VS Code's own Settings screen can still save changes (they land in the repo file)
  xdg.configFile."Code/User/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/vscode/settings.json";

  # --- Default apps: what opens a file / link (Thunar, xdg-open, yazi, other apps' links) ---
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      let
        browser = "firefox.desktop";
        editor  = "code.desktop";
        player  = "io.github.celluloid_player.Celluloid.desktop";
        media = types: lib.genAttrs types (_: player);
      in
      # Video and audio files open in Celluloid
      media [
        "video/mp4" "video/x-matroska" "video/webm" "video/quicktime" "video/x-msvideo"
        "video/mpeg" "video/ogg" "video/x-flv" "video/3gpp" "video/mp2t"
        "audio/mpeg" "audio/flac" "audio/ogg" "audio/opus" "audio/x-wav" "audio/wav"
        "audio/mp4" "audio/aac" "audio/x-m4a" "audio/webm"
      ] // {
        "text/html"                = browser;
        "x-scheme-handler/http"    = browser;
        "x-scheme-handler/https"   = browser;
        "x-scheme-handler/about"   = browser;
        "x-scheme-handler/unknown" = browser;
        "application/pdf"          = "org.pwmt.zathura.desktop";
        "inode/directory"          = "thunar.desktop";
        "text/plain"               = editor;
        "text/markdown"            = editor;
        "text/x-csrc"              = editor;
        "text/x-chdr"              = editor;
        "text/x-c++src"            = editor;
        "text/x-python"            = editor;
        "text/css"                 = editor;
        "text/javascript"          = editor;
        "application/javascript"   = editor;
        "application/json"         = editor;
        "application/xml"          = editor;
        "text/xml"                 = editor;
        "application/x-yaml"       = editor;
        "application/toml"         = editor;
        "application/x-shellscript" = editor;
      };
  };
  # Some apps (e.g. Firefox's "make default" button) rewrite this file; keep Nix in charge
  xdg.configFile."mimeapps.list".force = true;

  home.packages = with pkgs; [
    firefox        # browser
    claude-desktop
    # Apps
    spotify        # music
    # editor; told to use the GNOME keyring (it can't detect it on Hyprland)
    # .fhs = runs VS Code in a "normal Linux" layout so extensions (Copilot) find OpenSSL etc.
    (vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; }).fhs
    vesktop        # chat
    zapzap         # WhatsApp (WhatsApp Web wrapper; no official Linux app)
    pinta          # simple image editor, like Paint.NET (layers, shapes, text)
    celluloid      # video/audio player (mpv inside, GTK4: follows the palette)
  ];
}

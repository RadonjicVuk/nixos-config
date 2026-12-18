# Terminal: bash, kitty, yazi, the pager and terminal tools
{ pkgs, style, ... }:
let
  inherit (style) c opacity term;
in
{
  programs.bash.enable = true;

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
      background_opacity = opacity;        # see-through (opacity is set in home/vuk.nix)

      # Touchpad scrolling speed (kitty scrolls whole lines). The touchpad's scroll_factor
      # 0.5 in hyprland.lua made it slow here; 3.0 = about 1.5x the old speed.
      touch_scroll_multiplier = "3.0";

      background = c.bg;
      foreground = c.fg;
      cursor = c.accent;
      cursor_text_color = c.bg;
      selection_background = c.fg;
      selection_foreground = c.bg;
      url_color = c.muted;
    } // term;   # + the 16 terminal colours from the palette
  };

  # --- yazi: terminal file manager with image/PDF/video previews inside kitty (ALT+Y) ---
  # In a terminal, `y` opens it and leaves you in the folder you ended in when you quit.
  # Its default colours use kitty's 16 terminal colours, so it follows the palette already;
  # the theme below only adds SLAB's inverted "active" blocks and palette borders.
  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    settings.mgr = {
      show_hidden = true;
      sort_dir_first = true;
    };
    theme = {
      mgr.border_style.fg = c.rule;
      mgr.cwd.fg = c.muted;
      indicator.current = { fg = c.bg; bg = c.fg; };
      tabs.active = { fg = c.bg; bg = c.fg; bold = true; };
      tabs.inactive = { fg = c.muted; bg = c.surface; };
      mode = {
        normal_main = { fg = c.bg; bg = c.fg; bold = true; };
        normal_alt  = { fg = c.fg; bg = c.surface; };
        select_main = { fg = c.bg; bg = c.accent; bold = true; };
        select_alt  = { fg = c.accent; bg = c.surface; };
        unset_main  = { fg = c.bg; bg = c.accent; bold = true; };
        unset_alt   = { fg = c.accent; bg = c.surface; };
      };
    };
  };

  # --- Pager: man, git log/diff, journalctl, nix log ... open in moor (read at login) ---
  home.sessionVariables = {
    PAGER = "moor";
    MOOR = "--statusbar=bold";   # bold bottom line instead of an inverted bar
  };

  home.packages = with pkgs; [
    moor           # pager: ALT+K list, man, git, journalctl (see PAGER above)
    libqalculate   # qalc (ALT+= calculator)
    tio            # serial monitor (ALT+U)
    btop fastfetch
    _7zz-rar       # 7zz: 7-Zip for zip/7z/rar/tar (pack + unpack); yazi uses it for archive previews
  ];
}

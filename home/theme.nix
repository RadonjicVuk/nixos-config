# Look and feel: cursor, fonts, GTK/Qt dark theme, GTK apps coloured from the palette, and
# the colour files generated from it (read by the live dotfiles: hyprland.lua, waybar,
# swayosd and eww).
{ lib, pkgs, style, ... }:
let
  inherit (style) c colors hex paletteCss;

  # Palette as GTK's named colours. Apps (and the GTK4 default theme) that draw with
  # these pick the palette up on their own.
  gtkNamedColors = ''
    @define-color theme_bg_color ${c.bg};
    @define-color theme_fg_color ${c.light};
    @define-color theme_base_color ${c.bg};
    @define-color theme_text_color ${c.fg};
    @define-color theme_selected_bg_color ${c.fg};
    @define-color theme_selected_fg_color ${c.bg};
    @define-color insensitive_fg_color ${c.dim};
    @define-color borders ${c.rule};
    @define-color accent_color ${c.accent};
    @define-color accent_bg_color ${c.accent};
    @define-color accent_fg_color ${c.bg};
    @define-color window_bg_color ${c.bg};
    @define-color window_fg_color ${c.light};
    @define-color view_bg_color ${c.bg};
    @define-color view_fg_color ${c.fg};
    @define-color headerbar_bg_color ${c.bg};
    @define-color headerbar_fg_color ${c.light};
    @define-color sidebar_bg_color ${c.surface};
    @define-color card_bg_color ${c.surface};
    @define-color popover_bg_color ${c.bg};
    @define-color dialog_bg_color ${c.surface};
    @define-color destructive_bg_color ${c.term.color1};
  '';

  # Same for libadwaita (GTK4 apps in the GNOME style), which reads CSS variables
  adwaitaVars = ''
    :root {
      --accent-color: ${c.accent};
      --accent-bg-color: ${c.accent};
      --accent-fg-color: ${c.bg};
      --destructive-bg-color: ${c.term.color1};
      --destructive-fg-color: ${c.bg};
      --window-bg-color: ${c.bg};
      --window-fg-color: ${c.light};
      --view-bg-color: ${c.bg};
      --view-fg-color: ${c.fg};
      --headerbar-bg-color: ${c.bg};
      --headerbar-fg-color: ${c.light};
      --headerbar-backdrop-color: ${c.bg};
      --headerbar-border-color: ${c.rule};
      --sidebar-bg-color: ${c.surface};
      --sidebar-fg-color: ${c.light};
      --sidebar-backdrop-color: ${c.surface};
      --sidebar-border-color: ${c.rule};
      --card-bg-color: ${c.surface};
      --card-fg-color: ${c.light};
      --dialog-bg-color: ${c.surface};
      --dialog-fg-color: ${c.light};
      --popover-bg-color: ${c.bg};
      --popover-fg-color: ${c.light};
      --thumbnail-bg-color: ${c.surface};
      --thumbnail-fg-color: ${c.light};
    }
  '';

  # SLAB look for GTK apps: square corners, palette backgrounds, selection shown inverted
  # like the bar's active workspace, fills in petal like the volume pop-up, and the accent
  # only for focus, links, the main button of a dialog and the open tab.
  gtkCss = ''
    * { border-radius: 0; box-shadow: none; outline-color: alpha(${c.accent}, 0.7); }
    radio { border-radius: 100%; }
    /* :not(.calendar) / :not(calendar): leave eww's calendar panel alone (this file
       overrides eww's own styling, so it has to stay out of its way) */
    window.background:not(.calendar), .background:not(.calendar), .view:not(calendar),
    iconview, treeview.view, scrolledwindow,
    notebook > stack, .thunar { background-color: ${c.bg}; color: ${c.light}; }
    .sidebar, placessidebar, placessidebar list, placessidebar row { background-color: ${c.surface}; }
    headerbar, .titlebar, toolbar, .toolbar, menubar, statusbar {
      background: ${c.bg}; border-color: ${c.rule}; box-shadow: none; color: ${c.light};
    }
    entry { background-color: ${c.surface}; border-color: ${c.rule}; color: ${c.fg}; }
    entry:focus { border-color: ${c.fg}; }
    .view:selected, iconview:selected, treeview.view:selected, row:selected,
    placessidebar row:selected, *:selected, selection { background-color: ${c.fg}; color: ${c.bg}; }
    separator, paned > separator { background-color: ${c.rule}; }
    /* Drag-to-select box: see-through with a thin edge. Without this it picked up the
       solid .view background above and was drawn as a black rectangle. */
    .rubberband, rubberband, .view.rubberband, iconview.rubberband,
    treeview.view rubberband, flowbox rubberband {
      background-color: alpha(${c.fg}, 0.12);
      border: 1px solid ${c.fg};
    }

    /* Buttons: flat palette blocks; pressed / toggled on = inverted */
    button { background-image: none; background-color: ${c.surface}; border-color: ${c.rule}; color: ${c.light}; }
    button.flat, button.titlebutton, windowcontrols > button { background-color: transparent; border-color: transparent; }
    button:hover { background-color: ${c.rule}; }
    button.flat:hover, button.titlebutton:hover, windowcontrols > button:hover { background-color: ${c.rule}; }
    button:checked, button:active { background-color: ${c.fg}; border-color: ${c.fg}; color: ${c.bg}; }
    button:disabled { color: ${c.dim}; }
    button.suggested-action { background-color: ${c.accent}; border-color: ${c.accent}; color: ${c.bg}; }
    button.destructive-action { background-color: ${c.term.color1}; border-color: ${c.term.color1}; color: ${c.bg}; }

    /* Sliders, progress bars, level meters (pavucontrol): petal on a dark groove */
    scale trough, progressbar trough, levelbar trough, levelbar block.empty {
      background-color: ${c.rule}; border-color: ${c.rule};
    }
    scale highlight, progressbar progress, levelbar block.filled {
      background-image: none; background-color: ${c.fg}; border-color: ${c.fg};
    }
    scale slider { background-image: none; background-color: ${c.light}; border-color: ${c.light}; }
    scale:disabled highlight, progressbar:disabled progress { background-color: ${c.dim}; border-color: ${c.dim}; }

    /* Tick boxes, radio buttons, switches */
    check, radio { background-image: none; background-color: ${c.surface}; border: 1px solid ${c.edge}; color: ${c.bg}; }
    check:checked, radio:checked, check:indeterminate { background-color: ${c.fg}; border-color: ${c.fg}; }
    switch { background-image: none; background-color: ${c.rule}; border-color: ${c.rule}; }
    switch:checked { background-color: ${c.fg}; border-color: ${c.fg}; }
    switch slider { background-image: none; background-color: ${c.dim}; border-color: ${c.dim}; }
    switch:checked slider { background-color: ${c.bg}; border: 2px solid ${c.fg}; }

    /* Accent: open tab, links */
    notebook > header { background-color: ${c.bg}; border-color: ${c.rule}; }
    notebook > header.top > tabs > tab:checked { box-shadow: inset 0 -2px ${c.accent}; color: ${c.fg}; }
    notebook > header.bottom > tabs > tab:checked { box-shadow: inset 0 2px ${c.accent}; color: ${c.fg}; }
    notebook > header.left > tabs > tab:checked { box-shadow: inset -2px 0 ${c.accent}; color: ${c.fg}; }
    notebook > header.right > tabs > tab:checked { box-shadow: inset 2px 0 ${c.accent}; color: ${c.fg}; }
    *:link, link { color: ${c.accent}; }

    /* Menus, pop-overs, tooltips: window colour with a thin edge, like fuzzel */
    menu, .menu, .context-menu, popover > contents, popover.background {
      background-color: ${c.bg}; border: 1px solid ${c.edge}; color: ${c.light};
    }
    menuitem:hover, popover modelbutton:hover, popover row:hover { background-color: ${c.fg}; color: ${c.bg}; }
    tooltip, tooltip.background { background-color: ${c.bg}; border: 1px solid ${c.edge}; color: ${c.fg}; }
  '';
in
{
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

  # --- App theme: dark, matching SLAB ---
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";              # dark version of the standard GTK theme
      package = pkgs.gnome-themes-extra;
    };
    font = { name = "IBM Plex Sans"; size = 11; };
    iconTheme = {
      name = "Papirus-Dark";                                         # flat, consistent icons
      package = pkgs.papirus-icon-theme.override { color = "grey"; }; # grey folders suit every palette
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    # Palette for GTK3 apps (Thunar, file pickers, KiCad) and GTK4 apps (pavucontrol,
    # anything libadwaita). Same SLAB rules for both; see gtkCss above.
    gtk3.extraCss = gtkNamedColors + gtkCss + ''
      * { -gtk-outline-radius: 0; }
    '';
    gtk4.extraCss = adwaitaVars + gtkNamedColors + gtkCss + ''
      entry:focus-within { border-color: ${c.fg}; }
    '';
  };

  # GTK4/libadwaita apps ignore the theme and read this instead
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # Qt apps (KiCad, some others) follow the same dark look
  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "adwaita-dark";
  };

  home.packages = [ pkgs.ibm-plex ];   # SLAB font

  # --- Generated from the palette (read by the live dotfiles) ---
  xdg.configFile."hypr/palette.lua".text = ''
    -- Generated by home-manager from the palette chosen in home/vuk.nix. Do not edit here.
    return {
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "  ${name} = \"${hex value}\",") colors)}
    }
  '';
  xdg.configFile."waybar/colors.css".text = ''
    /* Generated by home-manager from the palette chosen in home/vuk.nix. Do not edit here. */
    ${paletteCss}
  '';
  # eww (SCSS variables)
  xdg.configFile."eww/colors.scss".text = ''
    // Generated by home-manager from home/palette.nix. Do not edit here.
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "${"$"}${name}: ${value};") colors)}
  '';
  # The pop-up reads its colours once at start, so restart it when they change
  xdg.configFile."swayosd/colors.css" = {
    text = ''
      /* Generated by home-manager from the palette chosen in home/vuk.nix. Do not edit here. */
      ${paletteCss}
    '';
    onChange = "${pkgs.systemd}/bin/systemctl --user try-restart swayosd.service || true";
  };
}

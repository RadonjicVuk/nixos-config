# Shell scripts: the code lives in dotfiles/scripts/*.sh (real shell files, easy to edit);
# here they're installed as commands. Each is checked with shellcheck at build time and
# runs with `set -euo pipefail`. Edits need a rebuild (unlike the other dotfiles).
{ pkgs, ... }:
let
  script = name: runtimeInputs: pkgs.writeShellApplication {
    inherit name runtimeInputs;
    text = builtins.readFile ../dotfiles/scripts/${name}.sh;
  };

  batteryCheck = script "battery-check" [ pkgs.libnotify pkgs.coreutils pkgs.power-profiles-daemon ];   # powerprofilesctl
in
{
  home.packages = [
    (script "notif-history" (with pkgs; [ mako jq fuzzel wl-clipboard libnotify ]))   # ALT+SHIFT+N
    (script "keybinds"      (with pkgs; [ jq gawk ]))   # ALT+K list; hyprctl comes from the system
    (script "powermenu"     (with pkgs; [ fuzzel ]))    # ALT+Escape
    (script "theme-reload"  [ ])                         # nixos-rebuild, hyprctl, makoctl come from the system
  ];

  # --- Low battery warning: checks every minute; 20% notice, 10% and 5% critical ---
  # (critical ones also show in focus mode and stay until you dismiss them)
  systemd.user.services.battery-warning = {
    Unit.Description = "Low battery notifications";
    Service = {
      Type = "oneshot";
      ExecStart = "${batteryCheck}/bin/battery-check";
    };
  };
  systemd.user.timers.battery-warning = {
    Unit.Description = "Check the battery every minute";
    Timer = {
      OnBootSec = "1min";
      OnUnitActiveSec = "1min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}

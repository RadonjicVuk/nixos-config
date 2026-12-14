{ inputs, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x1-9th-gen
    inputs.home-manager.nixosModules.home-manager
  ];

  # --- Extra packages from other flakes ---
  nixpkgs.overlays = [ inputs.claude-desktop.overlays.default ];

  # --- Home Manager (your user config lives in home/vuk.nix) ---
  home-manager = {
    useGlobalPkgs = true;          # use this system's pkgs (allowUnfree + overlays apply)
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    users.vuk = import ../../home/vuk.nix;
  };

  networking.hostName = "x1";

  # --- Boot ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  # The small Windows ESP on /efi, NixOS kernels on XBOOTLDR /boot
  boot.loader.efi.efiSysMountPoint = "/efi";
  boot.loader.systemd-boot.xbootldrMountPoint = "/boot";

  # --- Basics ---
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Belgrade";
  i18n.defaultLocale = "en_US.UTF-8";

  # --- Nix ---
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  # --- User ---
  users.users.vuk = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "dialout" ];
  };

  # --- Keyring (VS Code, Discord, etc. store passwords here) ---
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;   # unlock it automatically at login
  programs.seahorse.enable = true;                          # optional: app to view/manage saved passwords

  # --- Lock after sleep ---
  security.pam.services.hyprlock = { };

  # --- Hyprland ---
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'uwsm start hyprland-uwsm.desktop'";
      user = "greeter";
    };
  };
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # --- 1Password ---
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "vuk" ];
  };

  # --- Run downloaded Linux programs (Copilot, VS Code extensions, etc.) ---
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      openssl          # Copilot needs this
      zlib
      curl
      icu
      stdenv.cc.cc.lib # libstdc++, needed by most C++ programs
    ];
  };

  # --- Sound ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # --- Fonts ---
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];

  # --- Laptop ---
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  services.fwupd.enable = true;

  # --- Intel graphics ---
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };

  environment.systemPackages = with pkgs; [ git vim wget brightnessctl ];

  # --- Swap ---
  zramSwap.enable = true;
  swapDevices = [ { device = "/swap/swapfile"; } ];

  system.stateVersion = "26.11";
}

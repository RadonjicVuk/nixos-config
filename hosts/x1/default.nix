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
  # English, but European formats: Monday-first weeks, 24-hour clock, DD/MM/YYYY, metric, A4
  i18n.extraLocaleSettings = {
    LC_TIME = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
  };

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
    extraGroups = [ "wheel" "networkmanager" "video" "dialout" "tss" ];   # tss: use the TPM without sudo
  };

  # --- Keyring (VS Code, Discord, etc. store passwords here) ---
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;   # unlock it automatically at login
  # Login stays password-only: the keyring is unlocked with the password. greetd checks
  # passwords through the "login" service, so fingerprint is switched off there.
  security.pam.services.login.fprintAuth = false;
  programs.seahorse.enable = true;                          # optional: app to view/manage saved passwords

  # --- TPM (the laptop's security chip) ---
  security.tpm2.enable = true;
  security.tpm2.tctiEnvironment.enable = true;   # tpm2-tools etc. find the TPM on their own

  # --- Lock after sleep ---
  # hyprlock reads the fingerprint itself, next to the password box; adding it here
  # too would make the password box wait for a finger first.
  security.pam.services.hyprlock.fprintAuth = false;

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

  # --- Files: Thunar file manager, trash/USB/phones/network shares, thumbnails ---
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [ thunar-volman ];   # handles USB drives / phones when plugged in
  };
  services.gvfs.enable = true;     # trash, USB drives, phones (MTP), SMB/SFTP shares in Thunar & file pickers
  services.tumbler.enable = true;  # image/video/PDF thumbnails in Thunar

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
    # Speakers stay open (and hiss) for 5 s after sound stops before powering down;
    # power them down after 1 s instead
    wireplumber.extraConfig."10-speakers-sleep-fast" = {
      "monitor.alsa.rules" = [{
        matches = [{ "node.name" = "~alsa_output.*"; }];
        actions.update-props."session.suspend-timeout-seconds" = 1;
      }];
    };
  };

  # --- Browser ---
  # Installed system-wide (not in home/apps.nix) so apps that don't see the user profile
  # still find it: links clicked in the Claude app go through xdg-open, which runs with a
  # PATH without the per-user profile and failed with "firefox: command not found"
  programs.firefox.enable = true;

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
  services.fwupd.enable = true;     # BIOS/firmware updates: fwupdmgr refresh && fwupdmgr update
  services.upower.enable = true;    # battery info for apps that ask the system instead of reading it directly
  # Let vuk's background services switch the power profile (the battery check turns on
  # power saver at 20%). Normally only allowed from the active login session itself.
  security.polkit.extraConfig = ''
    polkit.addRule(function (action, subject) {
      if ((action.id == "net.hadess.PowerProfiles.switch-profile" ||
           action.id == "org.freedesktop.UPower.PowerProfiles.switch-profile") &&
          subject.user == "vuk") {
        return polkit.Result.YES;
      }
    });
  '';
  services.fprintd.enable = true;   # fingerprint: sudo, polkit prompts, lock screen (enroll with `fprintd-enroll`)

  # --- Disk ---
  services.btrfs.autoScrub.enable = true;   # monthly check of the btrfs disk for silent corruption

  # --- Intel graphics (Tiger Lake / Iris Xe) ---
  # The X1 profile from nixos-hardware can't tell which Intel GPU this is, so it installs every
  # video driver. Only the newer one (iHD) supports this GPU; it adds that driver itself.
  hardware.graphics.enable = true;
  hardware.intelgpu.vaapiDriver = "intel-media-driver";
  boot.kernelParams = [ "i915.enable_guc=3" ];   # GPU firmware for scheduling + video (as in the Tiger Lake profile)

  environment.systemPackages = with pkgs; [
    git vim wget brightnessctl
    libva-utils      # vainfo: is hardware video decoding working?
    intel-gpu-tools  # intel_gpu_top: live GPU usage
  ];

  # --- Swap ---
  zramSwap.enable = true;
  swapDevices = [ { device = "/swap/swapfile"; } ];

  system.stateVersion = "26.11";
}

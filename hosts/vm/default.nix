# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, ... }: {
  imports = [ ./hardware-configuration.nix ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  networking.hostName = "vm";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Belgrade";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  users.users.vuk = { isNormalUser = true; extraGroups = [ "wheel" "networkmanager" ]; };
  services.openssh.enable = true;
  virtualisation.virtualbox.guest.enable = true;          # VM only
  environment.systemPackages = with pkgs; [ git vim ];
  zramSwap.enable = true;
  swapDevices = [ { device = "/swap/swapfile"; } ];
  system.stateVersion = "26.11";                          # set once at install; never bump
}

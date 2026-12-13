{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../common.nix
  ];

  networking.hostName = "vm";

  services.openssh.enable = true;
  virtualisation.virtualbox.guest.enable = true;
  environment.sessionVariables.LIBGL_ALWAYS_SOFTWARE = "1";

  system.stateVersion = "26.11";
}

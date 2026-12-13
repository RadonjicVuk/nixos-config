{
  description = "Vuk's NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop = {
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, nixos-hardware, claude-desktop, ... }:
    let
      sharedModules = [
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "hm-bak";
          home-manager.users.vuk = import ./home/vuk.nix;
        }
        { nixpkgs.overlays = [ claude-desktop.overlays.default ]; }
      ];
    in {
      nixosConfigurations.vm = nixpkgs.lib.nixosSystem {
        modules = [ ./hosts/vm ] ++ sharedModules;
      };

      nixosConfigurations.x1 = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/x1
          nixos-hardware.nixosModules.lenovo-thinkpad-x1-9th-gen
        ] ++ sharedModules;
      };
    };
}

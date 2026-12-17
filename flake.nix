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

  # Wiring only: each host imports what it needs from `inputs` itself.
  outputs = inputs@{ nixpkgs, ... }: {
    nixosConfigurations.x1 = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };   # makes `inputs` available in every module
      modules = [ ./hosts/x1 ];
    };

    # `nix fmt` formats every .nix file in the repo
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
  };
}

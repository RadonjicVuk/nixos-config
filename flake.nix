{
	description = "Vuk's NixOS config";
	
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
		
		home-manager = {
			url = "github:nix-community/home-manager/release-26.11";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { nixpkgs, home-manager, ... }: {
		nixosConfigurations.vm = nixpkgs.lib.nixosSystem {
			modules = [ 
				./hosts/vm 
				
				home-manager.nixosModules.home-manager
				{
					home-manager.useGlobalPkgs = true;
					home-manager.useUserPackages = true;
					home-manager.backupFileExtension = "hm-bak";
					home-manager.users.vuk = import ./home/vuk.nix;
				}
			];
		};
	};
}

{
	description = "Vuk's NixOS config";
	
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
	};

	outputs = { nixpkgs, ... }: {
		nixosConfigurations.vm = nixpkgs.lib.nixosSystem {
			modules = [ ./hosts/vm ];
		};
	};
}

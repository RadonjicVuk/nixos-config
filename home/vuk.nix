{ pkgs, ... }:
{
	home.username = "vuk";
	home.homeDirectory = "/home/vuk";
	home.stateVersion = "26.11";

	programs.home-manager.enable = true;

	programs.bash.enable = true;

	programs.git = {
		enable = true;
		settings.user.name = "Vuk";
		settings.user.email = "97301572+RadonjicVuk@users.noreply.github.com";
	};

	home.packages = with pkgs; [
		btop
		fastfetch
	];
}

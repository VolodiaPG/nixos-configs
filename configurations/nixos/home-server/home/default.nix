# Home Manager for home-server — headless, so only the shell/CLI bits.
#
# These modules belong to this host only. They come from the previous NixOS
# setup and stay as they are, so that the deployed system does not change. The
# modules in modules/home/ are for the hosts in configurations/home/.
{ flake, pkgs-unstable, ... }:
let
  inherit (flake) inputs;
  inherit (inputs) self;
  inherit (flake.config) me;
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    # Build the user's packages from the system pkgs (one nixpkgs instance, and
    # the repo overlay applies to home configs too).
    useGlobalPkgs = true;
    useUserPackages = true;

    # Same arguments the NixOS modules get.
    extraSpecialArgs = {
      inherit flake pkgs-unstable;
    };

    users.${me.username} = {
      imports = [
        ./common-home.nix
        ./git.nix
        ./syncthing.nix
        ./tmux.nix
        ./zsh.nix
        (self + "/secrets/home-manager.nix")
        inputs.agenix.homeManagerModules.default
      ];

      my.commonHome.enable = true;

      # Upstream Home Manager options
      services.syncthing.enable = true;

      # Headless, and `documentation.enable` is already off system-wide: building
      # the Home Manager option manpage on every rebuild buys nothing here.
      manual.manpages.enable = false;
      programs.man.enable = false;

      home.stateVersion = "22.05";
    };
  };
}

# The `nixpkgs.config` used by *every* pkgs instance in this repo.
#
# Imported from two places, which must agree or you get two nixpkgs instances
# (and therefore two builds of everything):
#   - flake.nix, for the pkgs instances the flake builds by hand;
#   - modules/nixos/common-nix-settings.nix, for the pkgs instance NixOS
#     builds from `nixpkgs.config`.
{
  allowUnfree = true;
}

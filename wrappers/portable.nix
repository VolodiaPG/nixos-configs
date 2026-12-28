# The option that every wrapper here has.
{ lib, ... }:
{
  options.portable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Read the configuration from the copy of dotfiles/ in the Nix store, so
      that the program works on any computer.

      If false, the program reads its usual place in $HOME. Home Manager links
      that place to the checkout of this repository, so an edit applies without
      a rebuild.
    '';
  };
}

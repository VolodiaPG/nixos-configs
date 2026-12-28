# Programs wrapped together with their configuration, with nix-wrapper-modules
# (https://nix-community.github.io/nix-wrapper-modules/).
#
# The flake exposes each one as a package, so they work on any computer that has
# Nix, without Home Manager: `nix run github:volodiapg/nixos-configs#nvim`.
# modules/home/ installs the same ones on my own hosts.
{
  claude = ./claude.nix;
  nvim = ./nvim.nix;
  opencode = ./opencode.nix;
  tmux = ./tmux.nix;
  zsh = ./zsh.nix;
}

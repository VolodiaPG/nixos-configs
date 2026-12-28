# The in-repo packages. overlays/default.nix adds them to `pkgs`, and the flake
# exposes them as `packages`.
{ pkgs, ... }:
{
  caveman = pkgs.callPackage ./caveman/default.nix { };
  openrouter-credits = pkgs.callPackage ./openrouter-credits/default.nix { };
  tmux-session-color = pkgs.callPackage ./tmux-session-color/default.nix { };
  xinstall = pkgs.callPackage ./xinstall/default.nix { };
  xmount = pkgs.callPackage ./xmount/default.nix { };
}

{ flake, pkgs-unstable, ... }:
final: prev:
let
  inherit (flake) inputs;
  packages = import ../packages/default.nix { pkgs = final; };
in
{
  # Pulled forward from nixpkgs-unstable: newer than the pinned stable channel.
  inherit (pkgs-unstable)
    claude-code
    codegraph
    opencode
    rtk
    tailscale
    ;

  # In-repo packages (packages/default.nix), also exposed as flake `packages`.
  inherit (packages)
    caveman
    openrouter-credits
    tmux-session-color
    xinstall
    xmount
    ;

  # The sources of the agent plugins, for wrappers/opencode.nix.
  agentPlugins = { inherit (inputs) caveman simple-english; };

  mosh = prev.mosh.overrideAttrs (
    old:
    let
      patches = inputs.nixpkgs.lib.lists.remove (prev.fetchpatch {
        url = "https://github.com/mobile-shell/mosh/commit/eee1a8cf413051c2a9104e8158e699028ff56b26.patch";
        hash = "sha256-CouLHWSsyfcgK3k7CvTK3FP/xjdb1pfsSXYYQj3NmCQ=";
      }) old.patches;
    in
    {
      inherit patches;
      src = inputs.mosh;
      # remove perl diag to fix build on determinate nix builder
      preBuild = ''
        sed -i 's/perl -Mdiagnostics -c /perl -c /g' scripts/Makefile.am
      '';
    }
  );
}

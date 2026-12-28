{ flake, pkgs-unstable }:
final: _prev:
let
  inherit (flake) inputs;
  packages = import ../packages/default.nix { pkgs = final; };
in
{
  # The coding agents: newer than in the stable release.
  inherit (pkgs-unstable)
    sofka
    claude-code
    opencode
    rtk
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
}

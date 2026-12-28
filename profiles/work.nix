# Work computers: OpenCode, for the in-house models.
#
# This repository is public, so these stay on the host:
#   - the models and keys: ~/.config/opencode/opencode.json
#   - the work email and signing key for Git: ~/.config/git/local
#   - the SSH hosts: ~/.ssh/config.d/*.conf
{ lib, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./base.nix ];

  my.agents = {
    opencode.enable = on;
    caveman.enable = on;
  };
}

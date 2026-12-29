# Work computers: OpenCode, for the in-house models, and the browser.
#
# This repository is public, so these stay on the host:
#   - the models and keys: ~/.config/opencode/opencode.json
#   - the user name, email, SSH key and proxy: ~/.config/nixos-configs/local.nix
#   - the SSH hosts: ~/.ssh/config.d/*.conf
{ lib, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./base.nix ];

  my = {
    agents = {
      opencode.enable = on;
      caveman.enable = on;
    };
    browser.enable = on;
  };

  # topgrade updates the rest of the computer. Nix updates what is in this
  # repository.
  programs.topgrade = {
    enable = on;
    settings.misc.disable = [
      "claude_code"
      "claude_code_plugins"
      "containers"
      "home_manager"
      "nix"
    ];
  };
}

# The terminal: what every host has. The other profiles import it.
#
# A profile only turns modules on. The values are defaults, so a host can turn
# one off again: `my.tmux.enable = false;`.
{ lib, ... }:
let
  on = lib.mkDefault true;
in
{
  my = {
    dev.enable = on;
    git.enable = on;
    nvim.enable = on;
    shell.enable = on;
    ssh.enable = on;
    tmux.enable = on;
    topgrade.enable = on;
  };
}

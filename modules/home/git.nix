# Git itself comes from the operating system, because the first clone of this
# repository needs it.
{
  config,
  lib,
  pkgs,
  link,
  flake,
  ...
}:
let
  inherit (flake.config) me;
in
{
  options.my.git.enable = lib.mkEnableOption "the Git configuration and lazygit";

  config = lib.mkIf config.my.git.enable {
    home.packages = [
      pkgs.difftastic # `git diff` uses it
      pkgs.git-crypt
      pkgs.lazygit
    ];
    xdg.configFile = {
      "git/config".source = link "config/git/config";
      "git/identity".text = lib.generators.toGitINI {
        user = {
          inherit (me) name email;
          signingKey = "~/.ssh/${me.sshKey}.pub";
        };
      };
    };
  };
}

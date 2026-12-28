# zsh, its prompt and plugins, and the command line tools.
#
# The login shell is the zsh of the operating system. It reads the same files as
# the portable shell in wrappers/zsh.nix.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
{
  options.my.shell.enable = lib.mkEnableOption "zsh and the command line tools";

  config = lib.mkIf config.my.shell.enable {
    home.packages = import ../../wrappers/cli-tools.nix pkgs ++ [
      pkgs.grc
      pkgs.moreutils
      pkgs.nix-direnv
      pkgs.nix-zsh-completions
      pkgs.zsh-autosuggestions
      pkgs.zsh-completions
    ];

    home.file = {
      ".zshenv".source = link "config/zsh/.zshenv";
      ".zshrc".source = link "config/zsh/.zshrc";
    };

    xdg.configFile = {
      "direnv/direnv.toml".source = link "config/direnv/direnv.toml";
      "direnv/direnvrc".source = link "config/direnv/direnvrc";
      "direnv/lib/nix-direnv.sh".source = link "config/direnv/lib/nix-direnv.sh";
      "fzf".source = link "config/fzf";
      "glamour".source = link "config/glamour";
      "starship.toml".source = link "config/starship.toml";
    };
  };
}

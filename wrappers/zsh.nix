# The complete terminal: zsh with its plugins and prompt, the command line tools,
# and the wrapped nvim and tmux. This is the flake's default package.
#
# It is for computers without Home Manager, so it is always portable. My own
# hosts start the zsh of the operating system, with the same files
# (modules/home/shell.nix).
{
  config,
  wlib,
  lib,
  pkgs,
  ...
}:
let
  dotfiles = ../dotfiles/config;

  wrapped =
    module:
    wlib.evalPackage [
      module
      { inherit pkgs; }
    ];

  plugins = pkgs.symlinkJoin {
    name = "zsh-plugins";
    paths = [
      pkgs.nix-zsh-completions
      pkgs.zsh-autosuggestions
      pkgs.zsh-completions
    ]
    ++ tools;
  };

  tools = import ./cli-tools.nix pkgs ++ [
    pkgs.lazygit
    (wrapped ./nvim.nix)
    (wrapped ./tmux.nix)
  ];
in
{
  imports = [ wlib.wrapperModules.zsh ];

  zdotdir = "${dotfiles}/zsh";
  # .zshenv loads it, if it exists.
  hmSessionVariables = null;

  env = {
    # tmux and lazygit start this shell, not the login shell.
    SHELL = config.wrapperPaths.placeholder;

    # Read by the files in dotfiles/config/zsh
    DOTFILES_WRAPPER_PATH = lib.makeBinPath tools;
    DOTFILES_ZSH_SHARE = "${plugins}/share";

    # The configuration that Home Manager puts in ~/.config on my own hosts
    DIRENV_CONFIG = "${dotfiles}/direnv";
    FZF_DEFAULT_OPTS_FILE = "${dotfiles}/fzf/catppuccin-mocha.rc";
    GLAMOUR_STYLE = "${dotfiles}/glamour/catppuccin-mocha.json";
    NIX_DIRENV_RC = "${pkgs.nix-direnv}/share/nix-direnv/direnvrc";
    STARSHIP_CONFIG = "${dotfiles}/starship.toml";
  };
}

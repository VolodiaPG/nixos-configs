{
  config,
  wlib,
  pkgs,
  ...
}:
{
  imports = [
    wlib.wrapperModules.tmux
    ./portable.nix
  ];

  # Everything is in tmux.conf. It must run before the plugins, because they read
  # their options when they load.
  configBefore = "source-file ${
    if config.portable then ../dotfiles/config/tmux/tmux.conf else "~/.config/tmux/tmux.conf"
  }";
  disableConfirmationPrompt = false;

  plugins = [
    pkgs.tmuxPlugins.catppuccin
    pkgs.tmuxPlugins.resurrect
    # Last: it adds its save job to the final status-right.
    pkgs.tmuxPlugins.continuum
  ];

  runtimePkgs = [ pkgs.tmux-session-color ];
}

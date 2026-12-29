{
  config,
  wlib,
  pkgs,
  ...
}:
let
  # The catppuccin plugin keeps the first flavor that it loads. This file replaces
  # the palette, removes the colors that the two modules in tmux.conf copied from
  # it, and then applies the theme again.
  flavor =
    name:
    let
      plugin = dirOf pkgs.tmuxPlugins.catppuccin.rtp;
    in
    pkgs.runCommandLocal "tmux-catppuccin-${name}.conf" { } ''
      sed 's/^set -ogq /set -gq /' ${plugin}/themes/catppuccin_${name}_tmux.conf > $out
      for module in load date_time; do
        echo "set -gu @catppuccin_''${module}_color"
        for part in icon_fg icon_bg text_fg; do
          echo "set -gu @catppuccin_status_''${module}_$part"
        done
      done >> $out
      echo 'source-file ${plugin}/catppuccin_tmux.conf' >> $out
    '';
in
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

  # tmux runs these when a client attaches, and when its terminal changes between
  # light and dark.
  configAfter = ''
    set-hook -g client-dark-theme 'source-file ${flavor "mocha"}'
    set-hook -g client-light-theme 'source-file ${flavor "latte"}'
  '';

  runtimePkgs = [ pkgs.tmux-session-color ];
}

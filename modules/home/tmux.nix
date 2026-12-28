{
  config,
  lib,
  link,
  ...
}:
{
  options.my.tmux.enable = lib.mkEnableOption "tmux";

  config = lib.mkIf config.my.tmux.enable {
    wrappers.tmux = {
      enable = true;
      portable = false;
    };
    xdg.configFile."tmux/tmux.conf".source = link "config/tmux/tmux.conf";
  };
}

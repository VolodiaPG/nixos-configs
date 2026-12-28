# Only the configuration. mpv comes from SVP on Linux (ansible/roles/svp) and
# from Homebrew on macOS.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
let
  system = if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "linux";
in
{
  options.my.mpv.enable = lib.mkEnableOption "the mpv configuration";

  config = lib.mkIf config.my.mpv.enable {
    xdg.configFile = {
      "mpv/mpv.conf".source = link "config/mpv/mpv.conf";
      "mpv/system.conf".source = link "config/mpv/${system}.conf";
      "mpv/script-opts/modernz.conf".source = link "config/mpv/script-opts/modernz.conf";
      "mpv/scripts/modernz.lua".source = "${pkgs.mpvScripts.modernz}/share/mpv/scripts/modernz.lua";
    };
  };
}

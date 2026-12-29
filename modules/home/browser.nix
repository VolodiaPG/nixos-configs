# Brave Origin, from Nix.
#
# On Ubuntu, it also needs two steps with root: the graphics driver and an
# AppArmor profile for its sandbox. See "Brave Origin" in README.md.
{
  config,
  lib,
  flake,
  ...
}:
let
  inherit (flake.config.me) proxy;
in
{
  options.my.browser.enable = lib.mkEnableOption "the Brave Origin browser";

  config = lib.mkIf config.my.browser.enable {
    programs.brave-origin = {
      enable = true;
      # On GNOME, Brave ignores the proxy variables, so it needs these flags.
      commandLineArgs = lib.optionals (proxy != null) (
        map lib.escapeShellArg [
          "--proxy-server=${proxy.url}"
          # <local> is every host name without a dot.
          "--proxy-bypass-list=${lib.concatStringsSep "," (proxy.noProxy ++ [ "<local>" ])}"
        ]
      );
    };
  };
}

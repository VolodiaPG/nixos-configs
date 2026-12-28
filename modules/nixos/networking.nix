{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption;
  cfg = config.my.networking;
in
{
  options = {
    my.networking = {
      enable = mkEnableOption "networking configuration";
    };
  };

  config = mkIf cfg.enable {
    boot = {
      kernelModules = [ "ip6table_filter" ];
      kernel.sysctl = {
        "net.ipv6.conf.all.disable_ipv6" = 0;
        "net.ipv4.conf.all.forwarding" = 1;
        "net.ipv6.conf.all.forwarding" = 1;
        "net.ipv6.conf.all.accept_ra_rt_info_max_plen" = 64;
        "net.ipv6.conf.all.accept_ra" = 2;
      };
    };
  };
}

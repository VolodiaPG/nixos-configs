{ config, lib, ... }:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.kernel;
in
{
  options.my.kernel = {
    enable = mkEnableOption "power management and compressed swap in memory";
    serverNetworking = mkEnableOption "server networking (BBR congestion control)";
  };

  config = mkIf cfg.enable {
    powerManagement = {
      enable = true;
      powertop.enable = true;
    };

    zramSwap = {
      enable = true;
      # algorithm = "zstd"; # Fast compression with good ratio
      algorithm = "lz4"; # Very Fast compression with bad ratio
      priority = 100; # Highest priority over disk swap
      memoryPercent = 50;
    };

    boot = mkIf cfg.serverNetworking {
      kernelModules = [ "tcp_bbr" ];
      kernel.sysctl = {
        "net.core.default_qdisc" = "fq";
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.core.somaxconn" = 8192;
        "net.ipv4.tcp_max_syn_backlog" = 8192;
      };
    };
  };
}

{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mkOption;
  inherit (lib.types) listOf;
  cfg = config.my.vpn;
in
{
  options = {
    my.vpn = {
      enable = mkEnableOption "vpn";

      nameservers = mkOption {
        description = "dns nameservers";
        type = listOf lib.types.str;
        default = [
          "1.1.1.1"
          "1.0.0.1"
        ];
      };
    };
  };

  config = mkIf cfg.enable {
    # enable the tailscale daemon; this will do a variety of tasks:
    # 1. create the TUN network device
    # 2. setup some IP routes to route through the TUN
    services.tailscale = {
      enable = true;
      extraUpFlags = [
        "--advertise-tags=tag:server"
        "--advertise-exit-node"
      ];
    };
    networking = {
      inherit (cfg) nameservers;
      firewall = {
        trustedInterfaces = [ "tailscale0" ];
        checkReversePath = "loose"; # the exit node and subnet routes need it
        # Let's open the UDP port with which the network is tunneled through
        allowedUDPPorts = [ 41641 ];
        allowedTCPPorts = [ 22 ];
      };
    };

    # Let's make the tailscale binary available to all users
    environment.systemPackages = [ pkgs.tailscale ];
  };
}

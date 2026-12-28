# Extends the *upstream* services.samba: keyed off `services.samba.enable`, not
# an option of its own.
{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.services.samba;
  inherit (flake.config) me;

  mount =
    { path }:
    {
      browseable = "yes";
      comment = "Share for ${path}.";
      "guest ok" = "no";
      inherit path;
      "read only" = "yes";
    };
in
{
  config = mkIf cfg.enable {
    services.samba = {
      package = pkgs.samba;
      openFirewall = true;

      # https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html
      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "hosts allow" = "192.168.1. 100. 127.0.0.1 localhost"; # localhost = ::1
          "hosts deny" = "0.0.0.0/0";
          "invalid users" = [
            "root"
          ];
          "passwd program" = "/run/wrappers/bin/passwd %u";
          security = "user";
        };

        movies = mount { path = "/data/media/library/movies"; };
        series = mount { path = "/data/media/library/shows"; };
        torrents = mount { path = "/data/media/torrents"; };
        documents = mount { path = "/home/${me.username}/Documents"; };
      };
    };

    services = {
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
        settings.publish = {
          disable-publishing = false;
          disable-user-service-publishing = false; # auto register mDNS records
          publish-addresses = true;
        };
      };

      # Enable autodiscovery on Windows
      samba-wsdd = {
        enable = true;
        openFirewall = true;
        discovery = true;
      };
    };

    systemd.services.samba-user-setup = {
      description = "Setup Samba user";
      wantedBy = [ "multi-user.target" ];
      before = [ "samba-smbd.service" ];
      requiredBy = [ "samba-smbd.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        if ! ${pkgs.samba}/bin/pdbedit -L | grep -q '^${me.username}:'; then
          passwd="$(cat ${config.age.secrets.samba-user-password.path})";
          (echo "$$passwd"; echo "$$passwd") | ${pkgs.samba}/bin/smbpasswd -s -a ${me.username}
        fi
      '';
    };
  };
}

{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  cfg = config.my.commonHome;
  inherit (lib) mkEnableOption mkIf;
in
{
  options = {
    my.commonHome = {
      enable = mkEnableOption "Common home configuration";
    };
  };

  config = mkIf cfg.enable {
    xdg.enable = true;

    programs = {
      home-manager.enable = true;
      git.enable = true;
      zsh.enable = true;
      zsh.dotDir = config.home.homeDirectory;
      zoxide = {
        enable = true;
        enableZshIntegration = true;
        options = [
          "--cmd cd"
        ];
      };
      ssh = {
        enable = true;
        # Lock current SSH defaults explicitly (HM will remove enableDefaultConfig)
        enableDefaultConfig = false;
        settings."*" = {
          ForwardAgent = false;
          AddKeysToAgent = "no";
          Compression = false;
          ServerAliveInterval = 0;
          ServerAliveCountMax = 3;
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
        };
      };
      tmux.enable = true;
      keychain = {
        enable = true;
        enableZshIntegration = true;
        keys = [
          "id_ed25519"
        ];
      };
    };

    services = {
      ssh-agent.enable = true;
    };

    home = {
      inherit (flake.config.me) username;
      homeDirectory = flake.config.me.homeDirectory pkgs.stdenv;
      file = {
        ".ssh/config" = {
          text = builtins.readFile (flake.self + "/dotfiles/ssh/config");
          force = true;
        };
        ".ssh/authorized_keys" = {
          text = lib.concatStringsSep "\n" flake.config.me.keys;
          force = true;
        };
      };

      packages = [
        pkgs.mosh
        pkgs.ripgrep
        pkgs.findutils
        pkgs.parallel
        pkgs.zip
        pkgs.unzip
        pkgs.gdu
        pkgs.htop
        pkgs.nmap
        pkgs.wget
        pkgs.grc
        pkgs.bottom
        pkgs.libgtop
        pkgs.lsof
        pkgs.starship
      ];

      sessionVariables = {
        EDITOR = "vim";
        NIXOS_OZONE_WL = 1;
        MOZ_ENABLE_WAYLAND = 1;
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
      };
    };
  };
}

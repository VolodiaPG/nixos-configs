# Impermanence for a btrfs root: each boot starts with an empty root subvolume.
# The old one moves to old_roots/ and stays there for a few days. Only what is
# listed under `environment.persistence` survives. disko (disk.nix of the host)
# declares the file systems.
{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  inherit (lib) mkIf mkEnableOption mkOption;
  inherit (lib.types) str int;
  cfg = config.my.impermanence;
in
{
  imports = [ flake.inputs.impermanence.nixosModules.impermanence ];

  options.my.impermanence = {
    enable = mkEnableOption "impermanence";

    rootVolume = mkOption {
      description = "Full stable device path of the btrfs volume (e.g. /dev/disk/by-id/... or /dev/disk/by-label/...)";
      type = str;
    };

    deleteAfterDays = mkOption {
      description = "delete older roots after number of days";
      type = int;
      default = 7;
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.hasPrefix "/dev/" cfg.rootVolume;
        message = "my.impermanence.rootVolume must be a full device path starting with /dev/ (got: ${cfg.rootVolume})";
      }
    ];

    boot = {
      supportedFilesystems = [ "btrfs" ];

      initrd.systemd = {
        services.impermanence-btrfs-rolling-root = {
          description = "Archiving existing BTRFS root subvolume and creating a fresh one";
          unitConfig.DefaultDependencies = false;
          serviceConfig = {
            Type = "oneshot";
            StandardOutput = "journal+console";
            StandardError = "journal+console";
          };
          requiredBy = [ "initrd.target" ];
          before = [ "sysroot.mount" ];
          requires = [ "initrd-root-device.target" ];
          after = [
            "initrd-root-device.target"
            "local-fs-pre.target"
            "systemd-cryptsetup@crypted.service"
          ];
          script = ''
            mkdir -p /btrfs_tmp
            mount ${cfg.rootVolume} /btrfs_tmp
            if [[ -e /btrfs_tmp/root ]]; then
                mkdir -p /btrfs_tmp/old_roots
                timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/root)" "+%Y-%m-%-d_%H:%M:%S")
                mv /btrfs_tmp/root "/btrfs_tmp/old_roots/$timestamp"
            fi

            delete_subvolume_recursively() {
                IFS=$'\n'
                for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                    delete_subvolume_recursively "/btrfs_tmp/$i"
                done
                btrfs subvolume delete "$1"
            }

            for i in $(find /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +${toString cfg.deleteAfterDays}); do
                delete_subvolume_recursively "$i"
            done

            btrfs subvolume create /btrfs_tmp/root
            umount /btrfs_tmp
          '';
        };

        extraBin = {
          "mkdir" = "${pkgs.coreutils}/bin/mkdir";
          "date" = "${pkgs.coreutils}/bin/date";
          "stat" = "${pkgs.coreutils}/bin/stat";
          "mv" = "${pkgs.coreutils}/bin/mv";
          "find" = "${pkgs.findutils}/bin/find";
          "btrfs" = "${pkgs.btrfs-progs}/bin/btrfs";
        };
      };
    };

    fileSystems."/persistent".neededForBoot = true;

    environment.persistence."/persistent" = {
      hideMounts = true;
      directories = [
        "/run/k3s/containerd" # K3S caches
        "/var/log"
        "/var/lib/bluetooth"
        "/var/lib/nixos"
        "/var/lib/systemd"
        "/var/lib/containers" # podman caches
        "/var/lib/rancher"
        "/var/lib/docker"
        "/var/lib/tailscale"
        {
          directory = "/var/lib/postgresql";
          user = "postgres";
          group = "postgres";
          mode = "u=rwx,g=rx,o=";
        }
        {
          directory = "/var/lib/redis-immich";
          user = "redis-immich";
          group = "redis-immich";
          mode = "u=rwx,g=rx,o=";
        }
        "/var/lib/fail2ban"
        "/var/lib/flatpak"
        "/root"
        # NOTE: do NOT persist /etc/ssh as a directory: it would shadow the
        # NixOS-managed /etc/ssh symlink farm (sshd_config, ssh_config,
        # moduli) and break sshd. Only the host keys need to survive reboots.
        "/etc/NetworkManager/system-connections"
        {
          directory = "/var/lib/colord";
          user = "colord";
          group = "colord";
          mode = "u=rwx,g=rx,o=";
        }
      ];
      files = [
        "/etc/machine-id"
        # Host keys are persisted as files so /etc/ssh itself stays
        # NixOS-managed; sshd-keygen.service (ConditionFileNotEmpty)
        # regenerates empty ones, e.g. on fresh installs.
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"
        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_rsa_key.pub"
        "/etc/rancher/k3s/k3s.yaml"
      ];
      users.${flake.config.me.username} = {
        directories = [
          "Downloads"
          "Music"
          "Pictures"
          "Documents"
          "Videos"
          ".config"
          ".local"
          ".var/app"
          {
            directory = ".gnupg";
            mode = "0700";
          }
          {
            directory = ".ssh";
            mode = "0700";
          }
          {
            directory = ".nixops";
            mode = "0700";
          }
          {
            directory = ".local/share/keyrings";
            mode = "0700";
          }
          ".docker"
          ".tmux/resurrect"
          ".supermaven"
          ".hyperhdr"
          ".tmux"
          ".zotero"
          ".cache/flatpak"
          ".cache/nvim"
          "~/.cache/vsmlrt/"
          ".claude"
          ".t3"
        ];
        files = [
          ".bash_history"
          ".zsh_history"
        ];
      };
    };
  };
}

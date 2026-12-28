# Aggregator for the NixOS modules in this directory. Imported by every host as
# `self.nixosModules.default`; importing it only *declares* the `my.*` options —
# each module is inert until its `enable` is set by a host.
{
  imports = [
    ./backup.nix
    ./base.nix
    ./common-nix-settings.nix
    ./common-overlays.nix
    ./impermanence.nix
    ./kernel.nix
    ./kubernetes.nix
    ./laptop-server.nix
    ./networking.nix
    ./samba.nix
    ./version.nix
    ./vpn.nix
  ];
}

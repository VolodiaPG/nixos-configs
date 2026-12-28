# Python, Go, Kubernetes, shell scripts and general DevOps. Ansible is not here:
# it installs Nix, so it comes from the operating system.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.dev.enable = lib.mkEnableOption "the development and DevOps tools";

  config = lib.mkIf config.my.dev.enable {
    home.packages = [
      # Kubernetes
      pkgs.sofka
      pkgs.kubectl
      pkgs.kubernetes-helm

      # Python and Go
      pkgs.go
      pkgs.gopls
      pkgs.python3
      pkgs.ruff
      pkgs.uv

      # Shell scripts
      pkgs.shellcheck
      pkgs.shfmt

      # Nix. Neovim and Zed use nixd and nixfmt.
      pkgs.devenv
      pkgs.nixd
      pkgs.nixfmt

      pkgs.gh
    ];
  };
}

# topgrade updates the computer. It also pulls this repository and applies it.
{
  config,
  lib,
  host,
  ...
}:
{
  options.my.topgrade.enable = lib.mkEnableOption "topgrade";

  config = lib.mkIf config.my.topgrade.enable {
    programs.topgrade = {
      enable = true;
      settings = {
        # This step does not know the flake. The command below replaces it.
        misc.disable = [ "home_manager" ];
        # The same switch as `just home <host>`. --ff-only stops when the local
        # and remote branches differ, and nothing is applied.
        commands."nixos-configs" = lib.concatStringsSep " && " [
          "cd ${lib.escapeShellArg config.my.checkout}"
          "git pull --ff-only"
          "nix run .#home-manager -- switch --flake .#${host} --impure -b backup"
        ];
      };
    };
  };
}

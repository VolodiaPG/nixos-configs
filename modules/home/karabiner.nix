{ config, lib, ... }:
{
  options.my.karabiner.enable = lib.mkEnableOption "the Karabiner-Elements configuration (macOS)";

  # A copy in the Nix store, not a symlink to the checkout: the part of Karabiner
  # that reads the keyboard runs as root, and macOS does not let it read
  # ~/Documents.
  config = lib.mkIf config.my.karabiner.enable {
    xdg.configFile."karabiner/karabiner.json".source = ../../dotfiles/config/karabiner/karabiner.json;
  };
}

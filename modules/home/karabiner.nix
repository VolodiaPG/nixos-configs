{
  config,
  lib,
  link,
  ...
}:
{
  options.my.karabiner.enable = lib.mkEnableOption "the Karabiner-Elements configuration (macOS)";

  # The whole directory: Karabiner replaces karabiner.json when it saves, which
  # would remove a symlink to the file alone.
  config = lib.mkIf config.my.karabiner.enable {
    xdg.configFile."karabiner".source = link "config/karabiner";
  };
}

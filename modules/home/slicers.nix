# Printer and process presets for the 3D printing slicers.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;

  # One symlink per preset, so that presets that are not in this repository stay.
  presets =
    slicer:
    let
      root = ../../dotfiles/config;
    in
    lib.listToAttrs (
      map (
        file:
        let
          path = lib.removePrefix "${toString root}/" (toString file);
        in
        lib.nameValuePair path { source = link "config/${path}"; }
      ) (lib.filesystem.listFilesRecursive (root + "/${slicer}"))
    );

  bambuStudio = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/BambuStudio";
in
{
  options.my.slicers.enable = lib.mkEnableOption "the BambuStudio and OrcaSlicer presets";

  config = lib.mkIf config.my.slicers.enable {
    xdg.configFile = presets "BambuStudio" // lib.optionalAttrs isLinux (presets "OrcaSlicer");
    home.file = {
      "Library/Application Support/BambuStudio" = {
        enable = isDarwin;
        source = bambuStudio;
      };
      ".var/app/com.bambulab.BambuStudio/config/BambuStudio" = {
        enable = isLinux;
        source = bambuStudio;
      };
    };
  };
}

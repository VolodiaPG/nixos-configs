# My own computers: Claude Code and the hobby programs.
{ lib, pkgs, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./base.nix ];

  my = {
    agents = {
      claude.enable = on;
      caveman.enable = on;
    };
    mpv.enable = on;
    slicers.enable = on;
  };

  # ansible/roles/freecad_mcp installs the FreeCAD side.
  wrappers.claude.mcpConfig.freecad = {
    command = lib.getExe' pkgs.uv "uvx";
    args = [ "freecad-mcp" ];
  };
}

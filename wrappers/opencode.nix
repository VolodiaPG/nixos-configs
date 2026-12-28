# OpenCode, with the programs that its plugin and MCP server call.
#
# OpenCode merges these settings with ~/.config/opencode/opencode.json. That file
# is not in this repository: it is the place for the models and keys of one
# host, for example the in-house models at work.
{
  wlib,
  lib,
  pkgs,
  ...
}:
{
  imports = [ wlib.wrapperModules.opencode ];

  settings = {
    "$schema" = "https://opencode.ai/config.json";
    autoupdate = false; # Nix updates OpenCode
    # rtk shortens the output of shell commands.
    plugin = [ "file://${pkgs.rtk.src}/hooks/opencode/rtk.ts" ];
    mcp.codegraph = {
      type = "local";
      command = [
        (lib.getExe pkgs.codegraph)
        "serve"
        "--mcp"
      ];
      enabled = true;
    };
  };

  runtimePkgs = [
    pkgs.codegraph
    pkgs.rtk
  ];
}

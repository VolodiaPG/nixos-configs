# Claude Code, with the programs that its hooks and MCP servers call.
#
# The settings (hooks, plugins, permissions) are in dotfiles/claude. On my own
# hosts, ~/.claude/settings.json is a symlink to them, and this wrapper does not
# pass --settings: T3 Code always passes its own, and Claude Code keeps only the
# last one.
{
  config,
  wlib,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    wlib.wrapperModules.claude-code
    ./portable.nix
  ];

  mcpConfig.codegraph = {
    type = "stdio";
    command = lib.getExe pkgs.codegraph;
    args = [
      "serve"
      "--mcp"
    ];
  };

  flags = {
    "--settings" = lib.mkForce (if config.portable then ../dotfiles/claude/settings.json else null);
    # With `=`, because the space form of this flag also takes the arguments that
    # follow it, such as the prompt.
    "--mcp-config" = lib.mkForce {
      sep = "=";
      data = config.constructFiles.generatedMcpConfig.path;
    };
    "--agents" = lib.mkForce null;
  };

  # Nix updates Claude Code. The module's other defaults also turn off features.
  envDefault = lib.mkForce {
    DISABLE_AUTOUPDATER = "1";
    DISABLE_INSTALLATION_CHECKS = "1";
  };
  # The module unsets ANTHROPIC_API_KEY by default.
  unsetVar = [ ];

  runtimePkgs = [
    pkgs.codegraph
    # The hooks of the plugins run `node`, and do nothing without it.
    pkgs.nodejs
    pkgs.rtk
  ];
}

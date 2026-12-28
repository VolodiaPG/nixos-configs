# Coding agents. T3 Code finds each one on PATH as `claude` or `opencode`.
#
# With caveman, `claude-custom` and `opencode-custom` run the agent through its
# compression proxy. To use one in T3 Code, set it as the binary path of the
# provider. The plain commands do not change.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
let
  cfg = config.my.agents;
  inherit (lib) mkEnableOption mkIf;

  custom =
    agent:
    pkgs.writeShellScriptBin "${agent}-custom" ''
      export PATH="${config.wrappers.${agent}.wrapper}/bin:$PATH"
      exec ${lib.getExe pkgs.caveman} ${agent} "$@"
    '';
in
{
  options.my.agents = {
    claude.enable = mkEnableOption "Claude Code";
    opencode.enable = mkEnableOption "OpenCode";
    caveman.enable = mkEnableOption "caveman for the agents that are enabled";
  };

  config = lib.mkMerge [
    (mkIf cfg.claude.enable {
      wrappers.claude = {
        enable = true;
        portable = false;
      };
      # One by one: Claude Code and its plugins write other files next to them.
      home.file = {
        ".claude/CLAUDE.md".source = link "claude/CLAUDE.md";
        ".claude/settings.json".source = link "claude/settings.json";
        ".claude/skills/plain-user-text".source = link "claude/skills/plain-user-text";
      };
    })

    (mkIf cfg.opencode.enable {
      wrappers.opencode = {
        enable = true;
        portable = false;
      };
      # The same files as Claude Code.
      xdg.configFile = {
        "opencode/AGENTS.md".source = link "claude/CLAUDE.md";
        "opencode/skills/plain-user-text".source = link "claude/skills/plain-user-text";
      };
    })

    (mkIf (cfg.claude.enable || cfg.opencode.enable) {
      home.packages = [
        pkgs.codegraph
        pkgs.openrouter-credits
        pkgs.rtk
      ];
    })

    (mkIf cfg.caveman.enable {
      home.packages = [
        pkgs.caveman
      ]
      ++ lib.optional cfg.claude.enable (custom "claude")
      ++ lib.optional cfg.opencode.enable (custom "opencode");
      # `nativeOptOut` stops caveman from writing to ~/.claude/settings.json, which
      # is a link to this repository.
      xdg.configFile."caveman/config.json".source = link "config/caveman/config.json";
    })
  ];
}

# OpenCode, with the same plugins as Claude Code (dotfiles/claude/settings.json):
# rtk, codegraph, caveman and simple-english.
#
# OpenCode merges these settings with ~/.config/opencode/opencode.json. That file
# is not in this repository: it is the place for the models and keys of one
# host, for example the in-house models at work.
{
  config,
  wlib,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.agentPlugins) caveman simple-english;

  # OpenCode finds commands and agents only in its configuration directories, or
  # in its settings. So read caveman's Markdown files into the settings.
  readMarkdown =
    directory: name:
    let
      parts = lib.splitString "\n---\n" (builtins.readFile "${directory}/${name}.md");
      header = lib.head parts;
      # The text can continue on indented lines, after `>`.
      description = builtins.match ".*\ndescription:( >)?([^\n]*(\n +[^\n]*)*).*" header;
    in
    {
      description = lib.concatStringsSep " " (
        lib.filter (word: word != "") (
          lib.splitString " " (lib.replaceStrings [ "\n" ] [ " " ] (lib.elemAt description 1))
        )
      );
      body = lib.concatStringsSep "\n---\n" (lib.tail parts);
    };
in
{
  imports = [
    wlib.wrapperModules.opencode
    ./portable.nix
  ];

  settings = {
    "$schema" = "https://opencode.ai/config.json";
    update = "disable"; # Nix updates OpenCode

    # Each one is a directory.
    plugins = [
      # rtk shortens the output of shell commands.
      "${pkgs.runCommandLocal "opencode-rtk" { } ''
        install -D ${pkgs.rtk.src}/hooks/opencode/rtk.ts $out/index.ts
      ''}"
      # This one adds the rules of the active caveman mode to each request.
      "${caveman}/src/plugins/opencode"
      # This one checks the wording of Markdown files and of replies.
      {
        package = "${./opencode-simple-english}";
        options.script = "${simple-english}/src/hooks/lint_hook.py";
      }
    ];

    mcp.servers.codegraph = {
      type = "local";
      command = [
        (lib.getExe pkgs.codegraph)
        "serve"
        "--mcp"
      ];
    };

    skills = [
      "${caveman}/skills"
      "${simple-english}/skills"
    ]
    ++ lib.optional config.portable "${../dotfiles/claude/skills}";

    instructions = [
      # Claude Code has it as `outputStyle`.
      "${simple-english}/output-styles/simple-english.md"
    ]
    # If not portable, this file is ~/.config/opencode/AGENTS.md.
    ++ lib.optional config.portable "${../dotfiles/claude/CLAUDE.md}";

    commands =
      lib.genAttrs
        [
          "caveman"
          "caveman-commit"
          "caveman-compress"
          "caveman-help"
          "caveman-review"
          "caveman-stats"
          "megacave"
          "ultracave"
        ]
        (
          name:
          let
            file = readMarkdown "${caveman}/src/plugins/opencode/commands" name;
          in
          {
            inherit (file) description;
            template = file.body;
          }
        );

    agents =
      lib.genAttrs
        [
          "cavecrew-builder"
          "cavecrew-investigator"
          "cavecrew-reviewer"
        ]
        (
          name:
          let
            file = readMarkdown "${caveman}/agents" name;
          in
          {
            inherit (file) description;
            mode = "subagent";
            system = file.body;
          }
        );
  };

  # The same mode as in dotfiles/claude/settings.json.
  envDefault.CAVEMAN_DEFAULT_MODE = "ultra";

  runtimePkgs = [
    pkgs.codegraph
    pkgs.rtk
  ];
}

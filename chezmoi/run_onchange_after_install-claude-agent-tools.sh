#!/bin/sh
# Port of modules/home/claude.nix's `claudeAgentTools` activation script
# (PLAN.MD task 2.10).
#
# Claude Code rewrites ~/.claude/settings.json and ~/.claude.json at runtime
# (theme, onboarding, OAuth state), so NEITHER chezmoi nor Home Manager may
# own them. Instead the two tools that need an entry in those files ship
# idempotent merge installers, and we just run them:
#
#   rtk init -g --auto-patch [--opencode] -> PreToolUse hook in
#     ~/.claude/settings.json, and the OpenCode plugin
#   codegraph install --target=claude,opencode -> MCP server entry in
#     ~/.claude.json and in OpenCode's configuration
#
# Both merge their own block and leave unrelated keys alone, so re-running is
# safe and a hand-edited settings.json survives. `run_onchange_` (not
# `run_once_`) so editing this script re-triggers it; the installers being
# idempotent makes the extra runs free.
set -eu

# chezmoi inherits the caller's PATH; when apply runs from a non-login shell
# the package-manager bindirs may be missing. Mirror dot_zshrc's PATH order.
for d in /nix/var/nix/profiles/default/bin "$HOME/.nix-profile/bin" \
         /opt/homebrew/bin "$HOME/.local/bin"; do
  if [ -d "$d" ]; then
    case ":$PATH:" in
      *":$d:"*) ;;
      *) PATH="$d:$PATH" ;;
    esac
  fi
done
export PATH

# Must exist before either installer writes into it.
mkdir -p "$HOME/.claude"

# Wire up only the agents this host has: Claude Code on personal hosts and
# the macbook, OpenCode on work hosts. Not every agent rtk and codegraph can
# detect.
# ~/.local/bin/claude is chezmoi's wrapper and exists on every host, so look
# for the real Claude Code as the wrapper does: elsewhere on PATH, or in the
# native installer's versions directory.
has_claude() {
  [ -d "$HOME/.local/share/claude/versions" ] && return 0
  old_ifs=$IFS
  IFS=:
  for dir in $PATH; do
    [ "$dir" = "$HOME/.local/bin" ] && continue
    if [ -x "$dir/claude" ]; then
      IFS=$old_ifs
      return 0
    fi
  done
  IFS=$old_ifs
  return 1
}
targets=""
has_claude && targets="claude"
command -v opencode >/dev/null 2>&1 && targets="${targets:+$targets,}opencode"

if command -v rtk >/dev/null 2>&1; then
  # --auto-patch: approve overwriting a stock hook block without prompting,
  # but never touch unrelated content — safe to re-run.
  # --opencode adds the OpenCode plugin (~/.config/opencode/plugins/rtk.ts).
  # rtk always writes the Claude hook too, which is harmless without Claude.
  rtk_opencode=""
  command -v opencode >/dev/null 2>&1 && rtk_opencode="--opencode"
  # shellcheck disable=SC2086 # empty or one flag, split on purpose
  RTK_TELEMETRY_DISABLED=1 rtk init -g --auto-patch $rtk_opencode
else
  echo "claude-agent-tools: rtk not on PATH, skipping hook install" >&2
fi

if command -v codegraph >/dev/null 2>&1 && [ -n "$targets" ]; then
  # --yes implies --location=global and is non-interactive.
  CODEGRAPH_TELEMETRY=0 codegraph install --yes --target="$targets"
elif command -v codegraph >/dev/null 2>&1; then
  echo "claude-agent-tools: no claude or opencode on PATH, skipping MCP install" >&2
else
  echo "claude-agent-tools: codegraph not on PATH, skipping MCP install" >&2
fi

# FreeCAD MCP server, user scope (~/.claude.json). `add-json` fails if the
# server already exists, so remove first to stay idempotent.
if command -v claude >/dev/null 2>&1 && command -v uvx >/dev/null 2>&1; then
  claude mcp remove --scope user freecad >/dev/null 2>&1 || true
  claude mcp add-json --scope user freecad \
    '{"command":"uvx","args":["freecad-mcp"]}'
else
  echo "claude-agent-tools: claude or uvx not on PATH, skipping freecad MCP" >&2
fi

# Global trigger for the simple-english plugin (enabled via settings.json).
# ~/.claude/CLAUDE.md is also written by rtk and codegraph, so chezmoi cannot
# own it: keep a marked block, replaced in place on every run.
md="$HOME/.claude/CLAUDE.md"
touch "$md"
tmp=$(mktemp)
# awk also drops trailing blank lines so re-runs do not accumulate them.
awk '/<!-- SIMPLE_ENGLISH_START -->/{skip=1} !skip{if ($0=="") b++; else {for(;b>0;b--) print ""; print}} /<!-- SIMPLE_ENGLISH_END -->/{skip=0}' "$md" > "$tmp"
cat >> "$tmp" <<'BLOCK'

<!-- SIMPLE_ENGLISH_START -->
## Plain user-facing text

Before you write prose for a human reader, invoke the `simple-english:simple-english` skill. This covers the final answer, docs, README files, code comments, commit and PR text, and error messages. Never rewrite code, identifiers, commands, or paths. Explicit user instructions on tone or format win.
<!-- SIMPLE_ENGLISH_END -->
BLOCK
cat "$tmp" > "$md"
rm -f "$tmp"

// simple-english ships its writing checks only for Claude Code. They are one
// script (src/hooks/lint_hook.py), which reads an event of Claude Code and
// prints advice for the model. This plugin sends it the same events. Without
// python3 on the computer, there is no advice.
import { spawnSync } from "node:child_process"

export const SimpleEnglish = async ({ directory }, { script }) => {
  const check = (event) => {
    const input = JSON.stringify({ cwd: directory, ...event })
    const { stdout } = spawnSync("python3", [script], { input, encoding: "utf8" })
    return stdout ? JSON.parse(stdout).hookSpecificOutput.additionalContext : ""
  }

  return {
    // Markdown files: the advice comes with the result of the tool.
    "tool.execute.after": async ({ tool, args }, output) => {
      if (tool !== "edit" && tool !== "write") return
      const advice = check({
        hook_event_name: "PostToolUse",
        tool_name: tool === "edit" ? "Edit" : "Write",
        tool_input: { file_path: args.filePath, new_string: args.newString, replace_all: args.replaceAll },
      })
      if (advice) output.output += `\n\n${advice}`
    },

    // Replies: the script keeps its advice until the next message of the user.
    "experimental.text.complete": async ({ sessionID }, { text }) => {
      check({ hook_event_name: "Stop", session_id: sessionID, last_assistant_message: text })
    },
    "chat.message": async ({ sessionID }, { parts }) => {
      const advice = check({ hook_event_name: "UserPromptSubmit", session_id: sessionID })
      const { id, messageID } = parts.at(-1)
      // `synthetic`: the model reads it, but the user does not see it.
      if (advice) parts.push({ id: `${id}0`, sessionID, messageID, type: "text", text: advice, synthetic: true })
    },
  }
}

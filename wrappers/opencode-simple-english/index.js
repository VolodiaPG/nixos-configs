// simple-english ships its writing checks only for Claude Code. They are one
// script (src/hooks/lint_hook.py), which reads an event of Claude Code and
// prints advice for the model. This plugin sends it the same events. Without
// python3 on the computer, there is no advice.
import { spawnSync } from "node:child_process"

export default {
  id: "simple-english",
  async setup(ctx) {
    const check = (event) => {
      const input = JSON.stringify({ cwd: ctx.location.directory, ...event })
      const { stdout } = spawnSync("python3", [ctx.options.script], { input, encoding: "utf8" })
      return stdout ? JSON.parse(stdout).hookSpecificOutput.additionalContext : ""
    }

    // Markdown files: the advice comes with the result of the tool.
    await ctx.tool.hook("execute.after", (event) => {
      if (event.status !== "completed" || !["edit", "write"].includes(event.tool)) return
      const { path, newString, replaceAll } = event.input
      const advice = check({
        hook_event_name: "PostToolUse",
        tool_name: event.tool === "edit" ? "Edit" : "Write",
        tool_input: { file_path: path, new_string: newString, replace_all: replaceAll },
      })
      if (advice) event.result = { ...event.result, content: [...event.result.content, { type: "text", text: advice }] }
    })

    // Replies: the script keeps its advice until the next message of the user.
    // The model reads the advice, but the user does not see it.
    await ctx.session.hook("prompt", async ({ sessionID }) => {
      const text = check({ hook_event_name: "UserPromptSubmit", session_id: sessionID })
      if (text) await ctx.session.synthetic({ sessionID, text, resume: false })
    })
    const controller = new AbortController()
    ;(async () => {
      const events = ctx.event.subscribe({ types: ["session.text.ended"], signal: controller.signal })
      for await (const { data } of events) {
        check({ hook_event_name: "Stop", session_id: data.sessionID, last_assistant_message: data.text })
      }
    })().catch(() => {})
    return () => controller.abort()
  },
}

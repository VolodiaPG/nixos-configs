# tmux: name the session after the git repository and branch, or after the
# directory, that you cd into. tmux.conf colors the name with tmux-session-color.

if [ -n "$TMUX" ]; then
  function refresh_tmux_session_name() {
    local pane_index=$(tmux display-message -p '#P')
    [ "$pane_index" != "1" ] && return

    local current_session=$(tmux display-message -p '#S')
    local current_dir=$(basename "$PWD")

    if [ ! "$current_session" = "$current_dir" ]; then
      if git rev-parse --git-dir > /dev/null 2>&1; then
        tmux rename-session "$(basename $(git rev-parse --show-toplevel)) ($(git branch --show-current))"
      else
        tmux rename-session "$current_dir"
      fi
    fi
  }
  chpwd() {
    refresh_tmux_session_name
  }
  refresh_tmux_session_name
fi

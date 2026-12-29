# fzf, glamour (glow, gh) and difftastic do not follow the terminal, so set their
# colors here: Catppuccin Latte if the terminal is light, Mocha if it is dark.
#
# Each prompt asks the terminal with `CSI ? 996 n`. The answer comes back as a key
# sequence, so the prompt does not wait for it. Until the first answer, or if the
# terminal does not know the question, the values from .zshenv stay.

if [[ $options[zle] = on && $TERM != dumb ]]; then
  function _theme_set {
    export DFT_BACKGROUND=$1
    export FZF_DEFAULT_OPTS_FILE="${FZF_DEFAULT_OPTS_FILE:h}/catppuccin-$2.rc"
    export GLAMOUR_STYLE="${GLAMOUR_STYLE:h}/catppuccin-$2.json"
  }
  function _theme_dark { _theme_set dark mocha }
  function _theme_light { _theme_set light latte }
  zle -N _theme_dark
  zle -N _theme_light
  bindkey '^[[?997;1n' _theme_dark
  bindkey '^[[?997;2n' _theme_light

  # Not if there is input to read: it can start a program, which then gets the
  # answer.
  function _theme_ask {
    (( PENDING || KEYS_QUEUED_COUNT )) || print -n '\e[?996n'
  }
  autoload -Uz add-zle-hook-widget
  add-zle-hook-widget -Uz zle-line-init _theme_ask
fi

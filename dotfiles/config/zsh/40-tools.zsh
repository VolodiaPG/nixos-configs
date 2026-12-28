# Shell integration of the command line tools. Each one is skipped if the tool
# is not installed.

if [[ $options[zle] = on ]] && (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# keychain: reuse one ssh-agent across shells and hold id_ed25519 unlocked.
# It exports SSH_AUTH_SOCK, and adopts the agent the OS already started.
if (( $+commands[keychain] )) && [[ -f ~/.ssh/id_ed25519 ]]; then
  eval "$(SHELL=zsh keychain --eval --quiet id_ed25519)"
fi

(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

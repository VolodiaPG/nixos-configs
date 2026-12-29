# Shell integration of the command line tools. Each one is skipped if the tool
# is not installed.

if [[ $options[zle] = on ]] && (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# keychain: reuse one ssh-agent across shells and hold the SSH key unlocked:
# id_ed25519 on my own hosts, id_ecdsa at work.
# It exports SSH_AUTH_SOCK, and adopts the agent the OS already started.
_keys=(~/.ssh/{id_ed25519,id_ecdsa}(N:t))
if (( $+commands[keychain] && $#_keys )); then
  eval "$(SHELL=zsh keychain --eval --quiet $_keys)"
fi
unset _keys

(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

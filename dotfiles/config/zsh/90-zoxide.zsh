# `--cmd cd` replaces cd, so this must run last: zoxide warns if something
# redefines cd after it.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"

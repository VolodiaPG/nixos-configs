# `--cmd cd` replaces cd, so this must run last: zoxide warns if something
# redefines cd after it.
# The agents run commands in a shell that has this cd, but not the hooks of
# zoxide. Without _ZO_DOCTOR=0, each cd prints a warning there.
export _ZO_DOCTOR=0
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"

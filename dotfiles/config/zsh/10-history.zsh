export LC_ALL="C.UTF-8"

HISTSIZE=10000
SAVEHIST=2000000
HISTFILE="$HOME/.zsh_history"

setopt append_history
setopt share_history
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_fcntl_lock
unsetopt extended_history
unsetopt hist_expire_dups_first
unsetopt hist_find_no_dups
unsetopt hist_save_no_dups

HISTORY_IGNORE="(ls|ll|ls -alh|pwd|clear|c|history|htop)"

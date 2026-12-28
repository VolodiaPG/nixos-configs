# Completion and plugins. The files are in a different place on each kind of
# host: the Nix profile, Homebrew, or the portable shell's own directory
# (DOTFILES_ZSH_SHARE, from wrappers/zsh.nix). A missing plugin is skipped.

_shares=(
  $DOTFILES_ZSH_SHARE
  "$HOME/.nix-profile/share"
  /nix/var/nix/profiles/default/share
  /opt/homebrew/share
  /usr/share
)

# fpath must be complete before compinit.
for _share in $_shares; do
  fpath+=("$_share"/{zsh/site-functions,zsh/vendor-completions,zsh-completions/src}(N/))
done
autoload -U compinit && compinit -i

for _plugin in \
  zsh-autosuggestions/zsh-autosuggestions.zsh \
  nix-zsh-completions/nix-zsh-completions.zsh
do
  for _share in $_shares; do
    if [[ -f $_share/$_plugin ]]; then
      source "$_share/$_plugin"
      break
    fi
  done
done
ZSH_AUTOSUGGEST_STRATEGY=(history completion match_prev_cmd)

unset _shares _share _plugin

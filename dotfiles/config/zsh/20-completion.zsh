# Completion and plugins. The files are in a different place on each kind of
# host: the Nix profile, Homebrew, or the portable shell's own directory
# (DOTFILES_ZSH_SHARE, from wrappers/zsh.nix). A missing plugin is skipped.

_shares=(
  $DOTFILES_ZSH_SHARE
  "$HOME/.nix-profile/share"
  /nix/var/nix/profiles/default/share
  /opt/homebrew/share
  /usr/local/share
  /usr/share
)

# fpath must be complete before compinit. The first match wins, so a file that
# I put in ~/.zsh/completions replaces the one of a package.
fpath=(~/.zsh/completions(N/) $fpath)
for _share in $_shares; do
  fpath+=("$_share"/{zsh/site-functions,zsh/vendor-completions,zsh-completions/src}(N/))
done

# Some packages, mostly the ones that do not come from Nix, have no completion
# file, but the program can print one. Keep it in the cache, and write it again
# when the program is newer.
() {
  local dir="$XDG_CACHE_HOME/zsh/completions"
  local -A generate=(
    gh       'gh completion -s zsh'
    helm     'helm completion zsh'
    just     'just --completions zsh'
    k9s      'k9s completion zsh'
    kind     'kind completion zsh'
    kubectl  'kubectl completion zsh'
    minikube 'minikube completion zsh'
    rustup   'rustup completions zsh'
    uv       'uv generate-shell-completion zsh'
  )
  local cmd out
  local -a packaged
  mkdir -p "$dir"
  for cmd in ${(k)generate}; do
    (( $+commands[$cmd] )) || continue
    packaged=(${^fpath}/_$cmd(N))
    (( $#packaged )) && continue
    out="$dir/_$cmd"
    [[ -s $out && ! ${commands[$cmd]:A} -nt $out ]] && continue
    if ${(z)generate[$cmd]} >| "$out.tmp" 2>/dev/null && [[ -s $out.tmp ]]; then
      mv -f "$out.tmp" "$out"
    else
      rm -f "$out.tmp"
    fi
  done
  fpath+=("$dir")
}

zstyle ':completion:*' rehash true # find new programs without `rehash`
# Ignore the case, then match a part of a word.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/compcache"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' group-name ''

# One dump for each version of zsh, so an update cannot leave an old one.
autoload -Uz compinit && compinit -i -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
# For the programs that only have a bash completion.
autoload -Uz bashcompinit && bashcompinit

# carapace has completions for hundreds of programs. It comes last, so for these
# it replaces the completion files above.
if (( $+commands[carapace] )); then
  export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense'
  source <(carapace _carapace zsh)
fi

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

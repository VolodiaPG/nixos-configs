# ~/.zshenv. Every zsh reads this file, also scripts and `ssh host command`.
# Keep it to exports: no output and nothing slow. Interactive setup goes in the
# numbered files next to this one.

export XDG_CACHE_HOME="$HOME/.cache"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_BIN_HOME="$HOME/.local/bin"

export EDITOR=nvim
export VISUAL=nvim

# The portable shell (wrappers/zsh.nix) sets these two before zsh starts.
export FZF_DEFAULT_OPTS_FILE="${FZF_DEFAULT_OPTS_FILE:-$XDG_CONFIG_HOME/fzf/catppuccin-mocha.rc}"
export GLAMOUR_STYLE="${GLAMOUR_STYLE:-$XDG_CONFIG_HOME/glamour/catppuccin-mocha.json}"

export ELECTRON_OZONE_PLATFORM_HINT=auto
[[ $OSTYPE == linux* ]] && export MOZ_ENABLE_WAYLAND=1

# Session variables from Home Manager.
[[ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]] && . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"

# Secrets. This file is not in the repository.
[[ -f "$HOME/.envvars.sh" ]] && . "$HOME/.envvars.sh"

# PATH, highest priority first. ~/.nix-profile comes first, so what this
# repository installs wins over a copy from another package manager.
typeset -U path
_dotfiles_path() {
  local dir
  for dir in "$HOME/.cargo/bin" "$HOME/go/bin" /opt/homebrew/bin /nix/var/nix/profiles/default/bin "$HOME/.local/bin" "$HOME/.nix-profile/bin"; do
    [[ -d $dir ]] && path=("$dir" $path)
  done
  # The portable shell's own programs win over everything.
  [[ -n $DOTFILES_WRAPPER_PATH ]] && path=(${(s.:.)DOTFILES_WRAPPER_PATH} $path)
  export PATH
}
_dotfiles_path

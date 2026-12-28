# ~/.zshrc. Only the loader: the configuration is in the numbered files next to
# this one, which run in order. Add new configuration there, not here.

typeset -U cdpath fpath manpath

# Again, because macOS reorders PATH in /etc/zprofile, after .zshenv.
_dotfiles_path

# %x is this file. :A follows the symlink from $HOME to the repository.
for _frag in "${${(%):-%x}:A:h}"/*.zsh(N); do
  source "$_frag"
done
unset _frag

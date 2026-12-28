# shellcheck shell=bash
# nix-direnv replaces direnv's own `use flake` with a cached version. The
# portable shell (wrappers/zsh.nix) sets NIX_DIRENV_RC. Without nix-direnv,
# `use flake` still works, without the cache.
_nix_direnv_rc="${NIX_DIRENV_RC:-$HOME/.nix-profile/share/nix-direnv/direnvrc}"
if [[ -f "$_nix_direnv_rc" ]]; then
  # shellcheck source=/dev/null
  source "$_nix_direnv_rc"
fi
unset _nix_direnv_rc

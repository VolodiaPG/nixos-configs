# The command line tools of a terminal. The portable shell (zsh.nix) has them on
# its PATH, and modules/home/shell.nix installs them.
pkgs: [
  pkgs.bottom
  pkgs.carapace # completions, see dotfiles/config/zsh/20-completion.zsh
  pkgs.direnv
  pkgs.fd
  pkgs.fzf
  pkgs.gdu
  pkgs.htop
  pkgs.jq
  pkgs.just
  pkgs.keychain
  pkgs.nmap
  pkgs.ripgrep
  pkgs.starship
  pkgs.unzip
  pkgs.wget
  pkgs.yq-go
  pkgs.zip
  pkgs.zoxide
]

# Work laptop: Ubuntu GNOME. The user name, email, SSH key and proxy are in
# ~/.config/nixos-configs/local.nix on the laptop, see config.nix.
{
  imports = [
    ../../profiles/work.nix
    ../../profiles/gnome.nix
  ];
}

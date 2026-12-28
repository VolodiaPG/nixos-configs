# MacBook. Homebrew and macOS settings: ansible/playbooks/macos.yml.
{
  imports = [ ../../profiles/personal.nix ];

  my = {
    apps.enable = true;
    karabiner.enable = true;
  };
}

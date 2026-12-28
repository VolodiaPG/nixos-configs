# MacBook. Homebrew installs the graphical programs.
{
  imports = [ ../../profiles/personal.nix ];

  my = {
    apps.enable = true;
    karabiner.enable = true;
  };
}

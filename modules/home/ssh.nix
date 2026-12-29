{
  config,
  lib,
  flake,
  ...
}:
{
  options.my.ssh.enable = lib.mkEnableOption "the SSH client configuration";

  # A copy in the Nix store, not a symlink to the checkout: ssh refuses a file
  # that the group can write, and Ubuntu's default umask makes such files.
  config = lib.mkIf config.my.ssh.enable {
    home.file.".ssh/config".text = builtins.readFile ../../dotfiles/ssh/config + ''

      Host *
          IdentityFile ~/.ssh/${flake.config.me.sshKey}
    '';
  };
}

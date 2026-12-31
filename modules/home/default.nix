# The Home Manager modules. Each one adds one `my.<name>.enable` option and does
# nothing until a profile (profiles/) or a host (configurations/home/) sets it.
{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  inherit (flake.config) me;
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  inherit (flake.inputs.nix-wrapper-modules.lib) getInstallModule;

  # Some programs only read the lowercase names, others only the uppercase ones.
  proxyVariables = lib.optionalAttrs (me.proxy != null) rec {
    http_proxy = me.proxy.url;
    https_proxy = http_proxy;
    no_proxy = lib.concatStringsSep "," me.proxy.noProxy;
    HTTP_PROXY = http_proxy;
    HTTPS_PROXY = https_proxy;
    NO_PROXY = no_proxy;
  };
in
{
  imports = [
    ./agents.nix
    ./apps.nix
    ./browser.nix
    ./dev.nix
    ./git.nix
    ./gnome.nix
    ./karabiner.nix
    ./mpv.nix
    ./nvim.nix
    ./shell.nix
    ./slicers.nix
    ./ssh.nix
    ./tmux.nix
    ./topgrade.nix
  ]
  # `wrappers.<name>`: the wrapped programs, with every option of their wrapper.
  ++ lib.mapAttrsToList (name: value: getInstallModule { inherit name value; }) (
    import ../../wrappers
  );

  options.my.checkout = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/Documents/nixos-configs";
    defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/Documents/nixos-configs"'';
    description = "Where this repository is on the host. The symlinks point into it.";
  };

  config = {
    # `link "config/zed/keymap.json"` is a source for `home.file` that points to
    # that file of dotfiles/ in the checkout, not to a copy in the Nix store. An
    # edit on either side applies immediately and shows in `git diff`.
    _module.args.link =
      path:
      assert lib.assertMsg (builtins.pathExists (
        ../../dotfiles + "/${path}"
      )) "dotfiles/${path} does not exist";
      config.lib.file.mkOutOfStoreSymlink "${config.my.checkout}/dotfiles/${path}";

    home = {
      username = lib.mkDefault me.username;
      homeDirectory = lib.mkDefault "${if isDarwin then "/Users" else "/home"}/${config.home.username}";
      stateVersion = "26.05";
      sessionVariables = proxyVariables; # for zsh
    };
    # For the programs that start from the desktop.
    systemd.user.sessionVariables = lib.mkIf isLinux proxyVariables;

    programs.home-manager.enable = true;
    news.display = "silent";

    targets.genericLinux = {
      enable = isLinux;
      # The driver for graphical programs from Nix. It needs root once, and the
      # browser is the only such program.
      gpu.enable = isLinux && config.my.browser.enable;
    };
  };
}

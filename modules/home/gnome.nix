# GNOME: Pop Shell tiling, and the panel at the bottom of the screen.
#
# To find the key of a setting, run `dconf watch /` and change it in the GNOME
# settings. Log out and in after a change of the extensions.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.gnome;
  inherit (lib.hm.gvariant) mkUint32;

  workspaces = lib.range 1 10;
  perWorkspace =
    prefix: value:
    lib.listToAttrs (map (n: lib.nameValuePair "${prefix}-${toString n}" (value n)) workspaces);

  # What the keys 1 to 9 and 0 type without Shift on a French keyboard. GNOME
  # does not find <Super>1 there. On other keyboards these do nothing.
  frenchDigits = [
    "ampersand"
    "eacute"
    "quotedbl"
    "apostrophe"
    "parenleft"
    "minus"
    "egrave"
    "underscore"
    "ccedilla"
    "agrave"
  ];
in
{
  options.my.gnome = {
    enable = lib.mkEnableOption "the GNOME extensions and settings";
    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      description = ''
        The extensions to install and enable, from `pkgs.gnomeExtensions`.
        Ubuntu enables its own extensions, for example the app indicators.
        They are not in this list.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    my.gnome.extensions = [
      # Each release supports one version of GNOME. Ubuntu 26.04 has GNOME 50.
      pkgs.gnome50Extensions."auto-move-windows@gnome-shell-extensions.gcampax.github.com"
      pkgs.gnomeExtensions.just-perfection
      pkgs.gnomeExtensions.pop-shell
      pkgs.gnomeExtensions.workspaces-indicator-by-open-apps
    ];

    # GNOME Shell always looks in this directory. ~/.nix-profile/share depends on
    # the environment of the session.
    xdg.dataFile = lib.listToAttrs (
      map (
        extension:
        let
          path = "gnome-shell/extensions/${extension.extensionUuid}";
        in
        lib.nameValuePair path { source = "${extension}/share/${path}"; }
      ) cfg.extensions
    );

    dconf.settings = {
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = map (extension: extension.extensionUuid) cfg.extensions;
        # Extensions that Ubuntu enables by itself.
        disabled-extensions = [
          "ding@rastersoft.com" # desktop icons
          "tiling-assistant@ubuntu.com" # Pop Shell replaces it
          "ubuntu-dock@ubuntu.com"
        ];
      };

      "org/gnome/shell/extensions/just-perfection" = {
        clock-menu-position = 2; # left
        clock-menu-position-offset = 0; # before everything else on the left
        top-panel-position = 1; # bottom
        support-notifier-type = 0;
      };

      "org/gnome/shell/extensions/pop-shell" = {
        active-hint = true;
        active-hint-border-radius = mkUint32 15;
        mouse-cursor-follows-active-window = false; # the default is true
      };

      # It also hides the workspace indicator of GNOME.
      "org/gnome/shell/extensions/workspaces-indicator-by-open-apps".position-in-panel = "CENTER";

      # The workspace of each program. A program that is not installed has no effect.
      "org/gnome/shell/extensions/auto-move-windows".application-list = [
        "brave-origin.desktop:1" # from Nix
        "com.brave.Origin.desktop:1" # the second name of the same program
        "com.brave.Browser.desktop:1" # from Flathub
        "dev.shuv.rex-rune.desktop:2"
        "kitty.desktop:2"
        "t3code.desktop:4"
        "com.bitwarden.desktop.desktop:5" # from Flathub
        "org.keepassxc.KeePassXC.desktop:5"
      ];

      "org/gnome/desktop/peripherals/touchpad".accel-profile = "adaptive";

      # Shortcuts ---------------------------------------------------------------
      # Pop Shell uses Super with the arrows, h, j, k, l, m, o, s, y, g, q, / and
      # Return. Everything of GNOME on these keys is off.

      "org/gnome/mutter" = {
        edge-tiling = false;
        workspaces-only-on-primary = false;
      };
      "org/gnome/mutter/keybindings" = {
        toggle-tiled-left = [ ];
        toggle-tiled-right = [ ];
      };
      "org/gnome/mutter/wayland/keybindings".restore-shortcuts = [ ]; # <Super>Escape

      "org/gnome/desktop/wm/keybindings" = {
        close = [ "<Alt>F4" ];
        maximize = [ ];
        minimize = [ ];
        move-to-monitor-down = [ ];
        move-to-monitor-left = [ ];
        move-to-monitor-right = [ ];
        move-to-monitor-up = [ ];
        move-to-workspace-down = [ ];
        move-to-workspace-left = [ ];
        move-to-workspace-right = [ ];
        move-to-workspace-up = [ ];
        switch-to-workspace-down = [ ];
        switch-to-workspace-left = [ ];
        switch-to-workspace-right = [ ];
        switch-to-workspace-up = [ ];
        toggle-maximized = [ ];
        unmaximize = [ ];
      }
      # <Super>1 to <Super>9, and <Super>0 for workspace 10
      // perWorkspace "switch-to-workspace" (n: [
        "<Super>${toString (lib.mod n 10)}"
        "<Super>${lib.elemAt frenchDigits (n - 1)}"
      ]);

      "org/gnome/shell/keybindings" = {
        toggle-message-tray = [ "<Super>v" ];
        toggle-overview = [ ];
        toggle-quick-settings = [ ]; # <Super>s
      }
      // lib.removeAttrs (perWorkspace "switch-to-application" (_: [ ])) [ "switch-to-application-10" ]
      // lib.removeAttrs (perWorkspace "open-new-window-application" (_: [ ])) [
        "open-new-window-application-10"
      ];

      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
        email = [ "<Super>e" ];
        home = [ "<Super>f" ];
        next = [ "<Control><Alt><Super>space" ];
        play = [ "<Alt><Super>space" ];
        previous = [ "<Shift><Alt><Super>space" ];
        rotate-video-lock-static = [ ]; # <Super>o
        screensaver = [ "<Super>Escape" ];
        # The numeric keypad, so its - and + do not type any more.
        volume-down = [ "KP_Subtract" ];
        volume-up = [ "KP_Add" ];
        www = [ "<Super>b" ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        binding = "<Super>t";
        command = "x-terminal-emulator";
        name = "Terminal";
      };
    };
  };
}

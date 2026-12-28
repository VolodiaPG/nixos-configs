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
in
{
  options.my.gnome = {
    enable = lib.mkEnableOption "the GNOME extensions and settings";
    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      description = ''
        The extensions to install and enable, from `pkgs.gnomeExtensions`. The
        ones that Ubuntu enables by itself (dock, app indicators) are not in
        this list and stay enabled.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    my.gnome.extensions = [
      pkgs.gnomeExtensions.just-perfection
      pkgs.gnomeExtensions.pop-shell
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
        # Ubuntu's own tiling, which Pop Shell replaces.
        disabled-extensions = [ "tiling-assistant@ubuntu.com" ];
      };

      "org/gnome/shell/extensions/just-perfection" = {
        top-panel-position = 1; # bottom
        support-notifier-type = 0;
      };

      "org/gnome/shell/extensions/pop-shell" = {
        active-hint = true;
        active-hint-border-radius = mkUint32 15;
        mouse-cursor-follows-active-window = true;
      };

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
      // perWorkspace "switch-to-workspace" (n: [ "<Super>${toString (lib.mod n 10)}" ]);

      "org/gnome/shell/keybindings" = {
        toggle-message-tray = [ "<Super>v" ];
        toggle-overview = [ ];
        toggle-quick-settings = [ ]; # <Super>s
      }
      // lib.removeAttrs (perWorkspace "switch-to-application" (_: [ ])) [ "switch-to-application-10" ];
      # Ubuntu's dock also has <Super>1 to <Super>9.
      "org/gnome/shell/extensions/dash-to-dock".hot-keys = false;

      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
        email = [ "<Super>e" ];
        home = [ "<Super>f" ];
        rotate-video-lock-static = [ ]; # <Super>o
        screensaver = [ "<Super>Escape" ];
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

# Configuration of graphical programs. The programs themselves come from the
# operating system: on Ubuntu, a graphical program from Nix does not find the
# graphics driver. The browser is the exception, see browser.nix.
{
  config,
  lib,
  pkgs,
  link,
  ...
}:
let
  kittyTheme = name: "${pkgs.kitty-themes}/share/kitty-themes/themes/${name}.conf";
in
{
  options.my.apps.enable = lib.mkEnableOption "the configuration of kitty, Rex, Zed and kanata, and the font defaults";

  config = lib.mkIf config.my.apps.enable {
    xdg.configFile = {
      "fontconfig/fonts.conf".source = link "config/fontconfig/fonts.conf";
      "kitty/kitty.conf".source = link "config/kitty/kitty.conf";
      # kitty selects one of these when the system changes between light and dark.
      # GNOME reports "no preference" when its dark style is off.
      "kitty/dark-theme.auto.conf".source = kittyTheme "Catppuccin-Mocha";
      "kitty/light-theme.auto.conf".source = kittyTheme "Catppuccin-Latte";
      "kitty/no-preference-theme.auto.conf".source = kittyTheme "Catppuccin-Latte";
      "rex/init.lua".source = link "config/rex/init.lua";
      "zed/keymap.json".source = link "config/zed/keymap.json";
      "zed/settings.json".source = link "config/zed/settings.json";
    }
    # On macOS, Karabiner does this.
    // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      "kanata/kanata.lisp".source = link "config/kanata/kanata.lisp";
    };
  };
}

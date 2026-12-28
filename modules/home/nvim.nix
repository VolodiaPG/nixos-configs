{
  config,
  lib,
  link,
  ...
}:
{
  options.my.nvim.enable = lib.mkEnableOption "Neovim";

  config = lib.mkIf config.my.nvim.enable {
    wrappers.nvim = {
      enable = true;
      portable = false;
    };
    xdg.configFile."nvim".source = link "config/nvim";
  };
}

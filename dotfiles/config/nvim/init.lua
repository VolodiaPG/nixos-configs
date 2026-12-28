-- Neovim for Python, Go, Kubernetes, shell scripts, Markdown and general DevOps.
--
-- wrappers/nvim.nix installs the plugins, the language servers and the
-- formatters. This directory only configures them: nothing downloads at run
-- time. To add a plugin, add it to wrappers/nvim.nix and give it a spec in
-- lua/plugins/. The name of a spec is the plugin's `pname` in nixpkgs.
vim.loader.enable()

require 'config.options'
require 'config.keymaps'
require 'config.autocmds'

-- A Neovim that is not the wrapped one has no plugins, so stop here.
if vim.g.nix_info_plugin_name == nil then
  return
end

-- lze loads each plugin when its key, command or event first happens.
require('lze').load {
  { import = 'plugins.ui' },
  { import = 'plugins.treesitter' },
  { import = 'plugins.lsp' },
  { import = 'plugins.completion' },
  { import = 'plugins.format' },
  { import = 'plugins.telescope' },
  { import = 'plugins.git' },
  { import = 'plugins.editor' },
}

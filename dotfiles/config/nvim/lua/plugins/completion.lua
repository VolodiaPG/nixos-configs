return {
  {
    'blink.cmp',
    event = { 'InsertEnter', 'CmdlineEnter' },
    after = function(_)
      require('blink.cmp').setup {
        -- <C-y> accepts, <C-n> and <C-p> select, <C-space> opens the menu
        keymap = { preset = 'default' },
        cmdline = { completion = { menu = { auto_show = true } } },
        fuzzy = { sorts = { 'exact', 'score', 'sort_text' } },
        signature = { enabled = true, window = { show_documentation = true } },
        completion = {
          menu = { draw = { treesitter = { 'lsp' } } },
          documentation = { auto_show = true },
        },
        sources = {
          default = { 'lsp', 'path', 'snippets', 'buffer' },
          providers = {
            path = { score_offset = 50 },
            lsp = { score_offset = 40 },
            snippets = { score_offset = 40 },
          },
        },
      }
      vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
    end,
  },
}

return {
  {
    'conform.nvim',
    event = { 'BufWritePre' },
    on_require = { 'conform' }, -- formatexpr in config/options.lua
    after = function(_)
      require('conform').setup {
        default_format_opts = { lsp_format = 'fallback' },
        formatters_by_ft = {
          python = { 'ruff_organize_imports', 'ruff_format' },
          go = { lsp_format = 'prefer' }, -- gopls
          sh = { 'shfmt' },
          bash = { 'shfmt' },
          json = { 'prettierd' },
          jsonc = { 'prettierd' },
          markdown = { 'prettierd' },
          yaml = { 'prettierd' },
          nix = { 'nixfmt' },
          lua = { 'stylua' },
          ['*'] = { 'trim_whitespace' },
        },
        format_after_save = function(bufnr)
          if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
          end
          return { timeout_ms = 3000 }
        end,
        formatters = {
          shfmt = { prepend_args = { '-i', '2', '-ci' } },
        },
      }

      vim.api.nvim_create_user_command('FormatDisable', function(args)
        if args.bang then
          vim.g.disable_autoformat = true
        else
          vim.b.disable_autoformat = true
        end
      end, { desc = 'Disable autoformatting (! for every buffer)', bang = true })

      vim.api.nvim_create_user_command('FormatEnable', function()
        vim.b.disable_autoformat = false
        vim.g.disable_autoformat = false
      end, { desc = 'Enable autoformatting' })
    end,
  },
}

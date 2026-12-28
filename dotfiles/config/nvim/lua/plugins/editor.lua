-- Editing and moving around. Comments (gc) are built into Neovim.

return {
  {
    'harpoon2',
    event = 'DeferredUIEnter',
    after = function(_)
      local harpoon = require 'harpoon'
      harpoon:setup {}
      require('telescope').load_extension 'harpoon'

      vim.keymap.set('n', '<leader>hs', function()
        harpoon:list():add()
      end, { desc = 'Harpoon add file' })

      vim.keymap.set('n', '<leader>hd', function()
        harpoon.ui:toggle_quick_menu(harpoon:list())
      end, { desc = 'Harpoon quick menu' })

      vim.keymap.set('n', '&', function()
        harpoon:list():select(1)
      end, { desc = 'Harpoon file 1' })

      vim.keymap.set('n', 'é', function()
        harpoon:list():select(2)
      end, { desc = 'Harpoon file 2' })

      vim.keymap.set('n', '"', function()
        harpoon:list():select(3)
      end, { desc = 'Harpoon file 3' })

      vim.keymap.set('n', "'", function()
        harpoon:list():select(4)
      end, { desc = 'Harpoon file 4' })

      vim.keymap.set('n', '(', function()
        harpoon:list():select(5)
      end, { desc = 'Harpoon file 5' })

      vim.keymap.set('n', '§', function()
        harpoon:list():select(6)
      end, { desc = 'Harpoon file 6' })

      vim.keymap.set('n', 'è', function()
        harpoon:list():select(7)
      end, { desc = 'Harpoon file 7' })

      vim.keymap.set('n', '!', function()
        harpoon:list():select(8)
      end, { desc = 'Harpoon file 8' })

      vim.keymap.set('n', 'ç', function()
        harpoon:list():select(9)
      end, { desc = 'Harpoon file 9' })

      vim.keymap.set('n', '<leader>hp', function()
        harpoon:list():prev()
      end, { desc = 'Harpoon prev file' })

      vim.keymap.set('n', '<leader>hn', function()
        harpoon:list():next()
      end, { desc = 'Harpoon next file' })
    end,
  },

  {
    'vim-tmux-navigator',
    event = 'DeferredUIEnter',
  },

  {
    'nvim-surround',
    event = 'DeferredUIEnter',
    after = function(_)
      require('nvim-surround').setup()
    end,
  },

  {
    'vim-sleuth',
    event = 'DeferredUIEnter',
  },

  {
    'trouble.nvim',
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer Diagnostics (Trouble)' },
      { '<leader>xs', '<cmd>Trouble symbols toggle focus=false<cr>', desc = 'Symbols (Trouble)' },
      {
        '<leader>xl',
        '<cmd>Trouble lsp toggle focus=false win.position=right<cr>',
        desc = 'LSP Definitions / references / ... (Trouble)',
      },
    },
    event = 'DeferredUIEnter',
    after = function(_)
      require('trouble').setup {}
    end,
  },

  {
    'treesj',
    cmd = { 'TSJToggle' },
    keys = { { '<leader>Tt', ':TSJToggle<CR>', mode = { 'n' }, desc = 'treesj split/join' } },
    after = function(_)
      require('treesj').setup {}
    end,
  },
}

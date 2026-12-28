-- Theme, status line and key hints

return {
  {
    'catppuccin-nvim',
    priority = 1000,
    after = function(_)
      require('catppuccin').setup {
        flavour = 'mocha',
        background = {
          light = 'latte',
          dark = 'mocha',
        },
        transparent_background = true,
        term_colors = true,
        dim_inactive = {
          enabled = false,
          shade = 'dark',
          percentage = 0.15,
        },
        integrations = {
          blink_cmp = true,
          gitsigns = true,
          telescope = true,
          mini = false,
          harpoon = true,
          which_key = true,
          indent_blankline = {
            enabled = true,
            colored_indent_levels = false,
          },
          native_lsp = {
            enabled = true,
          },
          treesitter = true,
          treesitter_context = true,
        },
      }
      vim.cmd.colorscheme 'catppuccin'

      local C = require('catppuccin.palettes').get_palette()
      local mode_colors = {
        ['n'] = { 'NORMAL', C.blue },
        ['no'] = { 'N-PENDING', C.blue },
        ['i'] = { 'INSERT', C.green },
        ['ic'] = { 'INSERT', C.green },
        ['t'] = { 'TERMINAL', C.green },
        ['v'] = { 'VISUAL', C.mauve },
        ['V'] = { 'V-LINE', C.mauve },
        ['\22'] = { 'V-BLOCK', C.flamingo },
        ['R'] = { 'REPLACE', C.maroon },
        ['Rv'] = { 'V-REPLACE', C.maroon },
        ['s'] = { 'SELECT', C.maroon },
        ['S'] = { 'S-LINE', C.maroon },
        ['\19'] = { 'S-BLOCK', C.maroon },
        ['c'] = { 'COMMAND', C.peach },
        ['cv'] = { 'COMMAND', C.peach },
        ['ce'] = { 'COMMAND', C.peach },
        ['r'] = { 'PROMPT', C.teal },
        ['rm'] = { 'MORE', C.teal },
        ['r?'] = { 'CONFIRM', C.mauve },
        ['!'] = { 'SHELL', C.green },
      }

      local function dim_color(hex_color, dim_factor)
        hex_color = hex_color:gsub('^#', '')
        local r = tonumber(hex_color:sub(1, 2), 16)
        local g = tonumber(hex_color:sub(3, 4), 16)
        local b = tonumber(hex_color:sub(5, 6), 16)
        r = math.floor(r * dim_factor)
        g = math.floor(g * dim_factor)
        b = math.floor(b * dim_factor)
        return string.format('#%02x%02x%02x', r, g, b)
      end

      local function set_line_nr_color()
        local mode = vim.api.nvim_get_mode().mode
        local mode_info = mode_colors[mode]
        local mode_color = mode_info and mode_info[2] or C.text
        local dimmed = dim_color(mode_color, 0.65)
        vim.api.nvim_set_hl(0, 'CursorLineNr', { fg = mode_color, bold = true })
        vim.api.nvim_set_hl(0, 'LineNr', { fg = dimmed })
      end

      vim.api.nvim_create_augroup('ModeChangeLineNr', { clear = true })
      vim.api.nvim_create_autocmd('ModeChanged', {
        group = 'ModeChangeLineNr',
        callback = set_line_nr_color,
      })
      set_line_nr_color()
    end,
  },

  {
    'staline.nvim',
    load = function(_)
      vim.cmd.packadd 'nvim-web-devicons'
      vim.cmd.packadd 'staline.nvim'
    end,
    after = function(_)
      require('staline').setup {
        sections = {
          left = {
            '▊',
            ' ',
            { 'Evil', 'mode' },
            ' ',
            'file_name',
            ' ',
            'branch',
          },
          mid = { 'lsp' },
          right = {
            'lsp_name',
            ' ',
            'file_size',
            ' ',
            'line_column',
          },
        },
        mode_colors = {
          n = '#38b1f0',
          i = '#9ece6a',
          c = '#e27d60',
          v = '#c678dd',
          V = '#c678dd',
        },
        defaults = {
          true_colors = true,
          line_column = ' [%l/%L] :%c ',
          branch_symbol = ' ',
          mod_symbol = '  ',
        },
        special_table = {
          TelescopePrompt = { 'Telescope', ' ' },
        },
        lsp_symbols = {
          Error = ' ',
          Info = ' ',
          Warn = ' ',
          Hint = ' ',
        },
      }
    end,
  },

  {
    'which-key.nvim',
    event = 'DeferredUIEnter',
    after = function(_)
      require('which-key').setup {
        plugins = {
          marks = true,
          registers = true,
          spelling = {
            enabled = true,
            suggestions = 20,
          },
          presets = {
            operators = true,
            motions = true,
            text_objects = true,
            windows = true,
            nav = true,
            z = true,
            g = true,
          },
        },
        icons = {
          breadcrumb = '»',
          separator = '➜',
          group = '+',
        },
        show_help = true,
        disable = {
          buftypes = {},
          filetypes = { 'TelescopePrompt' },
        },
      }

      require('which-key').add {
        { '<leader>c', group = '[c]ode' },
        { '<leader>s', group = '[s]earch' },
        { '<leader>s_', hidden = true },
        { '<leader>w', group = '[w]orkspace' },
        { '<leader>w_', hidden = true },
        { '<leader>x', group = 'trouble' },
        { '<leader>x_', hidden = true },
        { '<leader>c_', hidden = true },
        { '<leader>d', group = '[d]ocument' },
        { '<leader>d_', hidden = true },
        { '<leader>g', group = '[g]it' },
        { '<leader>g_', hidden = true },
        { '<leader>h', group = '[h]arpoon' },
        { '<leader>h_', hidden = true },
      }
    end,
  },

  {
    'indent-blankline.nvim',
    event = 'DeferredUIEnter',
    after = function(_)
      require('ibl').setup()
    end,
  },
}

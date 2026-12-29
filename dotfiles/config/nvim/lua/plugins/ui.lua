-- Theme, status line and key hints

return {
  {
    'catppuccin-nvim',
    priority = 1000,
    after = function(_)
      require('catppuccin').setup {
        -- Neovim sets 'background' from the terminal, and again when it changes.
        flavour = 'auto',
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

      -- Names of colors in the palette
      local mode_colors = {
        ['n'] = { 'NORMAL', 'blue' },
        ['no'] = { 'N-PENDING', 'blue' },
        ['i'] = { 'INSERT', 'green' },
        ['ic'] = { 'INSERT', 'green' },
        ['t'] = { 'TERMINAL', 'green' },
        ['v'] = { 'VISUAL', 'mauve' },
        ['V'] = { 'V-LINE', 'mauve' },
        ['\22'] = { 'V-BLOCK', 'flamingo' },
        ['R'] = { 'REPLACE', 'maroon' },
        ['Rv'] = { 'V-REPLACE', 'maroon' },
        ['s'] = { 'SELECT', 'maroon' },
        ['S'] = { 'S-LINE', 'maroon' },
        ['\19'] = { 'S-BLOCK', 'maroon' },
        ['c'] = { 'COMMAND', 'peach' },
        ['cv'] = { 'COMMAND', 'peach' },
        ['ce'] = { 'COMMAND', 'peach' },
        ['r'] = { 'PROMPT', 'teal' },
        ['rm'] = { 'MORE', 'teal' },
        ['r?'] = { 'CONFIRM', 'mauve' },
        ['!'] = { 'SHELL', 'green' },
      }

      -- Mix a color with the background color.
      local function dim_color(hex_color, background, factor)
        local function channel(i)
          local color = tonumber(hex_color:sub(i, i + 1), 16)
          local base = tonumber(background:sub(i, i + 1), 16)
          return math.floor(color * factor + base * (1 - factor))
        end
        return string.format('#%02x%02x%02x', channel(2), channel(4), channel(6))
      end

      local function set_line_nr_color()
        local C = require('catppuccin.palettes').get_palette()
        local mode_info = mode_colors[vim.api.nvim_get_mode().mode]
        local mode_color = C[mode_info and mode_info[2] or 'text']
        vim.api.nvim_set_hl(0, 'CursorLineNr', { fg = mode_color, bold = true })
        vim.api.nvim_set_hl(0, 'LineNr', { fg = dim_color(mode_color, C.base, 0.65) })
      end

      vim.api.nvim_create_augroup('ModeChangeLineNr', { clear = true })
      vim.api.nvim_create_autocmd({ 'ModeChanged', 'ColorScheme' }, {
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
      local function set_mode_colors()
        local light = vim.o.background == 'light'
        local visual = light and '#8839ef' or '#c678dd'
        local colors = require('staline.config').mode_colors
        colors.n = light and '#1e66f5' or '#38b1f0'
        colors.i = light and '#40a02b' or '#9ece6a'
        colors.c = light and '#fe640b' or '#e27d60'
        colors.v = visual
        colors.V = visual
      end
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('StalineModeColors', { clear = true }),
        callback = set_mode_colors,
      })
      set_mode_colors()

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

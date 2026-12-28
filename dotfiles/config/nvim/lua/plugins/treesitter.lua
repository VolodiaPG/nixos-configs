-- wrappers/nvim.nix selects the grammars.

local function textobjects()
  require('nvim-treesitter-textobjects').setup {
    select = { lookahead = true },
    move = { set_jumps = true },
  }
  local map = vim.keymap.set
  local select = require 'nvim-treesitter-textobjects.select'
  local move = require 'nvim-treesitter-textobjects.move'
  local swap = require 'nvim-treesitter-textobjects.swap'

  for key, query in pairs {
    ['aa'] = '@parameter.outer',
    ['ia'] = '@parameter.inner',
    ['af'] = '@function.outer',
    ['if'] = '@function.inner',
    ['ac'] = '@class.outer',
    ['ic'] = '@class.inner',
  } do
    map({ 'x', 'o' }, key, function()
      select.select_textobject(query, 'textobjects')
    end, { desc = 'Select ' .. query })
  end

  for key, target in pairs {
    [']m'] = { 'goto_next_start', '@function.outer' },
    [']]'] = { 'goto_next_start', '@class.outer' },
    [']M'] = { 'goto_next_end', '@function.outer' },
    [']['] = { 'goto_next_end', '@class.outer' },
    ['[m'] = { 'goto_previous_start', '@function.outer' },
    ['[['] = { 'goto_previous_start', '@class.outer' },
    ['[M'] = { 'goto_previous_end', '@function.outer' },
    ['[]'] = { 'goto_previous_end', '@class.outer' },
  } do
    map({ 'n', 'x', 'o' }, key, function()
      move[target[1]](target[2], 'textobjects')
    end, { desc = target[1] .. ' ' .. target[2] })
  end

  -- Grow and shrink the selection by syntax node, with Neovim's own an and in
  map('n', '<M-t>', 'van', { remap = true, desc = 'Select node' })
  map('x', '<M-t>', 'an', { remap = true, desc = 'Select parent node' })
  map('x', '<M-r>', 'in', { remap = true, desc = 'Select child node' })

  map('n', '<leader>a', function()
    swap.swap_next '@parameter.inner'
  end, { desc = 'Swap with next parameter' })
  map('n', '<leader>A', function()
    swap.swap_previous '@parameter.inner'
  end, { desc = 'Swap with previous parameter' })
end

return {
  {
    'nvim-treesitter',
    event = { 'BufReadPre', 'BufNewFile' },
    dep_of = { 'treesj' },
    load = function(name)
      vim.cmd.packadd(name)
      vim.cmd.packadd 'nvim-treesitter-context'
      vim.cmd.packadd 'nvim-treesitter-textobjects'
    end,
    after = function(_)
      textobjects()
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local language = vim.treesitter.language.get_lang(args.match)
          if language and vim.treesitter.language.add(language) then
            vim.treesitter.start(args.buf, language)
          end
        end,
      })
    end,
  },
}

-- Neovim autocommands configuration

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- General settings
local general = augroup('General', { clear = true })

-- Highlight on yank
autocmd('TextYankPost', {
  group = general,
  callback = function()
    vim.hl.on_yank { higroup = 'IncSearch', timeout = 200 }
  end,
  desc = 'Highlight on yank',
})

-- Resize splits if window got resized
autocmd({ 'VimResized' }, {
  group = general,
  callback = function()
    vim.cmd 'tabdo wincmd ='
  end,
  desc = 'Resize splits on window resize',
})

-- Go to last location when opening a buffer
autocmd('BufReadPost', {
  group = general,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
  desc = 'Go to last location when opening a buffer',
})

-- Close some filetypes with <q>
autocmd('FileType', {
  group = general,
  pattern = {
    'qf',
    'help',
    'man',
    'checkhealth',
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = event.buf, silent = true })
  end,
  desc = 'Close some filetypes with <q>',
})

-- Auto create dir when saving a file
autocmd('BufWritePre', {
  group = general,
  callback = function(event)
    if event.match:match '^%w%w+://' then
      return
    end
    local file = vim.loop.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
  end,
  desc = "Create directory if it doesn't exist when saving a file",
})

-- Filetype-specific settings
local filetype_settings = augroup('FiletypeSettings', { clear = true })

-- Set indentation for specific filetypes
autocmd('FileType', {
  group = filetype_settings,
  pattern = { 'lua', 'json', 'yaml', 'helm', 'nix', 'sh', 'bash', 'zsh', 'terraform' },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
  end,
  desc = 'Set indentation to 2 spaces for specific filetypes',
})

-- Helm templates are YAML files in the templates/ directory of a chart
local function helm(path)
  if vim.fs.root(path, 'Chart.yaml') then
    return 'helm'
  end
end
vim.filetype.add {
  pattern = {
    ['.*/templates/.*%.ya?ml'] = { helm, { priority = 10 } },
    ['.*/templates/.*%.tpl'] = { helm, { priority = 10 } },
    ['.*/templates/NOTES%.txt'] = { helm, { priority = 10 } },
    ['.*/helmfile.*%.ya?ml'] = 'helm',
  },
}

-- Autowrap for textual files
autocmd('FileType', {
  group = filetype_settings,
  pattern = { 'text', 'markdown' },
  callback = function()
    -- Set line width to 80 characters
    vim.opt_local.textwidth = 80
    -- Enable auto-wrapping for running text ('r') and new lines on 'o'/'O' ('o'),
    -- c for comments ('c'), t to enable text wrapp on textwidth
    vim.opt_local.formatoptions = 'rot'
    vim.opt_local.linebreak = true
  end,
  desc = 'Autowrap for textual files',
})

-- Terminal settings
local terminal = augroup('Terminal', { clear = true })

-- Enter insert mode when opening a terminal
autocmd('TermOpen', {
  group = terminal,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.cmd 'startinsert'
  end,
  desc = 'Enter insert mode when opening a terminal',
})

-- Close terminal buffer on process exit
autocmd('BufLeave', {
  group = terminal,
  pattern = 'term://*',
  callback = function()
    vim.cmd 'stopinsert'
  end,
  desc = 'Exit insert mode when leaving a terminal buffer',
})

vim.api.nvim_create_user_command('FormatParagraph80', function()
  local save_cursor = vim.fn.getpos '.'

  vim.cmd 'normal! {'
  if vim.fn.getline('.'):match '^%s*$' then
    vim.cmd 'normal! j'
  end

  local start_line = vim.fn.line '.'

  vim.cmd 'normal! }'
  if vim.fn.getline('.'):match '^%s*$' then
    vim.cmd 'normal! k'
  end

  local end_line = vim.fn.line '.'

  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  local text = table.concat(lines, '\n')

  local wrapped_text = vim.fn.system('fmt -w 80', text)
  wrapped_text = wrapped_text:gsub('\n$', '')

  local wrapped_lines = {}
  for line in string.gmatch(wrapped_text, '[^\n]+') do
    table.insert(wrapped_lines, line)
  end

  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, wrapped_lines)
  vim.fn.setpos('.', save_cursor)
end, {
  desc = 'Formats the current paragraph to 80 characters',
})

vim.keymap.set('n', '<leader>f80', ':FormatParagraph80<CR>', { desc = 'Format current paragraph to 80 chars' })

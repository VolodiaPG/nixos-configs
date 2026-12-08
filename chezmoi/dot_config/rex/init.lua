-- Rex configuration, deployed by chezmoi to ~/.config/rex/init.lua on macOS
-- and Linux.
--
-- The Rex server on each machine reads its own copy of this file. Rex for Mac
-- uses the copy on the Mac, also for sessions on a remote host. The copy on a
-- Linux host applies to clients without their own server, such as Rex for iOS.
--
-- Rex replaced tmux and tty7 as the terminal. The shortcuts below copy the ones
-- in chezmoi/dot_config/tmux/tmux.conf and
-- chezmoi/dot_config/private_tty7/config.json, so the same keys keep working.
--
-- Rex does not watch this file. After you edit it, run `chezmoi apply`, then
-- `rex config reload` on the same machine. To find mistakes, run
-- `rex config check` and `rex keymap`.
--
-- Keyboard layout: Rex spells keys as they read on a US keyboard, but the Mac
-- and msi both type with a French AZERTY layout. Letters and `,` follow the
-- layout, so `c` is the key that types c. Keys that sit in another place on
-- AZERTY use the physical key code in brackets instead, such as [Digit3]
-- for `"`.

-- luacheck: read globals rex

-- Prefix ----------------------------------------------------------------------

-- ctrl+a starts every sequence below, so it no longer reaches the terminal
-- alone. Press it twice to send one ctrl+a, as tmux send-prefix does.
rex.bind('ctrl+a>ctrl+a', 'pane.send_key', { key = 'ctrl+a' })

-- Tabs (tmux windows) ---------------------------------------------------------

rex.bind('ctrl+a>c', 'client.tab.new')
rex.bind('ctrl+a>n', 'client.tab.next')
rex.bind('ctrl+a>p', 'client.tab.previous')
rex.bind('ctrl+a>,', 'client.tab.rename')

-- AZERTY types the digits with shift held.
for i = 1, 9 do
  rex.bind(('ctrl+a>shift+[Digit%d]'):format(i), 'client.tab.goto', { index = i })
end

-- Panes -----------------------------------------------------------------------

-- On AZERTY, `"` is the 3 key without shift, and `%` is shift and the ù key.
rex.bind('ctrl+a>[Digit3]', 'pane.split', { direction = 'down' })
rex.bind('ctrl+a>shift+[Quote]', 'pane.split', { direction = 'right' })
rex.bind('ctrl+a>z', 'pane.zoom')
rex.bind('ctrl+a>v', 'pane.copy_mode.enter')

rex.bind('ctrl+a>h', 'pane.focus', { direction = 'left' })
rex.bind('ctrl+a>j', 'pane.focus', { direction = 'down' })
rex.bind('ctrl+a>k', 'pane.focus', { direction = 'up' })
rex.bind('ctrl+a>l', 'pane.focus', { direction = 'right' })

rex.bind('ctrl+a>shift+h', 'pane.resize', { direction = 'left' })
rex.bind('ctrl+a>shift+j', 'pane.resize', { direction = 'down' })
rex.bind('ctrl+a>shift+k', 'pane.resize', { direction = 'up' })
rex.bind('ctrl+a>shift+l', 'pane.resize', { direction = 'right' })

-- Sessions and search ---------------------------------------------------------

rex.bind('ctrl+a>w', 'session.switch')
-- On AZERTY, `/` is shift and the : key.
rex.bind('ctrl+a>shift+[Period]', 'client.find.open')

-- ctrl+h/j/k/l without the prefix (vim-tmux-navigator) -------------------------

-- These keys move to the next pane, as in tmux.conf. When Neovim, vim or fzf
-- runs in the pane, the key goes to that program instead, so its own
-- ctrl+h/j/k/l moves keep working. The Neovim plugin cannot call Rex, so to
-- leave a Neovim pane, use ctrl+a and then h, j, k or l.

local terminal = 'com.superlogical.terminal'

-- The same programs as is_vim in tmux.conf: vi, vim, nvim, lvim, view and fzf,
-- with an optional `g` or `.` before the name and `diff` or `-wrapped` after it.
local function is_vim(process)
  if process == nil then
    return false
  end
  for _, word in ipairs { process.argv0 or '', process.name or '' } do
    local name = word:match '([^/]+)$' or ''
    name = name:gsub('^g', ''):gsub('^%.', ''):gsub('%-wrapped$', ''):gsub('diff$', '')
    if name == 'view' or name == 'fzf' or name:match '^l?n?vim?x?$' then
      return true
    end
  end
  return false
end

local function navigate(direction)
  return function(ctx)
    local info = rex.block.call(terminal, 'process', { block_id = ctx.block_id })
    if info ~= nil and is_vim(info.foreground) then
      -- Not handled here, so Rex sends the key to the program.
      return false
    end
    rex.client.perform { action = 'pane.focus', args = { direction = direction } }
    return true
  end
end

rex.bind('ctrl+h', navigate 'left')
rex.bind('ctrl+j', navigate 'down')
rex.bind('ctrl+k', navigate 'up')
rex.bind('ctrl+l', navigate 'right')

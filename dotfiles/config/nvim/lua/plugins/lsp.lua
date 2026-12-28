-- Language servers. nvim-lspconfig has the command, file types and root markers
-- of each one, so only settings that differ from its defaults are here.

local servers = {
  -- Python: ty for types and navigation, ruff for lint
  ty = {},
  ruff = {},
  bashls = {},
  -- Kubernetes and other YAML. The server finds the schema of a custom resource
  -- in the CRD catalog, and the schema of files such as GitHub workflows in the
  -- schema store.
  yamlls = {
    settings = {
      redhat = { telemetry = { enabled = false } },
      yaml = {
        keyOrdering = false,
        schemaStore = { enable = true },
        schemas = {
          kubernetes = {
            '**/kubernetes/**/*.yaml',
            '**/k8s/**/*.yaml',
            '**/manifests/**/*.yaml',
          },
        },
      },
    },
  },
  helm_ls = {
    settings = { ['helm-ls'] = { yamlls = { path = 'yaml-language-server' } } },
  },
  dockerls = {},
  terraformls = {},
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
      },
    },
  },
}

-- These two need a large program that the portable Neovim does not have (see
-- wrappers/nvim.nix). gopls stops with an error if `go` is missing.
if vim.fn.executable 'go' == 1 then
  servers.gopls = {}
end
if vim.fn.executable 'nixd' == 1 then
  servers.nixd = {
    settings = {
      nixd = {
        nixpkgs = { expr = 'import <nixpkgs> {}' },
        formatting = { command = { 'nixfmt' } },
        diagnostic = { suppress = { 'sema-escaping-with' } },
      },
    },
  }
end

local function on_attach(args)
  local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
  local telescope = function(picker)
    return function()
      require('telescope.builtin')[picker]()
    end
  end
  local map = function(keys, func, desc)
    -- nowait: Neovim's own gr* mappings otherwise delay gr
    vim.keymap.set('n', keys, func, { buffer = args.buf, desc = 'LSP: ' .. desc, nowait = true })
  end

  map('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
  map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  map('gr', telescope 'lsp_references', '[G]oto [R]eferences')
  map('gI', telescope 'lsp_implementations', '[G]oto [I]mplementation')
  map('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
  map('<leader>ds', telescope 'lsp_document_symbols', '[D]ocument [S]ymbols')
  map('<leader>ws', telescope 'lsp_dynamic_workspace_symbols', '[W]orkspace [S]ymbols')
  map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
  map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  map('<C-k>', vim.lsp.buf.signature_help, 'Signature Documentation')

  -- ty has the better hover
  if client.name == 'ruff' then
    client.server_capabilities.hoverProvider = false
  end
  if client:supports_method 'textDocument/inlayHint' then
    vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
  end
end

return {
  {
    'nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    after = function(_)
      -- blink.cmp tells the servers which completion features it supports
      require('lze').trigger_load 'blink.cmp'
      vim.api.nvim_create_autocmd('LspAttach', { callback = on_attach })
      for name, config in pairs(servers) do
        vim.lsp.config(name, config)
        vim.lsp.enable(name)
      end
    end,
  },
}

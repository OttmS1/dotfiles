vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float)

-- Server names match nvim-lspconfig's lsp/<name>.lua files; the settings here
-- are merged on top of those defaults (cmd, filetypes, root markers).
local servers = {
  -- C / C++ (filetypes: c, cpp, objc, objcpp, cuda; finds compile_commands.json)
  clangd = {
    cmd = {
      'clangd',
      '--background-index',
      '--clang-tidy',
      '--header-insertion=iwyu',
      '--completion-style=detailed',
    },
  },

  -- Rust
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' },
        cargo = { allFeatures = true },
      },
    },
  },

  -- Haskell (haskell-language-server-wrapper picks the HLS matching the project's GHC)
  hls = {
    filetypes = { 'haskell', 'lhaskell', 'cabal' },
    settings = {
      haskell = { formattingProvider = 'ormolu' },
    },
  },

  -- Dart / Flutter (`dart language-server`)
  dartls = {},

  -- Python: pyright does types, completion and navigation; ruff does lint and format
  pyright = {
    settings = {
      pyright = { disableOrganizeImports = true }, -- ruff handles imports
      python = {
        analysis = { typeCheckingMode = 'standard' },
      },
    },
  },
  ruff = {
    init_options = {
      settings = { lineLength = 88 },
    },
  },
}

-- Let pyright answer hover requests instead of ruff
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'ruff' then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

return {
  'neovim/nvim-lspconfig',
  lazy = false,
  config = function()
    for name, opts in pairs(servers) do
      vim.lsp.config(name, opts)
      -- Enable only servers whose binary is installed, so a missing one stays quiet
      local cmd = vim.lsp.config[name].cmd
      if type(cmd) ~= 'table' or vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
      end
    end
  end,
}

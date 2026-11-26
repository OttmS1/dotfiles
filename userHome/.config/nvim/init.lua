require('config.options')
require('config.keybinds')
require('config.lazy')

local function clear_bg()
  local groups = { 'Normal', 'NormalNC', 'NormalFloat', 'FloatBorder',
                   'SignColumn', 'LineNr', 'FoldColumn', 'EndOfBuffer',
                   'StatusLine', 'StatusLineNC' }
  for _, g in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = g, link = false })
    hl.bg = nil                      -- keep text colors, drop the background
    vim.api.nvim_set_hl(0, g, hl)
  end
end

vim.api.nvim_create_autocmd('ColorScheme', { callback = clear_bg })
clear_bg()

vim.cmd.colorscheme("themeux")
vim.api.nvim_set_hl(0, "Normal", { bg = "None" })

-- syntax highlighting
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'python', 'cpp', 'lua' },
  callback = function() vim.treesitter.start() end,
})

vim.lsp.config('dart-lsp', {
  cmd = { 'dart', 'language-server', '--client-id', 'neovim.dart-lsp', '--client-version', '1.2' },
  filetypes = { 'dart' },
});

vim.lsp.config('py-lsp', {
    cmd = { 'pylsp' },
    filetypes = { 'python' },
    settings = {
      pylsp = {
        plugins = {
          -- disable pylsp's weaker built-ins now that ruff covers them
          pyflakes    = { enabled = false },
          pycodestyle = { enabled = false },
          mccabe      = { enabled = false },

          ruff = {
            enabled = true,
            lineLength = 88,
          },

          pylsp_mypy = {
            enabled = true,
            live_mode = true,   -- lint as you type
            strict = false,     -- flip on once existing code is typed up
          },
        },
      },
    },
  })

vim.lsp.config('cpp-lsp', {
  cmd = { 'clangd'},
  filetypes = { 'cpp', 'hpp', 'h' },
});

vim.lsp.enable('dart-lsp');
vim.lsp.enable('py-lsp');
vim.lsp.enable('cpp-lsp');

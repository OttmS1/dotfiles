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
  pattern = { 'python', 'c', 'cpp', 'rust', 'haskell', 'dart', 'lua' },
  -- pcall: don't error if a parser hasn't finished installing yet
  callback = function() pcall(vim.treesitter.start) end,
})

-- LSP servers are configured in lua/plugins/lsp.lua

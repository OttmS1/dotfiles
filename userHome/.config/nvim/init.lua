require('config.options')
require('config.keybinds')
require('config.lazy')

vim.cmd.colorscheme("themeux")
vim.api.nvim_set_hl(0, "Normal", { bg = "None" })

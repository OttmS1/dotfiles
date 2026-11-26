return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local theme = require('lualine.themes.themeux')
      for _, mode in pairs(theme) do
        if mode.c then mode.c.bg = 'NONE' end
      end

      local L, R = '\u{e0b6}', '\u{e0b4}'  
      local function gap()                  -- transparent spacer at the edges
        return { function() return '  ' end, padding = 0, color = { bg = 'NONE' } }
      end

      require('lualine').setup({
        options = {
          theme = theme,
          component_separators = '',
          section_separators = { left = R, right = L },
        },
        sections = {
          lualine_a = { gap(), { 'mode', separator = { left = L, right = R } } },
          lualine_b = { 'branch', 'filename' },
          lualine_c = {},
          lualine_x = {},
          lualine_y = { 'filetype', 'progress' },
          lualine_z = { { 'location', separator = { left = L, right = R } }, gap() },
        },
      })
    end,
  },
}

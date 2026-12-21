-- nvim-treesitter `main` branch: setup() only takes install_dir; parsers are
-- installed with install() and highlighting is started per buffer in init.lua.
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    -- already-installed parsers are skipped
    require("nvim-treesitter").install({
      "lua", "python", "c", "cpp", "rust", "haskell", "dart",
    })
  end,
}

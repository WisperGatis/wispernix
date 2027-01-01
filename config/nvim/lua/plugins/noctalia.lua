return {
  -- Pas de tokyonight : son surlignage persistait après la palette Noctalia.
  { "folke/tokyonight.nvim", enabled = false },
  { "RRethy/base16-nvim", lazy = false, priority = 10001 },
  { "LazyVim/LazyVim", opts = { colorscheme = "habamax" } },
}

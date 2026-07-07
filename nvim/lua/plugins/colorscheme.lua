-- ~/.config/nvim/lua/plugins/colorscheme.lua
-- cyberdream.nvim by scottmckendry (the "wezterm guy"), set as LazyVim's default.
return {
  {
    "scottmckendry/cyberdream.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,      -- set true if you enable WezTerm opacity/acrylic
      italic_comments = true,
      hide_fillchars = false,
      borderless_pickers = false,
      terminal_colors = true,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "cyberdream",
    },
  },
}

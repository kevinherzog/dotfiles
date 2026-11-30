-- ~/.config/nvim/lua/plugins/colorscheme.lua
-- Everforest (dark, medium) to match the Ghostty terminal theme.
-- Original was scottmckendry/cyberdream.nvim — to switch back, comment this
-- block and restore the cyberdream spec (kept below), then set colorscheme.
return {
  {
    "sainnhe/everforest",
    lazy = false,
    priority = 1000,
    config = function()
      vim.g.everforest_background = "medium" -- soft | medium | hard
      vim.g.everforest_enable_italic = 1
      vim.g.everforest_ui_contrast = "low"
      vim.g.everforest_transparent_background = 1 -- match Ghostty's opacity/blur
      vim.g.everforest_diagnostic_virtual_text = "colored"
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "everforest",
    },
  },

  -- ── previous default (kept for easy switch-back) ─────────────────
  -- {
  --   "scottmckendry/cyberdream.nvim",
  --   lazy = false,
  --   priority = 1000,
  --   opts = { transparent = true, italic_comments = true, terminal_colors = true },
  -- },
}

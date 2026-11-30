-- Seamless navigation between Neovim splits and tmux panes with Ctrl-h/j/k/l.
-- The matching tmux side lives in ~/.config/tmux/tmux.conf.
return {
  "christoomey/vim-tmux-navigator",
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  keys = {
    { "<c-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Navigate pane left" },
    { "<c-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Navigate pane down" },
    { "<c-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Navigate pane up" },
    { "<c-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Navigate pane right" },
    { "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Navigate pane previous" },
  },
}

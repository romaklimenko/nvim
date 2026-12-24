return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      delay = 300,
      spec = {
        { "<leader>f", group = "Find and format" },
        { "<leader>g", group = "Git" },
        { "<leader>t", group = "Tabs and terminals" },
        { "<leader>u", group = "Display" },
        { "<leader>w", group = "Windows and splits" },
        { "<leader>z", group = "Yazi file manager" },
      },
    },
  },
}

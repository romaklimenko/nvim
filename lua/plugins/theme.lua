return {
  {
    "EdenEast/nightfox.nvim",
    priority = 1000, -- Load theme before other plugins
    config = function()
      -- Carbonfox matches the Carbonfox theme in Ghostty, so Neovim and the
      -- terminal around it share one background color.
      vim.cmd.colorscheme("carbonfox")
    end,
  },
}

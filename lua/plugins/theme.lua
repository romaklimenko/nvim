return {
  {
    "EdenEast/nightfox.nvim",
    priority = 1000, -- Load theme before other plugins
    config = function()
      require("nightfox").setup({
        palettes = {
          carbonfox = {
            -- Black background, the same as the Catthode theme in Ghostty.
            -- Everything else is stock Carbonfox.
            bg1 = "#000000",
          },
        },
      })
      vim.cmd.colorscheme("carbonfox")
    end,
  },
}

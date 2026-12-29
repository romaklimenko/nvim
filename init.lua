vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Keep Neovim 0.13's directory listing from opening behind Telescope.
vim.g.loaded_nvim_dir_plugin = 1

require("plugins").setup()
require("editor.options").setup()
require("editor.langmap").setup()
require("editor.explorer").setup()
require("editor.keymaps").setup()

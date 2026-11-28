-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/treesitter.lua
-- NVIM_TEST_PLUGINS can point to an existing lazy.nvim plugin directory.
local repo = vim.fn.getcwd()
local plugins = vim.env.NVIM_TEST_PLUGINS or (vim.fn.stdpath("data") .. "/lazy")
-- Like lazy.nvim, put the plugin before $VIMRUNTIME so its queries win.
vim.opt.rtp:prepend(plugins .. "/nvim-treesitter")
vim.opt.rtp:prepend(repo)

local spec = require("plugins.treesitter")[1]
if spec.init then
  spec.init()
end
-- -u NONE skips plugin/ files, so register the plugin's directives here.
require("nvim-treesitter")
spec.config()

-- Markdown code blocks run the master branch's set-lang-from-info-string!
-- directive. On Neovim 0.12 it failed without the shim in the plugin spec.
local buf = vim.api.nvim_create_buf(false, true)
vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "# Title", "", "```lua", "local x = 1", "```" })
local parser = vim.treesitter.get_parser(buf, "markdown")
local ok, err = pcall(function()
  parser:parse(true)
end)
assert(ok, "Markdown with a code block fails to parse: " .. tostring(err))

local languages = {}
parser:for_each_tree(function(_, tree)
  languages[tree:lang()] = true
end)
assert(languages.lua, "The lua code block is not injected: " .. vim.inspect(vim.tbl_keys(languages)))

print("PASS: Treesitter parses Markdown code blocks")
vim.cmd("qa!")

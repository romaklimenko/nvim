-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/keymaps.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local function mapping(key, mode)
  return vim.fn.maparg(key, mode or "n", false, true)
end

-- Some Neovim versions install their own mappings, including Insert Ctrl+W.
local function native_keys()
  local result = {}
  for _, mode in ipairs({ "n", "i", "x" }) do
    for _, key in ipairs({
      "<C-d>",
      "<C-f>",
      "<C-p>",
      "<C-w>",
      "<C-z>",
      "<C-y>",
      "<C-s>",
      "<C-g>",
      "<C-Tab>",
      "<C-S-Tab>",
      "<A-Up>",
      "<A-Down>",
      "<D-d>",
      "<D-f>",
      "<D-w>",
      "<D-p>",
      "<D-z>",
      "<D-s>",
      "<F3>",
      "<F4>",
      "<F6>",
      "<F7>",
      "<F8>",
      "<Tab>",
    }) do
      result[mode .. key] = mapping(key, mode)
    end
  end
  for _, key in ipairs({ "gi", "gr", "grr", "gra", "gri", "grn", "[d", "]d", "<C-i>" }) do
    result[key] = mapping(key)
  end
  result.I = mapping("I", "x")
  result.A = mapping("A", "x")
  return result
end

local before = native_keys()
require("editor.options").setup()
require("editor.keymaps").setup()
require("plugins.lsp")[1].config()
vim.api.nvim_exec_autocmds("LspAttach", { group = "UserLspConfig", buffer = 0 })
for key, value in pairs(native_keys()) do
  assert(vim.deep_equal(before[key], value), "Unexpected change to " .. key)
end
assert(mapping("gd").buffer == 1 and mapping("K").buffer == 1)
assert(vim.o.clipboard == "" and vim.o.whichwrap == "b,s" and vim.o.showtabline == 1)
assert(mapping(" y").rhs == '"+y' and mapping(" p").rhs == '"+p')
assert(mapping(" y", "x").rhs == '"+y' and mapping(" p", "x").rhs == '"+P')
assert(mapping(" tt").callback == require("editor.terminal").toggle)
assert(mapping("<C-g>", "t").rhs == [[<C-\><C-n>]])

local calls = {}
package.loaded["telescope.builtin"] = setmetatable({}, {
  __index = function(_, name)
    return function(opts)
      calls[name] = opts or {}
    end
  end,
})
for _, key in ipairs({ " ff", " fa", " fg", " fb", " gg" }) do
  mapping(key).callback()
end
assert(calls.find_files.hidden and calls.find_files.no_ignore)
assert(calls.live_grep.additional_args[1] == "--fixed-strings")
assert(calls.buffers.cwd == nil, "Buffers must include files from other projects")
for _, name in ipairs({ "find_files", "live_grep", "git_status" }) do
  assert(calls[name].cwd == vim.fn.getcwd(), name .. " should use the submodule root")
end
print("PASS: native keys, LSP, clipboard, terminal and project pickers")

local M = {}

local terminal = require("editor.terminal")

function M.project_root()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    path = vim.uv.cwd()
  end
  -- .git can be a file in submodules and worktrees.
  return vim.fs.root(path, ".git") or vim.uv.cwd()
end

local function picker(name, options)
  return function()
    require("telescope.builtin")[name](vim.tbl_extend("force", { cwd = M.project_root() }, options or {}))
  end
end

function M.setup()
  local function map(mode, keys, action, description)
    vim.keymap.set(mode, keys, action, { silent = true, desc = description })
  end
  local find_files = picker("find_files")
  local search_project = picker("live_grep", { additional_args = { "--fixed-strings" } })
  local git_changes = picker("git_status")
  local commands = picker("commands")
  local explorer = function()
    require("editor.explorer").toggle(M.project_root())
  end

  map("n", "<Esc>", "<cmd>nohlsearch<cr>", "Clear search highlights")

  -- Keep ordinary edits in Vim registers. Use the + register explicitly.
  map({ "n", "x" }, "<leader>y", '"+y', "Copy to system clipboard")
  map("n", "<leader>p", '"+p', "Paste from system clipboard")
  map("x", "<leader>p", '"+P', "Replace selection from system clipboard")

  -- Space menus use letters reachable without AltGr on Danish keyboards.
  map("n", "<leader>e", explorer, "Toggle project explorer")
  map("n", "<leader>s", "<cmd>write<cr>", "Save file")
  map("n", "<leader>q", "<cmd>confirm quit<cr>", "Quit window")
  map("n", "<leader>qa", "<cmd>confirm qall<cr>", "Quit all")
  map("n", "<leader>b", "<cmd>b#<cr>", "Switch to alternate buffer")
  map("n", "<leader>r", function()
    vim.cmd("source $MYVIMRC")
    vim.notify("Neovim config reloaded", vim.log.levels.INFO)
  end, "Reload init.lua")
  map("n", "<leader>un", function()
    vim.wo.relativenumber = not vim.wo.relativenumber
  end, "Toggle relative numbers")

  map("n", "<leader>fp", commands, "Search commands")
  map("n", "<leader>ff", find_files, "Find project files")
  -- Show dotfiles too, so gitignored files such as .env appear.
  local all_files = picker("find_files", { hidden = true, no_ignore = true })
  map("n", "<leader>fa", all_files, "Find files including hidden and gitignored")
  map("n", "<leader>fg", search_project, "Search project text")
  map("n", "<leader>fb", function()
    require("telescope.builtin").buffers()
  end, "Find open buffers")
  map("n", "<leader>fl", picker("current_buffer_fuzzy_find"), "Find lines in this file")
  map("n", "<leader>fc", function()
    vim.cmd.view(vim.fn.fnameescape(vim.fn.stdpath("config") .. "/README.md"))
  end, "Open Neovim cheat sheet")
  map("n", "<leader>fh", picker("help_tags"), "Search help")
  map("n", "<leader>fk", picker("keymaps"), "Search keyboard shortcuts")
  map("n", "<leader>fm", function()
    vim.lsp.buf.format({ async = false })
  end, "Format file")
  map("n", "<leader>gg", git_changes, "Git changed files and diffs")

  map("n", "<C-h>", "<C-w>h", "Move to left split")
  map("n", "<C-j>", "<C-w>j", "Move to split below")
  map("n", "<C-k>", "<C-w>k", "Move to split above")
  map("n", "<C-l>", "<C-w>l", "Move to right split")
  map("n", "<leader>wv", "<cmd>vsplit<cr>", "Split vertically")
  map("n", "<leader>wh", "<cmd>split<cr>", "Split horizontally")
  map("n", "<leader>wx", "<cmd>close<cr>", "Close split")
  map("n", "<leader>wo", "<cmd>only<cr>", "Close other splits")
  map("n", "<C-Up>", "<cmd>resize +2<cr>", "Increase split height")
  map("n", "<C-Down>", "<cmd>resize -2<cr>", "Decrease split height")
  map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", "Decrease split width")
  map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", "Increase split width")

  map("n", "<leader>tn", "<cmd>tabnew<cr>", "New tab")
  map("n", "<leader>tx", "<cmd>tabclose<cr>", "Close tab")
  map("n", "<leader>to", "<cmd>tabonly<cr>", "Close other tabs")
  map("n", "<leader>tt", terminal.toggle, "Toggle terminal")
  map("n", "<leader>tv", terminal.open_vertical, "Open terminal vertically")
  map("n", "<leader>ts", terminal.open_horizontal, "Open terminal horizontally")
  map("t", "<C-g>", [[<C-\><C-n>]], "Leave terminal mode")
  map("t", "<C-Space>", [[<C-\><C-n>]], "Leave terminal mode (alternative)")
end

return M

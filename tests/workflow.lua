-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/workflow.lua
-- NVIM_TEST_PLUGINS can point to an existing lazy.nvim plugin directory.
local repo = vim.fn.getcwd()
local plugins = vim.env.NVIM_TEST_PLUGINS or (vim.fn.stdpath("data") .. "/lazy")
local scratch = vim.fn.tempname()
for _, kind in ipairs({ "CONFIG", "DATA", "STATE", "CACHE" }) do
  local path = scratch .. "/" .. kind:lower()
  vim.fn.mkdir(path, "p")
  vim.env["XDG_" .. kind .. "_HOME"] = path
end
local config = vim.fn.stdpath("config")
vim.fn.mkdir(config, "p")
assert(vim.uv.fs_copyfile(repo .. "/README.md", config .. "/README.md"))
-- Send real input to a child process with an isolated clipboard.
local child = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-u", "NONE", "-i", "NONE" }, { rpc = true })
assert(child > 0, "Could not start test Neovim")

local function lua(code, args)
  return vim.rpcrequest(child, "nvim_exec_lua", code, args or {})
end

local function equal(expected, actual, label)
  assert(
    vim.deep_equal(expected, actual),
    label .. ": expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual)
  )
end

local function keys(text)
  vim.rpcrequest(child, "nvim_input", text)
  vim.wait(50)
end

local function line()
  return vim.rpcrequest(child, "nvim_get_current_line")
end

local function buffer(lines)
  keys("<Esc><Esc>")
  lua(
    [[
    vim.cmd.enew({ bang = true })
    vim.api.nvim_buf_set_lines(0, 0, -1, false, ...)
    vim.bo.modified = false
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
  ]],
    { lines }
  )
end

local function lines()
  return lua("return vim.api.nvim_buf_get_lines(0, 0, -1, false)")
end

local function test_editing()
  buffer({ "one", "two", "three" })
  keys("G<C-o>")
  equal(1, lua("return vim.fn.line('.')"), "Ctrl+O goes back")
  keys("<C-i>")
  equal(3, lua("return vim.fn.line('.')"), "Ctrl+I goes forward")
  keys("X")
  equal({ "one", "two", "three" }, lines(), "X at column one leaves the newline intact")
  keys("A!<Esc>gggi?<Esc>")
  equal("three!?", line(), "gi resumes insertion")

  buffer({ "x blåbær blåbær blåbær" })
  keys("/blåbær<CR>")
  keys("cgngrød<Esc>")
  keys(".")
  equal("x grød grød blåbær", line(), "Dot repeats cgn")
  keys("u")
  equal("x grød blåbær blåbær", line(), "Undo one change")
  keys("<C-r>")
  equal("x grød grød blåbær", line(), "Redo one change")

  buffer({ "foo", "bar", "baz" })
  keys("<C-v>2jI# <Esc>")
  equal({ "# foo", "# bar", "# baz" }, lines(), "Block insert")
  keys("j0lx")
  equal({ "# foo", "#bar", "# baz" }, lines(), "Only one cursor remains")
  keys("gg0<C-v>2jA!<Esc>")
  equal({ "#! foo", "#!bar", "#! baz" }, lines(), "Block append")

  buffer({ "one", "two", "three" })
  keys([[qaI"<Esc>A"<Esc>jq]])
  keys("2@a")
  equal({ '"one"', '"two"', '"three"' }, lines(), "Record and repeat a macro")
  keys("gg0<C-v>2j$A,<Esc>")
  equal({ '"one",', '"two",', '"three",' }, lines(), "Block append at different line lengths")
end

local function test_clipboard()
  buffer({ "blåbær æble" })
  keys(" yiw")
  equal("blåbær", lua([[return vim.fn.getreg("+")]]), "Space y accepts a text object")
  keys("wdiw")
  equal("blåbær", lua([[return vim.fn.getreg("+")]]), "Deletion leaves the clipboard alone")
  keys(" p")
  equal("blåbær blåbær", line(), "Space p pastes from the clipboard")
  keys(" yy")
  equal("blåbær blåbær\n", lua([[return vim.fn.getreg("+")]]), "Space y y copies the line")
  buffer({ "one two" })
  keys("viw y")
  keys("wviw p")
  equal("one one", line(), "Visual clipboard copy and paste")
end

local function picker_ready(filename)
  assert(
    vim.wait(3000, function()
      return lua(
        [[
        local entry = require("telescope.actions.state").get_selected_entry()
        return entry ~= nil and vim.fn.fnamemodify(entry.filename or entry.value, ":t") == ...
      ]],
        { filename }
      )
    end, 20),
    "Picker did not select " .. filename
  )
end

local function test_telescope()
  local function select_file(mode, key)
    lua(
      [[
      require("telescope.builtin").find_files({
        cwd = ...,
        find_command = { "git", "ls-files", "README.md" },
        initial_mode = select(2, ...),
        previewer = false,
      })
    ]],
      { repo, mode }
    )
    picker_ready("README.md")
    keys(key)
    equal("README.md", lua("return vim.fn.expand('%:t')"), key .. " opens the selected file")
  end

  lua("vim.cmd.enew({ bang = true }); vim.cmd.file(...)", { scratch .. "/draft.txt" })
  keys("iunsaved<Esc>")
  local win = lua("return vim.api.nvim_get_current_win()")
  keys(" fc")
  equal("# Neovim cheat sheet", line(), "Open the local cheat sheet")
  assert(lua("return vim.bo.readonly"), "Cheat sheet is read-only")
  keys(" b")
  equal("unsaved", line(), "Return from the cheat sheet")
  select_file("insert", "<CR>")
  equal(win, lua("return vim.api.nvim_get_current_win()"), "Enter reuses the original window")
  keys(" b")
  equal("unsaved", line(), "Alternate buffer retains edits")
  select_file("normal", "<CR>")
  keys(" fb")
  keys("draft.txt")
  picker_ready("draft.txt")
  keys("<CR>")
  equal("unsaved", line(), "Buffer picker returns to the draft")
  equal(win, lua("return vim.api.nvim_get_current_win()"), "Buffer picker reuses the window")
  equal(1, lua("return #vim.api.nvim_list_tabpages()"), "Enter never added a tab")
  select_file("insert", "<C-t>")
  equal(2, lua("return #vim.api.nvim_list_tabpages()"), "Ctrl+T explicitly opens a tab")
  keys("gt")
  equal("unsaved", line(), "gt returns to the draft")
  keys("gT tx")
  equal(1, lua("return #vim.api.nvim_list_tabpages()"), "Space t x closes the second tab")
end

local ok, err = xpcall(function()
  lua(
    [[
    local repo, plugins = ...
    vim.opt.rtp:prepend(repo)
    for _, name in ipairs({ "plenary.nvim", "telescope.nvim" }) do
      vim.opt.rtp:append(plugins .. "/" .. name)
    end
    local clipboard = {}
    local function copy(lines, kind)
      clipboard = { lines, kind }
    end
    local function paste()
      return clipboard
    end
    vim.g.clipboard = {
      name = "test",
      copy = { ["+"] = copy, ["*"] = copy },
      paste = { ["+"] = paste, ["*"] = paste },
      cache_enabled = 0,
    }
    vim.g.mapleader = " "
    vim.g.maplocalleader = " "
    vim.opt.swapfile = false
    vim.opt.shadafile = "NONE"
    vim.o.lines = 40
    vim.o.columns = 120
    require("editor.options").setup()
    require("plugins.telescope")[1].config()
    require("editor.keymaps").setup()
    vim.o.undofile = false
  ]],
    { repo, plugins }
  )
  test_editing()
  test_clipboard()
  test_telescope()
  equal(
    vim.fs.normalize(repo),
    lua("return vim.fs.normalize(require('editor.keymaps').project_root())"),
    "Submodule project root"
  )
end, debug.traceback)
if not ok then
  io.stderr:write(lua("return vim.api.nvim_exec2('messages', { output = true }).output") .. "\n")
  vim.fn.jobstop(child)
  vim.fn.delete(scratch, "rf")
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
end
vim.fn.jobstop(child)
vim.fn.delete(scratch, "rf")
print("PASS: native editing, jump history, clipboard, buffer switching and Telescope")
vim.cmd("qa!")

-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/yazi.lua
-- NVIM_TEST_PLUGINS can point to an existing lazy.nvim plugin directory.
-- Needs the yazi and ya commands. Drives the Space z keys against a real Yazi
-- in a throwaway project, with an empty Yazi config.
local repo = vim.fn.getcwd()
local plugins = vim.env.NVIM_TEST_PLUGINS or (vim.fn.stdpath("data") .. "/lazy")
local scratch = vim.fn.resolve(vim.fn.tempname())
local project = scratch .. "/project æøå"
vim.fn.mkdir(project .. "/.git", "p")
vim.fn.mkdir(project .. "/sub", "p")
vim.fn.mkdir(scratch .. "/yazi-config", "p")
vim.fn.writefile({ "a" }, project .. "/a.txt")
vim.fn.writefile({ "b" }, project .. "/b æøå.txt")
vim.fn.writefile({ "c" }, project .. "/sub/c.txt")

for _, command in ipairs({ "yazi", "ya" }) do
  if vim.fn.executable(command) == 0 then
    io.stderr:write("SKIP: " .. command .. " is not installed\n")
    vim.cmd("cquit 0")
  end
end

-- Yazi reads no user config, and tmux and the outer terminal stay out of it.
local child = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-u", "NONE", "-i", "NONE" }, {
  rpc = true,
  cwd = project,
  clear_env = true,
  env = {
    PATH = vim.env.PATH,
    HOME = vim.env.HOME,
    LANG = "en_US.UTF-8",
    YAZI_CONFIG_HOME = scratch .. "/yazi-config",
    XDG_STATE_HOME = scratch .. "/state",
    XDG_CACHE_HOME = scratch .. "/cache",
  },
})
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

local function eventually(check, label)
  local done = vim.wait(10000, check, 50)
  assert(done, label)
end

local function tab_files()
  return lua([[
    return vim.tbl_map(function(tab)
      local win = vim.api.nvim_tabpage_get_win(tab)
      return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)), ":t")
    end, vim.api.nvim_list_tabpages())
  ]])
end

-- Open Yazi with keys, wait until it accepts input, then type into it.
local function open_yazi(open_keys)
  lua("vim.g.yazi_ready = false")
  keys(open_keys)
  eventually(function()
    return lua("return vim.g.yazi_ready and vim.bo.filetype == 'yazi'")
  end, open_keys .. " opens Yazi")
  -- Yazi reports ready before it has drawn the folder it reveals.
  vim.wait(500)
end

local function wait_closed(label)
  eventually(function()
    return lua("return vim.bo.filetype ~= 'yazi'")
  end, label)
end

local function test_mappings()
  for _, key in ipairs({ " zz", " zp", " zr" }) do
    assert(lua("return vim.fn.maparg(..., 'n', false, true).desc", { key }), key .. " is mapped")
  end
end

local function test_project_root()
  -- Space z p opens the project root, even from a file in a subfolder.
  local opened = lua([[
    vim.cmd.edit("sub/c.txt")
    local yazi = require("yazi")
    local original, opened = yazi.yazi, nil
    yazi.yazi = function(_, path)
      opened = path
    end
    vim.api.nvim_feedkeys(vim.keycode(" zp"), "xt", false)
    yazi.yazi = original
    vim.cmd.enew()
    return opened
  ]])
  equal(project, opened, "Space z p opens the project root")
end

local function test_relative_path()
  local relative = lua([[
    local resolve = require("yazi").config.integrations.resolve_relative_path_implementation
    return {
      resolve({ source_dir = "/", selected_file = vim.fn.getcwd() .. "/sub/c.txt" }),
      resolve({ source_dir = "/", selected_file = "/etc/hosts" }),
    }
  ]])
  equal({ "sub/c.txt", "/etc/hosts" }, relative, "Ctrl+Y paths are relative to the project root")
end

local function test_open_in_empty_tab()
  -- The tab is empty, so Enter opens the hovered file in it. Yazi lists the
  -- sub folder first; j moves down to a.txt.
  open_yazi(" zz")
  keys("j")
  vim.wait(300)
  keys("<CR>")
  wait_closed("Enter closes Yazi")
  eventually(function()
    return vim.deep_equal({ "a.txt" }, tab_files())
  end, "Enter fills the empty tab: " .. vim.inspect(tab_files()))
end

local function test_open_in_current_window()
  lua("vim.api.nvim_set_current_line('unsaved')")
  open_yazi(" zr")
  keys("j")
  vim.wait(300)
  keys("<CR>")
  wait_closed("Enter closes Yazi in an occupied window")
  eventually(function()
    return vim.deep_equal({ "b æøå.txt" }, tab_files())
  end, "Enter switches files without creating a tab")
  equal("unsaved", lua("return vim.fn.getbufline('a.txt', 1)[1]"), "Previous edits survive")
end

local function test_multiple_files()
  open_yazi(" zr")
  keys("<C-a>")
  vim.wait(300)
  keys("<CR>")
  wait_closed("Enter closes Yazi after a selection")
  eventually(function()
    return lua("return vim.fn.argc() == 2")
  end, "The selected files become the argument list")
  equal(
    { "a.txt", "b æøå.txt" },
    lua([[
    return vim.fn.sort(vim.tbl_map(function(path)
      return vim.fn.fnamemodify(path, ":t")
    end, vim.fn.argv()))
  ]]),
    "Both files are available to :next and :previous"
  )
  equal(1, #tab_files(), "Multiple selections stay in one window")
end

local function test_explicit_tab()
  open_yazi(" zz")
  keys("<C-t>")
  wait_closed("Ctrl+T closes Yazi")
  eventually(function()
    return #tab_files() == 2
  end, "Ctrl+T requests a new tab")
end

local ok, err = xpcall(function()
  lua(
    [[
    local repo, plugins = ...
    vim.opt.rtp:prepend(repo)
    vim.opt.rtp:append(plugins .. "/plenary.nvim")
    vim.opt.rtp:append(plugins .. "/yazi.nvim")
    vim.g.mapleader = " "
    vim.g.maplocalleader = " "
    vim.opt.swapfile = false
    vim.opt.shadafile = "NONE"
    vim.o.lines = 40
    vim.o.columns = 120
    -- -u NONE skips plugin/ files, so create the :Yazi command here.
    vim.cmd.runtime("plugin/yazi.lua")
    local spec = require("plugins.yazi")[1]
    local opts = vim.deepcopy(spec.opts)
    opts.hooks.on_yazi_ready = function()
      vim.g.yazi_ready = true
    end
    require("yazi").setup(opts)
    for _, key in ipairs(spec.keys) do
      vim.keymap.set("n", key[1], key[2], { desc = key.desc })
    end
  ]],
    { repo, plugins }
  )
  test_mappings()
  test_project_root()
  test_relative_path()
  test_open_in_empty_tab()
  test_open_in_current_window()
  test_multiple_files()
  test_explicit_tab()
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
print("PASS: Space z keys, project root, relative paths, current window, argument list and explicit tab")
vim.cmd("qa!")

-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/git.lua
-- NVIM_TEST_PLUGINS can point to an existing lazy.nvim plugin directory.
-- Drive the Space g keys through vim-fugitive in a throwaway Git repository.
local repo = vim.fn.getcwd()
local plugins = vim.env.NVIM_TEST_PLUGINS or (vim.fn.stdpath("data") .. "/lazy")
local scratch = vim.fn.tempname()
local project = scratch .. "/project æøå"
vim.fn.mkdir(project, "p")

-- Ignore the user's Git configuration, such as hooks, signing and templates.
local git_env = {
  GIT_CONFIG_GLOBAL = scratch .. "/gitconfig",
  GIT_CONFIG_NOSYSTEM = "1",
  GIT_AUTHOR_NAME = "Test",
  GIT_AUTHOR_EMAIL = "test@example.com",
  GIT_COMMITTER_NAME = "Test",
  GIT_COMMITTER_EMAIL = "test@example.com",
}
vim.fn.writefile({}, git_env.GIT_CONFIG_GLOBAL)

local function git(...)
  local result = vim.system({ "git", ... }, { cwd = project, env = git_env, text = true }):wait()
  assert(result.code == 0, "git " .. table.concat({ ... }, " ") .. " failed: " .. result.stderr)
  return vim.trim(result.stdout)
end

git("init", "--quiet", "--initial-branch=main")
vim.fn.writefile({ "første linje" }, project .. "/notes.txt")
git("add", "notes.txt")
git("commit", "--quiet", "--message", "Add notes")

local child = vim.fn.jobstart(
  { vim.v.progpath, "--embed", "--headless", "-u", "NONE", "-i", "NONE" },
  { rpc = true, cwd = project, env = git_env }
)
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

-- Fugitive runs Git as a job, so wait for the result instead of sleeping.
local function eventually(check, label)
  local value
  local done = vim.wait(5000, function()
    value = check()
    return value
  end, 50)
  assert(done, label)
  return value
end

local function filetype()
  return lua("return vim.bo.filetype")
end

local function buffer_text()
  return table.concat(lua("return vim.api.nvim_buf_get_lines(0, 0, -1, false)"), "\n")
end

local function open_notes()
  keys("<Esc>")
  -- A fresh tab drops blame and diff windows, which fix their buffers.
  lua("vim.cmd.tabnew() vim.cmd.tabonly() vim.cmd.edit('notes.txt')")
end

local function test_status_and_commit()
  open_notes()
  lua("vim.api.nvim_buf_set_lines(0, -1, -1, false, { 'anden linje' }) vim.cmd.write()")
  keys(" gs")
  eventually(function()
    return filetype() == "fugitive"
  end, "Space g s opens the Git status window")
  assert(buffer_text():find("M notes.txt", 1, true), "Status lists the changed file:\n" .. buffer_text())

  lua("vim.fn.search('notes.txt')")
  keys("s")
  eventually(function()
    return git("diff", "--cached", "--name-only") == "notes.txt"
  end, "s in the status window stages the file")

  keys(" gc")
  eventually(function()
    return lua("return vim.api.nvim_buf_get_name(0)"):find("COMMIT_EDITMSG", 1, true) ~= nil
  end, "Space g c opens the commit message")
  lua("vim.api.nvim_buf_set_lines(0, 0, 0, false, { 'Tilføj anden linje' })")
  -- Space s saves and Space q closes the window, which finishes the commit.
  lua("vim.cmd.write() vim.cmd.quit()")
  eventually(function()
    return git("log", "-1", "--format=%s") == "Tilføj anden linje"
  end, "Closing the saved message commits")
  equal("", git("status", "--porcelain"), "Nothing is left to commit")
end

local function test_history_blame_and_diff()
  open_notes()
  keys(" gl")
  eventually(function()
    return buffer_text():find("Tilføj anden linje", 1, true) and buffer_text():find("Add notes", 1, true)
  end, "Space g l lists both commits of this file")

  open_notes()
  keys(" gb")
  eventually(function()
    return filetype() == "fugitiveblame"
  end, "Space g b opens blame beside the file")
  equal(2, lua("return #vim.api.nvim_tabpage_list_wins(0)"), "Blame uses one extra window")

  open_notes()
  lua("vim.api.nvim_buf_set_lines(0, 0, 1, false, { 'ændret linje' })")
  keys(" gd")
  eventually(function()
    return lua([=[
      local wins = vim.api.nvim_tabpage_list_wins(0)
      return #wins == 2 and vim.wo[wins[1]].diff and vim.wo[wins[2]].diff
    ]=])
  end, "Space g d shows a two-window diff")
end

local ok, err = xpcall(function()
  lua(
    [[
    local repo, plugins = ...
    vim.opt.rtp:prepend(repo)
    vim.opt.rtp:append(plugins .. "/vim-fugitive")
    vim.g.mapleader = " "
    vim.g.maplocalleader = " "
    vim.opt.swapfile = false
    vim.opt.shadafile = "NONE"
    vim.o.lines = 40
    vim.o.columns = 120
    -- -u NONE skips plugin/ files, so load fugitive's commands here.
    vim.cmd.runtime("plugin/fugitive.vim")
    require("editor.options").setup()
    require("plugins.git")[2].config()
    require("editor.keymaps").setup()
    vim.o.undofile = false
  ]],
    { repo, plugins }
  )
  test_status_and_commit()
  test_history_blame_and_diff()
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
print("PASS: Git status, staging, commit, file history, blame and diff through fugitive")
vim.cmd("qa!")

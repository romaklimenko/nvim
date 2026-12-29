-- Run from the repository: nvim --headless -u NONE -i NONE -l tests/langmap.lua
local repo = vim.fn.getcwd()
-- 'langmap' only applies to typed keys, so send real input to a child process.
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

local function buffer(lines)
  keys("<Esc><Esc>")
  lua(
    [[
    vim.cmd.enew({ bang = true })
    vim.api.nvim_buf_set_lines(0, 0, -1, false, ...)
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
  ]],
    { lines }
  )
end

local function lines()
  return lua("return vim.api.nvim_buf_get_lines(0, 0, -1, false)")
end

local function command_line()
  return lua("return { vim.fn.getcmdtype(), vim.fn.getcmdline(), vim.fn.getcmdpos() }")
end

-- What each key types in the Russian layout, and in the Danish layout.
local rows = {
  { "йцукенгшщз", "qwertyuiop" },
  { "фывапролд", "asdfghjkl" },
  { "ячсмить", "zxcvbnm" },
  { "ЙЦУКЕНГШЩЗ", "QWERTYUIOP" },
  { "ФЫВАПРОЛД", "ASDFGHJKL" },
  { "ЯЧСМИТЬ", "ZXCVBNM" },
  { "юбЮБёЁЪ№", ".,:;'*^#" },
}

local function test_every_key()
  -- Map each Danish character to a function that records it, then type the
  -- Russian characters.
  lua(
    [[
    _G.pressed = {}
    for _, row in ipairs(...) do
      for _, key in ipairs(vim.fn.split(row[2], "\\zs")) do
        vim.keymap.set("n", key, function()
          table.insert(_G.pressed, key)
        end, { buffer = true, nowait = true })
      end
    end
  ]],
    { rows }
  )
  for _, row in ipairs(rows) do
    lua("_G.pressed = {}")
    keys(row[1])
    equal(row[2], table.concat(lua("return _G.pressed")), "Keys " .. row[1])
  end
end

local function test_editing()
  buffer({ "one two three", "four", "five" })
  keys("вв")
  equal({ "four", "five" }, lines(), "вв deletes a line, like dd")
  keys("сшцшесть<Esc>")
  equal({ "шесть", "five" }, lines(), "сшц changes a word, like ciw, and Insert mode types Russian")
  keys("о")
  keys("ю")
  equal({ "шесть", "шесть" }, lines(), "ю repeats the change, like .")
  keys('"фннП"фз')
  equal({ "шесть", "шесть", "шесть" }, lines(), 'Registers: "фнн and "фз, like "ayy and "ap')
  keys("ппмшцв")
  equal({ "", "шесть", "шесть" }, lines(), "Visual mode: мшцв, like viwd")

  buffer({ "abc sыs" })
  keys("аы")
  equal(6, lua("return vim.fn.charcol('.')"), "аы finds ы, not s: f takes its character as typed")

  lua([[vim.keymap.set("n", "<leader>un", function() vim.g.leader_ran = true end)]])
  keys(" гт")
  equal(true, lua("return vim.g.leader_ran"), "Space г т runs Space u n")
end

local function test_command_line()
  buffer({ "one" })
  keys("Ю")
  equal({ ":", "", 1 }, command_line(), "Ю opens the command line, like :")
  keys("цй")
  equal({ ":", "wq", 3 }, command_line(), "The command name is translated")
  keys("<C-u>у файл.txt")
  equal({ ":", "e файл.txt", 15 }, command_line(), "The text after the command name stays as typed")
  keys("<C-u>%ы/слово/другое/п")
  equal(":%s/слово/другое/п", ":" .. command_line()[2], "A pattern stays as typed")
  keys("<C-u>Дфян")
  equal("Lazy", command_line()[2], "A command with a capital letter")
  keys("<C-u>ab<Left>ц")
  equal({ ":", "awb", 3 }, command_line(), "The cursor stays behind the translated letter")
  keys("<Esc>V")
  keys("Ю")
  keys("ы")
  equal("'<,'>s", command_line()[2], "A command after a Visual range")
  keys("<Esc><Esc>/цй")
  equal({ "/", "цй", 5 }, command_line(), "A search stays as typed")
  keys("<Esc>")
end

local ok, err = xpcall(function()
  lua(
    [[
    vim.opt.rtp:prepend(...)
    vim.g.mapleader = " "
    require("editor.langmap").setup()
  ]],
    { repo }
  )
  equal(false, lua("return vim.o.langremap"), "'langmap' must not change the keys that a mapping sends")
  test_editing()
  test_command_line()
  test_every_key()
end, debug.traceback)

vim.fn.jobstop(child)
if not ok then
  error(err, 0)
end
print("PASS: Russian layout in Normal mode, Visual mode and command names")
vim.cmd("qa!")

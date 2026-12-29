local M = {}

-- The letter keys, in keyboard order: what each key types in the Russian
-- layout, and what the same key types in the Danish layout. The pairs follow
-- the macOS layouts named Russian and Danish.
local russian_letters = "йцукенгшщзфывапролдячсмитьЙЦУКЕНГШЩЗФЫВАПРОЛДЯЧСМИТЬ"
local danish_letters = "qwertyuiopasdfghjklzxcvbnmQWERTYUIOPASDFGHJKLZXCVBNM"

-- Keys that type punctuation in the Danish layout and a character that only
-- the Russian layout has: ю is on the . key and № is Shift+3, where # is.
-- 'langmap' wants a backslash before a comma and a semicolon.
local punctuation = [[ю.,б\,,Ю:,Б\;,ё',Ё*,Ъ^,№#]]

local function to_danish(text)
  return vim.fn.tr(text, russian_letters, danish_letters)
end

-- 'langmap' does not reach the command line, so :w typed in the Russian layout
-- arrives as :ц. A command name is never Cyrillic, so the first word of a
-- : command is translated while you type it. The text after it stays as
-- typed: :e файл.txt and :s/слово/word/ keep their Russian.
local function fix_command_name()
  local line = vim.fn.getcmdline()
  -- The command name with the range in front of it, such as % or '<,'>.
  local name = line:match("^[%w%%$.,;'<>+%-\128-\255]*")
  local fixed = to_danish(name)
  if fixed == name then
    return
  end
  -- A Cyrillic letter takes two bytes and a Latin letter one, so the cursor
  -- moves back by one byte for each letter translated in front of it.
  local cursor = vim.fn.getcmdpos()
  local before_cursor = name:sub(1, cursor - 1)
  vim.fn.setcmdline(fixed .. line:sub(#name + 1), cursor - (#before_cursor - #to_danish(before_cursor)))
end

function M.setup()
  -- In Normal and Visual mode a Cyrillic letter means the command on the same
  -- key: в is on the d key, so вв deletes a line. Insert mode still types the
  -- letter. A symbol that both layouts type, such as / or $, can't be listed:
  -- 'langmap' translates characters and can't tell which layout sent one.
  vim.o.langmap = russian_letters .. ";" .. danish_letters .. "," .. punctuation

  vim.api.nvim_create_autocmd("CmdlineChanged", {
    group = vim.api.nvim_create_augroup("EditorLangmap", { clear = true }),
    pattern = ":",
    callback = fix_command_name,
  })
end

return M

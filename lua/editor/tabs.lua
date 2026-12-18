local M = {}

-- A tab is empty when its only window shows an unchanged blank buffer with no
-- name, or a folder. File pickers fill such a tab instead of opening another.
function M.is_empty(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local name = vim.api.nvim_buf_get_name(buf)
  local normal_windows = vim.tbl_filter(function(window)
    return vim.api.nvim_win_get_config(window).relative == ""
  end, vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(win)))
  return #normal_windows == 1
    and not vim.bo[buf].modified
    and vim.bo[buf].buftype == ""
    and (name == "" or vim.fn.isdirectory(name) == 1)
    and vim.api.nvim_buf_line_count(buf) == 1
    and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
end

-- Open a file in a new tab, or in the current tab when it is empty.
function M.open_file(path)
  if vim.fn.isdirectory(path) == 1 then
    return
  end
  local command = M.is_empty(vim.api.nvim_get_current_win()) and "edit" or "tabedit"
  vim.cmd(command .. " " .. vim.fn.fnameescape(path))
end

return M

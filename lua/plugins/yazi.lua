-- Yazi, the terminal file manager, in a floating window. The yazi command must
-- be installed. Space y y opens it at the current file.
local function open_files(files)
  local tabs = require("editor.tabs")
  for _, file in ipairs(files) do
    tabs.open_file(file)
  end
end

return {
  {
    "mikavilpas/yazi.nvim",
    version = "*",
    dependencies = { { "nvim-lua/plenary.nvim", lazy = true } },
    cmd = "Yazi",
    keys = {
      { "<leader>yy", "<cmd>Yazi<cr>", desc = "Yazi at the current file" },
      {
        "<leader>yp",
        function()
          require("yazi").yazi(nil, require("editor.keymaps").project_root())
        end,
        desc = "Yazi at the project root",
      },
      { "<leader>yr", "<cmd>Yazi toggle<cr>", desc = "Yazi where you left it" },
    },
    opts = {
      -- Enter opens files the way Telescope does: in a new tab, or in the
      -- current tab when it is empty. Several selected files open one tab each.
      open_file_function = function(file)
        open_files({ file })
      end,
      hooks = {
        yazi_opened_multiple_files = open_files,
      },
      keymaps = {
        -- These two need plugins this configuration doesn't install:
        -- grug-far.nvim and snacks.nvim.
        replace_in_directory = false,
        open_and_pick_window = false,
      },
      integrations = {
        -- Ctrl+Y copies paths relative to the project root, like VS Code's
        -- Copy Relative Path, and needs no GNU realpath. Files outside the
        -- project keep their full path.
        resolve_relative_path_implementation = function(args)
          local root = require("editor.keymaps").project_root()
          return vim.fs.relpath(root, args.selected_file) or args.selected_file
        end,
        -- No realpath command is used, so :checkhealth yazi doesn't look for one.
        resolve_relative_path_application = false,
      },
    },
  },
}

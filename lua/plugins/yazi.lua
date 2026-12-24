return {
  {
    "mikavilpas/yazi.nvim",
    version = "*",
    dependencies = { { "nvim-lua/plenary.nvim", lazy = true } },
    cmd = "Yazi",
    keys = {
      { "<leader>zz", "<cmd>Yazi<cr>", desc = "Yazi at the current file" },
      {
        "<leader>zp",
        function()
          require("yazi").yazi(nil, require("editor.keymaps").project_root())
        end,
        desc = "Yazi at the project root",
      },
      { "<leader>zr", "<cmd>Yazi toggle<cr>", desc = "Yazi where you left it" },
    },
    opts = {
      clipboard_register = "+",
      -- A selection can include folders, especially after Ctrl+A.
      open_file_function = function(path)
        if vim.fn.isdirectory(path) == 0 then
          require("yazi.openers").open_file(path)
        end
      end,
      hooks = {
        yazi_opened_multiple_files = function(paths)
          local files = vim.tbl_filter(function(path)
            return vim.fn.isdirectory(path) == 0
          end, paths)
          if #files > 0 then
            require("yazi.openers").open_multiple_files(files)
          end
        end,
      },
      keymaps = {
        -- These two need plugins this configuration doesn't install:
        -- grug-far.nvim and snacks.nvim.
        replace_in_directory = false,
        open_and_pick_window = false,
      },
      integrations = {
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

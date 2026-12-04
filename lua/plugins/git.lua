return {
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(key, action, description)
          vim.keymap.set("n", key, action, { buffer = buf, desc = description })
        end
        map("<leader>gh", gs.preview_hunk, "Preview change under cursor")
        map("<leader>gn", function()
          gs.nav_hunk("next")
        end, "Next Git change")
        map("<leader>gp", function()
          gs.nav_hunk("prev")
        end, "Previous Git change")
      end,
    },
  },
  {
    "tpope/vim-fugitive",
    config = function()
      local function map(key, command, description)
        vim.keymap.set("n", key, command, { silent = true, desc = description })
      end
      map("<leader>gs", "<cmd>Git<cr>", "Git status: stage and commit")
      map("<leader>gc", "<cmd>Git commit<cr>", "Commit staged changes")
      map("<leader>gd", "<cmd>Gvdiffsplit<cr>", "Diff file against staged version")
      map("<leader>gb", "<cmd>Git blame<cr>", "Blame this file")
      map("<leader>gl", "<cmd>Git log --oneline --follow -- %<cr>", "History of this file")
      -- No push or pull keys: Space g P is one Shift away from Space g p.
    end,
  },
}

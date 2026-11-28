return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", -- This configuration uses the pinned configs API.
    build = ":TSUpdate",
    init = function()
      -- Neovim 0.12 dropped the `all = false` option of add_predicate and
      -- add_directive. The master branch still registers its handlers with it
      -- and expects one node per capture, so Markdown code blocks failed with
      -- "attempt to call method 'range' (a nil value)". Restore the 0.11
      -- behaviour: pass each handler the last node of every capture.
      if vim.fn.has("nvim-0.12") == 0 then
        return
      end
      local query = vim.treesitter.query
      for _, register in ipairs({ "add_predicate", "add_directive" }) do
        local original = query[register]
        query[register] = function(name, handler, opts)
          if type(opts) == "table" and opts.all == false then
            local single_node_handler = handler
            handler = function(match, ...)
              local last_nodes = {}
              for id, nodes in pairs(match) do
                last_nodes[id] = nodes[#nodes]
              end
              return single_node_handler(last_nodes, ...)
            end
          end
          return original(name, handler, opts)
        end
      end
    end,
    config = function()
      require("nvim-treesitter.configs").setup({
        -- Install parsers for these languages
        ensure_installed = {
          "lua",
          "vim",
          "vimdoc",
          "query",
          "rust",
          "python",
          "markdown",
          "markdown_inline",
        },
        -- Install parsers synchronously (only applied to `ensure_installed`)
        sync_install = false,
        -- Automatically install missing parsers when entering buffer
        auto_install = true,
        highlight = {
          enable = true,
          -- Disable slow treesitter highlight for large files
          disable = function(lang, buf)
            local max_filesize = 100 * 1024 -- 100 KB
            local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
            if ok and stats and stats.size > max_filesize then
              return true
            end
          end,
          additional_vim_regex_highlighting = false,
        },
        indent = {
          enable = true,
        },
      })
    end,
  },
}

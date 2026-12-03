return {
  {
    "lewis6991/gitsigns.nvim",
    lazy = false,
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local icons = require("config.icons")
      require("gitsigns").setup({
        signs = {
          add = {
            text = icons.ui.BoldLineLeft,
          },
          change = {
            text = icons.ui.BoldLineLeft,
          },
          delete = {
            text = icons.ui.TriangleShortArrowRight,
          },
          topdelete = {
            text = icons.ui.TriangleShortArrowRight,
          },
          changedelete = {
            text = icons.ui.BoldLineLeft,
          },
          untracked = {
            text = icons.ui.LineMiddle,
          },
        },
        signcolumn = true,
        numhl = true,
        linehl = true,
        word_diff = true,
        watch_gitdir = {
          interval = 1000,
          follow_files = true,
        },
        auto_attach = true,
        attach_to_untracked = true,
        current_line_blame = false, -- <leader>hb opens the blame popup instead; :Gitsigns toggle_current_line_blame re-enables inline text
        current_line_blame_opts = {
          virt_text = true,
          virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
          delay = 400,
          ignore_whitespace = false,
          virt_text_priority = 100,
        },
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
        sign_priority = 6,
        update_debounce = 100,
        status_formatter = nil,
        max_file_length = 40000,
        preview_config = {
          border = "rounded",
          style = "minimal",
          relative = "cursor",
          row = 0,
          col = 1,
        },
        -- yadm = { enable = false },

        on_attach = function(bufnr)
          vim.keymap.set(
            "n",
            "<leader>H",
            require("gitsigns").preview_hunk,
            { buffer = bufnr, desc = "Preview git hunk" }
          )

          vim.keymap.set("n", "]]", require("gitsigns").next_hunk, { buffer = bufnr, desc = "Next git hunk" })

          vim.keymap.set("n", "[[", require("gitsigns").prev_hunk, { buffer = bufnr, desc = "Previous git hunk" })

          -- Full commit message (and hunk diff) for the current line in a popup.
          -- The inline blame annotation gets clipped at the window edge; this shows it all.
          vim.keymap.set("n", "<leader>hb", function()
            require("gitsigns").blame_line({ full = true })
          end, { buffer = bufnr, desc = "Blame line (popup)" })
        end,
      })
    end,
  },
  {
    "sindrets/diffview.nvim",
    event = "VeryLazy",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles" },
  },
  -- Git related plugins
  "tpope/vim-fugitive",
  "tpope/vim-rhubarb",

  -- not git, but it's okay
  "mbbill/undotree",
}

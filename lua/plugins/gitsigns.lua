return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  cmd = "Gitsigns",
  config = function()
    require("gitsigns").setup({
      signs = { add = { text = "│" }, change = { text = "│" } },
      current_line_blame = true,
      current_line_blame_opts = { delay = 500 },
      sign_priority = 1,
      update_debounce = 100,
      preview_config = { border = "rounded", row = 1, col = 0 },
      on_attach = function(bufnr)
        vim.api.nvim_buf_set_keymap(bufnr, "n", "<localleader>hr", "", {
          callback = function() require("gitsigns").reset_hunk() end,
          desc = "Git: [r]eset the current [h]unk",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "x", "<localleader>hr", "", {
          callback = function()
            require("gitsigns").reset_hunk({
              vim.api.nvim_call_function("line", { "." }),
              vim.api.nvim_call_function("line", { "v" }),
            })
          end,
          desc = "Git: [r]eset the current [h]unk",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "n", "<localleader>hs", "", {
          callback = function() require("gitsigns").stage_hunk() end,
          desc = "Git: [s]tage the current [h]unk",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "x", "<localleader>hs", "", {
          callback = function()
            require("gitsigns").stage_hunk({
              vim.api.nvim_call_function("line", { "." }),
              vim.api.nvim_call_function("line", { "v" }),
            })
          end,
          desc = "Git: [s]tage the current [h]unk",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "n", "<localleader>hp", "", {
          callback = function() require("gitsigns").preview_hunk() end,
          desc = "Git: [p]review the current [h]unk",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "n", "<localleader>bp", "", {
          callback = function() require("gitsigns").blame_line({ full = true }) end,
          desc = "Git: [p]review the current line [b]lame",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "n", "<localleader>gd", "", {
          callback = function() require("gitsigns").diffthis("~") end,
          desc = "Git: split [g]it [d]iffs",
        })

        vim.api.nvim_buf_set_keymap(bufnr, "n", "]h", "", { callback = function() require("gitsigns").next_hunk() end })
        vim.api.nvim_buf_set_keymap(bufnr, "n", "[h", "", { callback = function() require("gitsigns").prev_hunk() end })
      end,
    })

    if not pcall(require, "scrollbar.handlers.gitsigns") then return end

    require("scrollbar.handlers.gitsigns").setup()
  end,
}

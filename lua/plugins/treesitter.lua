return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local treesitter = require("nvim-treesitter")
            treesitter.setup()

            -- Neovim bundles C, Lua, Markdown, query, Vim, and Vimdoc.
            -- Install the additional parsers used by this configuration.
            treesitter.install({ "ada", "cpp", "javascript", "perl" })

            local highlight_group = vim.api.nvim_create_augroup("treesitter_highlight", { clear = true })
            vim.api.nvim_create_autocmd("FileType", {
                group = highlight_group,
                pattern = { "ada", "c", "cpp", "javascript", "lua", "markdown", "perl" },
                callback = function(event)
                    local filename = vim.api.nvim_buf_get_name(event.buf)
                    local ok, stats = pcall(vim.uv.fs_stat, filename)
                    if ok and stats and stats.size > 1024 * 1024 then
                        return
                    end

                    pcall(vim.treesitter.start, event.buf)
                end,
            })
        end
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        --event = "LazyFile",
        enabled = true,
        opts = { mode = "cursor", max_lines = 3 },
        --keys = {
        --    {
        --        "<leader>ut",
        --        function()
        --            local Util = require("lazyvim.util")
        --            local tsc = require("treesitter-context")
        --            tsc.toggle()
        --            if Util.inject.get_upvalue(tsc.toggle, "enabled") then
        --                Util.info("Enabled Treesitter Context", { title = "Option" })
        --            else
        --                Util.warn("Disabled Treesitter Context", { title = "Option" })
        --            end
        --        end,
        --        desc = "Toggle Treesitter Context",
        --    },
        --},
    }
}

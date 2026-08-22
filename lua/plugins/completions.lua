return {
    {
        "hrsh7th/cmp-nvim-lsp"
    },
    {
        "L3MON4D3/LuaSnip",
        dependencies = {
            "saadparwaiz1/cmp_luasnip",
            "rafamadriz/friendly-snippets"
        },
        config = function()
            local luasnip = require("luasnip")
            luasnip.config.setup({
                history = true,
                update_events = "TextChanged,TextChangedI",
                delete_check_events = "TextChanged",
            })
            require("luasnip.loaders.from_vscode").lazy_load()
            require("luasnip.loaders.from_lua").lazy_load({
                paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
            })

            vim.api.nvim_create_user_command("LuaSnipList", function()
                local available = luasnip.available()
                local filetypes = vim.tbl_keys(available)
                table.sort(filetypes)

                local lines = {
                    "LuaSnip snippets available in this buffer",
                    "Use / to search and q to close.",
                    "",
                }

                for _, filetype in ipairs(filetypes) do
                    local snippets = vim.deepcopy(available[filetype])
                    table.sort(snippets, function(left, right)
                        return left.trigger < right.trigger
                    end)

                    table.insert(lines, "[" .. filetype .. "]")
                    for _, snippet in ipairs(snippets) do
                        local description = snippet.description or snippet.name or ""
                        if type(description) == "table" then
                            description = table.concat(description, " ")
                        end
                        description = tostring(description):gsub("%s+", " ")
                        table.insert(lines, string.format("  %-20s %s", snippet.trigger, description))
                    end
                    table.insert(lines, "")
                end

                vim.cmd("botright vnew")
                local buffer = vim.api.nvim_get_current_buf()
                vim.api.nvim_buf_set_name(buffer, "LuaSnip://Available")
                vim.bo[buffer].buftype = "nofile"
                vim.bo[buffer].bufhidden = "wipe"
                vim.bo[buffer].buflisted = false
                vim.bo[buffer].swapfile = false
                vim.bo[buffer].filetype = "luasnip-list"
                vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
                vim.bo[buffer].modifiable = false
                vim.diagnostic.enable(false, { bufnr = buffer })
                vim.keymap.set("n", "q", "<cmd>close<cr>", {
                    buffer = buffer,
                    silent = true,
                    desc = "Close snippet list",
                })
            end, {
                desc = "List snippets available in the current buffer",
                force = true,
            })
            vim.api.nvim_create_user_command("LuaSnipEdit", function()
                require("luasnip.loaders").edit_snippet_files()
            end, {
                desc = "Edit snippets for the current filetype",
                force = true,
            })
            vim.keymap.set("n", "<leader>cs", "<cmd>LuaSnipList<cr>", {
                desc = "List available snippets",
            })
        end,
    },
    {
        "hrsh7th/nvim-cmp",
        version = false, -- last release is way too old
        event = "InsertEnter",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
        },
        opts = function()
            vim.api.nvim_set_hl(0, "CmpGhostText", { link = "Comment", default = true })
            local cmp = require("cmp")
            local luasnip = require("luasnip")
            local source_labels = {
                buffer = "[Buffer]",
                luasnip = "[Snippet]",
                nvim_lsp = "[LSP]",
                path = "[Path]",
            }

            return {
                completion = {
                    completeopt = "menu,menuone,noinsert",
                },
                snippet = {
                    -- REQUIRED - you must specify a snippet engine
                    expand = function(args)
                        require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                    end,
                },
                window = {
                    completion = cmp.config.window.bordered(),
                    documentation = cmp.config.window.bordered(),
                },
                mapping = cmp.mapping.preset.insert({
                    ['<C-b>'] = cmp.mapping.scroll_docs(-4),
                    ['<C-f>'] = cmp.mapping.scroll_docs(4),
                    ['<C-Space>'] = cmp.mapping.complete(),
                    ['<C-e>'] = cmp.mapping.abort(),
                    ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
                    ['<Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_locally_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ['<S-Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.locally_jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = 'nvim_lsp' },
                    { name = 'luasnip' }, -- For luasnip users.
                    {name = "path"},
                }, {
                        { name = 'buffer' },
                    }),
                formatting = {
                    format = function(entry, item)
                        local icons = require("config").icons.kinds
                        if icons[item.kind] then
                            item.kind = icons[item.kind] .. item.kind
                        end
                        item.menu = source_labels[entry.source.name]
                        return item
                    end,
                },
                experimental = {
                    ghost_text = {
                        hl_group = "CmpGhostText",
                    },
                }
            }
        end,
        config = function(_, opts)
            for _, source in ipairs(opts.sources) do
                source.group_index = source.group_index or 1
            end
            require("cmp").setup(opts)
        end
    },
    {
        "echasnovski/mini.pairs",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "<leader>up",
                function()
                    vim.g.minipairs_disable = not vim.g.minipairs_disable
                end,
                desc = "Toggle auto pairs",
            },
        },
    },
    {
        'echasnovski/mini.surround',
        version = false,
        config = function()
            require('mini.surround').setup()
        end
    },
}

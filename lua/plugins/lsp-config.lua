return {
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            { "mason-org/mason.nvim" },
            "neovim/nvim-lspconfig",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            require("mason").setup()

            -- Mason-lspconfig v1 calls Ada Language Server `als`, while
            -- current nvim-lspconfig calls the client configuration `ada_ls`.
            -- Read Mason's own mapping so this remains compatible with both.
            local mason_servers = require("mason-lspconfig.mappings.server").lspconfig_to_package
            local mason_ada_name = mason_servers.ada_ls and "ada_ls" or "als"
            local mason_options = {
                ensure_installed = {
                    "lua_ls",
                    "clangd",
                    "basedpyright",
                    mason_ada_name,
                    "texlab",
                },
            }
            if mason_servers.ada_ls then
                -- mason-lspconfig v2 otherwise enables every installed server.
                mason_options.automatic_enable = false
            end
            require("mason-lspconfig").setup(mason_options)

            -- mason-lspconfig only installs language servers.
            local registry = require("mason-registry")
            if not registry.is_installed("debugpy") then
                registry.refresh(vim.schedule_wrap(function()
                    if registry.has_package("debugpy") then
                        local debugpy = registry.get_package("debugpy")
                        if not debugpy:is_installed() and not debugpy:is_installing() then
                            debugpy:install()
                        end
                    end
                end))
            end

            local capabilities = require("cmp_nvim_lsp").default_capabilities()
            vim.lsp.config("*", { capabilities = capabilities })

            vim.lsp.config("lua_ls", {
                on_init = function(client)
                    local workspace = client.workspace_folders and client.workspace_folders[1]
                    local path = workspace and workspace.name
                    if path
                        and path ~= vim.fn.stdpath("config")
                        and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
                    then
                        return
                    end

                    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
                        runtime = {
                            version = "LuaJIT",
                            path = { "lua/?.lua", "lua/?/init.lua" },
                        },
                        workspace = {
                            checkThirdParty = false,
                            library = { vim.env.VIMRUNTIME },
                        },
                    })
                end,
                settings = { Lua = {} },
            })

            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--completion-style=detailed",
                },
            })

            -- Use the nearest project marker, including projects with only a virtualenv.
            local python_roots = vim.list_extend({ ".venv", "venv" }, vim.lsp.config.basedpyright.root_markers)
            vim.lsp.config("basedpyright", {
                root_markers = { python_roots },
                before_init = function(_, config)
                    config.settings.python = { pythonPath = require("util.python").executable(config.root_dir) }
                end,
                settings = {
                    basedpyright = { analysis = { typeCheckingMode = "standard" } },
                },
            })

            vim.lsp.config("perlpls", {
                cmd = { vim.fn.expand("~/perl5/bin/pls") },
                settings = {
                    perl = {
                        inc = {
                            vim.fn.expand("~/installations/lib"),
                            vim.fn.expand("~/perl5/lib"),
                            "${workspaceFolder}/lib",
                        },
                        perlcritic = { enabled = false },
                        syntax = { enabled = true },
                    },
                },
            })

            -- The defaults supplied by nvim-lspconfig correctly find .gpr,
            -- alire.toml, Makefile, and .git project roots.
            vim.lsp.config("ada_ls", {})

            vim.filetype.add({
                extension = { cif = "cif" },
            })

            vim.lsp.config("cif_ada", {
                cmd = {
                    "/home/jaro/projects/cif_parser/lsp/bin/cif_lsp",
                },
                filetypes = { "cif" },
                root_markers = { ".git" },

                -- Also attach to standalone CIF files outside Git repositories.
                workspace_required = false,
                init_options = {
                    dictionaryPaths = {
                        "/home/jaro/projects/cif_parser/externals/cod-tools/tests/inputs/cif_core.dic",
                    },
                },
            })

            vim.lsp.config("texlab", {
                settings = {
                    texlab = {
                        build = {
                            executable = "latexmk",
                            args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
                            onSave = false,
                            forwardSearchAfter = false,
                        },
                        hover = {
                            symbols = "image",
                        },
                    },
                },
            })

            vim.lsp.config("rust_analyzer", {
                cmd = { "rustup", "run", "stable", "rust-analyzer" },
            })

            vim.lsp.config("dafny", {
                cmd = {
                    vim.fn.expand("~/projects/dafny/Scripts/dafny"),
                    "server",
                    "--documents:verify=onsave",
                    "--verifier:gutterStatus=true",
                },
            })

            vim.lsp.enable({
                "lua_ls",
                "clangd",
                "basedpyright",
                "perlpls",
                "ada_ls",
                "cif_ada",
                "texlab",
                "rust_analyzer",
                "dafny",
            })

            local lsp_group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true })
            vim.api.nvim_create_autocmd("LspAttach", {
                group = lsp_group,
                callback = function(event)
                    local opts = { buffer = event.buf }
                    vim.keymap.set("n", "K", vim.lsp.buf.hover, vim.tbl_extend("force", opts, {
                        desc = "LSP hover",
                    }))
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, vim.tbl_extend("force", opts, {
                        desc = "Go to declaration",
                    }))
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, {
                        desc = "Go to definition",
                    }))
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, vim.tbl_extend("force", opts, {
                        desc = "Go to implementation",
                    }))
                    vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, vim.tbl_extend("force", opts, {
                        desc = "Rename symbol",
                    }))
                    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, {
                        desc = "Code action",
                    }))
                    vim.keymap.set("n", "<leader>cf", function()
                        vim.lsp.buf.format({ async = true })
                    end, vim.tbl_extend("force", opts, {
                        desc = "Format buffer",
                    }))
                end,
            })

            vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, {
                desc = "Show diagnostics in floating window",
            })
            vim.keymap.set("n", "[d", function()
                vim.diagnostic.jump({ count = -1 })
            end, { desc = "Previous diagnostic" })
            vim.keymap.set("n", "]d", function()
                vim.diagnostic.jump({ count = 1 })
            end, { desc = "Next diagnostic" })
            vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, {
                desc = "Diagnostics list",
            })

            vim.diagnostic.config({
                virtual_text = true,
                signs = true,
                underline = true,
                severity_sort = true,
                float = {
                    border = "rounded",
                    source = "always",
                },
            })
        end,
    },
}

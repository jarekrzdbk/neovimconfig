local function prompt_path(dap, prompt, default)
    local ok, path = pcall(vim.fn.input, {
        prompt = prompt,
        default = default,
        completion = "file",
    })
    if not ok or path == "" then
        return dap.ABORT
    end
    return vim.fs.normalize(path)
end

local function python_launch(config)
    -- MAVSim chapters import sibling packages from the project root.
    local file = vim.fn.expand("%:p")
    local root, chapter = file:match("^(.+)/launch_files/(chap%d+)%.py$")
    if root then
        return vim.tbl_extend("force", config, { cwd = root, module = "launch_files." .. chapter })
    end
    return vim.tbl_extend("force", config, { cwd = vim.fn.getcwd(), program = file })
end

return {
    "mfussenegger/nvim-dap",
    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
        "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
        local dap = require("dap")
        local dapui = require("dapui")

        dapui.setup()
        require("nvim-dap-virtual-text").setup()

        vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
        vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "Visual" })

        dap.listeners.before.attach.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.launch.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated.dapui_config = function()
            dapui.close()
        end
        dap.listeners.before.event_exited.dapui_config = function()
            dapui.close()
        end

        vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: Start/continue" })
        vim.keymap.set("n", "<F8>", dap.step_over, { desc = "Debug: Step over" })
        vim.keymap.set("n", "<F7>", dap.step_into, { desc = "Debug: Step into" })
        vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step out" })
        vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
        vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Start/continue" })
        vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Run last configuration" })
        vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "Open REPL" })
        vim.keymap.set("n", "<leader>dt", dap.terminate, { desc = "Terminate" })
        vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Toggle debug UI" })

        local last_args = { c = "", perl = "", python = "" }
        local function prompt_args(language)
            return function()
                local ok, input = pcall(vim.fn.input, {
                    prompt = ("Arguments for %s: "):format(language),
                    default = last_args[language],
                    completion = "file",
                })
                if not ok then
                    return dap.ABORT
                end

                last_args[language] = input
                return require("dap.utils").splitstr(input)
            end
        end

        dap.adapters.python = {
            type = "executable",
            command = "debugpy-adapter",
        }

        dap.configurations.python = {
            setmetatable({
                type = "python",
                name = "Python: current file + arguments",
                request = "launch",
                python = function()
                    return require("util.python").executable(vim.fn.expand("%:p:h"))
                end,
                args = prompt_args("python"),
                console = "integratedTerminal",
            }, { __call = python_launch }),
        }

        dap.adapters.perl = {
            type = "executable",
            command = "bash",
            args = { vim.fn.expand("~/.local/bin/start_language_server.sh") },
        }

        dap.configurations.perl = {
            {
                type = "perl",
                name = "Perl: current file + arguments",
                request = "launch",
                program = "${file}",
                cwd = "${workspaceFolder}",
                args = prompt_args("perl"),
                stopOnEntry = true,
                reloadModules = true,
            },
            {
                type = "perl",
                name = "Perl: select program + arguments",
                request = "launch",
                program = function()
                    local current = vim.api.nvim_buf_get_name(0)
                    local default = current ~= "" and current or (vim.fn.getcwd() .. "/")
                    return prompt_path(dap, "Perl program: ", default)
                end,
                cwd = "${workspaceFolder}",
                args = prompt_args("perl"),
                stopOnEntry = true,
                reloadModules = true,
            },
        }

        dap.adapters.gdb = {
            type = "executable",
            command = "gdb",
            args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
        }

        dap.configurations.c = {
            {
                name = "C/C++: launch executable + arguments",
                type = "gdb",
                request = "launch",
                program = function()
                    return prompt_path(dap, "Executable: ", vim.fn.getcwd() .. "/")
                end,
                cwd = "${workspaceFolder}",
                args = prompt_args("c"),
                stopAtBeginningOfMainSubprogram = false,
            },
            {
                name = "C/C++: attach to process",
                type = "gdb",
                request = "attach",
                program = function()
                    return prompt_path(dap, "Executable: ", vim.fn.getcwd() .. "/")
                end,
                pid = function()
                    local filter = vim.fn.input("Executable name (optional filter): ")
                    return require("dap.utils").pick_process({ filter = filter })
                end,
                cwd = "${workspaceFolder}",
            },
        }

        dap.configurations.cpp = dap.configurations.c
    end,
}

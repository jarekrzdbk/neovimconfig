local M = {}

-- Keep the language server and the debugged program on the same interpreter.
function M.executable(directory)
    local active = vim.env.VIRTUAL_ENV or vim.env.CONDA_PREFIX
    if active and vim.fn.executable(active .. "/bin/python") == 1 then
        return active .. "/bin/python"
    end

    local python = vim.fs.find({ ".venv/bin/python", "venv/bin/python" }, {
        path = directory or vim.fn.getcwd(),
        upward = true,
        type = "file",
    })[1]
    if python and vim.fn.executable(python) == 1 then
        return python
    end

    return vim.fn.executable("python3") == 1 and vim.fn.exepath("python3") or vim.fn.exepath("python")
end

return M

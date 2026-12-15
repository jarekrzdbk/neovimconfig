-- The built-in Ada ftplugin maps <Leader>aj/al in Insert mode. With Space as
-- leader, every typed space waits for timeoutlen to rule out those shortcuts.
-- Keep the Normal-mode tag shortcuts; Insert mode should insert text promptly.
for _, lhs in ipairs({ "<leader>aj", "<leader>al" }) do
    pcall(vim.keymap.del, "i", lhs, { buffer = true })
end

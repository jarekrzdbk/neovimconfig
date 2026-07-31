vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.clipboard:append("unnamedplus")
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.spelllang = "en_us"
vim.opt.spell = false
vim.opt.updatetime = 250
vim.opt.timeoutlen = 500

vim.opt.listchars = {
  tab = "▸-",
  trail = "•",
  space = "·",
  precedes = "«",
  extends = "»",
  nbsp = "␣",
}
vim.opt.list = true
vim.opt.signcolumn = "yes"
vim.opt.fillchars = {
  foldopen = "",
  foldclose = "",
  -- fold = "⸱",
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}

vim.opt.autoindent = true

if vim.fn.has("nvim-0.10") == 1 then
  vim.opt.smoothscroll = true
end

-- Folding
vim.opt.foldlevel = 99
vim.opt.foldtext = "v:lua.require'util'.ui.foldtext()"

if vim.fn.has("nvim-0.9.0") == 1 then
  vim.opt.statuscolumn = [[%!v:lua.require'util'.ui.statuscolumn()]]
end

-- HACK: causes freezes on <= 0.9, so only enable on >= 0.10 for now
if vim.fn.has("nvim-0.10") == 1 then
  vim.opt.foldmethod = "expr"
  vim.opt.foldexpr = "v:lua.require'util'.ui.foldexpr()"
else
  vim.opt.foldmethod = "indent"
end

local text_group = vim.api.nvim_create_augroup("text_options", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = text_group,
  pattern = { "bib", "gitcommit", "markdown", "plaintex", "text", "tex" },
  callback = function()
    vim.opt_local.spell = true
  end,
})

vim.keymap.set("x", "<leader>t", ":retab!<CR>", { silent = true, desc = "Retab selection" })

-- Move directly between visible windows without the extra <C-w> prefix.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focus window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focus window below" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focus window above" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus window right" })

vim.keymap.set("n", "<leader>ww", function()
  local current = vim.api.nvim_get_current_win()
  local choices = {}

  for index, window in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buffer = vim.api.nvim_win_get_buf(window)
    local name = vim.api.nvim_buf_get_name(buffer)
    if name == "" then
      name = "[No Name]"
    else
      name = vim.fn.fnamemodify(name, ":~:.")
    end

    choices[index] = {
      window = window,
      label = string.format("%s%d: %s", window == current and "* " or "  ", index, name),
    }
  end

  if #choices < 2 then
    vim.notify("Only one window is open")
    return
  end

  vim.ui.select(choices, {
    prompt = "Select window",
    format_item = function(choice)
      return choice.label
    end,
  }, function(choice)
    if choice and vim.api.nvim_win_is_valid(choice.window) then
      vim.api.nvim_set_current_win(choice.window)
    end
  end)
end, { desc = "Select window" })

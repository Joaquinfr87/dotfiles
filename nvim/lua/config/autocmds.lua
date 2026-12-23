-- Autocmds propios
local highlight_yank = vim.api.nvim_create_augroup("HighlightYank", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = highlight_yank,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

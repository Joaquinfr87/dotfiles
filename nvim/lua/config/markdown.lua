-- Ajustes para archivos Markdown
local markdown_group = vim.api.nvim_create_augroup("Markdown", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = markdown_group,
  pattern = "markdown",
  desc = "Markdown: spellcheck, conceal and literal backticks",
  callback = function()
    -- Corrector ortografico en espanol e ingles (solo en este buffer)
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "es,en_us"

    -- Ver la sintaxis tal cual (1 oculta parte, 2 casi toda)
    vim.opt_local.conceallevel = 0

    -- En Markdown los backticks se escriben literales:
    -- mini.pairs los emparejaria y estorbaria en bloques ```
    vim.keymap.set("i", "`", "`", { buffer = true, desc = "Insert backtick literally" })
  end,
})

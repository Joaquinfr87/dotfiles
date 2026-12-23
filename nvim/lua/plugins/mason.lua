-- Gestor de servidores LSP y herramientas externas
vim.pack.add({
    {src = "https://github.com/williamboman/mason.nvim",
    name = "mason.nvim"},
})

require("mason").setup()

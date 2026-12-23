-- Resaltado y analisis de sintaxis con Tree-sitter
vim.pack.add({
    {src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter"},
})

require("nvim-treesitter").install({
    "lua",
    "markdown",
    "markdown_inline",
    "typescript",
    "javascript",
    "rust",
    "php",
})

vim.api.nvim_create_autocmd("FileType", {
    pattern= { "lua","markdown","typescript",
    "javascript","json","rust", "php"},
    callback = function()
        vim.treesitter.start()
    end,
})


-- Menu flotante de atajos
vim.pack.add({
    { src = "https://github.com/folke/which-key.nvim",
    name = "which-key.nvim"},
})

require("which-key").setup({
    preset = "modern",
    delay = 100,
    win = {
        border = "single"
    },
})

require("which-key").add({
    {"<leader>f", group = "Find"},
    {"<leader>h", group = "Git hunks"},
    {"<leader>l", group = "LSP"},
    {"<leader>m", group = "Messages"},
    {"<leader>b", group = "Buffers"},
    {"<leader>n", group = "Notes"},
    {"<leader>t", group = "Toggle"},
    {"<leader>a", group = "Agent"},
    {"<leader>p", group = "Session"},
})


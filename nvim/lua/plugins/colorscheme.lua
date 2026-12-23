-- Colorscheme: gruvbox
vim.pack.add({
    {src = "https://github.com/ellisonleao/gruvbox.nvim", name
    = "gruvbox.nvim"},})

vim.o.background = "dark"
    require("gruvbox").setup({
        transparent_mode = true,
    })
vim.cmd.colorscheme("gruvbox")

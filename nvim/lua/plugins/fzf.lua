-- Busqueda rapida de archivos y texto
vim.pack.add({
    {src = "https://github.com/ibhagwan/fzf-lua",
    name = "fzf-lua" },
})

require("fzf-lua").setup({
    ui_select = {}, -- usar fzf-lua como selector de vim.ui.select
    buffers = {
        sort_lastused = false,
        show_unloaded = false,
        prompt = "Buffers❯ ",
        _headers = {},
        fzf_opts = {
            ["--header-first"] = true,
            ["--header"] = "% actual  # alternativo  a visible  h oculto\n= solo lectura  + cambios",
        },
    },
    winopts = {
        preview = { 
        layout= "horizontal", --horizontal
        horizontal = "right:50%",
        vertical = "down:45%",
    },
},
keymap = {
    builtin = {
        true, -- conservar los atajos por defecto
        ["<C-d>"] = "preview-half-page-down",
        ["<C-u>"] = "preview-half-page-up",
        ["<C-f>"] = "preview-page-down",
        ["<C-b>"] = "preview-page-up",
    },
    fzf = {
        true,
        ["ctrl-n"] = "down",
        ["ctrl-p"] = "up",
        ["ctrl-d"] = "preview-half-page-down",
        ["ctrl-u"] = "preview-half-page-up",
        ["ctrl-f"] = "preview-page-down",
        ["ctrl-b"] = "preview-page-up",
    },
},
})

-- Senales de cambios de Git en los buffers
vim.pack.add({
    {src = "https://github.com/lewis6991/gitsigns.nvim",
    name = "gitsigns.nvim" },
})

require("gitsigns").setup({
    numhl = true,
    linehl = true,
    word_diff = true,
    current_line_blame = true,
    current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        delay = 500,
    },
    preview_config = {
        border = "single",
    },
on_attach = function(bufnr)
    local gs = require("gitsigns")

    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    map("n", "]c", function() gs.nav_hunk("next") end, "Next git hunk")
    map("n", "[c", function() gs.nav_hunk("prev") end, "Previous git hunk")

    map("n", "<leader>hp", gs.preview_hunk, "Preview git hunk")
    map("n", "<leader>hs", gs.stage_hunk, "Stage git hunk")
    map("n", "<leader>hr", gs.reset_hunk, "Reset git hunk")
    map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame git line")
    map("n", "<leader>hd", gs.toggle_deleted, "Toggle deleted lines")
  end,
})

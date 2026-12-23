vim.pack.add({
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
    { src = "https://github.com/stevearc/oil.nvim" },
})

require("nvim-web-devicons").setup({})

require("oil").setup({
    default_file_explorer = true,
    columns = {
        "icon",
        { "size", align = "right", highlight = "Comment" },
    },
    prompt_save_on_select_new_entry = true,
    skip_confirm_for_deletion = false,
    view_options = {
        show_hidden = false,
        natural_order = true,
    },
})

-- Show each entry's mtime at the right edge, only when there is room.
local mtime_ns = vim.api.nvim_create_namespace("oil_mtime_right")

local function refresh_oil_mtime(bufnr)
    if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].filetype ~= "oil" then
        return
    end

    vim.api.nvim_buf_clear_namespace(bufnr, mtime_ns, 0, -1)

    if vim.bo[bufnr].modified then
        return
    end

    local win = vim.fn.bufwinid(bufnr)
    if win == -1 then
        return
    end
    local wininfo = vim.fn.getwininfo(win)[1]
    local available = wininfo.width - wininfo.textoff
    local oil = require("oil")
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

    for lnum, line in ipairs(lines) do
        local entry = oil.get_entry_on_line(bufnr, lnum)
        local stat = entry and entry.meta and entry.meta.stat
        if stat and entry.name ~= ".." then
            local date = vim.fn.strftime("%m/%d/%y %H:%M", stat.mtime.sec)
            local line_width = vim.api.nvim_strwidth(line)
            local date_width = vim.api.nvim_strwidth(date)
            if line_width + 2 + date_width <= available then
                vim.api.nvim_buf_set_extmark(bufnr, mtime_ns, lnum - 1, 0, {
                    virt_text = { { date, "Comment" } },
                    virt_text_pos = "eol_right_align",
                })
            end
        end
    end
end

local oil_view = require("oil.view")
local render_buffer_async = oil_view.render_buffer_async

oil_view.render_buffer_async = function(bufnr, opts, callback)
    if bufnr == 0 then
        bufnr = vim.api.nvim_get_current_buf()
    end
    return render_buffer_async(bufnr, opts, function(err)
        if err then
            if callback then
                callback(err)
            else
                error(err)
            end
            return
        end
        refresh_oil_mtime(bufnr)
        if callback then
            callback()
        end
    end)
end

local oil_mtime_group = vim.api.nvim_create_augroup("OilMtimeRight", { clear = true })

vim.api.nvim_create_autocmd("BufWinEnter", {
    group = oil_mtime_group,
    callback = function(args)
        if vim.bo[args.buf].filetype == "oil" then
            vim.schedule(function()
                refresh_oil_mtime(args.buf)
            end)
        end
    end,
})

vim.api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
    group = oil_mtime_group,
    callback = function()
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            local bufnr = vim.api.nvim_win_get_buf(win)
            if vim.bo[bufnr].filetype == "oil" then
                refresh_oil_mtime(bufnr)
            end
        end
    end,
})

vim.keymap.set("n", "<leader>e", "<cmd>Oil<Cr>", {
    desc = "Open file explorer",
})

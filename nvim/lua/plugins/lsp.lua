-- LSP nativo + configuraciones de nvim-lspconfig
vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig", name = "nvim-lspconfig" },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { library = { vim.env.VIMRUNTIME } },
      diagnostics = { globals = { "vim" } },
    },
  },
})

vim.lsp.enable({
  "lua_ls",
  "vtsls",
  "jsonls",
  "rust_analyzer",
})

-- Diagnósticos: iconos en la columna lateral, sin mensajes automáticos
vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.HINT] = "",
    },
  },
  underline = true,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then return end

    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    map("n", "<leader>ld", "<cmd>FzfLua lsp_definitions<cr>", "Go to definition")
    map("n", "<leader>lD", "<cmd>FzfLua lsp_declarations<cr>", "Go to declaration")
    map("n", "<leader>lh", vim.lsp.buf.hover, "Show hover")
    map("n", "<leader>lr", "<cmd>FzfLua lsp_references<cr>", "Find references")
    map("n", "<leader>le", vim.diagnostic.open_float, "Show diagnostics")
    map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
    map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
    map("n", "<leader>la", "<cmd>FzfLua lsp_code_actions<cr>", "Code action")
    map("n", "<leader>ln", vim.lsp.buf.rename, "Rename symbol")
    map("n", "<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
    map("n", "<leader>li", "<cmd>FzfLua lsp_implementations<cr>", "Find implementations")
    map("n", "<leader>lt", "<cmd>FzfLua lsp_typedefs<cr>", "Find type definitions")
    map("n", "<leader>ls", "<cmd>FzfLua lsp_document_symbols<cr>", "Document symbols")
    map("n", "<leader>lS", "<cmd>FzfLua lsp_workspace_symbols<cr>", "Workspace symbols")
    map("n", "<leader>lc", "<cmd>FzfLua lsp_incoming_calls<cr>", "Incoming calls")
    map("n", "<leader>lC", "<cmd>FzfLua lsp_outgoing_calls<cr>", "Outgoing calls")
    map("n", "<leader>lE", "<cmd>FzfLua diagnostics_document<cr>", "Document diagnostics")
    map("n", "<leader>lW", "<cmd>FzfLua diagnostics_workspace<cr>", "Workspace diagnostics")
  end,
})

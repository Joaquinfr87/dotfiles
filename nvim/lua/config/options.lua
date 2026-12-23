-- ~/.config/nvim/lua/config/options.lua

-- Tecla lide: espacio
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Apariencia
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes" -- reserva la columna de signos (git/LSP mas adelante)
vim.opt.scrolloff = 8
vim.opt.wrap = true
vim.opt.linebreak = true

-- Portapapeles del sistema: solo si hay un proveedor disponible (Wayland
-- wl-copy en escritorio). En SSH/servidor sin Wayland se deja desactivado.
local has_wayland_clipboard = vim.env.WAYLAND_DISPLAY ~= nil
  and vim.fn.executable("wl-copy") == 1
if has_wayland_clipboard and not vim.env.SSH_CONNECTION then
  vim.opt.clipboard = "unnamedplus"
else
  vim.opt.clipboard = ""
end

-- Raton
vim.opt.mouse = "a"

-- Busqueda
vim.opt.ignorecase = true
vim.opt.smartcase = true --si escribes mayusculas, distingue

-- tabulacion: 4 espacios
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

-- Ventanas
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Undo persistente entre sesiones
vim.opt.undofile = true

-- Tiempo de espera (ms) triggers como diagnosticos o CursorHold
vim.opt.updatetime = 250

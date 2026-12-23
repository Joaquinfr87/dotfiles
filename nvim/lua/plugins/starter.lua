-- Pantalla de inicio con mini.starter
vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.starter", name = "mini.starter" },
})

local starter = require("mini.starter")

-- Logo: QUINVIM unido en una sola palabra grande con bloques
local big_letters = {
  Q = {
    " ██████╗ ",
    "██╔═══██╗",
    "██║   ██║",
    "██║▄▄ ██║",
    "╚██████╔╝",
    " ╚══▀▀═╝ ",
  },
  U = {
    "██╗   ██╗",
    "██║   ██║",
    "██║   ██║",
    "██║   ██║",
    "╚██████╔╝",
    " ╚═════╝ ",
  },
  I = {
    "██╗",
    "██║",
    "██║",
    "██║",
    "██║",
    "╚═╝",
  },
  N = {
    "███╗   ██╗",
    "████╗  ██║",
    "██╔██╗ ██║",
    "██║╚██╗██║",
    "██║ ╚████║",
    "╚═╝  ╚═══╝",
  },
  V = {
    "██╗   ██╗",
    "██║   ██║",
    "██║   ██║",
    "╚██╗ ██╔╝",
    " ╚████╔╝ ",
    "  ╚══╝   ",
  },
  M = {
    "███╗   ███╗",
    "████╗ ████║",
    "██╔████╔██║",
    "██║╚██╔╝██║",
    "██║ ╚═╝ ██║",
    "╚═╝     ╚═╝",
  },
}

local big_order = { "Q", "U", "I", "N", "V", "I", "M" }
local big_gap = 1

-- Paleta Gruvbox viva para todo el logo QUINVIM
local quin_palette = {
  "#fe8019",
  "#fabd2f",
  "#b8bb26",
  "#8ec07c",
  "#83a598",
  "#d3869b",
  "#fb4934",
}

local function hex_to_rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

local function rgb_to_hex(r, g, b)
  return string.format("#%02x%02x%02x", math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5))
end

local function color_at(palette, phase)
  local n = #palette
  local p = phase % n
  local idx = math.floor(p) + 1
  local next_idx = (idx % n) + 1
  local t = p - math.floor(p)
  local r1, g1, b1 = hex_to_rgb(palette[idx])
  local r2, g2, b2 = hex_to_rgb(palette[next_idx])
  return rgb_to_hex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
end

local function apply_colors(phase)
  for i = 1, #big_order do
    vim.api.nvim_set_hl(0, "QuinLogo" .. i, { fg = color_at(quin_palette, phase + (i - 1)) })
  end
  vim.api.nvim_set_hl(0, "QuinKey", { fg = "#fabd2f" })
  vim.api.nvim_set_hl(0, "QuinDesc", { fg = "#d5c4a1" })
  vim.api.nvim_set_hl(0, "QuinFooter", { fg = "#928374" })
end

apply_colors(0)

-- Keymaps esenciales mostrados como referencia en la pantalla de inicio
local keymaps = {
  { "<Space>ff", "Find files" },
  { "<Space>fg", "Search text" },
  { "<Space>e", "File explorer" },
  { "<Space>w", "Save file" },
  { "<Space>q", "Close file" },
  { "<Space>bb", "Buffers" },
  { "<Space>ps", "Save session" },
  { "<Space>pl", "Load session" },
}

local footer_text = "<Space>fk  Search all keymaps  ·  Ctrl-c close"

local key_gap = 2
local col_gap = 3

local function row_width(letters, order, row, gap)
  local width = 0
  for i, letter in ipairs(order) do
    width = width + vim.fn.strdisplaywidth(letters[letter][row])
    if i < #order then
      width = width + gap
    end
  end
  return width
end

local function layout_hook(content, buf_id)
  local dummy_unit
  for _, line in ipairs(content) do
    for _, unit in ipairs(line) do
      if unit.type == "item" then
        dummy_unit = unit
      end
    end
  end
  if dummy_unit then
    dummy_unit.string = ""
    dummy_unit.hl = nil
  end

  local win_id = vim.fn.bufwinid(buf_id)
  local win_width = (win_id ~= -1 and vim.api.nvim_win_get_width(win_id)) or 80
  local win_height = (win_id ~= -1 and vim.api.nvim_win_get_height(win_id)) or 24

  local key_width = 0
  local desc_width = 0
  for _, entry in ipairs(keymaps) do
    key_width = math.max(key_width, vim.fn.strdisplaywidth(entry[1]))
    desc_width = math.max(desc_width, vim.fn.strdisplaywidth(entry[2]))
  end

  local cell_width = key_width + key_gap + desc_width
  local function table_width(cols)
    return cols * cell_width + (cols - 1) * col_gap
  end

  local cols = 2
  for _, candidate in ipairs({ 4, 3 }) do
    if win_width - 2 >= table_width(candidate) then
      cols = candidate
      break
    end
  end

  -- Limitar filas en ventanas bajas para que el logo no se corte
  local rows_allowed = math.max(1, win_height - 10)
  local entries = {}
  for i = 1, math.min(#keymaps, cols * rows_allowed) do
    entries[i] = keymaps[i]
  end
  local rows = math.ceil(#entries / cols)

  local big_width = row_width(big_letters, big_order, 1, big_gap)
  local footer_width = vim.fn.strdisplaywidth(footer_text)
  local block_width = math.max(big_width, table_width(cols), footer_width)

  local lines = {}

  local big_pad = string.rep(" ", math.max(math.floor((block_width - big_width) / 2), 0))
  for row = 1, 6 do
    local units = { { string = big_pad, type = "logo", hl = nil } }
    for i, letter in ipairs(big_order) do
      if i > 1 then
        units[#units + 1] = { string = string.rep(" ", big_gap), type = "logo", hl = nil }
      end
      units[#units + 1] = {
        string = big_letters[letter][row],
        type = "logo",
        hl = "QuinLogo" .. i,
      }
    end
    lines[#lines + 1] = units
  end

  -- Linea en blanco con el item dummy: el cursor queda aqui sin resaltar nada
  lines[#lines + 1] = { dummy_unit }
  lines[#lines + 1] = { { string = "", type = "empty", hl = nil } }

  for row = 1, rows do
    local units = {}
    for col = 1, cols do
      local idx = (col - 1) * rows + row
      local entry = entries[idx]
      local key = entry and entry[1] or ""
      local desc = entry and entry[2] or ""

      units[#units + 1] = {
        string = string.format("%-" .. key_width .. "s", key),
        type = "keymap",
        hl = "QuinKey",
      }
      units[#units + 1] = { string = string.rep(" ", key_gap), type = "keymap", hl = nil }

      local padded = string.format("%-" .. desc_width .. "s", desc)
      if col < cols then
        padded = padded .. string.rep(" ", col_gap)
      end
      units[#units + 1] = { string = padded, type = "keymap", hl = "QuinDesc" }
    end
    lines[#lines + 1] = units
  end

  lines[#lines + 1] = { { string = "", type = "empty", hl = nil } }

  local footer_pad = string.rep(" ", math.max(math.floor((block_width - footer_width) / 2), 0))
  lines[#lines + 1] = {
    { string = footer_pad, type = "footer", hl = nil },
    { string = footer_text, type = "footer", hl = "QuinFooter" },
  }

  return lines
end

-- Rellena el buffer hasta ocupar toda la ventana para que el fondo animado
-- pueda dibujar en cualquier celda libre (mini.starter refresca en VimResized).
local function canvas_hook(content, buf_id)
  local win_id = vim.fn.bufwinid(buf_id)
  if win_id < 0 then
    return content
  end
  local width = vim.api.nvim_win_get_width(win_id)
  local height = vim.api.nvim_win_get_height(win_id)

  local lines = {}
  for _, units in ipairs(content) do
    local line_width = 0
    for _, unit in ipairs(units) do
      line_width = line_width + vim.fn.strdisplaywidth(unit.string or "")
    end
    local out = {}
    for _, unit in ipairs(units) do
      out[#out + 1] = unit
    end
    if line_width < width then
      out[#out + 1] = { string = string.rep(" ", width - line_width), type = "empty", hl = nil }
    end
    lines[#lines + 1] = out
  end
  for _ = #lines + 1, height do
    lines[#lines + 1] = { { string = string.rep(" ", width), type = "empty", hl = nil } }
  end
  return lines
end

starter.setup({
  header = "",
  footer = "",
  items = {
    { name = "", action = function() end, section = "" },
  },
  content_hooks = {
    layout_hook,
    starter.gen_hook.aligning("center", "center"),
    canvas_hook,
  },
})

local starter_bg = require("config.starter_bg")
local bg_mode = vim.g.quin_starter_bg_mode or "doomfire"
starter_bg.setup({ mode = bg_mode }) -- "matrix" | "doomfire" | "none"

-- Animacion suave de colores y fondo animado mientras el starter esta visible
local timer = vim.uv.new_timer()
local phase = 0
local running = false

local function stop_animation()
  if running then
    running = false
    timer:stop()
  end
  starter_bg.stop()
end

local function step()
  if vim.bo.filetype ~= "ministarter" then
    stop_animation()
    return
  end
  phase = phase + 0.03
  apply_colors(phase)
  starter_bg.tick()
  pcall(vim.cmd, "redraw")
end

local function start_animation()
  phase = 0
  apply_colors(phase)
  starter_bg.start(vim.api.nvim_get_current_buf())
  if not running then
    running = true
    timer:start(0, 110, vim.schedule_wrap(function()
      pcall(step)
    end))
  end
end

local logo_group = vim.api.nvim_create_augroup("QuinStarterLogo", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = logo_group,
  pattern = "MiniStarterOpened",
  callback = start_animation,
})
vim.api.nvim_create_autocmd("ColorScheme", {
  group = logo_group,
  callback = function()
    apply_colors(phase)
    starter_bg.define_highlights()
  end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = logo_group,
  callback = stop_animation,
})

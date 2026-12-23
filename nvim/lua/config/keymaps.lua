-- Atajos de teclado
local map = vim.keymap.set

-- "n" modo normal, tecla, accion guardar, descripcion
-- guardar archvo
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file"})

-- cerrar archivo
map("n", "<leader>q", "<cmd>quit<cr>", {desc = "Close file"})

-- desaparecer resaltado
map("n", "<Esc>", "<cmd>nohlsearch<cr>", {desc = "Clear search highlight"})

-- Busqueda rapida (fzf-lua)
map("n","<leader>ff","<cmd>FzfLua files<cr>", {desc = "Find files"})
map("n","<leader>fg","<cmd>FzfLua live_grep<cr>", {desc = "Search text"})
map("n","<leader>fr","<cmd>FzfLua oldfiles<cr>", {desc = "Recent files"})
map("n","<leader>fk","<cmd>FzfLua keymaps<cr>", {desc = "Search keymaps"})
map("n","<leader>fh","<cmd>FzfLua helptags<cr>", {desc = "Search help tags"})

-- Mensajes de Neovim: picker fzf y copia al portapapeles
local function get_message_lines()
  local messages = vim.fn.execute("messages")
  local lines = vim.split(messages, "\n", { plain = true })
  while #lines > 0 and lines[#lines] == "" do
    table.remove(lines)
  end
  return lines
end

local function copy_to_clipboard(text, notification)
  vim.fn.setreg("+", text)
  vim.notify(notification, vim.log.levels.INFO)
end

local function messages_picker()
  local lines = get_message_lines()
  if #lines == 0 then
    vim.notify("No messages", vim.log.levels.INFO)
    return
  end

  local entries = {}
  for i, line in ipairs(lines) do
    entries[i] = string.format("%4d: %s", i, line)
  end

  local function make_previewer()
    local previewer = require("fzf-lua.previewer.builtin").buffer_or_file:extend()
    function previewer:parse_entry(entry_str)
      local idx = tonumber(entry_str:match("^%s*(%d+):"))
      local content = {}
      for i, line in ipairs(lines) do
        content[i] = (i == idx) and { { line, "Search" } } or line
      end
      return {
        content = content,
        filetype = "text",
        title = string.format(" Messages (%d/%d) ", idx or 0, #lines),
      }
    end
    return previewer
  end

  require("fzf-lua").fzf_exec(entries, {
    prompt = "Messages> ",
    fzf_opts = { ["--multi"] = true },
    previewer = { _ctor = make_previewer },
    actions = {
      ["enter"] = function(selected)
        local picked = {}
        for _, entry in ipairs(selected or {}) do
          local idx = tonumber(entry:match("^%s*(%d+):"))
          if idx and lines[idx] then
            table.insert(picked, lines[idx])
          end
        end
        if #picked > 0 then
          local notification = #picked == 1
            and "Message copied to clipboard"
            or (#picked .. " messages copied to clipboard")
          copy_to_clipboard(table.concat(picked, "\n"), notification)
        end
      end,
    },
  })
end

map("n", "<leader>ml", messages_picker, { desc = "List messages" })
map("n", "<leader>mc", function()
  local lines = get_message_lines()
  if #lines == 0 then
    vim.notify("No messages", vim.log.levels.INFO)
    return
  end
  copy_to_clipboard(table.concat(lines, "\n"), "All messages copied to clipboard")
end, { desc = "Copy all messages" })
map("n", "<leader>bb", "<cmd>FzfLua buffers<cr>", {desc = "Find buffers"})
map("n", "<leader>bd","<cmd>bdelete<cr>",{desc = "Delete buffer"})
map("n", "<leader>bn", "<cmd>bnext<cr>", {desc = "Next buffer"})
map("n", "<leader>bp", "<cmd>bprevious<cr>", {desc = "Previous buffer"})

-- Alternar corrector ortografico (spell)
map("n", "<leader>ts", function()
  vim.wo.spell = not vim.wo.spell
  vim.notify("Spellcheck " .. (vim.wo.spell and "on" or "off"), vim.log.levels.INFO)
end, { desc = "Toggle spell" })

-- Cambiar idioma del corrector: es+en -> es -> en_us
local spell_lang_cycle = { "es,en_us", "es", "en_us" }
map("n", "<leader>tl", function()
  local current = vim.bo.spelllang
  local next_lang = spell_lang_cycle[1]
  for i, lang in ipairs(spell_lang_cycle) do
    if current == lang then
      next_lang = spell_lang_cycle[(i % #spell_lang_cycle) + 1]
      break
    end
  end
  vim.bo.spelllang = next_lang
  vim.notify("Spell language: " .. next_lang, vim.log.levels.INFO)
end, { desc = "Cycle spell language" })

-- Agente OpenCode
map({ "n", "x" }, "<leader>aa", function()
  require("opencode").ask("@this: ")
end, { desc = "Ask OpenCode" })

map({ "n", "x" }, "<leader>as", function()
  require("opencode").select()
end, { desc = "Select OpenCode action" })

map("n", "<leader>ab", function()
  require("opencode").ask("@buffer: ")
end, { desc = "Ask OpenCode about buffer" })

map("n", "<leader>ad", function()
  require("opencode").ask("@diagnostics: ")
end, { desc = "Ask OpenCode about diagnostics" })

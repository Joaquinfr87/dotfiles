-- Notas personales en ~/repos/notes (sin plugins dedicados)
local M = {}

local vault = vim.fn.expand(vim.env.NOTES_VAULT or "~/repos/notes")
local inbox = vault .. "/00-inbox"
local weekly_dir = vault .. "/weekly"
local weekly_template = vault .. "/templates/weekly-note.md"

local RG_FILES_OPTS = [[--color=never --files -g "*.md" -g "!AGENTS.md" -g "!README.md" -g "!templates/**" -g "!.git/**" -g "!.freebuff/**"]]
local FD_FILES_OPTS = [[--color=never --type f --extension md --exclude AGENTS.md --exclude README.md --exclude templates --exclude .git --exclude .freebuff]]
local RG_GREP_OPTS = [[--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g "*.md" -g "!AGENTS.md" -g "!README.md" -g "!templates/**" -g "!.git/**" -g "!.freebuff/**" -e]]

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO)
end

local function list_note_files()
  if vim.fn.isdirectory(vault) == 0 then
    return {}
  end
  local result = vim.system({
    "rg", "--files",
    "-g", "*.md",
    "-g", "!AGENTS.md",
    "-g", "!README.md",
    "-g", "!templates/**",
    "-g", "!.git/**",
    "-g", "!.freebuff/**",
  }, { cwd = vault, text = true }):wait()
  if result.code ~= 0 and result.code ~= 1 then
    notify("Could not list notes: " .. (result.stderr or ""), vim.log.levels.ERROR)
    return {}
  end
  local files = vim.split(result.stdout or "", "\n", { trimempty = true })
  table.sort(files)
  return files
end

local function next_note_id()
  local max_id = 0

  local function consider(value)
    local n = tonumber(value)
    if n and n < 100000 then
      max_id = math.max(max_id, n)
    end
  end

  for _, rel in ipairs(list_note_files()) do
    local base = vim.fn.fnamemodify(rel, ":t")
    local name_id = base:match("^(%d+)%.md$") or base:match("^(%d+)%-[a-z0-9]")
    if name_id then
      consider(name_id)
    end

    local path = vault .. "/" .. rel
    local lines = vim.fn.readfile(path, "", 20)
    if lines[1] == "---" then
      for i = 2, #lines do
        if lines[i] == "---" then
          break
        end
        local id = lines[i]:match("^id:%s*(%d+)%s*$")
        if id then
          consider(id)
        end
      end
    end
  end

  local n = max_id + 1
  while vim.uv.fs_stat(string.format("%s/%02d.md", inbox, n)) do
    n = n + 1
  end
  return string.format("%02d", n)
end

function M.new_note()
  vim.fn.mkdir(inbox, "p")
  local id = next_note_id()
  local path = string.format("%s/%s.md", inbox, id)
  local lines = {
    "---",
    "id: " .. id,
    "aliases: []",
    "tags: []",
    "date: " .. os.date("%Y-%m-%d"),
    "---",
    "",
  }

  vim.fn.writefile(lines, path)
  vim.cmd.edit(vim.fn.fnameescape(path))
  vim.api.nvim_win_set_cursor(0, { #lines, 0 })
  notify("New note: 00-inbox/" .. id .. ".md")
end

local function replace_placeholders(text, values)
  return (text:gsub("{{([%w%-]+)}}", function(key)
    return values[key]
  end))
end

function M.weekly_note()
  vim.fn.mkdir(weekly_dir, "p")
  local week_id = vim.fn.strftime("%G-W%V")
  local path = weekly_dir .. "/" .. week_id .. ".md"

  if vim.uv.fs_stat(path) == nil then
    local lines
    if vim.uv.fs_stat(weekly_template) then
      lines = vim.fn.readfile(weekly_template)
    else
      lines = {
        "---",
        "id: {{week-id}}",
        "aliases: []",
        "tags:",
        "  - weekly",
        "week: {{week-number}}",
        "year: {{year}}",
        "date: {{date}}",
        "---",
        "",
        "# Semana {{week-number}} - {{year}}",
        "",
      }
    end

    local values = {
      ["week-id"] = week_id,
      ["week-number"] = vim.fn.strftime("%V"),
      ["year"] = vim.fn.strftime("%G"),
      ["date"] = os.date("%Y-%m-%d"),
    }
    for i, line in ipairs(lines) do
      lines[i] = replace_placeholders(line, values)
    end
    vim.fn.writefile(lines, path)
  end

  vim.cmd.edit(vim.fn.fnameescape(path))
  notify("Weekly note: weekly/" .. week_id .. ".md")
end

function M.find_files()
  require("fzf-lua").files({
    cwd = vault,
    prompt = "Notes❯ ",
    rg_opts = RG_FILES_OPTS,
    fd_opts = FD_FILES_OPTS,
  })
end

function M.search_text()
  require("fzf-lua").live_grep({
    cwd = vault,
    prompt = "Notes grep❯ ",
    rg_opts = RG_GREP_OPTS,
  })
end

function M.open_vault()
  require("oil").open(vault)
end

local function wiki_link_at_cursor()
  local line = vim.api.nvim_get_current_line()
  local cursor_col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local links = {}
  local start = 1

  while true do
    local s, e, inner = line:find("%[%[([^%]]+)%]%]", start)
    if not s then
      break
    end
    links[#links + 1] = { s = s, e = e, inner = inner }
    start = e + 1
  end

  if #links == 0 then
    return nil
  end
  for _, link in ipairs(links) do
    if cursor_col >= link.s and cursor_col <= link.e then
      return link.inner
    end
  end
  if #links == 1 then
    return links[1].inner
  end
  return nil
end

function M.follow_link()
  local inner = wiki_link_at_cursor()
  if not inner then
    notify("No wiki link under cursor", vim.log.levels.WARN)
    return
  end

  local target = vim.trim(inner:match("^([^|#]+)") or inner)
  target = target:gsub("%.md$", "")
  local stem = vim.fn.fnamemodify(target, ":t")
  local matches = {}

  for _, rel in ipairs(list_note_files()) do
    local base = vim.fn.fnamemodify(rel, ":t"):gsub("%.md$", "")
    if base == stem then
      matches[#matches + 1] = rel
    end
  end

  if #matches == 0 then
    notify("Note not found: " .. target, vim.log.levels.WARN)
  elseif #matches == 1 then
    vim.cmd.edit(vim.fn.fnameescape(vault .. "/" .. matches[1]))
  else
    vim.ui.select(matches, { prompt = "Open note" }, function(choice)
      if choice then
        vim.cmd.edit(vim.fn.fnameescape(vault .. "/" .. choice))
      end
    end)
  end
end

function M.backlinks()
  local stem = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":t"):gsub("%.md$", "")
  if stem == "" then
    notify("Current buffer has no file", vim.log.levels.WARN)
    return
  end

  local escaped = vim.fn.escape(stem, "\\^$.*+?()[]{}|")
  local pattern = "\\[\\[" .. escaped .. "(\\||#|\\]\\])"
  require("fzf-lua").grep({
    cwd = vault,
    search = pattern,
    no_esc = true,
    prompt = "Backlinks❯ ",
    rg_opts = RG_GREP_OPTS,
  })
end

local map = vim.keymap.set
map("n", "<leader>nf", M.find_files, { desc = "Find notes" })
map("n", "<leader>ng", M.search_text, { desc = "Search note text" })
map("n", "<leader>no", M.open_vault, { desc = "Open notes vault" })
map("n", "<leader>nn", M.new_note, { desc = "New note" })
map("n", "<leader>nw", M.weekly_note, { desc = "Open weekly note" })
map("n", "<leader>nl", M.follow_link, { desc = "Follow wiki link" })
map("n", "<leader>nb", M.backlinks, { desc = "Show backlinks" })

return M

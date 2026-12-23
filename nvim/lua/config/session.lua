-- Sesiones manuales por directorio
local M = {}

local session_dir = vim.fn.stdpath("state") .. "/sessions"

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO)
end

local function normalize_cwd(cwd)
  cwd = vim.fn.fnamemodify(cwd or vim.fn.getcwd(), ":p")
  return (cwd:gsub("/+$", ""))
end

local function session_file(cwd)
  local normalized = normalize_cwd(cwd)
  local name = normalized:gsub("/", "%%")
  if name == "" then
    name = "root"
  end
  return session_dir .. "/" .. name .. ".vim", normalized
end

function M.has_session(cwd)
  local file = session_file(cwd)
  return vim.uv.fs_stat(file) ~= nil
end

function M.save()
  local file, cwd = session_file()
  vim.fn.mkdir(session_dir, "p")
  local ok, err = pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(file))
  if ok then
    notify("Session saved: " .. cwd)
  else
    notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
  end
end

function M.load()
  local file, cwd = session_file()
  if vim.uv.fs_stat(file) == nil then
    notify("No saved session for " .. cwd, vim.log.levels.WARN)
    return
  end
  local ok, err = pcall(vim.cmd, "source " .. vim.fn.fnameescape(file))
  if ok then
    notify("Session restored: " .. cwd)
  else
    notify("Could not load session: " .. tostring(err), vim.log.levels.ERROR)
  end
end

function M.delete()
  local file, cwd = session_file()
  if vim.uv.fs_stat(file) == nil then
    notify("No saved session to delete for " .. cwd, vim.log.levels.WARN)
    return
  end
  if vim.fn.delete(file) == 0 then
    notify("Session deleted: " .. cwd)
  else
    notify("Could not delete session", vim.log.levels.ERROR)
  end
end

local map = vim.keymap.set
map("n", "<leader>ps", M.save, { desc = "Save session" })
map("n", "<leader>pl", M.load, { desc = "Load session" })
map("n", "<leader>pd", M.delete, { desc = "Delete session" })

return M

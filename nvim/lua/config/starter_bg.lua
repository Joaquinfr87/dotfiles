-- Fondo animado para mini.starter: doomfire (por defecto) o matrix, con paleta Gruvbox.
-- Se dibuja con extmarks virtuales sobre las celdas vacias del buffer, sin
-- modificar el buffer de mini.starter ni interferir con su navegacion.

local M = {}

local ns = vim.api.nvim_create_namespace("QuinStarterBg")

local config = {
  mode = "doomfire", -- "doomfire" | "matrix" | "none"
  max_fire = 16, -- intensidad del fuego Doom (mas bajo = llamas mas bajas)
}

local RAIN_GLYPHS = {
  "ｦ", "ｱ", "ｳ", "ｴ", "ｵ", "ｶ", "ｷ", "ｹ", "ｺ", "ｻ", "ｼ", "ｽ", "ｾ", "ｿ",
  "ﾀ", "ﾂ", "ﾃ", "ﾅ", "ﾆ", "ﾇ", "ﾈ", "ﾊ", "ﾋ", "ﾎ", "ﾏ", "ﾐ", "ﾑ", "ﾒ",
  "ﾓ", "ﾔ", "ﾕ", "ﾗ", "ﾘ", "ﾜ", "0", "1", "2", "3", "4", "5", "6", "7",
  "8", "9", ":", "=", "*", "+", "-", "<", ">",
}

local FIRE_LEVELS = 6
local FIRE_CHAR = "█"

local function define_highlights()
  -- Lluvia Matrix en verdes/amarillos/naranjas Gruvbox.
  vim.api.nvim_set_hl(0, "QuinRain1", { fg = "#3c3836" })
  vim.api.nvim_set_hl(0, "QuinRain2", { fg = "#504945" })
  vim.api.nvim_set_hl(0, "QuinRain3", { fg = "#98971a" })
  vim.api.nvim_set_hl(0, "QuinRain4", { fg = "#b8bb26" })
  vim.api.nvim_set_hl(0, "QuinRain5", { fg = "#8ec07c" })
  vim.api.nvim_set_hl(0, "QuinRain6", { fg = "#fabd2f" })
  vim.api.nvim_set_hl(0, "QuinRain7", { fg = "#fe8019" })

  -- Fuego Doom con la paleta calida oficial de Gruvbox dark (sin blancos
  -- chillones): bg1, neutral red, neutral orange, neutral yellow, bright
  -- yellow y fg1.
  vim.api.nvim_set_hl(0, "QuinFire1", { fg = "#3c3836" })
  vim.api.nvim_set_hl(0, "QuinFire2", { fg = "#cc241d" })
  vim.api.nvim_set_hl(0, "QuinFire3", { fg = "#d65d0e" })
  vim.api.nvim_set_hl(0, "QuinFire4", { fg = "#d79921" })
  vim.api.nvim_set_hl(0, "QuinFire5", { fg = "#fabd2f" })
  vim.api.nvim_set_hl(0, "QuinFire6", { fg = "#ebdbb2" })
end
M.define_highlights = define_highlights

local buf = nil
local active = false
local sim_w, sim_h = 0, 0
local columns = nil
local fire = nil
local line_cache = {}
local lines_key = nil
local entries = nil

local function analyze_line(line)
  local cached = line_cache[line]
  if cached then
    return cached
  end

  local runs = {}
  local col = 0
  local run_start = nil
  for _, ch in ipairs(vim.fn.split(line, "\\zs")) do
    local w = vim.fn.strdisplaywidth(ch)
    if ch == " " then
      if not run_start then
        run_start = col
      end
    else
      if run_start and col > run_start then
        runs[#runs + 1] = { run_start, col - run_start }
      end
      run_start = nil
    end
    col = col + w
  end
  if run_start and col > run_start then
    runs[#runs + 1] = { run_start, col - run_start }
  end

  cached = { runs = runs, width = col }
  line_cache[line] = cached
  return cached
end

local function new_drop(height, initial)
  local len = math.random(4, math.max(6, math.floor(height * 0.4)))
  local speed = math.random(1, 2)
  local y
  if initial then
    y = math.random(-len - height, height)
  else
    y = -len - math.random(1, math.max(1, math.floor(height * 0.5)))
  end
  return { y = y, len = len, speed = speed, tick = math.random(0, speed - 1) }
end

local function init_columns(width, height)
  columns = {}
  for c = 1, width do
    columns[c] = new_drop(height, true)
  end
end

local function step_columns(width, height)
  for c = 1, width do
    local st = columns[c]
    if st then
      st.tick = st.tick + 1
      if st.tick >= st.speed then
        st.tick = 0
        st.y = st.y + 1
        if st.y - st.len > height then
          columns[c] = new_drop(height, false)
        end
      end
    end
  end
end

local function matrix_cell(row, c0)
  local st = columns and columns[c0 + 1]
  if not st then
    return nil
  end
  local age = st.y - row
  if age < 0 or age >= st.len then
    return nil
  end

  local ch = RAIN_GLYPHS[math.random(#RAIN_GLYPHS)]
  local hl
  if age == 0 then
    hl = (math.random() < 0.6) and "QuinRain6" or "QuinRain7"
  elseif age <= 1 then
    hl = (math.random() < 0.5) and "QuinRain5" or "QuinRain4"
  elseif age >= st.len - 1 then
    hl = "QuinRain1"
  elseif age == st.len - 2 then
    hl = "QuinRain2"
  else
    local r = math.random()
    if r < 0.3 then
      hl = "QuinRain5"
    elseif r < 0.65 then
      hl = "QuinRain4"
    else
      hl = "QuinRain3"
    end
  end
  return ch, hl
end

local function fire_step(width, height)
  local bottom = fire[height]
  for c = 1, width do
    if math.random() < 0.35 then
      bottom[c] = 0
    else
      bottom[c] = math.random(1, config.max_fire)
    end
  end
  for r = height - 1, 1, -1 do
    local src_row = fire[r + 1]
    local dst_row = fire[r]
    for c = 1, width do
      local sc = c + math.random(-1, 1)
      if sc < 1 then
        sc = 1
      elseif sc > width then
        sc = width
      end
      local v = src_row[sc] - math.random(0, 3)
      if v < 0 then
        v = 0
      end
      dst_row[c] = v
    end
  end
end

local function init_fire(width, height)
  fire = {}
  for r = 1, height do
    local row = {}
    for c = 1, width do
      row[c] = 0
    end
    fire[r] = row
  end
  for _ = 1, math.min(height, config.max_fire + 4) do
    fire_step(width, height)
  end
end

local function fire_cell(row, c0)
  local row_data = fire and fire[row]
  if not row_data then
    return nil
  end
  local v = row_data[c0 + 1] or 0
  if v < 2 then
    return nil
  end
  local level = math.min(FIRE_LEVELS, math.max(1, math.ceil(v / config.max_fire * FIRE_LEVELS)))
  return FIRE_CHAR, "QuinFire" .. level
end

local function set_segment(row, start_col, chunks)
  if not start_col or not chunks or #chunks == 0 then
    return
  end
  pcall(vim.api.nvim_buf_set_extmark, buf, ns, row - 1, 0, {
    virt_text_win_col = start_col,
    virt_text = chunks,
    hl_mode = "replace",
    priority = 100,
  })
end

local function render(cell_fn, width)
  if not buf or not vim.api.nvim_buf_is_valid(buf) or not entries then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  for row = 1, #entries do
    local entry = entries[row]
    local runs = entry.runs
    local extra = entry.width < width and entry.width or nil
    local run_count = #runs + (extra and 1 or 0)
    for ri = 1, run_count do
      local s, e
      if ri <= #runs then
        s = runs[ri][1]
        e = math.min(s + runs[ri][2] - 1, width - 1)
      else
        s = extra
        e = width - 1
      end
      if s and e and e >= s then
        local seg_start, chunks, last_hl = nil, nil, nil
        for c0 = s, e do
          local ch, hl = cell_fn(row, c0)
          if ch and hl then
            if not seg_start then
              seg_start = c0
              chunks = {}
              last_hl = nil
            end
            if last_hl == hl and chunks[#chunks] then
              chunks[#chunks][1] = chunks[#chunks][1] .. ch
            else
              chunks[#chunks + 1] = { ch, hl }
              last_hl = hl
            end
          elseif seg_start then
            set_segment(row, seg_start, chunks)
            seg_start, chunks, last_hl = nil, nil, nil
          end
        end
        if seg_start then
          set_segment(row, seg_start, chunks)
        end
      end
    end
  end
end

local function update_entries(height)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, height, false)
  local key = table.concat(lines, "\n")
  if key == lines_key then
    return
  end
  lines_key = key
  entries = {}
  for i = 1, #lines do
    entries[i] = analyze_line(lines[i])
  end
end

function M.setup(opts)
  opts = opts or {}
  if opts.mode == "matrix" or opts.mode == "doomfire" or opts.mode == "none" then
    config.mode = opts.mode
  end
  if type(opts.max_fire) == "number" and opts.max_fire > 0 then
    config.max_fire = opts.max_fire
  end
  define_highlights()
end

function M.start(buf_id)
  buf = buf_id or vim.api.nvim_get_current_buf()
  active = true
  sim_w, sim_h = 0, 0
  columns = nil
  fire = nil
  line_cache = {}
  lines_key = nil
  entries = nil
  math.randomseed(os.time() + vim.fn.getpid())
  define_highlights()
  if config.mode ~= "none" then
    M.tick()
  end
end

function M.stop()
  if buf and vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.api.nvim_buf_clear_namespace, buf, ns, 0, -1)
  end
  active = false
  columns = nil
  fire = nil
  entries = nil
  lines_key = nil
end

function M.tick()
  if not active or config.mode == "none" then
    return
  end
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    active = false
    return
  end
  if vim.bo[buf].filetype ~= "ministarter" then
    M.stop()
    return
  end

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  if width <= 0 or height <= 0 then
    return
  end

  if width ~= sim_w or height ~= sim_h then
    sim_w, sim_h = width, height
    line_cache = {}
    lines_key = nil
    entries = nil
    if config.mode == "matrix" then
      init_columns(width, height)
    elseif config.mode == "doomfire" then
      init_fire(width, height)
    end
  end

  update_entries(math.min(height, vim.api.nvim_buf_line_count(buf)))
  if not entries then
    return
  end

  if config.mode == "matrix" then
    step_columns(width, height)
    render(matrix_cell, width)
  elseif config.mode == "doomfire" then
    fire_step(width, height)
    render(fire_cell, width)
  end
end

return M

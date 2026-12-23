# Contexto: configuración de Neovim de Joaquín

> Última actualización: 20 dic 2026. Este documento resume el perfil, flujo de trabajo y decisiones de la configuración de Neovim. Un agente debe leerlo antes de proponer cambios o continuar la guía.

## Perfil y flujo de trabajo

- Idioma: español. Comentarios/explicaciones en español; `desc` de los keymaps en **inglés**.
- **No escribe código profesionalmente**: los agentes escriben el código. Usa Neovim como capa de revisión, búsqueda, edición de instrucciones/guías para agentes y gestión de notas; no como IDE para programar.
- Usos principales de Neovim:
  1. Revisar rápido archivos de código: **TypeScript, Rust, JavaScript, JSON** (prioritarios); Lua para su propia configuración. PHP/Laravel y Python quedan como secundarios/opcionales.
  2. Búsqueda rápida de archivos y texto (código o no) dentro del proyecto.
  3. Crear y editar archivos **Markdown** para dar mejores instrucciones, guías y contexto a los agentes.
  4. Editar y gestionar **notas personales Markdown** en el vault `~/repos/notes` (sin plugin de Obsidian).
  5. Navegación rápida del proyecto: archivos, buffers, contenido, cambios de git, definiciones/referencias.
  6. Revisar cambios de agentes y aprender Rust de vez en cuando.
- Usa `herdr` externamente: mantiene Neovim y OpenCode en pestañas separadas. `opencode.nvim` es solo un puente para enviar contexto del editor; no sustituye su flujo de OpenCode externo.
- Tema visual: **gruvbox dark** (`ellisonleao/gruvbox.nvim`), `vim.o.background = "dark"`, `transparent_mode = true`.

### Preferencias firmes (no cambiar sin preguntar)

- **Sin autocompletado automático ni autoformateo al guardar**: le resultan ruido/molestia. Solo formateo manual con `<leader>lf`.
- **Sin tabpages ni bufferline estilo LazyVim**: buffers + splits nativos + `fzf-lua`.
- **Sin ventana de notificaciones tipo noice/trouble** (por ahora).
- **Sin plugin de Obsidian** y **sin nota diaria**: solo nota semanal en el vault; el resto lo gestiona el módulo Lua propio `config.notes`.
- **Sin `snacks.nvim`**: se consideró opcional para `opencode.nvim` y se descartó.
- **Sin `mason-lspconfig` ni `require("lspconfig").setup()` legacy**: LSP con API nativa 0.12.
- **Sin distros tipo LazyVim/NvChad**: configuración propia, modular, minimalista y basada en API nativa cuando se puede.

## Cómo trabajar en esta configuración

- Explicar brevemente el concepto y el porqué de cada opción/atajo/plugin; cambios pequeños y verificables.
- No modificar archivos de configuración sin petición explícita.
- Verificar cada cambio: `nvim --headless` o `loadfile` para sintaxis Lua, `:restart`, `:checkhealth`, `maparg`/`:nmap`, y pruebas en `/tmp/opencode` cuando aplique.
- No crear git dentro de `~/.config/nvim`: la configuración está versionada en `~/repos/dotfiles/nvim` y copiada a `~/.config/nvim`. Mantener ambas copias sincronizadas al cambiarla.
- Documentación activa en la raíz del config: `SHORTCUTS.md` (atajos y comportamiento), `AGENTS.md` (este documento) e `INSTALL.md` (prerrequisitos y puesta en marcha). Mantenerlos sincronizados al añadir/cambiar atajos, plugins o decisiones.
- Los borradores antiguos en `~/.opencode/plan/nvim-*.md` están desactualizados y no son la fuente de verdad.

## Entorno

- Debian 13 (kernel 6.12), Wayland, terminal **kitty**, shell zsh, fuente IosevkaTerm Nerd Font Mono.
- Neovim **v0.12.6** instalado con `bob` (`~/.local/share/bob/v0.12.6`), LuaJIT 2.1.
- Directorios:
  - Config: `~/.config/nvim`
  - Datos/plugins: `~/.local/share/nvim`
  - Estado: `~/.local/state/nvim` (sesiones en `~/.local/state/nvim/sessions/`)
  - Caché: `~/.cache/nvim`
- Herramientas disponibles: `rg`, `fzf`, `git` 2.47.3, `node` v22.22.2 + `npm`, `php` 8.5.12 + `composer` (herd-lite), `python3` 3.13.5, `rustc`/`cargo` 1.100.1 + `rust-analyzer` 1.100.1 (componente de rustup), `gcc`, `lazygit`, `curl`, `tar`, `make`, `unzip`, `wl-copy`, `lsof`, `pgrep`, `opencode` v2.5.1, `bob`, `tree-sitter-cli` 0.27.3 (instalado con `cargo install tree-sitter-cli`).
- `fd` puede estar como `fdfind`; existe enlace en `~/.local/bin/fd`.
- Los restos de la configuración anterior (LazyVim, Mason viejo) están fuera de la ruta activa; el config actual empezó desde cero y sin `.git`.

## Estructura actual

```text
~/.config/nvim/
├── init.lua                 -- solo require() de módulos
├── nvim-pack-lock.json      -- lockfile de vim.pack
├── AGENTS.md, SHORTCUTS.md, INSTALL.md
└── lua/
    ├── config/
    │   ├── options.lua      -- opciones base
    │   ├── keymaps.lua      -- atajos generales + mensajes, buffers, spell, OpenCode
    │   ├── autocmds.lua     -- resaltado al hacer yank
    │   ├── markdown.lua     -- ajustes FileType markdown
    │   ├── notes.lua        -- módulo de notas personales (API M)
    │   ├── session.lua      -- sesiones manuales por cwd (API M)
    │   └── starter_bg.lua   -- fondo animado Matrix/Doom fire para mini.starter
    └── plugins/
        ├── colorscheme.lua  -- gruvbox.nvim
        ├── fzf.lua          -- fzf-lua
        ├── gitsigns.lua     -- gitsigns.nvim
        ├── which-key.lua    -- which-key.nvim
        ├── treesitter.lua   -- nvim-treesitter
        ├── mason.lua        -- mason.nvim
        ├── lsp.lua          -- nvim-lspconfig + configs nativas + diagnósticos + keymaps
        ├── pairs.lua        -- mini.pairs
        ├── oil.lua          -- oil.nvim + nvim-web-devicons + mtime derecho
        ├── opencode.lua     -- opencode.nvim
        └── starter.lua      -- mini.starter (pantalla de inicio QUINVIM con fondo animado)
```

- `init.lua` carga en orden: `config.options`, `config.keymaps`, `config.autocmds`, `config.markdown`, `config.notes`, `config.session` y luego todos los `plugins.*` listados arriba.
- `keymaps.lua` usa `local map = vim.keymap.set`. Algunos atajos viven en su módulo/plugin: sesión (`session.lua`), notas (`notes.lua`), Oil, gitsigns y LSP (buffer-locales). El listado completo está en `SHORTCUTS.md`.

## Decisiones técnicas

### Gestor de plugins: `vim.pack` nativo de Neovim 0.12

- No se usa lazy.nvim, packer ni vim-plug. `vim.pack` viene integrado; no requiere bootstrap.
- Los plugins se declaran con `vim.pack.add(...)` en módulos bajo `lua/plugins/`; el lockfile `nvim-pack-lock.json` está en la raíz del config.
- No hay lazy-loading: es suficiente para un stack de ~12 plugins y coherente con la preferencia por Neovim puro.
- Actualizar: `:lua vim.pack.update()`; borrar: `:lua vim.pack.del({ "nombre" })`; diagnosticar: `:checkhealth vim.pack`.

### Plugins instalados (12 en lockfile)

| Plugin | Archivo | Papel |
|---|---|---|
| `gruvbox.nvim` | `colorscheme.lua` | Tema oscuro con `transparent_mode = true` (la transparencia real depende de kitty: `background_opacity`) |
| `fzf-lua` | `fzf.lua` | Archivos, texto (`rg`), buffers, recientes, help, keymaps, símbolos, diagnósticos, mensajes |
| `gitsigns.nvim` | `gitsigns.lua` | Revisar cambios/hunks de agentes, blame y líneas eliminadas |
| `which-key.nvim` | `which-key.lua` | Menú de descubrimiento de atajos |
| `nvim-treesitter` | `treesitter.lua` | Resaltado/estructura sintáctica local |
| `mason.nvim` | `mason.lua` | Instalar servidores LSP y herramientas externas (solo instalación) |
| `nvim-lspconfig` | `lsp.lua` | Configuraciones de servidores; la activación es con API nativa de Neovim 0.12 |
| `mini.pairs` | `pairs.lua` | Autocompletado de pares en inserción (por defecto) |
| `oil.nvim` + `nvim-web-devicons` | `oil.lua` | Explorador/gestión de archivos editable e iconos |
| `opencode.nvim` | `opencode.lua` | Puente de contexto Neovim ↔ OpenCode |
| `mini.starter` | `starter.lua` | Pantalla de inicio QUINVIM con logo, atajos esenciales y fondo animado |

### Opciones base (`lua/config/options.lua`)

Leader y localleader `" "` (espacio), `number`, `relativenumber`, `signcolumn = "yes"`, `scrolloff = 8`, `wrap = true`, `linebreak = true`, `clipboard = "unnamedplus"` solo con Wayland local y `wl-copy` (desactivado en SSH/sin Wayland), `mouse = "a"`, búsqueda `ignorecase`/`smartcase`, tabulación de 4 espacios (`expandtab`, `tabstop`, `shiftwidth`, `softtabstop`), `splitright`, `splitbelow`, `undofile`, `updatetime = 250`.

### Autocmds y Markdown

- `lua/config/autocmds.lua`: grupo `HighlightYank` con `TextYankPost` → `vim.hl.on_yank()`. Resalta `yy`/`y`/visual; no resalta `dd` porque `on_yank` ignora operadores distintos de `y`.
- `lua/config/markdown.lua`: autocmd `FileType markdown` con `spell = true`, `spelllang = "es,en_us"`, `conceallevel = 0` y keymap buffer-local de modo inserción `` ` `` → `` ` `` literal (evita que `mini.pairs` estorbe en bloques de código Markdown).
- `mini.pairs` usa configuración por defecto. Advertencia conocida: en Rust la comilla simple convive con lifetimes (`'a`); si molesta, ajustar/desactivar por filetype. No se ha hecho.
- Spell manual: `<leader>ts` alterna `vim.wo.spell` en la ventana; `<leader>tl` cicla `es,en_us → es → en_us`.

### LSP nativo

- `lua/plugins/lsp.lua` instala `nvim-lspconfig` con `vim.pack` y usa `vim.lsp.config("lua_ls", ...)` con runtime LuaJIT, `VIMRUNTIME` como librería y `diagnostics.globals = { "vim" }`.
- `vim.lsp.enable({ "lua_ls", "vtsls", "jsonls", "rust_analyzer" })`. No se usa `mason-lspconfig` ni `require("lspconfig").setup()`.
- Servidores instalados con Mason: `lua-language-server`, `vtsls`, `json-lsp`. `rust-analyzer` se instala como componente de rustup (`rustup component add rust-analyzer`), nunca con `cargo install rust-analyzer` ni duplicado en Mason.
- Diagnósticos: `virtual_text = false` (el usuario no quiere mensajes automáticos al final de línea), `signs` con iconos Nerd Font (error , warn , info , hint ), `underline = true`, `severity_sort = true`, `float = { border = "rounded", source = true }`.
- Keymaps LSP buffer-locales en `LspAttach` mediante una función local `map(mode, lhs, rhs, desc)`. Lista completa en `SHORTCUTS.md`: `<leader>l` + `d/D/h/r/e/a/n/f/i/t/s/S/c/C/E/W` y `[d`/`]d`.
- **Autocompletado y autoformato desactivados a propósito**: no se llama a `vim.lsp.completion.enable(...)`, no hay `vim.o.autocomplete`, no hay formateo al guardar. Solo `<leader>lf` formatea manualmente (`vim.lsp.buf.format({ async = true })`). Si en el futuro se pide autocompletado, activarlo en `LspAttach` es suficiente, pero no hacerlo por iniciativa propia.

### Treesitter

- `nvim-treesitter` en su rama nueva (compatible con Neovim 0.12), instalado con `vim.pack`.
- `require("nvim-treesitter").install({ "lua", "markdown", "markdown_inline", "typescript", "javascript", "rust", "php" })`.
- Autocmd `FileType` para `lua, markdown, typescript, javascript, json, rust, php` que llama a `vim.treesitter.start()`.
- Requiere `tree-sitter` CLI ≥ 0.26.1 (instalado 0.27.3 vía cargo), además de `tar`, `curl` y compilador C.
- Diferencia conceptual: Tree-sitter = sintaxis/resaltado/estructura local; LSP = semántica del proyecto/diagnósticos/hover/definiciones/referencias.

### fzf-lua

- `require("fzf-lua").setup({...})` con `ui_select = {}`: `vim.ui.select` (incluido `<leader>as` de OpenCode y el selector de wiki-links ambiguas) usa la ventana de fzf-lua.
- Preview: `winopts.preview.layout = "horizontal"` (derecha), `horizontal = "right:50%"`, `vertical = "down:45%"`; `F5` rota posiciones.
- `keymap.builtin = true` y `keymap.fzf = true` conservan los defaults y añaden mover el preview estilo Neovim: `Ctrl-d`/`Ctrl-u` media página, `Ctrl-f`/`Ctrl-b` página completa; en `fzf` también `Ctrl-n`=down y `Ctrl-p`=up.
- Picker de buffers: `sort_lastused = false` (orden fijo, no por último uso), `show_unloaded = false`, `prompt = "Buffers❯ "`, `_headers = {}` y cabecera de dos líneas vía `fzf_opts["--header-first"]` / `["--header"]`:
  `% actual  # alternativo  a visible  h oculto` / `= solo lectura  + cambios`.
  No usa `--header-lines=1` (ese era el bug inicial que trataba el buffer actual como cabecera y ordenaba por último uso).
- En `<leader>ff` los ocultos están activados por defecto (`hidden = true`); `Alt-h`/`Alt-i`/`Alt-f` dentro del picker activan ocultos/ignorados/symlinks. En `<leader>fg`, ripgrep oculta ocultos e ignorados por defecto; dentro del picker se incluyen con `Alt-h`/`Alt-i`.
- El picker de mensajes (`<leader>ml`) es un `fzf_exec` personalizado en `keymaps.lua` con preview resaltando la línea y `Enter` copiando seleccionados al portapapeles.

### which-key

- `folke/which-key.nvim`, `preset = "modern"`, `delay = 100`, `win.border = "single"`.
- Grupos registrados con `require("which-key").add(...)`: `<leader>f` Find, `<leader>h` Git hunks, `<leader>l` LSP, `<leader>m` Messages, `<leader>b` Buffers, `<leader>n` Notes, `<leader>t` Toggle, `<leader>a` Agent, `<leader>p` Session. Si se añade un prefijo nuevo, registrar el grupo aquí.
- Los keymaps buffer-locales (gitsigns/LSP) solo aparecen en el menú cuando existen (archivo en repo Git / servidor LSP adjunto).

### Gitsigns

- Config: `numhl = true`, `linehl = true`, `word_diff = true`, `current_line_blame = true` con `virt_text = true`, `virt_text_pos = "eol"`, `delay = 500`, y `preview_config = { border = "single" }`.
- Keymaps buffer-locales dentro de `on_attach`: `]c`, `[c`, `<leader>hp`, `<leader>hs`, `<leader>hr`, `<leader>hb`, `<leader>hd`. Descs en inglés.
- `hs` prepara el hunk en el índice Git (`stage_hunk`); `hr` revierte el hunk en el archivo de trabajo (`reset_hunk`); `hd` alterna líneas eliminadas; `hb` blame completo. LazyGit queda para operaciones globales.

### Oil

- `lua/plugins/oil.lua` instala `nvim-tree/nvim-web-devicons` y `stevearc/oil.nvim`, ejecuta `require("nvim-web-devicons").setup({})` y configura Oil:
  - `default_file_explorer = true`
  - `columns = { "icon", { "size", align = "right", highlight = "Comment" } }` (sin permisos ni mtime nativo; el usuario prefiere solo icono + tamaño)
  - `prompt_save_on_select_new_entry = true`
  - `skip_confirm_for_deletion = false`
  - `view_options = { show_hidden = false, natural_order = true }`
  - `delete_to_trash` no está activado (el usuario siempre trabajó sin papelera; opcional futuro).
- Atajo `<leader>e` → `<cmd>Oil<cr>` (`Open file explorer`).
- **Fecha de modificación a la derecha**: como las columnas nativas van antes del nombre, se añadió código propio en `oil.lua`:
  - namespace `oil_mtime_right`; función `refresh_oil_mtime(bufnr)` que recorre líneas con `oil.get_entry_on_line`, lee `entry.meta.stat.mtime.sec`, formatea con `strftime("%m/%d/%y %H:%M")` y solo dibuja si `line_width + 2 + date_width <= available` (`available = width - textoff`) usando `virt_text_pos = "eol_right_align"` con highlight `Comment`.
  - Omite `..` y buffers modificados.
  - Envuelve `oil.view.render_buffer_async` (monkeypatch) para refrescar los extmarks tras cada render (incluido toggle de ocultos), y añade autocmds `BufWinEnter`, `WinResized`, `VimResized` en el grupo `OilMtimeRight`.
  - Cuidado al actualizar Oil: este wrapper depende de que exista `oil.view.render_buffer_async`; si cambia la API, revisar/adaptar el wrapper y probar el render.
- Papelera opcional futura: Oil soporta FreeDesktop trash con `delete_to_trash = true` (ver `g\` o `:Oil --trash /`, restaurar moviendo desde la papelera; borrar dentro de la papelera es definitivo).

### OpenCode

- `lua/plugins/opencode.lua` instala `nickjvandyke/opencode.nvim` con `vim.pack` y `vim.g.opencode_opts = {}`. Sin `snacks.nvim`.
- Keymaps en `keymaps.lua`: `<leader>aa` (n/x) `require("opencode").ask("@this: ")`; `<leader>as` (n/x) `require("opencode").select()`; `<leader>ab` (n) `ask("@buffer: ")`; `<leader>ad` (n) `ask("@diagnostics: ")`. Descs en inglés. Grupo `<leader>a` = Agent.
- `@this` en modo normal es la posición del cursor (línea/columna); en visual es la selección; `@buffer` el buffer completo; `@diagnostics` los diagnósticos del buffer/rango.
- OpenCode lee desde disco: guardar el archivo antes de preguntar. Neovim y OpenCode deben estar en el mismo directorio/proyecto. El flujo sigue en la pestaña externa de OpenCode (herdr).
- No se han añadido operadores `go`/`goo` ni prompts directos extra; son opcionales del README.

### Sesiones (`lua/config/session.lua`)

- API `M`: `has_session(cwd)`, `save()`, `load()`, `delete()`.
- Manuales y **por directorio de trabajo (`cwd`)**, no globales. Ruta: `vim.fn.stdpath("state") .. "/sessions/<cwd normalizado con /→%>.vim"`; ejemplo `/home/joaquin/repos/proyecto` → `%home%joaquin%repos%proyecto.vim`. Una subcarpeta cuenta como otro `cwd`.
- `save` usa `mksession!`; `load` usa `source` (restaura ventanas, splits y buffers dentro del Neovim actual); `delete` borra el archivo. Avisa con `vim.notify`.
- Keymaps: `<leader>ps` Save session, `<leader>pl` Load session, `<leader>pd` Delete session. Grupo `<leader>p` = Session.
- No hay autoguardado ni autocarga.

### Pantalla de inicio (`lua/plugins/starter.lua`)

- `nvim-mini/mini.starter` instalado con `vim.pack`. Es una pantalla personalizada **sin menú accionable** (decisión explícita del usuario; antes pidió reducir los keymaps mostrados a solo 8 esenciales), ahora con fondo animado. Se abre con `nvim` sin archivo o con `:lua MiniStarter.open()`.
- Implementación: un único item dummy invisible (`name = ""`, `action = function() end`) para que mini.starter coloque el cursor sin resaltar nada; `content_hooks` con `layout_hook` + `starter.gen_hook.aligning("center", "center")` + `canvas_hook`. `layout_hook` reemplaza el contenido por líneas construidas manualmente:
  - Logo `QUINVIM` unido en una sola palabra grande de 6 filas (bloques ASCII, 7 letras con separación de 1 espacio y colores animados `QuinLogo1..7`), centrado sobre el mismo `block_width`.
  - Tabla de keymaps en 2/3/4 columnas según el ancho de ventana, recortando filas según el alto; highlights `QuinKey`, `QuinDesc`, `QuinFooter`.
  - Footer: `<Space>fk  Search all keymaps  ·  Ctrl-c close`.
  - `canvas_hook` rellena cada línea con espacios hasta el ancho de la ventana y añade filas vacías hasta el alto, para que el fondo pueda dibujar en toda la pantalla (mini.starter refresca en `VimResized`).
- Tabla `keymaps` actual con 8 entradas: `<Space>ff` Find files, `<Space>fg` Search text, `<Space>e` File explorer, `<Space>w` Save file, `<Space>q` Close file, `<Space>bb` Buffers, `<Space>ps` Save session, `<Space>pl` Load session. Si se cambian atajos importantes, actualizar esta tabla.
- Fondo animado en `lua/config/starter_bg.lua`: namespace de extmarks `QuinStarterBg`, dibuja caracteres con `virt_text_win_col` solo en celdas vacías (no modifica el buffer ni la navegación de mini.starter). Modos: `"doomfire"` (fuego Doom, por defecto), `"matrix"` (lluvia digital) y `"none"`; configurable en `starter_bg.setup({ mode = ... })` o con `vim.g.quin_starter_bg_mode`. Paletas Gruvbox: `QuinRain1..7` (verdes/amarillos/naranjas) y `QuinFire1..6` (rojos/naranjas/amarillos). Timer de 110 ms compartido con la animación del logo, que interpola `phase = phase + 0.03` cada tick. Autocmds en grupo `QuinStarterLogo`: `User MiniStarterOpened` inicia animación y fondo, `ColorScheme` reaplica colores y highlights del fondo, `VimLeavePre` detiene ambos. `step()` detiene la animación y limpia los extmarks si el filetype deja de ser `ministarter`.
- Verificado en arranque headless (modos `matrix`, `doomfire` y `none`, redibujado entre frames y cierre con `Ctrl-c`) y en ventana real de Sway/Kitty (64x27, 139 extmarks activos).

### Notas personales (`lua/config/notes.lua` + vault `~/repos/notes`)

- Sin plugin de Obsidian. Módulo Lua propio cargado desde `init.lua`, con API `M` y keymaps `<leader>n*` en el propio módulo. Grupo `<leader>n` = Notes.
- Vault por defecto: `vim.fn.expand(vim.env.NOTES_VAULT or "~/repos/notes")`. Subcarpetas usadas: `00-inbox/`, `weekly/`, `templates/weekly-note.md`.
- Búsquedas con `rg` acotadas al vault, solo `*.md`, excluyendo `AGENTS.md`, `README.md`, `templates/**`, `.git/**`, `.freebuff/**`.
- `next_note_id()`: escanea basenames numéricos (`^(%d+)%.md$` o `^(%d+)%-[a-z0-9]`) e IDs numéricos puros `id:` del frontmatter (<100000) en las primeras 20 líneas; ignora IDs legados de 10 dígitos; toma máximo + 1, salta si existe en inbox y formatea `%02d`.
- `<leader>nn` (`New note`): crea `00-inbox/NN.md` con frontmatter mínimo `id: NN`, `aliases: []`, `tags: []`, `date: YYYY-MM-DD` y línea en blanco; abre el archivo y deja el cursor al final. No pide título (lo escribirá el usuario en el cuerpo y la IA lo ajustará al clasificar).
- `<leader>nw` (`Open weekly note`): crea/abre `weekly/YYYY-Www.md` con `strftime("%G-W%V")`; si no existe, lee `templates/weekly-note.md` (o plantilla interna fallback) y reemplaza solo `{{week-id}}`, `{{week-number}}`, `{{year}}`, `{{date}}`. No hay nota diaria.
- `<leader>nf` Find notes y `<leader>ng` Search note text: fzf-lua con `cwd = vault` y prompts `Notes❯ ` / `Notes grep❯ `.
- `<leader>no` Open notes vault: `require("oil").open(vault)` (llamada perezosa).
- `<leader>nl` Follow wiki link: busca `[[...]]` en la línea, elige el que está bajo el cursor (o el único de la línea); extrae target sin alias `|`, heading `#` ni `.md`; busca por basename/stem entre notas del vault; abre si es único, `vim.ui.select` (fzf-lua) si hay varios, avisa si no existe.
- `<leader>nb` Show backlinks: toma el stem del buffer actual, escapa regex y busca con fzf-lua grep en el vault el patrón `\[\[stem(\||#|\]\])` usando `rg_opts` del módulo.
- Reglas del vault en `~/repos/notes/AGENTS.md` y `~/repos/notes/00-inbox/README.md`: toda nota nueva nace en `00-inbox/` como ID numérico puro (`01.md`, `02.md`...); excepción `weekly/`. IDs numéricos únicos y no reutilizados, estables al mover/cambiar título; al clasificar se renombra a `<ID>-<slug-descriptivo>.md` conservando el ID; slug kebab-case español sin acentos/espacios; profundidad máxima 3; enlaces wiki `[[<stem>|texto]]`; tags minúsculas sin acentos/sinónimos; no borrar notas; notas legadas conservan su ID legado y no se renombran sin migración aprobada. La IA puede mover/renombrar, completar/ajustar frontmatter, actualizar título visible/H1/`aliases`/slug y enlaces, pero **no reescribir/resumir/reformatear el cuerpo**.
- Los agentes que clasifican notas deben usar herramientas reales (inventariar con `rg --files`/`find`, leer la nota completa, buscar duplicados con `rg`, revisar enlaces con `rg -n '\[\[[^]]+\]\]'`, mover/renombrar solo con `git mv`, validar con `bash scripts/validate-vault.sh`; si una herramienta falla, detenerse y reportar, no clasificar de memoria ni solo por el nombre).
- Validación del vault (`scripts/validate-vault.sh`): los nombres numéricos puros solo se permiten en `00-inbox/`; acepta IDs numéricos/secuenciales, IDs legados `10 dígitos-4 letras` opcionalmente con `-slug`, slugs kebab-case, semana ISO `YYYY-Www` y README; para notas nuevas verifica que el `id:` del frontmatter coincida con el prefijo numérico del nombre y que no haya IDs numéricos duplicados en todo el vault. Plantillas, README y AGENTS excluidos.
- Pendiente del usuario en el repo de notas (no tocar sin que lo pida): error preexistente `ERROR sin frontmatter: infra/terminal/plannotator-herdr.md`, estado git sucio previo (borrado/modificado/untracked legados) y commit de los cambios ya hechos en `AGENTS.md`, `00-inbox/README.md`, `scripts/validate-vault.sh`. Posible borde conocido del validador: una nota legada renombrada a `<10dígitos>-<4letras>-<slug>.md` con frontmatter `id: <10dígitos>-<4letras>` podría chocar con la rama numérica; hoy no existen esos archivos y las legadas no se renombran.

### Detalles de keymaps y comportamiento

- Listado completo y actualizado en `SHORTCUTS.md`. `desc` siempre en inglés.
- `<leader>w` guardar; `<leader>q` cerrar ventana; `<Esc>` limpiar resaltado de búsqueda; `<leader>e` Oil.
- Búsqueda: `<leader>ff` files, `<leader>fg` live_grep, `<leader>fr` oldfiles, `<leader>fk` keymaps, `<leader>fh` helptags.
- Buffers: `<leader>bb` buffers picker, `<leader>bd` bdelete, `<leader>bn` bnext, `<leader>bp` bprevious.
- Mensajes: `<leader>ml` picker fzf de `:messages` (líneas numeradas, preview con la línea resaltada, `Enter` copia el/los seleccionados, `Tab` marca varios, `Esc` cierra), `<leader>mc` copia todos los mensajes al portapapeles. Funciones locales `get_message_lines`, `copy_to_clipboard`, `messages_picker` en `keymaps.lua`; el preview extiende `fzf-lua.previewer.builtin.buffer_or_file` con `parse_entry`.
- Spell: `<leader>ts` Toggle spell, `<leader>tl` Cycle spell language.
- Text objects nativos de comillas/backticks/paréntesis/corchetes/llaves son de Neovim, no de un plugin; no hay `i*`/`a*` propio (opcional futuro si se usa mucho en Markdown).
- `vim.ui.select` usa fzf-lua globalmente gracias a `ui_select = {}` en el setup de fzf-lua.
- `<leader>fk` (FzfLua keymaps) y which-key son las formas de descubrir atajos.

## Estado actual (20 dic 2026)

- Configuración completa y funcional para el flujo del usuario: tema, búsqueda, buffers/ventanas, gitsigns, Treesitter, LSP nativo con pickers fzf, Mensajes, which-key, highlight de yank, mini.pairs, Oil con iconos/tamaño/fecha derecha, notas sin Obsidian, sesiones manuales, pantalla de inicio mini.starter estática, OpenCode sin snacks y selector `vim.ui.select` con fzf-lua.
- Documentación recién actualizada: `SHORTCUTS.md`, `AGENTS.md` e `INSTALL.md`.
- Integrada en `~/repos/dotfiles/nvim` (sustituye la antigua config LazyVim); `~/.config/nvim` sigue sin `.git` y es copia de la versión del repo. El despliegue general de dotfiles es `bin/dot-sync deploy` (copia repo → sistema con backup).
- Pendientes/opcionales futuros (no iniciar sin que el usuario lo pida):
  - Mantener sincronizadas `~/.config/nvim` y `~/repos/dotfiles/nvim` al modificar la configuración.
  - Tareas del vault de notas que el usuario hará cuando toque ese repo (frontmatter de `plannotator-herdr.md`, commit/estado git).
  - Opcionales descartados por ahora: papelera en Oil (`delete_to_trash`), `conform.nvim`/`nvim-lint` (quizá formateo/lint manual), `lazygit` integrado en Neovim (hoy se usa en terminal), bufferline/tabpages, `snacks.nvim`, text object `i*`/`a*`, incluir ocultos/ignorados por defecto en `live_grep`.
  - No activar autocompletado automático ni autoformateo al guardar sin petición explícita.

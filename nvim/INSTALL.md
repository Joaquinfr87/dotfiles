# Prerrequisitos e instalación — Neovim desde cero

> Guía reproducible para montar esta configuración en otra máquina. La configuración usa **Neovim 0.12+**, `vim.pack` nativo y herramientas externas instaladas por el usuario o por Mason.

## 1. Sistema base (Debian/Ubuntu/Wayland)

Paquetes del sistema recomendados:

```bash
sudo apt install git curl wget tar gzip unzip make gcc ripgrep fzf fd-find \
  wl-clipboard lsof procps
```

Notas:
- `git`, `curl`, `tar`, `unzip`, `make` y `gcc` son necesarios para Neovim, `vim.pack`, Mason, Tree-sitter y Cargo.
- En Debian el binario de `fd` se llama `fdfind`; crear un enlace si alguna herramienta lo busca como `fd`:
  ```bash
  mkdir -p ~/.local/bin
  ln -s "$(command -v fdfind)" ~/.local/bin/fd
  ```
- `wl-clipboard` (`wl-copy`) habilita `vim.opt.clipboard = "unnamedplus"` cuando hay una sesión Wayland local; en SSH o sesiones sin Wayland el portapapeles del sistema queda desactivado automáticamente.
- `lsof` y `ps`/`pgrep` (`procps`) los usan algunos plugins/herramientas para comprobar procesos.

### Terminal, fuente y transparencia (opcional)

- Terminal recomendada: **kitty** (probada en Wayland).
- Fuente con iconos: **Nerd Font** (el autor usa *IosevkaTerm Nerd Font Mono*). Los iconos de `nvim-web-devicons` (Oil), los diagnósticos LSP y otros elementos los necesitan; sin una Nerd Font se ven cuadros.
- El tema `gruvbox.nvim` está configurado con `transparent_mode = true`; la transparencia real depende de la terminal. En kitty se ajusta con `background_opacity` en `~/.config/kitty/kitty.conf`.

### Herramientas externas opcionales

- **`lazygit`**: para operaciones globales de Git desde terminal (commits, ramas, historial, push/pull). No está integrado dentro de Neovim.
- **`opencode`**: CLI del agente (probado con v2.5.1); ver sección 8.

## 2. Neovim 0.12+

Se necesita Neovim **0.12 o superior** (probado con 0.12.6). No usar una versión vieja de `apt` si no cumple.

Opción usada por el autor: **bob** (gestor de versiones de Neovim):

```bash
# instalar bob según su documentación y luego:
bob install stable
```

Verificar:

```bash
nvim --version | head -n 1
```

## 3. Node.js y Rust

### Node.js + npm

Necesarios para instalar y ejecutar servidores LSP basados en Node (por ejemplo `vtsls` y `json-lsp` vía Mason):

```bash
node --version
npm --version
```

Probado con Node v22.

### Rust (rustup) y rust-analyzer

Instalar Rust con **rustup** (no solo `rustc`/`cargo` sueltos):

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

`rust-analyzer` **no se instala con `cargo install rust-analyzer`**. Se instala como componente de rustup:

```bash
rustup component add rust-analyzer
```

Verificar:

```bash
rustc --version
cargo --version
rust-analyzer --version
```

### Error típico de rust-analyzer

Si `~/.cargo/bin/rust-analyzer` existe pero el componente no está instalado, rustup muestra:

```text
error: Unknown binary 'rust-analyzer' in official toolchain 'stable-x86_64-unknown-linux-gnu'.
```

Solución: `rustup component add rust-analyzer`.

**Importante:** si también se instala `rust-analyzer` desde Mason, habrá dos copias. Elegir una sola fuente:

- Opción recomendada (la de esta configuración): rustup (`rustup component add rust-analyzer`) y **no** instalar `rust-analyzer` con Mason.
- Si se usa Mason, comprobar dentro de Neovim con `:lua print(vim.fn.exepath("rust-analyzer"))` qué binario se usará (Mason antepone `~/.local/share/nvim/mason/bin` al `PATH` de Neovim).

## 4. Tree-sitter CLI (para `nvim-treesitter`)

El plugin `nvim-treesitter` (rama nueva para Neovim 0.12) necesita el CLI `tree-sitter` **0.26.1 o superior** para compilar los parsers de cada lenguaje.

Instalación recomendada con Cargo:

```bash
cargo install tree-sitter-cli
```

Asegurarse de que `~/.cargo/bin` está en el `PATH`. Verificar:

```bash
tree-sitter --version   # debe ser >= 0.26.1 (probado con 0.27.3)
```

Notas:
- El README de `nvim-treesitter` recomienda instalar el CLI desde el gestor de paquetes del sistema o Cargo, **no desde npm**.
- Para compilar parsers también se necesita: `tar`, `curl` y un compilador de C (`gcc`/`cc`) disponibles en el `PATH`.
- El CLI solo se usa como herramienta de compilación/instalación de parsers; una vez instalados, Neovim los carga sin invocar el CLI.
- Al primer arranque, `lua/plugins/treesitter.lua` instala con `require("nvim-treesitter").install({...})` los parsers: `lua`, `markdown`, `markdown_inline`, `typescript`, `javascript`, `rust`, `php`. Los archivos `json` usan el parser incluido en Neovim. Los parsers quedan en `~/.local/share/nvim/site`.

## 5. Configuración de Neovim

Copiar la configuración a `~/.config/nvim` desde `~/repos/dotfiles/nvim` (sin `.git` dentro). En el primer arranque, `vim.pack` descarga los plugins declarados en `lua/plugins/` y crea/actualiza `nvim-pack-lock.json`.

Plugins instalados con `vim.pack` (12 en el lockfile):

| Archivo | Plugins |
|---|---|
| `colorscheme.lua` | `ellisonleao/gruvbox.nvim` |
| `fzf.lua` | `ibhagwan/fzf-lua` |
| `gitsigns.lua` | `lewis6991/gitsigns.nvim` |
| `which-key.lua` | `folke/which-key.nvim` |
| `treesitter.lua` | `nvim-treesitter/nvim-treesitter` |
| `mason.lua` | `williamboman/mason.nvim` |
| `lsp.lua` | `neovim/nvim-lspconfig` |
| `pairs.lua` | `nvim-mini/mini.pairs` |
| `oil.lua` | `stevearc/oil.nvim` + `nvim-tree/nvim-web-devicons` |
| `opencode.lua` | `nickjvandyke/opencode.nvim` |
| `starter.lua` | `nvim-mini/mini.starter` |

Gestión de plugins:
- Actualizar: `:lua vim.pack.update()`
- Borrar: `:lua vim.pack.del({ "nombre" })`
- Diagnóstico: `:checkhealth vim.pack`

## 6. Servidores LSP con Mason

Los servidores se instalan después, dentro de Neovim:

```vim
:MasonInstall lua-language-server vtsls json-lsp
```

`rust-analyzer` queda cubierto por rustup (ver sección 3); solo instalar con Mason si se decide no usar rustup:

```vim
:MasonInstall rust-analyzer   # alternativa, no hacerlo en ambos sitios
```

Configuración activa (`lua/plugins/lsp.lua`): `lua_ls`, `vtsls`, `jsonls`, `rust_analyzer`. Opcionales según necesidad: servidores de PHP (`intelephense`/`phpactor`) o Python (`pyright`/`basedpyright`); no vienen configurados.

Verificar dentro de Neovim:

```vim
:Mason
:checkhealth mason
:checkhealth lsp
:lua print(vim.fn.exepath("rust-analyzer"))
```

## 7. Notas personales (opcional)

El módulo `lua/config/notes.lua` usa por defecto el vault Markdown `~/repos/notes`. Si se quiere otra ruta, exportar la variable de entorno antes de iniciar Neovim:

```bash
export NOTES_VAULT="$HOME/ruta/a/mis-notas"
```

El módulo crea `00-inbox/` y `weekly/` si no existen; si existe `templates/weekly-note.md` lo usa para la nota semanal (si no, usa una plantilla interna). No requiere plugin ni Obsidian. Atajos: `<Space>n*` (ver `SHORTCUTS.md`). El vault del autor tiene sus propias reglas en `AGENTS.md`; un vault nuevo puede empezar vacío.

## 8. OpenCode (para los atajos del agente)

El plugin `opencode.nvim` se instala solo con `vim.pack`; para usarlo hace falta el CLI `opencode` disponible en el `PATH` (probado con v2.5.1) y su configuración/autenticación habitual. Los atajos `<Space>aa`, `<Space>as`, `<Space>ab`, `<Space>ad` envían contexto del editor a OpenCode; el autor lo usa en otra pestaña de `herdr`, así que Neovim y OpenCode deben estar abiertos en el mismo directorio/proyecto. No se necesita `snacks.nvim`.

## 9. Verificación rápida de entorno

```bash
nvim --version | head -n 1          # >= 0.12
git --version
rg --version
fzf --version
fd --version || fdfind --version
node --version
npm --version
rustc --version
cargo --version
rust-analyzer --version
tree-sitter --version               # >= 0.26.1
gcc --version | head -n 1
curl --version | head -n 1
tar --version | head -n 1
opencode --version                  # opcional, para opencode.nvim
lazygit --version                   # opcional
```

Comprobaciones dentro de Neovim:

```vim
:checkhealth
:vim.pack
:checkhealth vim.pack
:checkhealth nvim-treesitter
:checkhealth mason
:InspectTree
:Mason
```

Pruebas funcionales rápidas: `<Space>ff`/`<Space>fg` abren fzf-lua; `<Space>e` abre Oil; `<Space>bb` lista buffers; `<Space>ps`/`<Space>pl` guardan/cargan sesión del directorio; `<Space>lf` formatea manualmente si hay LSP con formatter; abrir un `.lua`, `.ts`, `.json` o `.rs` debe mostrar diagnósticos/hover con `<Space>lh`.

## 10. Orden recomendado para la guía de instalación de terceros

1. Instalar paquetes del sistema base (sección 1) y, si se quiere, kitty + Nerd Font.
2. Instalar Neovim 0.12+ (bob o binario oficial).
3. Instalar Node.js/npm y Rust vía rustup.
4. Ejecutar `rustup component add rust-analyzer`.
5. Ejecutar `cargo install tree-sitter-cli` y verificar `~/.cargo/bin` en `PATH`.
6. Opcional: instalar `opencode` y `lazygit`.
7. Copiar la configuración a `~/.config/nvim` (sin `.git` dentro).
8. Primer arranque de Neovim: `vim.pack` descarga los plugins y `nvim-treesitter` compila los parsers.
9. Ejecutar `:MasonInstall lua-language-server vtsls json-lsp`.
10. Opcional: preparar el vault de notas (o exportar `NOTES_VAULT`).
11. Verificar con `:checkhealth`, `:checkhealth vim.pack`, `:InspectTree`, `:Mason` y probar LSP, fzf-lua, Oil y sesiones.

## Notas de comportamiento

- No hay autocompletado automático ni autoformateo al guardar por decisión del usuario; el formateo es manual con `<Space>lf`.
- No hay lazy-loading de plugins: todos se cargan al inicio con `vim.pack`.
- Los atajos completos y el comportamiento de cada plugin están en `SHORTCUTS.md`; el contexto de diseño y decisiones para agentes está en `AGENTS.md`.

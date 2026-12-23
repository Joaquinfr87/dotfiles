# Atajos de Neovim

> `<Space>` es la tecla líder (`vim.g.mapleader = " "`). Salvo que se indique otro modo, los atajos son de modo Normal.

## Grupos de la tecla líder

| Prefijo | Grupo | Contenido |
|---|---|---|
| `<Space>f` | Find | Archivos, texto, recientes, keymaps, help |
| `<Space>b` | Buffers | Picker, borrar, siguiente, anterior |
| `<Space>m` | Messages | Ver y copiar mensajes de Neovim |
| `<Space>p` | Session | Guardar, cargar y borrar sesión del directorio |
| `<Space>n` | Notes | Notas del vault personal |
| `<Space>t` | Toggle | Corrector ortográfico |
| `<Space>h` | Git hunks | Cambios de Git en el buffer (gitsigns) |
| `<Space>l` | LSP | Definiciones, referencias, diagnósticos, símbolos |
| `<Space>a` | Agent | Enviar contexto a OpenCode |

`<Space>e` no pertenece a ningún grupo: abre el explorador de archivos (Oil).

## Atajos generales

Definidos en `lua/config/keymaps.lua` y `lua/plugins/oil.lua`:

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>w` | Guardar archivo | Save file |
| `<Space>q` | Cerrar ventana actual (si es la última, sale de Neovim) | Close file |
| `<Esc>` | Limpiar resaltado de búsqueda | Clear search highlight |
| `<Space>e` | Abrir/cerrar el explorador de archivos con Oil | Open file explorer |

## Búsqueda y navegación (fzf-lua)

### Abrir pickers

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>ff` | Buscar archivos por nombre | Find files |
| `<Space>fg` | Buscar texto en el proyecto con `rg` | Search text |
| `<Space>fr` | Archivos abiertos recientemente (historial) | Recent files |
| `<Space>fk` | Buscar atajos de teclado | Search keymaps |
| `<Space>fh` | Buscar etiquetas de ayuda (`:help`) | Search help tags |
| `<Space>bb` | Buscar entre buffers abiertos | Find buffers |

`:FzfLua` sin argumentos muestra todos los pickers disponibles (git, diagnósticos, símbolos, etc.).

### Dentro de un picker: moverse y abrir

| Tecla | Acción |
|---|---|
| Flechas o `Ctrl-n` / `Ctrl-p` | Moverse por los resultados |
| `Enter` | Abrir el archivo en la ventana actual |
| `Ctrl-s` | Abrir en split horizontal |
| `Ctrl-v` | Abrir en split vertical |
| `Ctrl-t` | Abrir en una pestaña nueva |
| `Alt-q` | Enviar la selección a la quickfix list |
| `Alt-Q` | Enviar la selección a la location list |
| `Tab` | Marcar/desmarcar resultado para selección múltiple |
| `Alt-a` | Seleccionar/deseleccionar todos |
| `Alt-g` / `Alt-G` | Ir al primer / último resultado |
| `Esc` | Cerrar el picker |

### Filtros de búsqueda

| Tecla | Acción |
|---|---|
| `Alt-h` | Mostrar/ocultar archivos ocultos (`--hidden`) |
| `Alt-i` | Respetar/ignorar reglas de `.gitignore` (`--no-ignore`) |
| `Alt-f` | Seguir/no seguir enlaces simbólicos |

Notas:
- En `<Space>ff` los archivos ocultos ya vienen activados por defecto (`hidden = true`).
- Si `.env` está en `.gitignore`, pulsa `Alt-i` para que aparezca.
- En `<Space>fg` (ripgrep) los archivos ocultos e ignorados no se buscan por defecto; usa `Alt-h` y `Alt-i` dentro del picker para incluirlos.

### Ventana de vista previa (preview) y ayuda

| Tecla | Acción |
|---|---|
| `F1` | Mostrar/ocultar la ayuda con los atajos disponibles del picker |
| `F2` | Pantalla completa / restaurar |
| `F4` o `Ctrl-/` | Mostrar/ocultar la vista previa |
| `F3` o `Ctrl-\` | Activar/desactivar ajuste de línea (wrap) en la vista previa |
| `F5` | Rotar la posición del preview (`arriba → derecha → abajo → izquierda`) |
| `Ctrl-d` / `Ctrl-u` | Bajar / subir media página en la vista previa (estilo Neovim) |
| `Ctrl-f` / `Ctrl-b` | Bajar / subir una página completa en la vista previa (estilo Neovim) |
| `Shift-Down` / `Shift-Up` | Bajar / subir una página en la vista previa (por defecto de fzf-lua) |
| `Alt-Shift-Down` / `Alt-Shift-Up` | Bajar / subir una línea en la vista previa (por defecto de fzf-lua) |

Notas:
- El preview se configura en `lua/plugins/fzf.lua` con `winopts.preview.layout = "horizontal"`, `horizontal = "right:50%"` y `vertical = "down:45%"`. `F5` rota las posiciones.
- `Ctrl-n` y `Ctrl-p` también están mapeados dentro de `fzf` para moverse por la lista de resultados.

### Picker de buffers en particular

- Orden fijo (no por último uso) y sin ocultar el buffer actual: `sort_lastused = false`, `show_unloaded = false`.
- La cabecera explica los flags: `%` actual, `#` alternativo, `a` visible, `h` oculto, `=` solo lectura, `+` cambios.
- `Ctrl-x` dentro del picker borra el buffer seleccionado (`buf_del`). Si tiene cambios sin guardar, pide confirmación; un buffer sin nombre con cambios no se borra.

### Selector global `vim.ui.select`

`ui_select = {}` está activo en `lua/plugins/fzf.lua`: cualquier menú de `vim.ui.select` se muestra con la ventana de fzf-lua. Esto incluye `<Space>as` (acciones de OpenCode) y el selector de notas cuando una wiki-link es ambigua.

## Buffers y ventanas

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>bb` | Buscar buffers con fzf-lua | Find buffers |
| `<Space>bd` | Borrar el buffer actual (`bdelete`) | Delete buffer |
| `<Space>bn` | Siguiente buffer | Next buffer |
| `<Space>bp` | Buffer anterior | Previous buffer |

No hay barra de pestañas ni bufferline: se usan buffers, splits nativos y `<Space>bb`. Para dividir ventanas: `Ctrl-w s`/`Ctrl-w v` o `:split`/`:vsplit`; las ventanas nuevas se abren a la derecha o abajo (`splitright`, `splitbelow`).

## Mensajes de Neovim

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>ml` | Abrir el historial `:messages` en un picker fzf numerado | List messages |
| `<Space>mc` | Copiar todos los mensajes al portapapeles del sistema | Copy all messages |

En `<Space>ml`: cada línea aparece numerada; la vista previa resalta la línea seleccionada; `Enter` copia el mensaje (o los seleccionados) al portapapeles; `Tab` marca varios; `Esc` cierra sin copiar.

## Sesiones (por directorio)

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>ps` | Guardar la sesión del directorio actual | Save session |
| `<Space>pl` | Cargar la sesión del directorio actual | Load session |
| `<Space>pd` | Borrar la sesión guardada del directorio actual | Delete session |

- La sesión se identifica por el **directorio de trabajo (`:pwd`)**, no es global: abrir Neovim en otra carpeta busca otra sesión (también una subcarpeta cuenta como distinta).
- Se guardan en `~/.local/state/nvim/sessions/<ruta-con-%>.vim`. Ejemplo: `~/repos/mi-proyecto` → `%home%joaquin%repos%mi-proyecto.vim`.
- Guardar usa `mksession!`, que conserva ventanas, splits, buffers y el directorio. Cargar hace `source` del archivo; abre la sesión dentro del Neovim actual.
- No hay autoguardado ni restauración automática: todo es manual con `<Space>ps` / `<Space>pl`.

## Gestión de archivos con Oil

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>e` | Abrir/cerrar Oil en el directorio actual | Open file explorer |

Oil muestra una carpeta como un buffer editable con iconos, tamaño y fecha de modificación a la derecha (la fecha solo aparece si hay espacio suficiente).

| Tecla | Acción |
|---|---|
| `Enter` | Abrir archivo o entrar en directorio |
| `-` | Subir al directorio padre |
| `g.` | Mostrar/ocultar archivos ocultos |
| `g?` | Ayuda con todas las acciones de Oil |
| `Ctrl-p` | Vista previa de la entrada |
| `Ctrl-l` | Refrescar |
| `Ctrl-c` | Cerrar Oil |

Cómo operar:
- **Crear** archivo o carpeta: añade una línea nueva con el nombre (y `/` final para carpeta) y guarda con `:w`.
- **Renombrar o mover**: edita el nombre en la línea y guarda con `:w`.
- **Eliminar**: borra la línea y guarda con `:w`; pide confirmación (`skip_confirm_for_deletion = false`).
- Si hay cambios sin guardar y pulsas `Enter` sobre otra entrada, Oil pregunta antes de salir para no perderlos (`prompt_save_on_select_new_entry = true`).
- Sin papelera activada por ahora (`delete_to_trash = false`): lo eliminado se borra definitivamente.

## Notas personales

Vault Markdown en `~/repos/notes` (se puede cambiar con la variable de entorno `NOTES_VAULT`). No se usa plugin de Obsidian: los atajos los define `lua/config/notes.lua`. Las búsquedas solo consideran archivos `.md` y excluyen `AGENTS.md`, `README.md`, `templates/`, `.git` y `.freebuff`.

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>nn` | Crear una nota nueva en `00-inbox/` con ID numérico | New note |
| `<Space>nw` | Abrir/crear la nota semanal `weekly/YYYY-Www.md` | Open weekly note |
| `<Space>nf` | Buscar archivos de notas | Find notes |
| `<Space>ng` | Buscar texto dentro de las notas | Search note text |
| `<Space>no` | Abrir el vault en Oil | Open notes vault |
| `<Space>nl` | Seguir la wiki-link `[[...]]` bajo el cursor | Follow wiki link |
| `<Space>nb` | Ver notas que enlazan a la nota actual (backlinks) | Show backlinks |

Detalles:
- `<Space>nn` crea `00-inbox/NN.md` con frontmatter mínimo (`id`, `aliases: []`, `tags: []`, `date`) y deja el cursor al final. El ID se calcula como máximo numérico existente + 1, se formatea a dos dígitos y no se reutiliza. El título y la clasificación los hace un agente después según las reglas de `~/repos/notes/AGENTS.md`.
- `<Space>nw` usa `templates/weekly-note.md` si existe (si no, una plantilla interna) y reemplaza `{{week-id}}`, `{{week-number}}`, `{{year}}`, `{{date}}`. No hay nota diaria.
- `<Space>nl` toma el destino de la wiki-link (sin alias `|`, ni `#sección`, ni `.md`), lo busca por nombre de archivo (stem) en el vault y abre la nota; si hay varias coincidencias muestra un selector (`vim.ui.select` vía fzf-lua).
- `<Space>nb` busca en el vault las referencias `[[stem` a la nota actual con ripgrep en un picker.

## Markdown y corrección ortográfica

Los archivos Markdown activan automáticamente (`lua/config/markdown.lua`):
- Corrector ortográfico con `spelllang = "es,en_us"`.
- `conceallevel = 0`: se ve la sintaxis tal cual (sin ocultar enlaces ni marcas).
- La tecla `` ` `` en modo inserción escribe un backtick literal, sin emparejarlo automáticamente (para escribir bloques de código ``` sin estorbo).

Ajustes globales: `wrap = true` y `linebreak = true`, así las líneas largas se ven completas en pantalla sin cortar palabras y sin insertar saltos reales en el archivo.

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>ts` | Activar/desactivar el corrector ortográfico en la ventana actual | Toggle spell |
| `<Space>tl` | Cambiar idioma del corrector: `es,en_us → es → en_us` | Cycle spell language |

## Git dentro del buffer (gitsigns)

Definidos en `lua/plugins/gitsigns.lua` como atajos locales al buffer (solo se activan en archivos dentro de un repositorio Git). Las marcas de la columna lateral indican cambios: `+` añadido, `~` modificado, `_` eliminado. Están activos además `numhl`, `linehl`, `word_diff` y el blame de la línea actual (`current_line_blame`, aparece a los 500 ms).

| Atajo | Acción | `desc` |
|---|---|---|
| `]c` | Saltar al siguiente bloque de cambios (hunk) | Next git hunk |
| `[c` | Saltar al bloque de cambios anterior | Previous git hunk |
| `<Space>hp` | Ver el diff del bloque de cambios bajo el cursor | Preview git hunk |
| `<Space>hs` | Preparar (`stage`) el bloque de cambios en Git | Stage git hunk |
| `<Space>hr` | Descartar/restablecer el bloque de cambios en el archivo | Reset git hunk |
| `<Space>hb` | Ver el blame completo de la línea actual | Blame git line |
| `<Space>hd` | Mostrar/ocultar las líneas eliminadas como texto fantasma | Toggle deleted lines |

Notas:
- `<Space>hs` modifica el índice de Git (prepara el hunk para el próximo commit).
- `<Space>hr` revierte el hunk en el archivo de trabajo; úsalo con cuidado.
- Para operaciones globales de Git (commits, ramas, historial, push/pull) se usa `lazygit` desde terminal.

## LSP y diagnósticos

Servidores configurados (se activan solos al abrir un archivo de su tipo): `lua_ls` (Lua), `vtsls` (TypeScript/JavaScript), `jsonls` (JSON) y `rust_analyzer` (Rust). Los tres primeros se instalan con Mason (`:MasonInstall lua-language-server vtsls json-lsp`); `rust_analyzer` viene de rustup.

Los atajos son locales al buffer y solo existen cuando hay un servidor LSP adjunto. Diagnósticos: iconos en la columna lateral (error , warning , info , hint ), subrayado y sin texto automático al final de línea; el detalle se ve en un cuadro flotante.

| Atajo | Acción | `desc` |
|---|---|---|
| `<Space>ld` | Ir a la definición (picker fzf-lua) | Go to definition |
| `<Space>lD` | Ir a la declaración (picker fzf-lua) | Go to declaration |
| `<Space>lh` | Mostrar hover (documentación/tipo) | Show hover |
| `<Space>lr` | Buscar referencias (picker fzf-lua) | Find references |
| `<Space>le` | Abrir cuadro flotante con los diagnósticos de la línea | Show diagnostics |
| `[d` / `]d` | Diagnóstico anterior / siguiente (con flotante) | Previous/Next diagnostic |
| `<Space>la` | Acciones de código (code actions) | Code action |
| `<Space>ln` | Renombrar símbolo | Rename symbol |
| `<Space>lf` | Formatear el buffer manualmente (asíncrono) | Format buffer |
| `<Space>li` | Buscar implementaciones | Find implementations |
| `<Space>lt` | Buscar definiciones de tipo | Find type definitions |
| `<Space>ls` | Símbolos del documento | Document symbols |
| `<Space>lS` | Símbolos del workspace | Workspace symbols |
| `<Space>lc` | Llamadas entrantes (quién llama a la función) | Incoming calls |
| `<Space>lC` | Llamadas salientes (a qué llama la función) | Outgoing calls |
| `<Space>lE` | Diagnósticos del documento en picker | Document diagnostics |
| `<Space>lW` | Diagnósticos del workspace en picker | Workspace diagnostics |

Notas:
- **No hay autocompletado automático ni autoformateo al guardar**, por decisión propia. El formateo es manual con `<Space>lf`.
- `declaration` es la firma/contrato y `definition` el cuerpo/implementación; en muchos casos coinciden. `references` muestra dónde se usa.
- `incoming calls` / `outgoing calls` requieren que el servidor soporte call hierarchy.
- `:Mason` abre el gestor de servidores; `:checkhealth lsp` y `:checkhealth mason` diagnostican problemas.

## Agente OpenCode

Puente entre Neovim y la sesión de OpenCode (normalmente en otra pestaña de `herdr`): envía el contexto del editor y el prompt sin tener que copiar rutas a mano.

| Atajo | Modo | Acción | `desc` |
|---|---|---|---|
| `<Space>aa` | Normal / Visual | Preguntar a OpenCode con `@this: ` (posición del cursor, o selección en Visual) | Ask OpenCode |
| `<Space>as` | Normal / Visual | Elegir una acción de OpenCode (explain, fix, review, etc.) con fzf-lua | Select OpenCode action |
| `<Space>ab` | Normal | Preguntar a OpenCode sobre el buffer completo (`@buffer: `) | Ask OpenCode about buffer |
| `<Space>ad` | Normal | Preguntar a OpenCode sobre los diagnósticos (`@diagnostics: `) | Ask OpenCode about diagnostics |

Notas:
- Guarda el archivo antes de preguntar: OpenCode lee el contenido desde disco.
- Neovim y OpenCode deben estar abiertos en el mismo directorio/proyecto.
- Al pulsar el atajo se abre un prompt en Neovim; escribes tu pregunta y la envías al agente. El flujo de trabajo sigue en tu pestaña externa de OpenCode.

## Descubrir atajos y pantalla de inicio

- **which-key**: al pulsar `<Space>` y esperar 100 ms aparece un menú flotante con los grupos y atajos disponibles. Es la forma más rápida de descubrir combinaciones.
- **Pantalla de inicio** (`mini.starter`): se muestra al abrir Neovim sin archivo (o con `:lua MiniStarter.open()`). Tiene el logo `QUINVIM` unido y animado en colores Gruvbox, fondo animado tipo Doom fire (o `matrix`) también en Gruvbox, y una tabla estática con los 8 atajos esenciales (`ff`, `fg`, `e`, `w`, `q`, `bb`, `ps`, `pl`), además del pie `<Space>fk Search all keymaps · Ctrl-c close`. No es un menú accionable: el cursor está en una línea neutra y se cierra con `Ctrl-c` o simplemente ejecutando cualquier atajo.
- Dentro de cualquier picker de fzf-lua: `F1` muestra la ayuda con las teclas activas.
- `:FzfLua` (sin argumentos) muestra/autocompleta todos los pickers disponibles.
- `:checkhealth` revisa el estado general de Neovim y sus plugins.
- `:nmap` lista los atajos propios actuales.

## Moverse dentro de un archivo ya abierto (modo Normal)

| Tecla | Acción |
|---|---|
| `h` `j` `k` `l` | Izquierda, abajo, arriba, derecha |
| `5j`, `10k`, etc. | Repetir movimiento N veces (prefijo numérico) |
| `w` / `b` / `e` | Inicio de la siguiente palabra / inicio de la anterior / final de la palabra |
| `0` / `^` / `$` | Inicio de línea / primer carácter no vacío / final de línea |
| `gg` / `G` | Inicio del archivo / final del archivo |
| `42G` o `:42` + Enter | Ir a la línea 42 |
| `Ctrl-d` / `Ctrl-u` | Bajar / subir media pantalla |
| `Ctrl-f` / `Ctrl-b` | Bajar / subir una pantalla completa |
| `{` / `}` | Párrafo o bloque anterior / siguiente |
| `%` | Ir a la llave/corchete/paréntesis que hace match |
| `/texto` + Enter | Buscar hacia adelante |
| `?texto` + Enter | Buscar hacia atrás |
| `n` / `N` | Siguiente / anterior coincidencia de búsqueda |
| `*` | Buscar la palabra bajo el cursor |
| `Ctrl-o` / `Ctrl-i` | Volver atrás / adelante en el historial de saltos (jumps) |
| `m` + letra / `'` + letra | Crear marca / saltar a la marca |

## Edición básica y text objects nativos

### Edición (útil para Markdown y notas)

| Tecla | Acción |
|---|---|
| `i` | Entrar en modo inserción antes del cursor |
| `Esc` | Volver a modo Normal |
| `v` / `V` | Selección visual de caracteres / de líneas completas |
| `y` / `d` / `p` | Copiar (yank) / cortar (delete) / pegar |
| `u` / `Ctrl-r` | Deshacer / rehacer |
| `:w` o `<Space>w` | Guardar |
| `:q` o `<Space>q` | Cerrar ventana |

Con `clipboard=unnamedplus` (Wayland local con `wl-copy`; desactivado en SSH/sin Wayland), `y` y `d` también usan el portapapeles del sistema.

### Copiar/borrar texto dentro o alrededor de comillas y llaves

Los text objects son nativos de Neovim (no son un plugin). Se combinan con un operador: `y` copia, `d` borra, `c` cambia, `v` selecciona. `i` = interior (sin los delimitadores), `a` = alrededor (incluidos los delimitadores).

| Text object | Qué abarca |
|---|---|
| `i"` / `a"` | Dentro de / alrededor de comillas dobles |
| `i'` / `a'` | Dentro de / alrededor de comillas simples |
| `` i` `` / `` a` `` | Dentro de / alrededor de backticks |
| `i(` / `a(` o `ib` / `ab` | Dentro de / alrededor de paréntesis |
| `i[` / `a[` | Dentro de / alrededor de corchetes |
| `i{` / `a{` | Dentro de / alrededor de llaves |

Ejemplos: `yi"` copia el texto dentro de las comillas dobles; `da(` borra el contenido de los paréntesis y los paréntesis; `ci{` cambia el interior de las llaves; `vi[` selecciona el interior de los corchetes. Con `clipboard=unnamedplus`, lo copiado con `y` queda en el portapapeles del sistema.

Para `*` (por ejemplo `**negrita**` en Markdown) Neovim no trae un text object nativo `i*`/`a*`: se puede seleccionar a mano con `f*` y modo visual, o añadir un text object propio más adelante si se usa mucho (no implementado).

# OpenCode — Harness de agentes por proyecto

Plantilla minimalista y editable de agentes para OpenCode V2. Cada proyecto se queda con su copia de `.opencode/` y su `AGENTS.md`, que se commitean con el proyecto. La configuración global (`~/.config/opencode/`) queda solo para proveedor/modelos, plugins y preferencias de la máquina.

Está inspirado en la idea de [OpenAgentsControl](https://github.com/darrenhinde/OpenAgentsControl) (contexto bajo demanda, workflow plan → implement → verify → review) pero sin su capa de agentes/contexto encadenados ni frontmatter V1.

## Instalación en un proyecto

Desde el repo de dotfiles:

```bash
./bin/opencode-harness init /ruta/a/tu/proyecto
```

O, tras `dot-sync deploy`:

```bash
opencode-harness init /ruta/a/tu/proyecto
```

El script no sobrescribe nada. Si el proyecto ya tiene `AGENTS.md`, deja la plantilla en `.opencode/AGENTS.template.md`. Después:

1. Edita `AGENTS.md` y completa los `TODO` (stack, comandos de verificación, reglas y mapa del proyecto).
2. Ajusta `.opencode/opencode.jsonc` si quieres otra política de permisos.
3. Ajusta la política de shell de `.opencode/agents/verifier.md` a los comandos de tu proyecto.
4. Commitea `AGENTS.md` y `.opencode/` en el proyecto.

## Qué incluye

```text
AGENTS.md
.opencode/
├── opencode.jsonc
├── agents/
│   ├── reviewer.md
│   └── verifier.md
├── commands/
│   ├── feature.md
│   ├── check.md
│   ├── review.md
│   └── learn.md
└── context/
    └── README.md
```

- **`AGENTS.md`**: se carga siempre. Corto: stack, comandos, reglas, workflow, delegación e índice de contexto.
- **`.opencode/context/`**: documentos que se leen solo cuando hacen falta (`architecture.md`, `conventions.md`, etc.). Tú decides cuáles creas; no se cargan automáticamente.
- **`.opencode/opencode.jsonc`**: solo permisos por proyecto. No fija modelo ni proveedor: se hereda el modelo activo de la sesión (`opencode-go` o el que uses).
- **`reviewer`**: subagente de solo lectura (sin editar, sin lanzar subagentes, shell limitado a `git status/diff/log/show`). Devuelve hallazgos por severidad con `archivo:línea`.
- **`verifier`**: subagente sin edición que ejecuta la verificación del proyecto y devuelve un informe compacto. Su shell arranca en `ask` y se puede convertir en lista blanca estricta (ver abajo).
- **`explore`**, **`plan`**, **`build`**, **`general`**: agentes built-in de OpenCode. Se usan tal cual, sin duplicarlos.

## Flujo de trabajo

| Comando | Qué hace |
|---|---|
| `/feature <descripción>` | Cambia al agente built-in `plan` (solo lectura), explora y propone un plan; espera tu aprobación. Tras aprobar, vuelve a `build` para implementar. |
| `/check` | Pide a `build` que delegue en `verifier`, corrija los fallos y repita hasta que pase. |
| `/review [foco]` | Lanza `reviewer` en una sesión hija en segundo plano; el informe vuelve a la sesión principal. |
| `/learn` | Consolida en `AGENTS.md` / `.opencode/context/` las convenciones estables descubiertas en la sesión. |

Delegación esperada: `build` es el único escritor; `explore` ahorra contexto en búsquedas amplias, `verifier` resume la salida de tests y `reviewer` audita los cambios. `general` existe pero no se usa por defecto para escribir en paralelo.

## Permisos

`.opencode/opencode.jsonc` parte de la política segura de OpenCode V2 y añade:

- bloqueo de edición de `*.env`, `*.env.*` y `.git/*` (`.env.example` sí se puede editar);
- `external_directory` en `ask`;
- `sudo`, `git push`, `git reset --hard` y `rm -rf` en `deny`.

> **Ojo con `autoaccept`:** `~/.config/opencode/cli.json` tiene `session.permissions: "autoaccept"`. Con eso, las reglas `ask` (incluidas las de `external_directory`, `verifier` y la lectura de `.env`) se aprueban solas. Por eso las operaciones destructivas están en `deny`. Si quieres que te pregunte de verdad, quita `autoaccept` de `cli.json` o cambia `ask` por `deny` según el caso.

Ajustes habituales:

- **Pedir aprobación para todo el shell** (con `autoaccept` desactivado): añade al principio de `permissions` en `.opencode/opencode.jsonc`:
  ```jsonc
  { "action": "shell", "resource": "*", "effect": "ask" },
  ```
  y debajo una lista blanca de comandos seguros, por ejemplo `git status *`, `git diff *`.
- **Lista blanca estricta para `verifier`**: en `.opencode/agents/verifier.md`, cambia `effect: ask` de la regla `shell *` por `effect: deny` y añade reglas `allow` para los comandos de `AGENTS.md`:
  ```yaml
  - action: shell
    resource: "pnpm test *"
    effect: allow
  ```
- **Dar más libertad**: quita de `.opencode/opencode.jsonc` las reglas `deny` que no quieras (por ejemplo `git push`) y cámbialas por `ask`.

## Ampliar el harness

Todo es Markdown/JSONC editable:

- **Más contexto:** crea `.opencode/context/<tema>.md` y añádelo al índice de `AGENTS.md`.
- **Otro subagente:** copia `reviewer.md` o `verifier.md` en `.opencode/agents/<nombre>.md`, cambia `description`, prompt y permisos. Para tareas concretas del proyecto (migraciones, documentación, i18n) suele bastar un subagente pequeño.
- **Más comandos:** añade `.opencode/commands/<nombre>.md`. El frontmatter admite `description`, `agent`, `model` y `subagent: true`. El cuerpo es el prompt; usa `$ARGUMENTS` o `$1`.
- **Skills:** crea `.opencode/skills/<nombre>/SKILL.md` con frontmatter `name` y `description`. Se cargan bajo demanda por el modelo; útiles para procedimientos repetitivos o que deban activarse solos. No están incluidas en la plantilla para mantenerla pequeña.
- **Modelo por agente (opcional):** añade `model: provider/model#variant` en el frontmatter del agente. Si se omite, el subagente hereda el modelo del padre; no hay modelos hardcodeados.
- **Reglas por área (monorepo):** puedes añadir `AGENTS.md` anidados en subdirectorios; OpenCode los descubre al explorar esa zona.

## Referencias

- [OpenCode — Agents](https://opencode.ai/docs/agents/)
- [OpenCode — Permissions](https://opencode.ai/docs/permissions/)
- [OpenCode — Commands](https://opencode.ai/docs/commands/)
- [OpenCode — Skills](https://opencode.ai/docs/skills/)
- [OpenCode — Plugins](https://opencode.ai/docs/plugins/)

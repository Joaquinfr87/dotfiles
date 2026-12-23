# AGENTS.md — Guía del proyecto

> Plantilla de `opencode-harness`. Completa los `TODO` al iniciar el proyecto y mantenla al día con `/learn`.
> Mantén este archivo corto (<100 líneas). El detalle va en `.opencode/context/` y se lee solo cuando hace falta.

## Proyecto

- Nombre: TODO
- Propósito: TODO (una o dos frases)
- Stack: TODO (lenguaje, frameworks, gestor de paquetes)
- Estructura: TODO (carpetas clave y qué vive en cada una)

## Comandos

- Instalar: TODO (ej. `pnpm install`)
- Desarrollo: TODO (ej. `pnpm dev`)
- Verificación: TODO (lint, typecheck, tests, build; los comandos exactos que ejecuta `verifier`)
- Un solo test: TODO (ej. `pnpm test -- ruta/al/test`)

## Contexto bajo demanda

Lee solo lo necesario antes de tocar esa área y actualízalo si cambia:

- `.opencode/context/architecture.md` — TODO: créalo si el diseño no es obvio.
- `.opencode/context/conventions.md` — TODO: patrones y convenciones no evidentes.
- `.opencode/context/` — otros temas (testing, API, despliegue, etc.).

## Reglas del proyecto

- TODO: reglas duras (API pública, compatibilidad, migraciones, estilo, zonas prohibidas).
- No editar `*.env*` salvo `.env.example`; no exponer secretos ni credenciales.
- No añadir dependencias nuevas sin justificarlo.
- No hacer commit ni push salvo que se pida explícitamente.

## Workflow

1. **Explorar:** para búsquedas amplias o que abarquen varias áreas, delega en el subagente `explore` (en paralelo si son independientes). Para tareas pequeñas, lee directamente.
2. **Planificar:** cambios pequeños → directo. Features, refactors o cambios con ambigüedad → presenta un plan breve y espera aprobación antes de editar.
3. **Implementar:** un solo escritor, el agente principal. Cambios pequeños y enfocados; no reescribas zonas no relacionadas.
4. **Verificar:** ejecuta la verificación definida arriba. Si la salida es grande o el usuario pide `/check`, delega en `verifier` y corrige los fallos. No declares éxito sin haber ejecutado los checks.
5. **Revisar:** antes de cerrar cambios grandes o riesgosos, usa `reviewer` (o `/review`).
6. **Aprender:** si descubres una convención estable, actualiza este archivo o `.opencode/context/` (o ejecuta `/learn`).

## Delegación

- `explore`: búsqueda y lectura de código; no edita.
- `verifier`: ejecuta los comandos de verificación y devuelve fallos resumidos; no edita. Corrige tú los fallos.
- `reviewer`: revisa los cambios en solo lectura y devuelve hallazgos por severidad.
- No uses `general` para escribir en paralelo sobre las mismas zonas.

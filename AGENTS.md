# Instrucciones de Sesión — Codex (`AGENTS.md`)

## 1. Obligatorio al Iniciar Cada Sesión
1. **Leer los archivos `.md` del proyecto** antes de actuar:
   - `docs/GDD.md` (diseño del juego, historia v2 y alcance V1 MVP)
   - `docs/ARCHITECTURE.md` (arquitectura técnica y las 5 reglas)
   - `docs/MECHANICS.md` y `docs/UI_DESIGN.md` (mecánicas, herramientas e interfaz contextual)
   - `docs/NPCS.md` y `docs/NPC_VISUAL_DESIGN.md` (elenco de 22 NPCs y diseño visual R15)
   - `docs/ROADMAP_V1.md` (estado por bloques V1)
   - `docs/ASSETS_CATALOG.md` (catálogo de placeholders `NombreGeneral_id` para modelado 3D)
   - `docs/DEV_SETUP.md` (entorno, MCP y checklist de arranque)
   - `Memory.md` (bitácora de cambios previos)
   - `pending_task.md` (tareas y decisiones abiertas)
2. **Verificar entorno y MCP:**
   - Comprobar el gateway MCP compartido (`http://127.0.0.1:8765/mcp`) con `roblox-mcp status` o `list_roblox_studios`.
   - Ejecutar `./scripts/start-dev.sh` para validar las 4 puertas (`rojo build`, `lune`, `selene`, `stylua`) y levantar `rojo serve`.
   - Confirmar en Roblox Studio una única conexión Rojo y el build stamp en Output.

## 2. Reglas de Ingeniería
- **Disco como única fuente de verdad:** Todo código vive en `src/`; no editar scripts dentro de Studio.
- **Lógica pura en `src/shared/Core/`** con pruebas headless en `tests/`.
- **Remotes en `src/shared/Net.luau`** y **parámetros de balance en `src/shared/Config/`**.
- **Puertas de verificación:** Correr `./scripts/check.sh` tras cada cambio de código.
- **Subir assets a Roblox:** `./scripts/upload-asset.py <archivo>` (modelo, imagen o audio; no necesita Studio). Valida la key con `--check`. Las subidas son permanentes: confirmar con el usuario antes de cada una y versionar `assets/uploads.json`. Nunca leer, imprimir ni subir a Git `.env`.

## 3. Obligatorio al Agregar Cambios
1. **Informar al usuario** de cada cambio agregado.
2. **Documentar en `Memory.md`** los cambios realizados.
3. **Actualizar `pending_task.md`** con lo completado y los próximos pasos.

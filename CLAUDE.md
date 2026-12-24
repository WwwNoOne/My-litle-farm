# Instrucciones de Sesión — Claude Code (`CLAUDE.md`)

## 1. Obligatorio al Iniciar Cada Sesión
1. **Leer los archivos `.md` clave** al comenzar:
   - `docs/GDD.md` (diseño del juego, historia v2, alcance V1 MVP)
   - `docs/ARCHITECTURE.md` (estructura Luau, Knit/Net/Core/Config, 5 reglas)
   - `docs/MECHANICS.md` y `docs/UI_DESIGN.md` (mecánicas, herramientas e interfaz contextual)
   - `docs/NPCS.md` y `docs/NPC_VISUAL_DESIGN.md` (elenco de 22 NPCs y diseño visual R15)
   - `docs/ROADMAP_V1.md` (estado por bloques V1)
   - `docs/ASSETS_CATALOG.md` (catálogo de placeholders `NombreGeneral_id` para modelado 3D)
   - `docs/DEV_SETUP.md` (arranque del entorno y MCP)
   - `Memory.md` (bitácora de cambios)
   - `pending_task.md` (tareas y decisiones pendientes)
2. **Arrancar / verificar el entorno de desarrollo:**
   - Verificar gateway MCP compartido (`http://127.0.0.1:8765/mcp`): `roblox-mcp status` y herramienta `list_roblox_studios`.
   - Si no está corriendo `rojo serve`, arrancar con `./scripts/start-dev.sh` (valida toolchain + 4 puertas + `rojo serve` en puerto `34872`).
   - En Roblox Studio: conectar el plugin Rojo **una sola vez** y confirmar el build stamp en Output.

## 2. Reglas de Ingeniería
- **Disco es la única fuente de verdad:** Edita solo en `src/`, nunca scripts en Studio ni por MCP.
- **Lógica pura en `src/shared/Core/`** testeable en Lune (`lune run tests/run`).
- **Remotes declarados en `src/shared/Net.luau`** y **tunables en `src/shared/Config/`**.
- **Validar antes de probar en Studio:** `./scripts/check.sh` debe terminar en verde.
- **Subir assets a Roblox:** `./scripts/upload-asset.py <archivo>` (modelo, imagen o audio; no necesita Studio). Valida la key con `--check`. Las subidas son permanentes: confirmar con el usuario antes de cada una y versionar `assets/uploads.json`. Nunca leer, imprimir ni subir a Git `.env`.

## 3. Obligatorio al Agregar Cambios
1. **Informar cada cambio agregado** al usuario.
2. **Registrar el cambio en `Memory.md`** (fecha, resumen y archivos modificados).
3. **Actualizar `pending_task.md`** con el progreso y nuevas decisiones pendientes.

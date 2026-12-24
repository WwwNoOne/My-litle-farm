# Instrucciones de Sesión — Antigravity (`Agy.md`)

## 1. Obligatorio al Iniciar Cada Sesión
1. **Leer la documentación del proyecto** antes de proponer o editar nada:
   - `docs/GDD.md` (diseño, historia v2, alcance V1 MVP)
   - `docs/ARCHITECTURE.md` (estructura, 5 reglas de ingeniería)
   - `docs/MECHANICS.md` y `docs/UI_DESIGN.md` (mecánicas, herramientas e interfaz contextual)
   - `docs/NPCS.md` y `docs/NPC_VISUAL_DESIGN.md` (elenco de 22 NPCs y diseño visual R15)
   - `docs/ROADMAP_V1.md` (estado por bloques V1)
   - `docs/ASSETS_CATALOG.md` (catálogo de piezas placeholder `NombreGeneral_id` para modelado posterior)
   - `docs/DEV_SETUP.md` (entorno, MCP y arranque)
   - `Memory.md` (últimos cambios realizados)
   - `pending_task.md` (tareas y decisiones pendientes)
2. **Verificar el entorno y conexión MCP:**
   - Llamar a `list_roblox_studios` (MCP `roblox-studio`) para confirmar si Roblox Studio está abierto y conectado.
   - Si el MCP no responde, indicar o ejecutar `roblox-mcp status` / `roblox-mcp restart` (gateway compartido en `http://127.0.0.1:8765/mcp`).
   - Recordar al usuario arrancar `./scripts/start-dev.sh` para tener `rojo serve` activo (una sola conexión Rojo en Studio).

## 2. Reglas de Desarrollo (No Negociables)
- **Disco como única fuente de verdad:** Todo código Luau vive en `src/`. Nunca editar scripts dentro de Studio ni usar `set_script_source` por MCP.
- **Lógica pura en `src/shared/Core/`:** Sin `Instance`/`Vector3`/`CFrame`, siempre con specs en `tests/` verificadas con `lune run tests/run`.
- **Remotes en `src/shared/Net.luau`** y **valores balanceables en `src/shared/Config/`**.
- **Servidor autoritativo:** Validar tipos, rangos y propiedad de parcela en el servidor antes de mutar estado.
- **Puertas en verde antes de cerrar:** Ejecutar `./scripts/check.sh` (`rojo build`, `lune`, `selene`, `stylua`) después de cambios en Luau.
- **Placeholders y catálogo de assets:** Al programar o armar escenas en greybox, usar piezas/Parts renombradas como `NombreGeneral_id` (ej. `Arbol_1`, `Arbol_2`) y registrar cada una en `docs/ASSETS_CATALOG.md` bajo su sección correspondiente con: **medidas**, **tipo**, **requisitos adicionales** (rigs, animaciones, colisiones, etc.) y una **descripción visual breve** (se detallará mejor cuando el juego ya funcione para que otro agente haga los modelos 3D).

## 3. Obligatorio al Terminar o Agregar Cambios
1. **Informar al usuario** de cada cambio agregado de forma clara y concisa.
2. **Actualizar `Memory.md`** con fecha, resumen de cambios y archivos tocados.
3. **Actualizar `pending_task.md`** marcando tareas completadas y añadiendo nuevos pendientes o decisiones.

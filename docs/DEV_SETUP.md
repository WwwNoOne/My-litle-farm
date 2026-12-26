# Entorno de Desarrollo, MCP y Arranque de Sesión

Guía práctica para preparar herramientas y arrancar el entorno de desarrollo de **My Little Farm** en cada sesión (Linux).

---

## 1. Arquitectura del Entorno Local

| Componente | Estado / Herramienta | Propósito |
|---|---|---|
| **Roblox Studio (Linux)** | TuxBlox (preferido) o Vinegar | Editor 3D, pruebas en Playtest y escena |
| **Roblox Studio MCP** | `roblox-studio-mcp.service` (`http://127.0.0.1:8765/mcp`) | Gateway compartido para **Antigravity, Claude Code, Codex y opencode** a la vez |
| **Control MCP** | `roblox-mcp` (`~/.local/bin/roblox-mcp`) | Ver estado, reiniciar gateway, listar Studios conectados y ver logs |
| **Toolchain Luau** | **Rokit** (`rokit.toml`) → Rojo, Wally, Lune, Selene, StyLua | Sincronización disco→Studio, paquetes, tests headless, lint y formato |
| **Modelado 3D** | **Blender** (Flatpak: `org.blender.Blender`) | Piezas modulares diorama/cozy con bordes biselados |
| **Cliente Roblox** | **Sober** (Flatpak: `org.vinegarhq.Sober`) | Pruebas de juego fuera de Studio |

---

## 2. Instalación Única de Herramientas (Primera Vez)

Si `rojo`, `wally`, `lune`, `selene` o `stylua` no están instalados aún en tu máquina, ejecuta:

```bash
./scripts/install-tools.sh
```

Este script:
1. Instala **Rokit** (si falta) en `~/.rokit/bin` (ya está en tu `PATH`).
2. Ejecuta `rokit install` usando `rokit.toml` para instalar las versiones fijadas de:
   - `rojo` (sync disco ↔ Studio y `rojo build`)
   - `wally` (gestor de paquetes Luau: Knit, Signal, Trove, Promise)
   - `lune` (runtime headless para tests de `src/shared/Core/`)
   - `selene` (linter Luau)
   - `stylua` (formateador Luau)
3. Ejecuta `wally install` para poblar `Packages/`.

> **Plugin Rojo en Studio:** Instala el plugin oficial de **Rojo** dentro de Roblox Studio (Creator Store o `rojo plugin install`) para conectar Studio a `localhost:34872`.

---

## 3. Conexión MCP de Roblox Studio

Tu máquina usa un **gateway compartido** por `systemd --user`:
- Habla con Roblox Studio por el puerto `13469`.
- Expone el MCP por HTTP en `http://127.0.0.1:8765/mcp` para que **Antigravity, Claude Code, Codex y opencode** puedan conectarse simultáneamente.

### Comandos útiles de MCP
```bash
roblox-mcp status     # Verifica servicio systemd, puertos 8765/13469, Studio y clientes
roblox-mcp studios    # Lista las instancias de Studio conectadas
roblox-mcp restart    # Reinicia el gateway si se desconecta o traba
roblox-mcp logs 40    # Muestra las últimas 40 líneas de log del gateway
```

### Regla de uso del MCP
- **SÍ usar MCP para:** inspeccionar el DataModel (`list_roblox_studios`, `get_studio_state`, `search_game_tree`, `inspect_instance`), leer logs (`get_console_output`), capturas (`screen_capture`), pruebas (`start_stop_play`), geometría/escena.
- **NO usar MCP para:** editar scripts de gameplay (todo código vive en `src/` y entra a Studio vía `rojo serve`).

---

## 4. Cómo Arrancar el Entorno en Cada Sesión (Checklist)

Sigue estos pasos al comenzar cualquier sesión de trabajo:

### Paso 1 — Abrir Roblox Studio
Abre Roblox Studio (vía TuxBlox o Vinegar) y carga el archivo del juego (o un Place nuevo si es la primera vez). Asegúrate de tener habilitado el **MCP / Assistant** en Studio.

### Paso 2 — Verificar MCP y Toolchain
En una terminal dentro de la carpeta del proyecto:
```bash
cd /home/miranda/Documentos/Proyectospersonales/My-litle-farm
./scripts/start-dev.sh
```
Qué hace `start-dev.sh`:
1. Comprueba el estado del gateway MCP (`roblox-mcp status`) y verifica si Studio está conectado.
2. Verifica que `rojo`, `wally`, `lune`, `selene` y `stylua` estén disponibles.
3. Ejecuta las puertas de verificación (`./scripts/check.sh`).
4. Arranca `rojo serve` en el puerto `34872`.

### Paso 3 — Conectar Rojo en Studio (UNA sola conexión)
1. En Roblox Studio, abre el plugin **Rojo** y haz clic en **Connect** (`localhost:34872`).
2. Verifica en la ventana **Output** de Studio que aparezcan las líneas del **build stamp**:
   - `[MyLittleFarm][Server] Boot v0.1.6-aniversario`
   - `[MyLittleFarm][Client] Boot v0.1.6-aniversario`
3. ⚠️ **Nunca conectes dos servidores Rojo a la vez** (duplica ModuleScripts y rompe Knit).

### Probar misiones sin esperar
Durante Play, en la barra de comandos con la vista **Servidor**. Solo funcionan en Studio:

```lua
workspace:SetAttribute("PruebaSinGuardar", true)   -- primero: no toca la partida guardada
workspace:SetAttribute("PruebaMision", "Luna_1:1") -- salta a ese paso (0 borra la misión)
workspace:SetAttribute("PruebaHecha", "Luna_1")    -- la da por terminada, sin recompensa
workspace:SetAttribute("PruebaMateriales", true)   -- monedas, gemas, madera, piedra, cosechas y esencia
workspace:SetAttribute("PruebaDia", 13)            -- día del jugador
workspace:SetAttribute("PruebaAdelanto", 6)        -- adelanta el reloj 6 horas del valle en total
```

**Jugador automático.** Recorre las misiones con los avisos y diálogos reales, en su día y su hora. Va a saltos, así que no comprueba caminos ni ritmo. Vista **Cliente**; no guarda la partida. Las 14 primeras tardan unos 6 minutos y las 18 del pueblo, unos 8, y las 18 de la Tanda 3, otros tantos. El resultado queda en `workspace.PruebaRegistro`:

```lua
require(game.ReplicatedStorage.Shared.Dev.QuestBot).Run()            -- todas
require(game.ReplicatedStorage.Shared.Dev.QuestBot).Run({ "Mia_2" }) -- solo esa, con las anteriores hechas
```

Tras una prueba sin guardar, espera 3 minutos antes de volver a dar a Play: hasta entonces la partida sigue bloqueada y entras con una vacía, que no se guarda.

### Paso 4 — Arrancar tu Agente IA (Antigravity / Claude Code / Codex)
Al iniciar el chat, el agente leerá automáticamente:
1. Su archivo de instrucciones (`Agy.md`, `CLAUDE.md` o `AGENTS.md`)
2. `docs/GDD.md` y `docs/ARCHITECTURE.md`
3. `Memory.md` (últimos cambios) y `pending_task.md` (qué sigue)

---

## 5. Comandos Rápidos del Día a Día

```bash
# Validar build + tests + lint + formato antes de probar en Studio
./scripts/check.sh

# Auto-formatear Luau con StyLua y revalidar
./scripts/check.sh --fix

# Correr solo los tests unitarios de lógica pura (sin Studio)
lune run tests/run

# Construir archivo .rbxl local para respaldo o inspección
rojo build -o build/MyLittleFarm.rbxl

# Abrir Blender (Flatpak)
flatpak run org.blender.Blender &
```

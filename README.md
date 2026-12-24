# My Little Farm (Roblox)

Juego **cozy farming simulator** en Roblox con estética diorama/estilizada, intro narrativa en viñetas estilo cómic, granja y pueblo personal (`MaxPlayers = 1`, 22 NPCs) y feria agrícola social opcional en Sub-Place.

---

## Documentación del Proyecto

- **Diseño del Juego (GDD):** [docs/GDD.md](docs/GDD.md)
- **Lista maestra de medidas de construcción:** [docs/MEASURES.md](docs/MEASURES.md)
- **Mecánicas y prioridades de producción:** [docs/MECHANICS.md](docs/MECHANICS.md)
- **Diseño y funciones de la UI contextual:** [docs/UI_DESIGN.md](docs/UI_DESIGN.md)
- **Personajes y habitantes:** [docs/NPCS.md](docs/NPCS.md) · [docs/NPC_VISUAL_DESIGN.md](docs/NPC_VISUAL_DESIGN.md)
- **Arquitectura Técnica y Reglas:** [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- **Catálogo de Assets 3D (Placeholders):** [docs/ASSETS_CATALOG.md](docs/ASSETS_CATALOG.md)
- **Entorno Dev, MCP y Arranque de Sesión:** [docs/DEV_SETUP.md](docs/DEV_SETUP.md)
- **Bitácora de Cambios:** [Memory.md](Memory.md)
- **Plan de Ejecución por Bloques (V1):** [docs/ROADMAP_V1.md](docs/ROADMAP_V1.md)
- **Tareas y Decisiones Pendientes:** [pending_task.md](pending_task.md)
- **Guías para Agentes IA:** [Agy.md](Agy.md) · [CLAUDE.md](CLAUDE.md) · [AGENTS.md](AGENTS.md)

---

## Arranque Rápido en Cada Sesión

1. **Abre Roblox Studio** (TuxBlox / Vinegar) y verifica que el MCP esté habilitado.
2. **Inicia el entorno de desarrollo** desde la raíz del repo:
   ```bash
   ./scripts/start-dev.sh
   ```
   Esto verifica el gateway MCP (`roblox-mcp status`), corre las 4 puertas (`rojo build`, `lune`, `selene`, `stylua`) y levanta `rojo serve` en el puerto `34872`.
3. **Conecta Rojo en Studio** (una sola conexión) y confirma en **Output** el build stamp:
   - `[MyLittleFarm][Server] Boot v0.1.0-mvp`
   - `[MyLittleFarm][Client] Boot v0.1.0-mvp`

### Comandos Útiles
```bash
./scripts/install-tools.sh   # Primera vez: instala Rokit, Rojo, Wally, Lune, Selene, StyLua y Packages/
./scripts/check.sh           # Valida build + tests + lint + formato
./scripts/check.sh --fix     # Formatea con StyLua y revalida
roblox-mcp status            # Estado del gateway MCP compartido (http://127.0.0.1:8765/mcp)
roblox-mcp restart           # Reinicia el gateway MCP si Studio no responde
```

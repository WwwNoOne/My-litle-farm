# Arquitectura Técnica — My Little Farm

Este documento define las reglas de ingeniería, estructura de carpetas y convenciones del proyecto en Roblox Luau.

---

## 1. Las 5 Reglas Fundamentales

1. **El disco es la única fuente de verdad.** Studio se conecta mediante `rojo serve`. Nunca edites scripts directamente dentro de Studio ni uses `set_script_source` por MCP. El MCP de Roblox Studio se usa para geometría, inspección, pruebas de escena y capturas.
2. **Lógica pura en `src/shared/Core/`, `Instance` en los bordes.** Toda fórmula o regla de negocio (crecimiento de cultivos, precios, recompensas de limpieza, validaciones numéricas) vive en `Core/` usando tipos puros de Luau (números, tablas, strings) sin `Vector3`/`CFrame`/`Instance`, para poder probarla sin Studio con **Lune**.
3. **Red explícita en `src/shared/Net.luau`.** Todos los `RemoteEvent` de gameplay se declaran en un único módulo (`Net.luau`). Knit se usa para ciclo de vida e inyección de dependencias, no como transporte oculto.
4. **Los cosméticos nunca rompen el gameplay.** VFX, SFX, animaciones y transiciones de UI se ejecutan de forma asíncrona y protegida con `pcall` + `warn` (nunca `pcall` silencioso).
5. **Todo valor balanceable vive en `src/shared/Config/`.** Precios, tiempos de crecimiento, recompensas y límites se ajustan editando datos en `Config/`, nunca números mágicos en Services/Controllers.

---

## 2. Autoridad del Servidor

> **El servidor es dueño del estado del juego. El cliente solo muestra y solicita.**

| Responsabilidad | Dónde vive |
|---|---|
| Monedas, inventario, progreso de limpieza, cultivos, parcela asignada | **Servidor (`src/server/Services/`)** |
| Validación de compras, ventas, cosechas y zona actual (granja o pueblo, según la posición) | **Servidor** |
| Persistencia (`DataStoreService`) | **Servidor (`DataService`)** |
| Intro de cómic, HUD, tiendas UI, inputs, VFX/SFX locales | **Cliente (`src/client/Controllers/`)** |

Todo evento que llega del cliente es una **petición**, nunca un hecho: validar tipo (`typeof`), rango, distancia/propiedad de parcela y cooldown antes de mutar estado.

---

## 3. Estructura del Proyecto

```text
My-litle-farm/
├── README.md                    # Entrada principal y comandos rápidos
├── CLAUDE.md / AGENTS.md / Agy.md # Instrucciones de sesión para agentes IA
├── Memory.md                    # Bitácora cronológica de cambios
├── pending_task.md              # Tareas y decisiones pendientes
├── default.project.json         # Mapa de Rojo hacia el DataModel de Roblox
├── rokit.toml                   # Versiones fijadas del toolchain (Rojo, Wally, Lune, Selene, StyLua)
├── wally.toml                   # Dependencias Luau (Knit, Promise, Signal, Trove)
├── selene.toml                  # Linter Luau
├── stylua.toml                  # Formateador Luau
├── docs/
│   ├── GDD.md                   # Game Design Document
│   ├── ARCHITECTURE.md          # Este documento
│   ├── MECHANICS.md             # Backlog de mecánicas, animaciones y SFX
│   ├── UI_DESIGN.md             # Diseño funcional de la UI contextual
│   ├── NPCS.md                  # Elenco de 22 personajes, vínculos e historias
│   ├── NPC_VISUAL_DESIGN.md     # Fichas visuales R15 y atuendos A/B de los 22 NPC
│   ├── ASSETS_CATALOG.md        # Catálogo de piezas placeholder NombreGeneral_id
│   ├── ROADMAP_V1.md            # Plan de ejecución activo por bloques V1
│   └── DEV_SETUP.md             # Entorno, MCP y arranque de cada sesión
├── scripts/
│   ├── install-tools.sh         # Instala Rokit + toolchain + paquetes Wally
│   ├── check.sh                 # 4 puertas previas a Studio (build, tests, lint, format)
│   └── start-dev.sh             # Arranque de sesión (verifica MCP + lanza rojo serve)
├── assets/
│   ├── blender/                 # Archivos .blend (diorama, edificios, parcela modular)
│   ├── comic/                   # Viñetas 2D de la intro (estilo ZZZ)
│   ├── exports/                 # Modelos .fbx / .glb / .rbxmx listos para importar
│   └── ui/                      # Iconos, mockups y miniaturas
├── src/
│   ├── server/
│   │   ├── init.server.luau     # Arranque servidor + build stamp + Knit.Start()
│   │   ├── Modules/
│   │   │   ├── HouseShell.luau      # Paredes, barandas, techos y tejado automáticos de la casa
│   │   │   ├── NPCRig.luau          # Cuerpo de un NPC: animaciones, giro y caminata
│   │   │   ├── PlacementHandler.luau # Autoridad común de colocar, mover y quitar (granja y casa)
│   │   │   ├── TownRamps.luau       # Rampas provisionales a las alturas del pueblo
│   │   │   └── TerrainPaint.luau    # Limpieza/restauración de césped 3D bajo labrado y obras
│   │   └── Services/
│   │       ├── DataService.luau     # Persistencia DataStoreService (session lock, autosave, offline)
│   │       ├── PlotService.luau     # Limpieza permanente (Capa 4) y reparación Puentes/Rampas
│   │       ├── ResourceService.luau # Recursos renovables, tala, tocones y recolección directa
│   │       ├── CropService.luau     # Cultivos data-driven (8×8), riego opcional y pinos
│   │       ├── BuildService.luau    # Granja: usa PlacementHandler + césped y bono de caminos
│   │       ├── HouseService.luau    # Casa: cuartos (PlacementHandler), estilos (HouseShell) y cabaña inicial
│   │       ├── NPCService.luau      # Habitantes: rutinas, compañeros, diálogos y encargos
│   │       ├── QuestService.luau    # Misiones: escenas con respuestas, avance y recompensas
│   │       └── EconomyService.luau  # Tiendas V1, zona del jugador y logística Zona de Carga
│   ├── client/
│   │   ├── init.client.luau     # Arranque cliente + build stamp + Knit.Start()
│   │   ├── UI/                  # Theme, CatalogPanel, PlacementToolbar, HouseHud, DialoguePanel y QuestPanel
│   │   └── Controllers/
│   │       ├── IntroComicController.luau  # Intro cómic 10–15s con botón Saltar
│   │       ├── FarmController.luau        # Cultivos: vista previa 8×8, labrar, plantar y cosechar
│   │       ├── PlacementController.luau   # Construir en granja y casa: vista previa, toques y barra
│   │       ├── HouseCameraController.luau # Cámara del editor de la casa
│   │       ├── ValleyLightController.luau # Día y noche, faroles y luz del claro (única dueña de Lighting)
│   │       ├── NPCController.luau         # Diálogos, burbujas, miradas y cámara de conversación
│   │       ├── QuestController.luau       # Resumen, diario, marcadores y objetos de misiones
│   │       ├── FireflyController.luau     # Luciérnagas del Lago Superior (tras Luna 1)
│   │       ├── MagicGlowController.luau   # Claro dormido o despierto (Mia 3, Flora 1 y 3)
│   │       ├── InteractionController.luau # Raycast táctil PC/móvil, Highlight filtrado y VFX
│   │       └── UIController.luau          # UI contextual, carruseles, tiendas y carga
│   └── shared/
│       ├── Net.luau             # Registro único de RemoteEvents
│       ├── ValleyClock.luau     # Hora y día del valle, iguales en servidor y cliente
│       ├── ValleyPlaces.luau    # Posición real de los lugares y objetos de misión
│       ├── Config/              # GameConfig, CropConfig, ToolConfig, ResourceConfig, DebrisConfig,
│       │                        # RepairConfig, GridConfig, BuildConfig, HouseCatalogConfig,
│       │                        # ShopConfig, TransportConfig, PlotLayoutConfig,
│       │                        # MeasureConfig (lista maestra de medidas), PieceRecipes,
│       │                        # QuestConfig, Quests/<Personaje> (misiones como datos)
│       │                        # y Quests/TownProps y ValleyProps (objetos de las
│       │                        # misiones de las Tandas 2 y 3)
│       ├── Placement/           # PlacementRules (reglas comunes cliente/servidor) y PieceBuilder
│       ├── Dev/QuestBot.luau    # Jugador automático para probar misiones (solo Studio)
│       └── Core/                # Lógica pura sin APIs de Roblox: CropMath, ResourceMath,
│                                # InteractionRules, GridMath, UIPagination, RepairMath,
│                                # BuildMath, LogisticsMath, SaveSchema, HouseMath,
│                                # PlacementGrid (encaje y ocupación), LayoutMigration,
│                                # HouseLayout (cuartos → paredes), HouseCabin (cabaña plantilla), RoofMath (tejado),
│                                # WorldClock, DayLight, WorldArea, NPCRoutine y DialogueMath (habitantes),
│                                # QuestMath, StoryCalendar, ForestStory y Keepsakes (misiones, días, claro y recuerdos)
└── tests/
    ├── run.luau                 # Runner headless para Lune
    └── *.spec.luau              # Suite completa de pruebas unitarias de Core/
```

---

## 4. Pipeline de Validación (Antes de Tocar Studio)

```text
Editar código en disco
  1. rojo build       → ¿Compila y ensambla el árbol sin errores?
  2. lune run tests   → ¿Pasa la lógica pura en Core/?
  3. selene src       → ¿Cumple reglas de lint y evita APIs deprecadas?
  4. stylua --check   → ¿Formato consistente?
  5. rojo serve       → Studio sincroniza (1 sola conexión, verificar build stamp en Output)
```

Ejecutar todo junto con:
```bash
./scripts/check.sh
```

---

## 5. Estrategia de Servidor (Mundo Personal `MaxPlayers = 1` + Sub-Place Social)

- **Place principal (`MaxPlayers = 1`):** Un servidor dedicado por jugador con **1 granja (`Valle de la Estrella`) + 1 pueblo personal (`Pueblo_Central`)** unidos por un camino a pie (`Workspace.CaminoPueblo`; el límite de zona está en `WorldAreaConfig`). Mantiene un uso mínimo de memoria/CPU (1 sola instancia de los 22 NPCs y de la casa multi-planta) y permite historia y estado del pueblo 100% personales.
- **Sub-Place social futuro (`Feria Agrícola`):** Experiencia compartida (`20+` jugadores) en un Sub-Place independiente conectado mediante `TeleportService` para exposiciones de logros, concursos y convivencia sin sobrecargar la granja/pueblo personal.
- **Importante con Rojo:** Todo lo que deba persistir entre sesiones en `Workspace` (terreno, pueblo, estructuras fijas) vive en el Place de Studio (fuera del subárbol gestionado por Rojo, con `"$ignoreUnknownInstances": true`) para evitar que una reconexión de Rojo borre instancias de escena.

---

## 6. Convención de Placeholders y Catálogo de Assets 3D

- Durante el desarrollo de gameplay y greybox, **Antigravity (`Agy`)** construye y programa usando piezas/Parts simples renombradas con el patrón **`NombreGeneral_id`** (ej. `Arbol_1`, `Arbol_2`, `Escombro_1`).
- Cada pieza placeholder creada se anota inmediatamente en [`docs/ASSETS_CATALOG.md`](ASSETS_CATALOG.md), agrupada por categoría, indicando:
  1. **Medidas** (en studs)
  2. **Tipo / qué representa** (ej. árbol de pino, árbol de abeto)
  3. **Requisitos adicionales** (rigs, animaciones, colisiones, puntos de interacción/anclaje)
  4. **Descripción visual breve** (poca información mientras se valida el gameplay; se detallará a fondo cuando el juego ya funcione para delegar el modelado final a otro agente 3D).

---

## 7. Modelo Oficial de Construcción y Grilla (`8 × 8 studs` — Híbrido Escalonado)

Decisión aprobada sobre el mapa base `Valle de la Estrella` (`Workspace.Terrain`, terrazas planas alineadas a grilla de `4 studs`):

- **Terreno macro e hitos fijos:** `Workspace.Terrain`, ríos/playa, `Salida`/`CaminoPueblo`, `ZonaCarga_1`/`MesaCarga_1`, `EntradaMina_1`, `ViaTren_1`, `Cantera_1`, `CabanaPlaya_1`/`MuellePlaya_1`, `MuelleLago_1` y `ArbolMagico_1` (`BosqueHongos_1`) permanecen fijos.
- **Puentes y rampas fijos desbloqueables:** `Puente_1..6` y `Escalera_1..6` permanecen en sus ubicaciones fijas, iniciando en estado deteriorado/bloqueado en runtime; el jugador hace clic con los materiales requeridos en su inventario para construirlos/repararlos y desbloquear nuevas zonas del valle.
- **Área de la Casa (`ZonaCasa_1`):** Única zona con **construcción por cuartos enteros** (cuadrados o rectangulares, y terrazas, en **hasta 4 plantas** de `12 studs`; muebles y decoración libres en grilla `4 × 4 studs`). Paredes y tejado son automáticos: el servidor los deduce de los cuartos y solo se guardan los tramos con estilo cambiado. Está acotada a ese rectángulo para controlar rendimiento y tamaño de `DataStoreService`.
- **Medidas:** toda pieza usa una medida de la [lista maestra](MEASURES.md), en módulos de `4 studs`. Cultivos y caminos ocupan casillas de `8 × 8`; paredes y cercas van en la línea entre casillas; lámparas y adornos pequeños pueden ir sobre caminos.
- **Guardado:** posiciones en módulos de 4 studs desde `SchemaVersion = 2`; casa por cuartos y `HouseWalls` desde `SchemaVersion = 3`. `LayoutMigration` convierte las partidas anteriores al cargarlas.
- **Resto del valle (Grilla libre `8 × 8 studs`):**
  - **Prefabricados colocables:** Edificios de granja (`Granero`, `Gallinero`, `Molino`, `Silo`, maquinaria, corrales, cercas) vienen pre-hechos con huella fija y el jugador los coloca/rota (`90°`) libremente sin requisito obligatorio de conexión a caminos.
  - **Caminos opcionales:** Baldosas/senderos (`1×1`) colocables libremente que otorgan un bono opcional de comodidad (`+15% WalkSpeed`) sin bloquear la colocación de edificios.
  - **Cultivos y Árboles (Tocón + Semillas):** Cultivos individuales en celdas `1×1` (escalando área/cantidad con herramientas). Árboles talables sobre la grilla (`2×2` o celda con margen): talar deja **tocón** (que regenera `Tocón → Brote → Joven → Adulto`) y suelta madera + semilla de pino; quitar el tocón con Pala libera la celda permanentemente para cultivar/construir y permite al jugador plantar su propio bosque maderero con semillas.
- **Validación en servidor:** Toda colocación se valida por raycast (`ΔY ≤ 0.6`, material `Grass`/`LeafyGrass`, fuera de `NoBuildZones` y celdas ocupadas) y se persiste en coordenadas de grilla del perfil del jugador.
- **Césped 3D limpio bajo tierra labrada y construcciones (`src/server/Modules/TerrainPaint.luau`):** Al labrar casillas (`TillSoil`) o colocar edificios/caminos en Modo Construcción, el servidor reemplaza el material superficial de `Enum.Material.Grass` por `Ground` o `LeafyGrass` en los voxeles cubiertos (eliminando las briznas 3D de `Terrain.Decoration` para que nunca atraviesen cultivos ni estructuras) y restaura el material original al retirar el elemento.

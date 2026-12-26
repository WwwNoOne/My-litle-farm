# Bitácora de Cambios (`Memory.md`)

Registro cronológico de cambios estructurales, de diseño y de código en **My Little Farm**.

---

## 2026-12-23 — Organización de Documentos, Estructura del Proyecto y Entorno Dev

### Qué se hizo
- **Documentación organizada:**
  - Se estructuró el GDD original en [`docs/GDD.md`](docs/GDD.md) (eliminando el `GDD.md` sin formato en raíz).
  - Se creó [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) con las 5 reglas de ingeniería, autoridad del servidor, estructura de carpetas y estrategia de 1→10 parcelas.
  - Se creó [`docs/DEV_SETUP.md`](docs/DEV_SETUP.md) con la configuración del gateway MCP compartido (`roblox-mcp` en `127.0.0.1:8765`), toolchain Rokit y checklist de arranque de sesión.
  - Se actualizaron [`README.md`](README.md), [`Agy.md`](Agy.md), [`CLAUDE.md`](CLAUDE.md) y [`AGENTS.md`](AGENTS.md) con el protocolo de arranque en cada sesión.
- **Estructura base de Roblox (Rojo + Wally + Knit + Lune):**
  - Configuraciones creadas: `default.project.json`, `rokit.toml`, `wally.toml`, `selene.toml`, `stylua.toml`, `.gitignore`.
  - Módulos compartidos: `src/shared/Net.luau`, `src/shared/Config/{GameConfig,CropConfig,ShopConfig}.luau`, `src/shared/Core/CropMath.luau`.
  - Servidor (`src/server/`): `init.server.luau` + esqueletos de `DataService`, `PlotService`, `CropService`, `EconomyService`.
  - Cliente (`src/client/`): `init.client.luau` + esqueletos de `IntroComicController`, `FarmController`, `UIController`.
  - Pruebas headless: `tests/run.luau` y `tests/CropMath.spec.luau` (4 pruebas unitarias).
  - Carpetas de arte: `assets/{blender,comic,exports,ui}/`.
- **Scripts y entorno verificado:**
  - Creados `scripts/install-tools.sh`, `scripts/check.sh`, `scripts/start-dev.sh`.
  - Instalados con Rokit 1.2.0: `rojo 7.4.4`, `wally 0.3.2`, `lune 0.8.9`, `selene 0.28.0`, `stylua 2.0.2`.
  - Instalados paquetes Wally en `Packages/`: `Knit`, `Signal`, `Trove`, `Promise`, `Comm`, `Option`.
  - Verificada conexión MCP en vivo con Roblox Studio (`list_roblox_studios` -> `Place1` en modo `Edit`).
  - Verificadas las 4 puertas en verde con `./scripts/check.sh`: `rojo build`, 4/4 tests en `lune`, 0 errores en `selene`, formato OK en `stylua`.

### Corrección posterior (mismo día)
- Se añadió `"$ignoreUnknownInstances": true` en [default.project.json](default.project.json) (`DataModel`, `ReplicatedStorage`, `ServerScriptService`, `StarterPlayer`, `StarterPlayerScripts`) para evitar que Rojo intente borrar servicios internos de Studio o instancias existentes al conectar.
- Se actualizó `rojo` en [rokit.toml](rokit.toml) de `7.4.4` a `7.7.1` (`protocolVersion: 5`) para coincidir con el plugin `Rojo.rbxm` 7.7.1 instalado en Roblox Studio y resolver `rejectWrongProtocolVersion`.
- **Decisión de desarrollo (Placeholders & Catálogo 3D):** Se creó [docs/ASSETS_CATALOG.md](docs/ASSETS_CATALOG.md) y se documentó en `Agy.md`, `docs/ARCHITECTURE.md`, `CLAUDE.md`, `AGENTS.md` y `README.md` que Antigravity usará piezas placeholder `NombreGeneral_id` registrando medidas, tipo, requisitos técnicos (rigs/animaciones/colisiones) y una descripción visual breve para su posterior reemplazo por un agente de modelado 3D.

## 2026-12-23 — Revisión del diseño de la parcela

- Se definió el recorrido del río desde la zona alta al noroeste hasta la zona baja al sureste, en diagonal y con dos curvas en S.
- Se detalló una escala preliminar de 960 × 768 studs y una distribución agrícola con seis campos, huerta inicial, frutal, invernadero, arbustos y reserva de ampliación. La huerta y los seis campos ofrecen una capacidad espacial de hasta 768 casillas estándar.
- Archivos actualizados: `docs/GDD.md` y `pending_task.md`. Queda pendiente validar el terreno y las medidas en el greybox de Studio.

## 2026-12-23 — Recopilación de mecánicas y plano V1 por capas

- Se creó [`docs/MECHANICS.md`](docs/MECHANICS.md) con las mecánicas investigadas de cultivo, limpieza, cuidado de animales y desbloqueo de zonas, organizadas por prioridad y por programación, arte, animaciones y sonidos. Incluye referencias de juegos y videos.
- Se trasladó el desarrollo detallado del mapa preliminar de `docs/GDD.md` a [`pending_task.md`](pending_task.md#parcela--diseño-de-referencia-v1), donde se registran las medidas, zonas, relieve, recorrido del río en doble S y las cuatro capas de producción en orden (terreno, estructuras, vegetación y obstáculos).
- Se añadió [`docs/references/parcela_v1_greybox.png`](docs/references/parcela_v1_greybox.png) como referencia espacial inicial del terreno. Todas las superficies agrícolas están marcadas como zonas de cultivo genéricas, de libre elección del jugador.
- Se actualizó `README.md` con el enlace al backlog. Se mantiene pendiente la construcción y validación de la capa 1 del terreno en Studio.
- **Inicio V1 — Capa 1 (Terreno greybox de la Parcela V1):**
  - Se creó [`src/shared/Config/PlotLayoutConfig.luau`](src/shared/Config/PlotLayoutConfig.luau) como fuente de verdad de las medidas (`960 × 768 studs`), nodos del río en doble S y las 20 zonas del plano `docs/references/parcela_v1_greybox.png`.
  - Se generó el terreno voxel en Studio (`Workspace.Terrain`, 12 chunks) con terrazas niveladas (baja `+2/+4`, intermedia `+10..+26`, alta `+44..+52`, mirador `+68`), río en doble curva S de `+46` a `-4` con agua y riberas de arena, y paleta cálida.
  - Se colocaron las 20 placas de referencia (`Workspace.PlotTemplate_Capa1_Referencias`) con nombres `NombreGeneral_id` ajustadas a la altura real del terreno mediante raycast y `SpawnLocation` en `Entrada_1`.
  - Se validó visualmente con capturas de Studio (`screen_capture`) y se actualizaron `docs/ASSETS_CATALOG.md` y `pending_task.md`.
- **Actualización de Terreno Capa 1 — "Valle de la Estrella" (`1280 × 720 studs`):**
  - Se tomó como nueva referencia visual [`docs/references/Gemini_Generated_Image_2629d9e4a77e7421.jpeg`](docs/references/Gemini_Generated_Image_2629d9e4a77e7421.jpeg) ("Valle de la Estrella", proporción 16:9).
  - Se esculpió el terreno completo en Studio (`Workspace.Terrain`, 16 chunks, `1280 × 720 studs` base ajustable): cordillera norte, terraza superior (`+28`) con Lago Superior, Estanque Norte, rampa de acceso y zona de mina/vías; cantera NE (`Slate`); meseta plana de la Granja Oeste (`+12`); Bosque de Hongos SW; Lago Central con Isla Central; Río Oeste y Río Este; Colinas Verdes al este; Playa de arena y Océano al sur con islotes rocosos y caminos de tierra pintados sobre el terreno.
  - Se colocaron 16 placas de referencia (`Workspace.ValleEstrella_Capa1_Referencias`) con `NombreGeneral_id` y `SpawnLocation` en el centro de la Granja.
  - Verificado visualmente en Studio con 3 capturas (`screen_capture`). Pendiente evaluación de escala/tamaño a pie por el usuario para ajustar dimensiones antes de pasar a Capa 2.
- **Ajustes de terreno Valle de la Estrella (v2, `1472 × 880 studs` con borde perimetral):**
  - Se amplió el bloque total a `1472 × 880 studs` manteniendo el área jugable de `1280 × 720` con márgenes y muros perimetrales gruesos (Oeste `+96`, Norte `+80`, Este `+96`, Sur océano ampliado) para que el Lago Superior y los bordes nunca queden al filo del vacío.
  - Se ensancharon y profundizaron ambos ríos (Río Oeste `44 studs` ancho / `11` prof., Río Este `38 studs` ancho / `10` prof.) y los lagos (`11 studs` prof.) con orillas más marcadas sin reducir el espacio útil del mapa.
  - Se reemplazaron las transiciones suaves por saltos bruscos de altura con muros rocosos marcados (`Playa +3` → `Valle +16` → `Terraza Alta +38` → `Cordillera +62..+88`), añadiendo 4 rampas transitables dedicadas (2 hacia la terraza alta y 2 hacia la playa).
  - Se engrosó el muro de contención sur del Lago Superior para evitar filtraciones visuales de agua en el acantilado.
- **Pulido de `Salida` y nivelación/continuidad del agua (preservando ediciones manuales del usuario en Studio):**
  - Se niveló el pasaje de `Workspace.Salida` (cota `Y = 16.0` con camino de tierra continuo y placa `Salida` visible sobre el suelo) y se suavizaron las colinas laterales que flanquean la salida oeste sin tocar el resto del terreno editado por el usuario.
  - Se niveló el agua de ambos ríos y lagos en planos exactos por terraza (`Lago Superior` y `Estanque Norte` a `Y = 36.0`; `Río Oeste`, `Lago Central` y `Río Este` en todo el valle a `Y = 12.0`; desembocaduras y océano a `Y = 0.5`), con cascadas continuas suaves entre niveles y sellado de rendijas/cortes junto a las orillas.
- **Terreno Cúbico Diorama (`20 studs` fijos) + Decisión de Agua Custom (Arte):**
  - Se inspeccionaron `Workspace["Zona de referencia"]` y `Workspace["R15 Dummy"]` en Studio para replicar el estilo de paredes lisas verticales cúbicas.
  - Se reconstruyó `Workspace.Terrain` (`1472 × 880 studs`, 16 chunks) con paredes ortogonales lisas alineadas a grilla de 4 studs y **saltos de altura fijos de `20 studs`** en todo el mapa (`Playa 0` → `Valle 20` → `Terraza Alta 40` → `Cordillera 60` → `Cimas 80`), manteniendo curvas únicamente en la **playa** y los **ríos/lagos**, más rampas rectas transitables y paso cúbico en `Workspace.Salida`.
  - Se eliminó toda el agua voxel (`Enum.Material.Water`): los cauces de ríos, lagos, cascadas y océano quedan excavados y vacíos para aplicar **agua estilizada custom** en la fase de Arte.
  - Se reajustaron `ValleEstrella_Capa1_Referencias`, `Salida`, `SpawnLocation`, `Zona de referencia` y `R15 Dummy` a las nuevas cotas exactas, y se documentaron ambas decisiones en `docs/GDD.md`, `docs/ASSETS_CATALOG.md` y `pending_task.md`.
- **Capa 2 — Estructuras Placeholder (`Workspace.Parcela_Capa2_Estructuras`):**
  - Se colocaron y anclaron al relieve real (medido por raycast) todas las estructuras placeholder nombradas `NombreGeneral_id`:
    - **Edificios:** `CasaGranja_1` (tejado a dos aguas corregido), `Silo_1`, `Molino_1`, `Granero_1`, `Gallinero_1`, `CabanaMina_1`, `EntradaMina_1`, `CabanaPlaya_1`.
    - **Puentes transitables (6):** `Puente_1`, `Puente_2`, `Puente_3`, `Puente_4` (rampa suave `~10.9°` hacia la playa), `Puente_5`, `Puente_6` (se retiraron las 6 placas guía naranjas reemplazadas).
    - **Escaleras/Rampas (5):** `Escalera_1` a `Escalera_5` con plataforma continua y bordillos en todos los saltos de `20 studs`.
    - **Ferrocarril y Muelles:** `ViaTren_1`, `PuenteTren_1`, `TunelTren_1`, `MuelleLago_1`, `MuellePlaya_1`, `Bote_1`.
    - **Cercas y Señalización:** `CercaGranja_1` a `CercaGranja_4` y `LetreroTP_1` (con `ProximityPrompt` en `Workspace.Salida`).
  - Todas las piezas quedaron catalogadas con medidas y requisitos técnicos en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md) y verificadas visualmente con 4 capturas en Studio.
- **Revisión y ordenamiento de ajustes del usuario (Capa 2):**
  - **Casa aislada vs. Molino/Silo:** Se centró `CasaGranja_1` aislada dentro de `ZonaCasa_1` (orientada al norte con patio amplio libre para futura decoración del jugador) y se movieron `Molino_1` y `Silo_1` a la nueva `ZonaMolino_1` junto a los campos de cultivo sur.
  - **Cultivos y cercas ordenados:** Se organizaron las placas sueltas en `ValleEstrella_Capa1_Referencias` como `ZonaCultivo_1` (norte), `ZonaCultivo_2` y `ZonaCultivo_3` (sur) y `ZonaMolino_1`; se bajaron al suelo (`Y = 22`) la placa `ZonaCultivo_2` y la cerca `CercaCultivo_2` que habían quedado flotando, y se movieron `CercaCultivo_2`/`CercaCultivo_3` dentro de `Parcela_Capa2_Estructuras.Cercas`.
  - **Bosque de Hongos:** Se respetó el nuevo claro apartado al suroeste y se niveló `BosqueHongos_1` al piso del claro.
  - **Ferrocarril terminado:** Se eliminó la copia suelta que sobresalía del borde este y se construyó `ViaTren_1` continua (`X = 740..1456`), `TopeTren_1`, `VagonMina_1`, `PuenteTren_2` (viaducto de piedra sobre la cantera sin vías flotantes) y `TunelTren_1` empotrado en un macizo rocoso cúbico al borde este.
  - **Puentes saneados:** Se renombró `puente _4` → `Puente_4` (respetando su nivel horizontal), se eliminaron 12 pilotes con coordenadas `NaN` (`Y = -1,000,000`) de los 6 puentes y se recalcularon los 44 pilotes para que apoyen firmemente en el terreno.

## 2026-12-23 — Bosque de Hongos y árbol mágico de mejoras

- Se asignó al claro existente `BosqueHongos_1`, al suroeste del mapa aprobado Valle de la Estrella, la función de albergar un árbol mágico de mejoras permanentes para la granja.
- Se añadió el sistema de ramas de cultivo y restauración (P1), animales (P2) y exploración (P3) a `docs/MECHANICS.md`, con una propuesta de recurso mágico, niveles, persistencia, arte, animaciones y sonidos. Los valores de bonificación son ejemplos pendientes de balance.
- Se registró la decisión en `pending_task.md`, incluyendo la incorporación del árbol y los hongos en la capa 3 de vegetación y la referencia al mapa actual. Quedan pendientes el diseño definitivo y la implementación del sistema.

## 2026-12-23 — Propuesta de obstáculos iniciales y vegetación renovable

- Se documentó en `docs/MECHANICS.md` la propuesta de restauración permanente, sectores de árboles talables con crecimiento por etapas, vegetación silvestre recolectable, vegetación ornamental fija y compra complementaria de madera en la Ferretería.
- Se añadió a `pending_task.md` la planificación de posiciones para los obstáculos de limpieza inicial y la vegetación de la fase actual, con la elección definitiva de recursos renovables y valores de balance pendiente de aprobación.
- Se confirmó la distribución de recursos mediante pequeñas manchas de bosque con árboles, arbustos y plantas recolectables que vuelven a crecer en puntos reservados. Las cantidades, tiempos y medidas se ajustarán durante el greybox y el balance.
- **Capa 3 — Vegetación y Comportamiento Prototipo de Recursos Renovables (`Workspace.Parcela_Capa3_Vegetacion`):**
  - **Bosque de Hongos (`ArbolMagicoYHongos/`):** Se colocó `ArbolMagico_1` en el centro de `BosqueHongos_1` (raíces, 4 nodos de ramas de colores, luz ambiental y `ProximityPrompt`), rodeado de `HongoGigante_1..6` (decorativos) y `HongoLuminoso_1..8` (recolectables renovables de `MagicEssence`).
  - **Huerta Frutal (`HuertaFrutal/`):** 9 `Manzano_1..9` en cuadrícula 3×3 en `ZonaHuertaFrutal_1` con 3 manzanas visibles por árbol (regeneración de fruta sin talar el árbol).
  - **5 Manchas de Bosque Renovables (`ManchasBosqueRenovables/ManchaBosque_1..5`):** Cada claro (`~64 × 64 studs`, fuera de cultivos, caminos y edificios) contiene 5 `ArbolTalable_*` (25 total), 3 `ArbustoBayas_*` (15 total) y 3 `PlantaSilvestre_*` (15 total), con silueta distinguible de los árboles decorativos.
  - **Vegetación Decorativa Fija (`VegetacionDecorativa/`):** 32 `ArbolDecorativo_*` (perímetro, Lago Superior, `IslaCentral_1`, Colinas Verdes), 4 `PalmeraPlaya_*`, 16 `ArbustoDecorativo_*` y 18 `FlorDecorativa_*` (`CanCollide = false` en arbustos/flores).
  - **Comportamiento jugable en Luau para prueba en Studio:**
    - Creados [`src/shared/Config/ResourceConfig.luau`](src/shared/Config/ResourceConfig.luau) (con `UseFastPrototypeTimers = true` para ver `Tocón → Brote → Joven → Adulto` en `24s` al probar, y tiempos reales `20–40 min` listos en `false`), [`src/shared/Core/ResourceMath.luau`](src/shared/Core/ResourceMath.luau), [`tests/ResourceMath.spec.luau`](tests/ResourceMath.spec.luau), [`src/server/Services/ResourceService.luau`](src/server/Services/ResourceService.luau) y HUD/toasts de prueba en [`src/client/Controllers/UIController.luau`](src/client/Controllers/UIController.luau) + evento `ResourceFeedback` en `Net.luau`.
  - Verificado con 4 capturas en Studio y `./scripts/check.sh` (4/4 puertas en verde, 7/7 tests en Lune).
- **Interacción directa por clic/toque (PC y Teléfono) + feedback visual en Capa 3:**
  - Se retiraron los 73 `ProximityPrompt` de `Workspace.Parcela_Capa3_Vegetacion` y se añadieron 73 `TapHitbox` invisibles (`CanCollide = false`, `CanQuery = true`, mínimo `6 × 6 × 6 studs`) para tocar cómodamente árboles frutales completos, arbustos completos, árboles talables y plantas pequeñas en teléfono y PC.
  - Se implementó [`InteractionController.luau`](src/client/Controllers/InteractionController.luau) (raycast al clic/toque con filtro anti-arrastre de cámara en móvil, `Highlight` sutil en rango y animación placeholder de manzanas que caen y luego flotan hacia el jugador + bayas que flotan una por una).
  - Se actualizó [`ResourceService.luau`](src/server/Services/ResourceService.luau), [`ResourceConfig.luau`](src/shared/Config/ResourceConfig.luau), [`ResourceMath.luau`](src/shared/Core/ResourceMath.luau) y [`Net.luau`](src/shared/Net.luau) (`InteractResource`) para soportar tala por golpes con puño (`3` golpes) o herramienta equipada (`ChopPower`), cosecha de árbol/arbusto completo y 8/8 tests en Lune pasando.
  - Se documentaron estas decisiones de interacción y animaciones (frutas que caen y flotan, bayas una por una, cultivos individuales que amplían con herramientas) en [`docs/MECHANICS.md`](docs/MECHANICS.md).
- **Corrección de `Highlight` y reglas de interacción por herramienta (`InteractionRules`):**
  - Se movió el `Highlight` de `Workspace` a `PlayerGui` con `Enabled = false` cuando no hay objetivo, corrigiendo el bug donde `Adornee = nil` iluminaba todo `Workspace`.
  - Se creó [`src/shared/Core/InteractionRules.luau`](src/shared/Core/InteractionRules.luau) y [`tests/InteractionRules.spec.luau`](tests/InteractionRules.spec.luau) (usado por cliente y servidor) para filtrar exactamente qué objetos se resaltan e interactúan según estado y herramienta equipada (`ToolKind` / `RequiredTool`).
- **Decisión arquitectónica confirmada — Modelo Híbrido Escalonado (Grilla `8 × 8 studs`):**
  - Se fijó en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md), [`docs/GDD.md`](docs/GDD.md), [`docs/MECHANICS.md`](docs/MECHANICS.md) y [`pending_task.md`](pending_task.md):
    1. Puentes (`Puente_1..6`) y rampas (`Escalera_1..5`) fijos y desbloqueables al hacer clic con materiales.
    2. `ZonaCasa_1` fija como única área de construcción modular custom (paredes, muebles y decoración).
    3. Resto del valle en grilla libre `8 × 8` para estructuras prefabricadas colocables/rotables (sin obligación de caminos; caminos opcionales con bono de velocidad), cultivos individuales (`1×1`) que amplían con herramientas, y árboles talables con tocón regenerable / retiro de tocón + semillas para plantar bosques propios.
- **Sistema de Cultivos Data-Driven por Categorías sobre Grilla `8 × 8`:**
  - **Configuración maestra (`src/shared/Config/`):**
    - [`CropConfig.luau`](src/shared/Config/CropConfig.luau): tabla única con 3 categorías reutilizables (`TilledCrop` anuales `Turnip/Carrot/Pumpkin` + perennes rebrotables `Strawberry/Tomato`, `BushCrop` `BlueberryBush`, `TreeCrop` `AppleTree`), precios, tiempos, rebrote, herramienta de retiro y `ModelPrefix` para swap automático en fase de Arte (`ReplicatedStorage.Assets.Crops/<ModelPrefix>_<Stage>`).
    - [`GridConfig.luau`](src/shared/Config/GridConfig.luau): grilla `8 × 8`, materiales permitidos (`Grass`/`LeafyGrass`) y `NoBuildZones` (`ZonaCasa_1`, `Salida`, escaleras, `ViaTren_1`, `SpawnLocation`, centro de `BosqueHongos_1`).
  - **Lógica pura testeable (`src/shared/Core/` + `tests/`):** [`GridMath.luau`](src/shared/Core/GridMath.luau), [`CropMath.luau`](src/shared/Core/CropMath.luau) (bono opcional de riego `+50%` y rebrote perenne) y [`InteractionRules.luau`](src/shared/Core/InteractionRules.luau) actualizados con **19/19 pruebas unitarias en Lune** pasando.
  - **Servidor y Cliente:** [`CropService.luau`](src/server/Services/CropService.luau) (labrado con `Azada`, plantado por categoría, riego opcional `Regadera`, cosecha con rebrote o tierra lista, retiro protegido con `Pala`/`Hacha`), [`DataService.luau`](src/server/Services/DataService.luau) (kit inicial de herramientas + semillas de prueba), [`FarmController.luau`](src/client/Controllers/FarmController.luau) (preview fantasma verde/rojo `8×8` / `16×16`), [`UIController.luau`](src/client/Controllers/UIController.luau) (barra inferior de semillas) y [`InteractionController.luau`](src/client/Controllers/InteractionController.luau) (Highlight filtrado por herramienta también sobre `Parcela_Cultivos`).
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, 19/19 Lune, 0 errores Selene, StyLua OK).
- **Limpieza visual de placas guía en Studio y decisión de UI contextual:**
  - Se eliminaron de `Workspace.ValleEstrella_Capa1_Referencias` las placas obsoletas (`ZonaCultivo_1..3`, `ZonaHuertaFrutal_1`, `ZonaGranero_1`, `ZonaMolino_1`, `ColinasVerdes_1`) y se dejaron completamente transparentes (`Transparency = 1`, `SurfaceGui.Enabled = false`, `CanQuery = false`) las guías de zonas fijas (`ZonaCasa_1`, `BosqueHongos_1`, `IslaCentral_1`, `EntradaMina_1`, `Cantera_1`, `PlayaMuelle_1` y `Workspace.Salida`).
  - Se confirmó y registró en [`pending_task.md`](pending_task.md) tanto la tarea de reparación de puentes/rampas con materiales como la nueva filosofía de **UI contextual por herramienta** (pantalla limpia sin acumulación de botones; cada herramienta/bolsa abre su selector al equiparla y se oculta al elegir, pendiente del diseño simple del usuario).

## 2026-12-23 — Diseño funcional de la UI contextual

- Se creó [`docs/UI_DESIGN.md`](docs/UI_DESIGN.md) con las seis interfaces acordadas: HUD/mano libre, herramientas, bolsa de semillas, construcción, editor de casa e inventario, sus flujos de interacción y criterios para previsualizar el diseño gráfico.
- Se confirmó que la decoración exterior (bancos, faroles, macetas y otros adornos del mundo) pertenece a una categoría del modo construcción. El editor de casa se utiliza en `ZonaCasa_1` para editar interiores.
- Se enlazó el documento desde `README.md`, `docs/MECHANICS.md` y `pending_task.md`. Las previsualizaciones y la implementación de la nueva interfaz contextual quedan pendientes de revisión gráfica.

## 2026-12-23 — Progresión logística de las cosechas

- Se confirmó la progresión de transporte: canasta, caja, carrito manual, carreta de caballo, pickup y camión. Las tres primeras etapas se incorporarán en V1.
- Se añadió al `docs/GDD.md` el bucle de recogida, carga, traslado y venta en el Mercado, el mantenimiento de la carga durante el TP y las capacidades provisionales de cada etapa.
- Se actualizó `docs/MECHANICS.md` con las tareas de programación, arte, animaciones y sonidos de cada transporte. Se registró el indicador contextual de carga en `docs/UI_DESIGN.md` y la implementación y balance pendientes en `pending_task.md`.

## 2026-12-23 — Alimentación contextual mediante comederos

- Se confirmó que los alimentos de los animales se guardan en el inventario y los comederos se colocan desde construcción y se asignan a los corrales o animales compatibles. Al interactuar con el comedero, se deposita automáticamente el alimento correspondiente.
- Se actualizaron `docs/MECHANICS.md`, `docs/UI_DESIGN.md` y `pending_task.md` con el flujo de alimentación contextual. El catálogo concreto de alimentos y las capacidades de los comederos quedan pendientes de balance e implementación en V2.
- **Implementación de UI Contextual Completa (Slots Fijos, Carruseles y 6 Herramientas Fijas):**
  - Se leyeron [`docs/UI_DESIGN.md`](docs/UI_DESIGN.md) y las 6 referencias gráficas en `docs/references/`.
  - **Lógica pura y configs escalables:** [`UIPagination.luau`](src/shared/Core/UIPagination.luau) (+ [`UIPagination.spec.luau`](tests/UIPagination.spec.luau)), [`ToolConfig.luau`](src/shared/Config/ToolConfig.luau) (**6 herramientas fijas**: Azada, Regadera, Pala, Hacha, Pico, Rastrillo), [`BuildConfig.luau`](src/shared/Config/BuildConfig.luau) y [`HouseCatalogConfig.luau`](src/shared/Config/HouseCatalogConfig.luau).
  - **Sincronización servidor:** Remote `EquipTool` en [`Net.luau`](src/shared/Net.luau) y gestión unificada de herramientas en [`DataService.luau`](src/server/Services/DataService.luau), consumida por `ResourceService` y `CropService`.
  - **UI Contextual ([`UIController.luau`](src/client/Controllers/UIController.luau)):** Oculta el Backpack gris por defecto de Roblox; HUD superior (`Nivel • Día`, `Monedas`, `Inventario`), dock inferior de 5 accesos (`Mano`, `Herram.`, `Semillas`, `Construir`, `Casa`), píldora compacta activa (`Cambiar` / `Girar` / `X`), selector fijo de 6 herramientas, carrusel paginado de 5 slots para semillas, catálogo paginado de 4 slots para Construcción, 6 slots para Editor de Casa e Inventario libro de 15 slots por página con inspector de detalle. Bloquea clics al mundo mientras un panel está abierto (`IsModalOpen()`).
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **22/22 tests en Lune**, 0 errores Selene, StyLua OK).

## 2026-12-23 — Compañeros de granja, casa y labores manuales

- Se incorporó al `docs/GDD.md` la convivencia del jugador con dos NPC residentes (la chica de la introducción y un nuevo trabajador masculino), la cocina de la casa y la división de tareas de cinco labores por ciclo, dos delegables a los compañeros y tres disponibles para el jugador.
- Se definió el reparto de responsabilidades entre pueblo y granja. Los comercios del pueblo concentran las herramientas, sus mejoras y los suministros de construcción. Las estructuras agrícolas aportan almacenamiento, cuidado, transporte y actividades productivas manuales.
- Se actualizaron `docs/MECHANICS.md`, `docs/UI_DESIGN.md` y `pending_task.md` con el diseño de encargos, cocina, interacciones con los compañeros, funciones propuestas de las estructuras y vehículos de recolección conducidos manualmente. Se sustituyó la propuesta de automatización agrícola por mejoras de trabajo directo.
- Quedan pendientes las personalidades y nombres, las rutinas concretas, las recetas, el balance de encargos y los implementos de los vehículos.

## 2026-12-23 — Actividades complementarias y habitantes del pueblo

- Se agregaron al `docs/GDD.md` la pesca en los muelles de la granja, la minería en su mina y cantera y un minijuego de planeador con aros y monedas desde la montaña. Se mantienen las seis tiendas previstas en el pueblo y se identificaron las áreas cívicas y talleres que permiten desarrollar nuevos personajes.
- Se registraron las actividades en `docs/MECHANICS.md`, `docs/UI_DESIGN.md` y `pending_task.md`. Quedan pendientes la implementación, el balance de recompensas y las personalidades de los NPC de cada área.
- **Eliminación automática de césped 3D bajo tierra labrada y estructuras (`TerrainPaint.luau`):**
  - Se creó el módulo reutilizable [`src/server/Modules/TerrainPaint.luau`](src/server/Modules/TerrainPaint.luau) (`ClearGrassForSoil`, `ClearGrassForStructure`, `RestoreGrass`) que cambia únicamente el material de los voxeles superficiales de `Grass` → `Ground`/`LeafyGrass` para eliminar al instante las briznas de césped 3D (`Terrain.Decoration`) sin deformar la altura del terreno.
  - Se integró en [`CropService.luau`](src/server/Services/CropService.luau): al labrar con la Azada desaparece el césped 3D debajo de la casilla, y al quitar la tierra labrada con la Pala se restaura el material original de césped. Queda listo para reutilizarse al colocar edificios, cercas y caminos en Modo Construcción.
  - El usuario limpió los caminos pre-pintados en Studio (para que los caminos sean colocables por el jugador) y pintó la zona de la casa con otro material de césped (`LeafyGrass`).

## 2026-12-23 — Primer elenco de NPC y llegadas narrativas

- Se creó [`docs/NPCS.md`](docs/NPCS.md) con las ideas del usuario para Gabriel, Santiago, Manolín, la Sra. Claudia y sus tres empleados, Alfred, Juan, Sara, Mei Wei, Chen Bao y Víctor. Se documentaron las historias, relaciones y comercios aportados y se identificaron las propuestas de desarrollo de personalidad pendientes.
- Se registraron en `docs/GDD.md` y `docs/MECHANICS.md` los desbloqueos de Gabriel por restaurar la mina y de los pescadores por desbloquear la costa y reparar su barco después del naufragio.
- Se enlazó el elenco desde `README.md` y `pending_task.md`. Quedan pendientes los diálogos, diseños visuales, nombres de empleados y compañeros, tiempos de llegada y catálogos comerciales concretos.
- **Corrección de labrado sobre rastros de `Ground` y recorte limpio de césped en bordes:**
  - Se inspeccionó en vivo en modo Play la celda bloqueada `(26, 52)` bajo el jugador: las esquinas aún tenían `Enum.Material.Ground` residual de los antiguos caminos borrados. Se habilitó `Ground = true` en [`GridConfig.luau`](src/shared/Config/GridConfig.luau) (manteniendo bloqueados `Sand`, `Rock`, `Slate` y `Mud`).
  - Se añadió `trimGrassRing` en [`TerrainPaint.luau`](src/server/Modules/TerrainPaint.luau) para pintar un anillo exterior de `1 voxel` (`4 studs`) de `Grass` → `LeafyGrass` alrededor de cada casilla labrada/estructura, eliminando por completo las briznas de césped 3D en los bordes sin afectar voxeles vecinos de tierra/arena/roca.
- **Optimización del labrado, reserva de `Ground` para caminos y corrección de precisión al clic rápido:**
  - [`TerrainPaint.luau`](src/server/Modules/TerrainPaint.luau) ahora usa `LeafyGrass` (verde limpio sin briznas 3D) tanto dentro como en el borde de cada casilla labrada, con salida temprana (`changed`) si ya está limpio, y [`CropService.luau`](src/server/Services/CropService.luau) lo ejecuta en diferido (`task.defer`) con cooldown bajado a `0.08s` para respuesta inmediata.
  - [`GridConfig.luau`](src/shared/Config/GridConfig.luau) volvió a restringir `AllowedMaterials` a `Grass` y `LeafyGrass`, reservando `Ground` exclusivamente para futuros caminos de tierra (evitando labrar encima de caminos); además se limpiaron 1,632 voxeles `Ground` residuales de los caminos antiguos en el terreno Edit de Studio (preservando el jardín `LeafyGrass` de la casa).
  - Se corrigió el desfase de puntería al labrar rápido en [`FarmController.luau`](src/client/Controllers/FarmController.luau) e [`InteractionController.luau`](src/client/Controllers/InteractionController.luau): se unificó `ScreenPointToRay` descontando `GuiService:GetGuiInset()` entre el preview y el clic (`startPos`), y el labrado/plantado/riego ahora hace raycast exclusivo contra `Workspace.Terrain` para no rebotar en casillas vecinas.

## 2026-12-23 — Nuevas habitantes: Sofía, Madeline y Luna

- Se añadieron al elenco de `docs/NPCS.md` las características aportadas por el usuario para Sofía, su vínculo familiar con Madeline y su afición por las flores, así como Luna, sus visitas nocturnas y sus intereses en las estrellas e insectos.
- Se añadieron ideas de interacciones opcionales y se dejaron pendientes los detalles de trasfondo reservados por el autor, las personalidades aún sin definir y los horarios. Se actualizaron las referencias al elenco en `docs/GDD.md` y `pending_task.md`.
- **Conteo de referencias por voxel y protección de estructuras fijas en `TerrainPaint`:**
  - Se actualizó [`TerrainPaint.luau`](src/server/Modules/TerrainPaint.luau) y [`CropService.luau`](src/server/Services/CropService.luau) con `PaintHandle` y `refCountByKey` por voxel: al quitar una casilla labrada con la Pala se restaura **todo** el anillo exterior de `LeafyGrass` a `Grass` solo cuando ningún cultivo vecino lo comparte.
  - Se protegen explícitamente `NoBuildZones` (`ZonaCasa_1`), estructuras fijas de `Parcela_Capa2_Estructuras` y cualquier voxel que el usuario haya pintado manualmente en `LeafyGrass`, evitando invadir o restaurar césped 3D en sus zonas.

## 2026-12-23 — Lucien y Nicolás

- Se confirmaron Lucien como sastre del pueblo y Nicolás como músico de un pequeño teatro. Nicolás visita la sastrería para comprar atuendos destinados a sus actuaciones, conectando las rutinas de ambos personajes.
- Se actualizaron `docs/NPCS.md`, `docs/GDD.md` y `pending_task.md` con los personajes, las dos áreas del pueblo y las interacciones propuestas. Quedan pendientes los diseños definitivos, el catálogo de ropa y las actuaciones.
- **Plan de Ejecución por Bloques V1 (`docs/ROADMAP_V1.md`) e implementación del Bloque A (Capa 4 + Reparación de Puentes/Rampas):**
  - Se creó [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md) con seguimiento por bloques (`A → D` del núcleo V1 + bloques posteriores `E → J`) enlazado desde `README.md` y `pending_task.md`.
  - **Configuración y lógica pura:** Creados [`DebrisConfig.luau`](src/shared/Config/DebrisConfig.luau) (6 tipos: `Maleza`, `Hojas`, `Ramas`, `Tronco`, `Piedra`, `Escombro`), [`RepairConfig.luau`](src/shared/Config/RepairConfig.luau) (`Puente_1..6` y `Escalera_1..6`), [`RepairMath.luau`](src/shared/Core/RepairMath.luau) (+ [`RepairMath.spec.luau`](tests/RepairMath.spec.luau)) y reglas de interacción ampliadas en [`InteractionRules.luau`](src/shared/Core/InteractionRules.luau); se registró `Escalera_6` en `GridConfig.NoBuildZones` y `RepairStructure` en [`Net.luau`](src/shared/Net.luau).
  - **Capa 4 en Studio (`Workspace.Parcela_Capa4_Escombros`):** Colocados `60` obstáculos permanentes (`14 Maleza`, `12 Hojas`, `10 Ramas`, `8 Tronco`, `10 Piedra`, `6 Escombro`) sobre terreno plano verificado sin invadir casa, salida, spawn ni capas 2/3, catalogados en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md).
  - **Servidor y Cliente:** Implementado [`PlotService.luau`](src/server/Services/PlotService.luau) (limpieza permanente con recompensas inmediatas + estado bloqueado/barricado en runtime con `BillboardGui` de costos y reparación por clic para los 12 accesos), actualizado [`InteractionController.luau`](src/client/Controllers/InteractionController.luau) (distancia a caja más cercana para puentes largos, highlight estricto por herramienta, VFX de piedra y reparación), [`CropService.luau`](src/server/Services/CropService.luau) (impide labrar bajo escombros sin limpiar), [`DataService.luau`](src/server/Services/DataService.luau) (`RepairedStructures`, `GetToolMinePower`) y [`UIController.luau`](src/client/Controllers/UIController.luau) (`Fibra vegetal` en Inventario).
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **29/29 tests en Lune**, 0 errores Selene, StyLua OK). Pendiente prueba en Play (F5) por el usuario para cerrar el Bloque A `[x]`.
- **Cierre de Bloque A — Selección automática de herramientas, 10–15 golpes y granja más poblada:**
  - **Selección automática contextual (`InteractionRules.ResolveEffectiveTool` + `DataService:FlashAutoTool`):** Desde modo **Mano (`Fist`)**, tocar árboles talables o troncos equipa visualmente el **Hacha** durante la acción y vuelve solo a Mano; tocar rocas/escombros/depósitos equipa visualmente el **Pico** y vuelve solo a Mano. `Azada`, `Regadera`, `Pala` y `Rastrillo` siguen siendo selección manual (y el retiro de árboles frutales cultivados exige `Hacha` deliberado).
  - **Dureza 10–15 golpes por tamaño/tipo:** Se calibró `Axe`/`Pickaxe` Nv.1 a potencia `1` (escalable por nivel en `DataService:GetToolPowerForKind`), con `MaxHp` de `10`, `12` o `15` en árboles talables, troncos, piedras y escombros, cooldown ágil (`0.16s`) y micro-vibración en cada golpe (`InteractionController`).
  - **Ajustes de mapa en Studio:** Se eliminaron `Granero_1`, `Molino_1` y `Gallinero_1` (quedan para construcción libre del jugador en Bloque B) y se añadieron `50` árboles talables dispersos (`ArbolTalable_26..75` en 3 tamaños) + `15` manzanos silvestres regados (`Manzano_10..24`), catalogados en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md).
  - Marcado **Bloque A `[x]`** en [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md); `./scripts/check.sh` pasó **4/4 en verde** (`30/30` tests en Lune).
- **Ajustes post-prueba Bloque A (Grupo de selección automática con Rastrillo + tocones asentados al suelo):**
  - Se amplió el grupo de selección automática en [`InteractionRules.luau`](src/shared/Core/InteractionRules.luau) y [`DataService.luau`](src/server/Services/DataService.luau) a **`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`** (cambia automáticamente entre cualquiera de los cuatro según el objetivo y muestra la herramienta temporalmente), manteniendo completamente aisladas las herramientas manuales **`Azada`, `Regadera` y `Pala`** (desde `Pala` no cambia a `Hacha`/`Pico`/`Rastrillo`).
  - Se corrigió el cálculo de base del tronco en [`ResourceService.luau`](src/server/Services/ResourceService.luau) (`getPartWorldBottomY` usando proyección real de `CFrame` sobre cilindros rotados 90° + anclaje `-0.2 studs` en el tocón), eliminando los tocones y brotes flotantes.
- **Bloque B implementado — Modo Construcción (`8 × 8`) + Caminos + Retiro de Tocones y Semillas de Pino:**
  - **Limpieza en Studio:** Se eliminaron `Silo_1`, `CercaGranja_2..4` y `CercaCultivo_2..3` de `Parcela_Capa2_Estructuras`, dejando únicamente `CercaGranja_1` alrededor de `ZonaCasa_1`.
  - **Lógica pura y configs:** Creado [`BuildMath.luau`](src/shared/Core/BuildMath.luau) (+ [`BuildMath.spec.luau`](tests/BuildMath.spec.luau)), ampliado [`BuildConfig.luau`](src/shared/Config/BuildConfig.luau) (`GetById`, `+15% WalkSpeed`), añadido `TimberTree` ("Semilla de Pino") en [`CropConfig.luau`](src/shared/Config/CropConfig.luau), regla `TreeStump` (solo `Shovel`) en [`InteractionRules.luau`](src/shared/Core/InteractionRules.luau) y remotes `PlaceStructure`, `RemoveStructure`, `MoveStructure`, `RemoveTreeStump` en [`Net.luau`](src/shared/Net.luau).
  - **Servidor ([`BuildService.luau`](src/server/Services/BuildService.luau), [`ResourceService.luau`](src/server/Services/ResourceService.luau), [`CropService.luau`](src/server/Services/CropService.luau), [`DataService.luau`](src/server/Services/DataService.luau)):** Colocación en grilla `8 × 8` con rotación `90°`, limpieza automática de césped 3D (`TerrainPaint`), caminos con `Enum.Material.Ground` debajo (bloquean labrado) + bono `+15% WalkSpeed`, Mover sin costo extra y Quitar con `100%` reembolso; retiro permanente de tocones con Pala (`+2 Madera`), caída de `+1 Semilla de Pino` al talar y promoción de pinos plantados a árboles talables reales.
  - **Cliente ([`FarmController.luau`](src/client/Controllers/FarmController.luau), [`UIController.luau`](src/client/Controllers/UIController.luau), [`InteractionController.luau`](src/client/Controllers/InteractionController.luau)):** Preview fantasma rectangular verde/rojo con barra de dirección frontal, tecla `R` + botón `Girar`, botones `Mover` y `Quitar (100%)` en el panel de Construcción y highlight de estructuras colocadas.
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **36/36 tests en Lune**, 0 errores Selene, StyLua OK). Pendiente prueba en vivo (F5) por el usuario para cerrar Bloque B `[x]`.
- **Cierre de Bloque B (`[x]`) — Controles visibles de Mover/Rotar/Quitar + Notas para Agente de Arte:**
  - Se añadieron los botones explícitos **`Rotar (R)`**, **`Mover`**, **`Quitar`**, **`Catálogo`** y **`X`** directamente en la píldora activa del Modo Construcción (`AutomaticSize = X` en [`UIController.luau`](src/client/Controllers/UIController.luau)) para tener todos los controles a la vista sin reabrir el catálogo.
  - Se registraron en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md) y [`docs/MECHANICS.md`](docs/MECHANICS.md) los requisitos para el agente de Arte/Animación: **materiales saliendo en arco desde el jugador hacia la obra** y **animación de armado progresivo** al construir o reparar.
  - Marcado **Bloque B `[x]`** en [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md) y registrado el futuro ajuste de precios/materiales en [`pending_task.md`](pending_task.md).
- **Bloque C implementado — Pueblo Central (Greybox `pueblo.jpeg`) + TP Natural + Tiendas V1 y Logística de Cosechas:**
  - **Studio (`Workspace.Pueblo_Central` + terreno en `X = -1120..-480, Z = 80..720`):** Construido el Pueblo Central fiel a [`docs/references/pueblo.jpeg`](docs/references/pueblo.jpeg) con `PlazaCentral_1`, `FuentePlaza_1`, las 3 tiendas V1 activas (`Mercado_1`, `Vivero_1`, `Ferreteria_1` con NPC placeholders `Claudia`, `Alfred` y `Juan`), comercios futuros (`Cafeteria_1`, `Restaurante_1`, `Herreria_1`, `Carpinteria_1`, `TiendaAnimales_1`, `Sastreria_1`), edificios sociales (`Teatro_1`, `Alcaldia_1`, `Iglesia_1`, `CasaPueblo_1..4`), 3 puentes peatonales, puntos de exploración (`RocaPascua_1`, `CuevaPueblo_1`, montaña mirador, lago y colina de flores) y `LetreroTP_Granja_1`. Catalogado en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md).
  - **Lógica pura y configs:** Creados [`TransportConfig.luau`](src/shared/Config/TransportConfig.luau) (`Canasta 12 → Caja 24 → CarritoManual 96`), [`LogisticsMath.luau`](src/shared/Core/LogisticsMath.luau) (+ [`LogisticsMath.spec.luau`](tests/LogisticsMath.spec.luau)), ampliado [`ShopConfig.luau`](src/shared/Config/ShopConfig.luau) y añadidos remotes `ManageCargo` / `OpenShop` en [`Net.luau`](src/shared/Net.luau).
  - **Servidor y Cliente ([`EconomyService.luau`](src/server/Services/EconomyService.luau), [`DataService.luau`](src/server/Services/DataService.luau), [`CropService.luau`](src/server/Services/CropService.luau), [`ResourceService.luau`](src/server/Services/ResourceService.luau), [`UIController.luau`](src/client/Controllers/UIController.luau), [`InteractionController.luau`](src/client/Controllers/InteractionController.luau)):** TP bidireccional natural (`LetreroTP_1` ↔ `LetreroTP_Granja_1`) que conserva íntegra la carga; carga automática de cosechas/frutos en transporte con excedente al almacén; botón HUD de carga + modal de carga/descarga; y modales completos de Mercado (vender carga), Vivero (semillas ×1/×5) y Ferretería (madera, piedra y mejoras de transporte).
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **39/39 tests en Lune**, 0 errores Selene, StyLua OK). Pendiente prueba en vivo (F5) por el usuario para cerrar Bloque C `[x]`.
- **Nueva Zona Fija — Zona de Carga (`MesaCarga_1` con Canastas) + Menú Lateral Derecho + 1-Slot Bloqueado en Mano:**
  - **Studio (`Workspace.Parcela_Capa2_Estructuras.ZonaCarga.MesaCarga_1`):** Creada mesa fija de carga con toldo, letrero dinámico y `CanastaMesa_1..3` en `(148, 22, 430)` (protegida en [`GridConfig.luau`](src/shared/Config/GridConfig.luau) y catalogada en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md)).
  - **Servidor ([`EconomyService.luau`](src/server/Services/EconomyService.luau), [`DataService.luau`](src/server/Services/DataService.luau), [`CropService.luau`](src/server/Services/CropService.luau), [`ResourceService.luau`](src/server/Services/ResourceService.luau), [`PlotService.luau`](src/server/Services/PlotService.luau), [`BuildService.luau`](src/server/Services/BuildService.luau)):** Cosechas y frutos van al inventario; al depositar en la mesa (`DepositToBasket`) se acumulan esferas visibles en `CanastaMesa_1` y se dispara el efecto `DepositToBasket` desde el jugador hacia la canasta. Al tomarla (`PickupBasket`), se suelda `CanastaMano_1` frente al avatar (`CarryingCargo = true`), se bloquean herramientas/cultivo/tala/limpieza/construcción y se conserva durante el TP hasta vender en el Mercado o soltar en la mesa.
  - **Cliente ([`UIController.luau`](src/client/Controllers/UIController.luau), [`InteractionController.luau`](src/client/Controllers/InteractionController.luau), [`FarmController.luau`](src/client/Controllers/FarmController.luau)):** Menú lateral derecho `LoadingTableSidePanel` con filtros por **Tienda** (`Todas`, `Mercado`, `Restaurante`) y **Precio** (`Precio ↓ / ↑`) respaldados por `LogisticsMath.FilterAndSortSellables`; dock inferior de **1 solo slot** mientras llevas la canasta; animación en arco del objeto saliendo del jugador hacia la canasta.
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **40/40 tests en Lune**, 0 errores Selene, StyLua OK).
- **Pulido de Zona de Carga, Camino de Salida, TP por Contacto y Entrada Amplia del Pueblo:**
  - **Zona de Carga (`ZonaCarga_1`):** Se movió el marcador del usuario `zona de carga` (`76×82` en `(38, 22, 392)`) como guía invisible en `ValleEstrella_Capa1_Referencias.ZonaCarga_1` (y actualizado en `GridConfig.NoBuildZones`), nivelando su patio y trasladando `MesaCarga_1` a `(38, 22, 386)`.
  - **Camino de salida y TP automático al tocar (`EconomyService.luau`):** Se suavizó el camino ampliado (`X=-144..88, Z=428..464`) y se conectó `BasePart.Touched` en `Workspace.Tp` (Granja → Pueblo) y `Pueblo_Central.PortalTP_Granja_1` (Pueblo → Granja), con `2.2s` de cooldown y spawns interiores seguros para evitar rebotes.
  - **Pueblo Central listo para futuro camión:** Se amplió la avenida de entrada Oeste del Pueblo a `68 studs` de ancho (`Z=376..444`), moviendo `LetreroTP_Granja_1` al costado y añadiendo 6 casas decorativas más (`CasaPueblo_5..10`), todo catalogado en [`docs/ASSETS_CATALOG.md`](docs/ASSETS_CATALOG.md). `./scripts/check.sh` 4/4 en verde (`40/40` tests Lune).
- **Cierre Bloque C (`[x]`) e implementación de Bloque D — Persistencia Real (`DataStoreService`):**
  - Marcado **Bloque C `[x]`** en [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md) y [`pending_task.md`](pending_task.md).
  - **Lógica pura de guardado:** Creado [`SaveSchema.luau`](src/shared/Core/SaveSchema.luau) (+ [`SaveSchema.spec.luau`](tests/SaveSchema.spec.luau)): validación de session lock (`CanAcquireLock`), migración/sanitización de esquema (`SchemaVersion = 1`) y cálculo de tiempo offline (`UnixToClockTime` / `FutureUnixToClockTime`).
  - **Motor DataStore ([`DataService.luau`](src/server/Services/DataService.luau)):** `DataStoreService` (`MyLittleFarm_Profile_v1`) con `UpdateAsync` + session locking, autosave cada `60s`, guardado + liberación de lock en `PlayerRemoving` y `game:BindToClose`, hooks `OnProfileLoaded` / `RegisterBeforeSave` y degradación segura en Studio si API Services no está activado.
  - **Hidratación y serialización completa:** Conectados [`PlotService.luau`](src/server/Services/PlotService.luau) (escombros limpiados y puentes/rampas reparados), [`ResourceService.luau`](src/server/Services/ResourceService.luau) (tocones retirados), [`BuildService.luau`](src/server/Services/BuildService.luau) (construcciones y caminos con `TerrainPaint`), [`CropService.luau`](src/server/Services/CropService.luau) (tierra labrada y cultivos con crecimiento real offline) y [`EconomyService.luau`](src/server/Services/EconomyService.luau) (canasta en mesa o en mano).
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **44/44 tests en Lune**, 0 errores Selene, StyLua OK). Pendiente prueba de guardado/recarga en Studio para cerrar Bloque D `[x]`.
- **Cierre Bloque D (`[x]`) e implementación de Bloque E — Editor de Casa (`ZonaCasa_1`):**
  - Marcado **Bloque D `[x]`** en [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md) y [`pending_task.md`](pending_task.md) (con pruebas de estrés registradas para antes del lanzamiento).
  - **Studio (`CasaGranja_1`):** Convertida en carcasa transitable con puerta abierta, porche con escalón, luz interior cálida y carpeta `RoofGroup` ocultable en modo edición.
  - **Lógica pura, catálogo y persistencia:** Creado [`HouseMath.luau`](src/shared/Core/HouseMath.luau) (+ [`HouseMath.spec.luau`](tests/HouseMath.spec.luau)), ampliado [`HouseCatalogConfig.luau`](src/shared/Config/HouseCatalogConfig.luau) (15 artículos en 5 categorías y 4 capas compatibles `Floor`/`Rug`/`Wall`/`Object`, más atributos `HouseStation` listos para el agente de NPCs), añadido `HouseItems` en [`SaveSchema.luau`](src/shared/Core/SaveSchema.luau) y [`DataService.luau`](src/server/Services/DataService.luau), y remotes `PlaceHouseItem`/`RemoveHouseItem`/`MoveHouseItem` en [`Net.luau`](src/shared/Net.luau).
  - **Servidor y Cliente ([`HouseService.luau`](src/server/Services/HouseService.luau), [`UIController.luau`](src/client/Controllers/UIController.luau), [`FarmController.luau`](src/client/Controllers/FarmController.luau), [`InteractionController.luau`](src/client/Controllers/InteractionController.luau)):** Grilla fina `4 × 4` acotada a `ZonaCasa_1`, soporte de muebles encima de pisos y alfombras, controles `Rotar (R)` / `Mover` / `Quitar (100%)` / `Techo: OFF|ON` en la píldora activa y guardado/restauración automática en `DataStoreService`.
  - Verificado con `./scripts/check.sh`: **4/4 puertas en verde** (`rojo build`, **47/47 tests en Lune**, 0 errores Selene, StyLua OK). Pendiente prueba en Play por el usuario para cerrar Bloque E `[x]`.
- **Corrección Bloque E — Casa Inicial 100% Modular y Editable (sin carcasa fija):**
  - Se eliminó la `CasaGranja_1` estática de `Parcela_Capa2_Estructuras.Edificios` (que causaba la sensación de casa fija/superpuesta y bloqueaba quitar sus piezas).
  - Se añadió la capa **`Roof`** (`TechoTeja` / `TechoCasa_1`) en [`HouseMath.luau`](src/shared/Core/HouseMath.luau) y [`HouseCatalogConfig.luau`](src/shared/Config/HouseCatalogConfig.luau), más `CreateStarterHouseItems()` y el flag persistente `HouseInitialized` en [`SaveSchema.luau`](src/shared/Core/SaveSchema.luau) y [`DataService.luau`](src/server/Services/DataService.luau).
  - Ahora la cabaña inicial (`32 × 24` con pisos, paredes, ventanas, puerta, techos y muebles básicos) se genera como piezas modulares reales dentro de [`HouseService.luau`](src/server/Services/HouseService.luau): el jugador puede **mover, rotar o quitar cualquier pared, piso, techo o mueble inicial**, y `Techo: OFF / ON` oculta o muestra todos los techos modulares limpiamente.

## 2026-12-23 — Cafetería y cierre del elenco principal

- Se añadió la cafetería como lugar de trabajo de Luna y Amelia. Amelia tiene una personalidad tranquila, se mueve a su ritmo y le encanta la miel. Luna conserva sus encuentros nocturnos y sus intereses en las estrellas, polillas e insectos.
- Se actualizó el elenco de `docs/NPCS.md`, el mapa funcional del pueblo en `docs/GDD.md` y las tareas de `pending_task.md`. El autor cerró el elenco principal, compuesto por 16 personajes con nombre y cinco papeles asignados pendientes de nombre.

## 2026-12-23 — Nombres definitivos y personalidades del elenco

- Se confirmaron los nombres de Mia y Lucas, los compañeros de la granja, y Moe, Larry y Curly, los tres empleados de Claudia. El elenco principal completo de 21 NPC queda nombrado.
- Se definieron las personalidades de Gabriel (joven, enérgico y aficionado a las rocas), Madeline (amable, protectora y cariñosa), Santiago (algo mayor, humilde, solitario y perseverante), Manolín (leal, tierno y servicial) y Víctor (de pocas palabras, tranquilo y amable).
- Se actualizaron `docs/NPCS.md`, `docs/GDD.md`, `docs/MECHANICS.md` y `pending_task.md`, incluyendo el nombre de Mia en el guion original de la introducción y los nombres de ambos compañeros en el sistema de tareas. Quedan pendientes diseños visuales, diálogos, rutinas y rasgos por desarrollar de los personajes.

## 2026-12-23 — Selección contextual de hacha y pico

- Se definió que el modo Mano permita utilizar automáticamente el hacha o pico al tocar un árbol talable, tronco, roca, escombro mineral o depósito de la mina. Azada, regadera, pala y rastrillo se siguen equipando deliberadamente; el hacha manual permite retirar árboles frutales cultivados.
- Se actualizó `docs/MECHANICS.md`, `docs/UI_DESIGN.md`, `pending_task.md` y el Bloque A de `docs/ROADMAP_V1.md` con el cambio de interacción. La implementación y validación jugable del ajuste quedan pendientes.

## 2026-12-23 — Propuesta de calendario compartido

- Se registró en `pending_task.md` y `docs/MECHANICS.md` una propuesta de reloj día/noche y estaciones globales para las diez parcelas y el pueblo, sincronizados mediante una referencia temporal compartida entre servidores. La progresión de las granjas y de los cultivos permanece individual.
- Se proponen como valores de prueba 24 minutos reales por día y siete días reales por estación, con iluminación sincronizada, cambios ambientales y bonificaciones estacionales que preserven el progreso agrícola. Quedan pendientes la aprobación del calendario, su balance y su implementación.

## 2026-12-23 — Revisión del calendario: clima y cultivo libre

- Se priorizó el ciclo día/noche compartido, el cultivo libre durante todo el año y los eventos climáticos temporales. El calendario estacional individual por granja queda como una posible ampliación ambiental, sin restricciones de siembra por estación.
- Se revisó el planteamiento de `pending_task.md` y `docs/MECHANICS.md`. Quedan pendientes la duración de los eventos, sus efectos, ámbito local o compartido y la implementación futura del calendario individual.

## 2026-12-23 — Flora y revisión del modelo multijugador

- Se añadió Flora, druida de fantasía con aura misteriosa y protectora que se encuentra junto al árbol mágico del Bosque de Hongos. El elenco llega a 22 personajes. Su posible función como guía del árbol queda pendiente de desarrollo.
- El autor plantea una granja individual por servidor. Se registró como propuesta conservar granja y pueblo personales para V1 y evaluar un espacio social opcional posterior, con la opción de ocultar otros jugadores en los espacios compartidos. El escalado a diez parcelas está pendiente de decisión.

## 2026-12-23 — Feria agrícola como espacio social

- El autor propone sustituir la idea de un pueblo público por una feria agrícola compartida, donde los jugadores puedan mostrar logros como la calabaza más grande, el cerdo más grande y el huevo de oro más valioso, además de disfrutar de atracciones de feria.
- Se registraron en `pending_task.md` propuestas de exposiciones organizadas por categoría, concursos, recompensas conmemorativas y minijuegos. El diseño de la feria y su implementación quedan para una ampliación del juego individual.

## 2026-12-23 — Bases visuales R15 del elenco

- Se acordó utilizar dos cuerpos R15 estilizados, femenino y masculino, como base de los 22 personajes, diferenciándolos mediante rasgos faciales, cabello, color de pelo, vestimenta y accesorios. Quedan pendientes los modelos de referencia guardados por el autor y la validación de sus animaciones.
- Se preparó [`docs/NPC_VISUAL_DESIGN.md`](docs/NPC_VISUAL_DESIGN.md) con una ficha por cada uno de los 22 personajes y dos atuendos por NPC, incluyendo el uniforme de cajera y el atuendo gótico nocturno de Luna. Se conservaron como referencias la primera captura femenina y la tercera masculina en `docs/references/`, por elección del autor.

## 2026-12-23 — Bloque E: Editor de Casa 100% Modular (`ZonaCasa_1`)

- **Corrección de casa duplicada/no editable:** Se eliminó el modelo estático `Workspace.Parcela_Capa2_Estructuras.Edificios.CasaGranja_1` en Studio y se convirtió la cabaña inicial (`32 × 24`) en piezas **100% modulares editables** sembradas por [`HouseService.luau`](src/server/Services/HouseService.luau) mediante `HouseCatalogConfig.CreateStarterHouseItems()` al iniciar una partida nueva o pre-Bloque E (`profile.HouseInitialized`).
- **Capa `Roof` y catálogo ampliado (16 artículos, 5 capas):** Se añadió la capa `"Roof"` (`HouseMath.luau`, `TechoTeja` en [`HouseCatalogConfig.luau`](src/shared/Config/HouseCatalogConfig.luau)), alternable visualmente en [`UIController.luau`](src/client/Controllers/UIController.luau) con `Techo: OFF / ON` (se activa automáticamente al elegir `TechoTeja`).
- **Persistencia e integración NPC:** `SaveSchema.luau` y `DataService.luau` persisten `HouseItems` y `HouseInitialized` (respetando si el jugador demuele toda la casa). Todas las estaciones (`Kitchen`, `TaskBoard`, `Bed`, `DiningTable`) mantienen el atributo `HouseStation` en `Workspace.Parcela_Casa_Interior` para el agente de NPCs.
- **Soporte Multi-Planta (hasta 4 pisos) + Escalera Interior:** Se añadió `MaxFloorLevel = 4` y `FloorHeight = 12` en [`HouseCatalogConfig.luau`](src/shared/Config/HouseCatalogConfig.luau), pieza transitable `EscaleraInterior` (`EscaleraCasa_1`, `1×3`, rampa suave + 12 peldaños + pasamanos), separación por planta en [`HouseMath.luau`](src/shared/Core/HouseMath.luau) (`FloorLayerCellKey`, `NormalizeFloorLevel`, `ComputeFloorBaseY`), persistencia de `Level` (1..4) en [`SaveSchema.luau`](src/shared/Core/SaveSchema.luau), selector **`▼ Piso 1/4 ▲`** + corte visual automático de plantas superiores en [`UIController.luau`](src/client/Controllers/UIController.luau) (conservando transparencia original de vidrios/rampas) y plano horizontal virtual por planta en [`FarmController.luau`](src/client/Controllers/FarmController.luau).
- **Validación:** `./scripts/check.sh` **4/4 en verde** (`rojo build`, **49/49 tests Lune**, 0 errores Selene, StyLua OK).

## 2026-12-23 — Modelos de NPC: piloto de Mia, Lucas y Luna

- El autor aprobó vestir copias de sus dos bases R15 con piezas del catálogo de Roblox. Se construyeron seis modelos (atuendos A y B) en `Workspace.NPC_Modelos`, sobre una tarima temporal junto a las bases, que no se modificaron. Solo apariencia: sin IA, interacciones ni misiones.
- [`assets/npcs/npc_builder.luau`](assets/npcs/npc_builder.luau) guarda las recetas y recrea los seis modelos. Es una herramienta de arte para el modo Edit y no se sincroniza con Rojo.
- **Aprendizajes:** el tipo de cada accesorio debe coincidir con el del catálogo o la pieza no carga y no avisa; el calzado va antes que el pantalón en las capas; los tintes multiplican la textura.
- **Revisión:** capturas de frente, de espalda y en dos momentos de la animación de caminar, en modo Edit. No se probó en Play. Quedan pendientes la aprobación del autor y los otros 19 personajes.

## 2026-12-23 — Modelos de NPC: cuerpos nuevos

- El autor aprobó los conjuntos de ropa y descartó los cuerpos del primer piloto. Dejó `chica_v1`, `chica_v2`, `chico_v1` y `chico_v2` en `Workspace` y retiró las dos bases anteriores.
- Se reconstruyeron los seis modelos: Mia con `chica_v2`, Lucas con `chico_v1` y Luna con `chica_v1`. En Mia A se cambió la blusa porque la anterior deformaba el peto con el cuerpo nuevo.
- `chico_v1` y `chico_v2` usan las mismas piezas de cuerpo con distinta escala (6.50 y 6.35 studs de alto). Las chicas se distinguen más (6.50 y 5.88).
- **Revisión:** capturas de frente, de espalda y caminando en modo Edit, sin prueba en Play. Pendiente la aprobación del autor.
- El autor añadió `Chico_v3` (6.05 studs, más bajo y delgado). Se vistió como prueba con los conjuntos de Lucas y se ajusta bien. También se probó una variante robusta de `chico_v2` con `WidthScale` y `DepthScale` en 1.2; queda propuesta, sin modelo guardado.

## 2026-12-23 — Auditoría y Unificación de Documentación + `Panaderia_1` en el Pueblo

- **Servidor oficial V1 (`MaxPlayers = 1`):** Fijado el modelo de **1 jugador por servidor (granja + pueblo personal)** y **Feria Agrícola compartida (`20+`) en Sub-Place independiente** vía `TeleportService` en `README.md`, `docs/GDD.md`, `docs/ARCHITECTURE.md`, `docs/MECHANICS.md`, `docs/ROADMAP_V1.md` y `pending_task.md`.
- **Panadería en Studio (`Pueblo_Central`):** Colocados `Panaderia_1` (`24×14×20`) y `NPC_ChenBao_1` junto a `Restaurante_1` (Mei Wei) mirando la avenida Oeste; retiradas las menciones de "escuela" en `docs/GDD.md`.
- **Contradicciones resueltas en todos los `.md`:** Unificado el grupo automático **`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`** vs. manual estricto (`Azada`, `Regadera`, `Pala`), cosecha de árbol/arbusto completo, **`Escalera_1..6`**, catálogo limpio en `docs/ASSETS_CATALOG.md` (retirados restos de Capa 2 borrados, `ProximityPrompt` obsoletos y tabla del mapa descartado `960 × 768`; conservada íntegra la sección de pilotos NPC del agente compañero), árbol técnico real en `docs/ARCHITECTURE.md`, UI contextual + 4 plantas en `docs/UI_DESIGN.md` y enlaces completos en `Agy.md`, `CLAUDE.md` y `AGENTS.md`. No se modificaron `docs/NPCS.md` ni `docs/NPC_VISUAL_DESIGN.md` (en edición por el agente de NPCs).

## 2026-12-23 — Modelos de NPC: grupo 1

- El autor aprobó el piloto, el reparto de cuerpos y el trabajo por grupos. La variante robusta de `chico_v2` se usará para Víctor, Juan y Chen Bao.
- Se construyeron Gabriel, Santiago y Manolín con sus atuendos A y B, en una segunda tarima de muestra. `npc_builder.luau` permite ahora escalar y subir o bajar accesorios rígidos, necesario para que el cabello no atraviese los gorros.
- **Revisión:** capturas de frente, de espalda y caminando en modo Edit, sin prueba en Play. Pendiente la aprobación del autor.

## 2026-12-23 — Cierre del día: modelos de NPC

- El autor aprobó el grupo 1. Avance: 6 de 22 personajes y 12 de 44 atuendos. La próxima sesión empieza con el grupo 2: Claudia, Moe, Larry y Curly.
- Se actualizaron `NPC_VISUAL_DESIGN.md` (reparto de cuerpos, estado por grupo y diferencias con las fichas), `NPCS.md`, `ASSETS_CATALOG.md`, `pending_task.md` y el [documento de diseño](docs/superpowers/specs/2026-12-23-npc-modelos-design.md), que explica cómo continuar.

## 2026-12-24 — Modelos de NPC: grupo 2 (equipo del Mercado)

- Se construyeron Claudia, Moe, Larry y Curly con sus atuendos A y B en `Workspace.NPC_Modelos`, sobre dos tarimas nuevas (`TarimaMuestra_3` en Z = 284 y `TarimaMuestra_4` en Z = 268). Los 12 modelos aprobados no se tocaron. Los tres empleados comparten camisa crema y delantal verde, y se distinguen por el color del pañuelo.
- [`npc_builder.luau`](assets/npcs/npc_builder.luau) suma las ocho recetas, los ajustes `Push` y `Side`, la escala por ejes, el filtro `ONLY` y la posición de cada fila en `ROWS`.
- **Revisión:** capturas de frente, de espalda y en dos momentos de la caminata, en modo Edit, sin prueba en Play. Las recetas del archivo se compararon con los atributos de los modelos y coinciden; el archivo completo no se volvió a ejecutar en Studio. `./scripts/check.sh` en verde (49/49 pruebas).
- **Pendiente:** aprobación del autor. Archivos: `assets/npcs/npc_builder.luau`, `docs/NPC_VISUAL_DESIGN.md`, `docs/ASSETS_CATALOG.md`, `docs/superpowers/specs/2026-12-23-npc-modelos-design.md` y `pending_task.md`.

## 2026-12-24 — Modelos de NPC: ajustes del grupo 2

- El autor aceptó los atuendos casuales y descartó los delantales por abultados. Moe, Larry y Curly visten ahora camisa verde, vaqueros y gorra verde; Claudia conserva su conjunto burdeos, sin delantal.
- Larry tiene un rostro nuevo, del mismo tipo de cabeza que el resto, con ojos miel y pecas.
- El autor trasladó la muestra a `Workspace.NPC_place`. `npc_builder.luau` usa ya esas coordenadas.
- **Revisión:** capturas de frente, de espalda y en dos momentos de la caminata, en modo Edit, sin prueba en Play. Recetas del archivo y modelos comparados. Archivos: `assets/npcs/npc_builder.luau`, `docs/NPC_VISUAL_DESIGN.md`, `docs/ASSETS_CATALOG.md`, el documento de diseño y `pending_task.md`.

## 2026-12-24 — Modelos de NPC: grupo 2 aprobado y grupo 3 construido

- El autor aprobó el grupo 2 y pidió el grupo 3 sin delantales.
- Construidos Alfred, Juan, Sara, Mei Wei, Chen Bao, Víctor y Lucien, atuendos A y B (14 modelos), en `Workspace.NPC_Modelos`, con dos tarimas nuevas sobre `NPC_place`. Pendientes de aprobación.
- `npc_builder.luau` incorpora sus recetas y el campo `Width` para la complexión robusta.
- **Revisión:** capturas de frente, de espalda y caminando, en modo Edit, sin prueba en Play. Recetas del archivo y modelos comparados; el archivo completo no se ha ejecutado en Studio. Archivos: `assets/npcs/npc_builder.luau`, `docs/NPC_VISUAL_DESIGN.md`, `docs/ASSETS_CATALOG.md`, el documento de diseño y `pending_task.md`.

## 2026-12-24 — Modelos de NPC: grupo 3 aprobado, grupo 4 construido y nuevo atuendo de Luna

- El autor aprobó el grupo 3, pidió para Amelia el mismo delantal que Luna y un atuendo casual menos voluminoso para Luna.
- `NPC_Luna_B` rehecho: blusa negra, falda corta plisada y chaqueta corta violeta oscura.
- Construidos Amelia, Sofía, Madeline, Nicolás y Flora, atuendos A y B (10 modelos), con dos tarimas nuevas. Quedan construidos los 44 atuendos; los de esta entrada, pendientes de aprobación.
- **Revisión:** capturas de frente, de espalda y caminando, en modo Edit, sin prueba en Play. Recetas del archivo y modelos comparados; el archivo completo no se ha ejecutado en Studio. Archivos: `assets/npcs/npc_builder.luau`, `docs/NPC_VISUAL_DESIGN.md`, `docs/ASSETS_CATALOG.md`, el documento de diseño y `pending_task.md`.

## 2026-12-24 — Modelos de NPC: 44 atuendos aprobados y prueba en Play

- El autor aprobó el grupo 4 y el nuevo atuendo B de Luna en un primer vistazo. Al final revisará los modelos uno por uno y entregará una lista única de correcciones.
- **Prueba en Play:** los 44 modelos cargan completos y reproducen la caminata; los 101 accesorios rígidos se mantienen sujetos.
- La consola muestra avisos de carga de cinco `TexturePack` de la cuenta del autor y de un sonido (`203785492`). Los `TexturePack` vienen probablemente de prendas de los NPC: las únicas `SurfaceAppearance` del place están en sus modelos, pero Studio no deja leer esa propiedad para confirmar cuáles. No se aprecian fallos en las capturas. Volver a mirarlo tras la revisión final.

## 2026-12-24 — Modelos de NPC: correcciones de la revisión del autor

- Todas las chicas usan el cuerpo alto `chica_v1`: cambian Mia, Sara y Sofía. `chica_v2` queda sin uso.
- Rostros nuevos de Claudia (los ojos estaban muy separados) y Amelia (mostraba un solo diente), en sus dos atuendos.
- El autor dio por bueno el resto. Revisados de frente en Edit; Mia, Sara y Sofía, además, de espalda y caminando. Archivos: `assets/npcs/npc_builder.luau`, `docs/NPC_VISUAL_DESIGN.md`, `docs/ASSETS_CATALOG.md`, el documento de diseño y `pending_task.md`.
- Fallo encontrado y corregido: 34 de los 44 modelos tenían `HipHeight` cerca de 0 y se habrían hundido al desanclarlos. El constructor fija ahora la altura y desactiva `AutomaticScalingEnabled`; los 44 modelos de Studio se corrigieron igual, sin cambio visible.
- Probado en Play con copias desancladas: las 44 se apoyan en el suelo quietas y al desplazarse con `MoveTo`. Sin probar todavía en el terreno del pueblo.

## 2026-12-24 — Renovación de los sistemas de construcción (granja y casa)

- **Lista maestra de medidas** aprobada por el autor: `MeasureConfig.luau`, con copia de consulta en [`docs/MEASURES.md`](docs/MEASURES.md). Categorías nuevas: Vehículos, Lámparas, Flores, Árboles y setos, Estanques, Techos, Escaleras, Alfombras, Plantas y adornos de mesa y de pared. Corral tiene medidas, pero no se muestra hasta V2.
- **Piezas:** 36 de granja y 34 de casa, con forma provisional en `PieceRecipes.luau`. No hay puerta de media pared: un personaje no cabría.
- **Sistema único:** `PlacementGrid`, `PlacementRules`, `PieceBuilder`, `PlacementHandler` (servidor) y `PlacementController` (cliente) sustituyen a las dos implementaciones separadas de `BuildService` y `HouseService`. `FarmController` queda solo para cultivos.
- **Paredes y cercas en el borde** de la casilla: las esquinas cierran y los muebles se pegan a la pared.
- **Interfaz:** catálogo por categorías con filtro de tamaño, barra común y confirmación con **Colocar** en táctil.
- **Partidas:** `SchemaVersion = 2`; `LayoutMigration` convierte las anteriores. La partida del autor se convirtió en la primera prueba: conserva recursos y sus 39 piezas, más 4 medias paredes que cierran las esquinas.
- `string-require.yml` amplía el estándar de Selene: Roblox y Lune admiten `require` por ruta y Selene 0.28 no.
- **Fallos hallados en Play y corregidos:** se podían tocar techos ocultos (`CanQuery` no tiene efecto si la pieza colisiona), los cuadros tomaban la orientación del poste, los botones se corrían al ocultarse **Rotar**, costes cortados y catálogo bajo la barra de Roblox en pantallas bajas.
- **Revisión:** `./scripts/check.sh` en verde (73/73). Probado en Play con ratón y en un Galaxy A06 simulado; sin probar en un teléfono real ni con tableta o mando.

## 2026-12-24 — Casa por cuartos enteros

- **Motivo:** al autor no le convenció construir la casa pieza a pieza ni el botón para subir de planta. Diseño aprobado en [`2026-12-24-casa-cuartos-design.md`](docs/superpowers/specs/2026-12-24-casa-cuartos-design.md).
- **Cuartos y terrazas** en seis medidas cada uno. El jugador solo coloca cuartos; paredes, barandas, techos interiores y tejado los deduce el servidor (`HouseLayout`, `RoofMath`, `HouseShell`). Solo se guardan los tramos con estilo cambiado (`HouseWalls`).
- **Se retiraron** las piezas sueltas de piso, pared, techo y baranda. Muebles, lámparas, alfombras, plantas, adornos y escalera siguen igual.
- **Editor:** columna de plantas, columna de cámara, menú **Estilo** y botón Casa solo dentro de `ZonaCasa_1`. En teléfono se ocultan la barra de modos, el inventario y la canasta mientras se edita.
- **Partidas:** `SchemaVersion = 3`. `LayoutMigration.ConvertRooms` agrupa los pisos en cuartos, conserva puertas, ventanas y muebles, y devuelve el valor de lo que no encaje. Comprobado leyendo la partida del autor, sin escribirla: queda un `Cuarto_M_Largo` con sus 3 muebles y los mismos recursos. Se convertirá en su próximo Play.
- **Fallos hallados en Play y corregidos:** el personaje caminaba con `WASD` al mover la cámara (ahora se ancla en el cliente), el clic derecho no giraba (con el ratón bloqueado `Delta` llegaba en cero en la prueba) y los avisos largos se salían de su recuadro.
- **Revisión:** `./scripts/check.sh` en verde (100/100). Probado en Play con ratón y en un Galaxy A06 simulado. Sin probar: teléfono real, gestos de dos dedos, tableta y mando.
- **Decisión:** el autor aprobó quedarse con este sistema.

## 2026-12-24 — Bloque G: Árbol Mágico de Mejoras (P1) y Reordenamiento de Capa Narrativa

- **Decisión de hoja de ruta:** Por indicación del autor, la **Intro Estilo Cómic + capa de historia, animaciones y misiones** se mueve al final del roadmap (`Bloque J`), después de validar todas las mecánicas jugables y arte.
- **Árbol Mágico (`BosqueHongos_1`):**
  - Creados [`MagicTreeConfig.luau`](src/shared/Config/MagicTreeConfig.luau) (ramas activas P1 `Cultivos` y `Restauración` con 3 nodos × 3 niveles cada una; `Animales V2` y `Exploración P3` en vista previa bloqueada), [`MagicTreeMath.luau`](src/shared/Core/MagicTreeMath.luau) + [`MagicTreeMath.spec.luau`](tests/MagicTreeMath.spec.luau) y [`MagicTreeService.luau`](src/server/Services/MagicTreeService.luau).
  - Persistencia en [`SaveSchema.luau`](src/shared/Core/SaveSchema.luau) y [`DataService.luau`](src/server/Services/DataService.luau) (`profile.MagicUpgrades`, sin alterar `SchemaVersion = 3`).
  - Bonos aplicados en vivo en [`CropService.luau`](src/server/Services/CropService.luau) (`CropSpeedMult` incluyendo crecimiento offline + `CropExtraYieldChance`), [`ResourceService.luau`](src/server/Services/ResourceService.luau) (`HitPowerBonus`, `MaterialBonus`, `CropExtraYieldChance` y velocidad de rebrote/regeneración) y [`PlotService.luau`](src/server/Services/PlotService.luau) (`HitPowerBonus`, `MaterialBonus` + hitos de `MagicEssence` cada 10 escombros / 12 cosechas).
  - Interfaz modal `MagicTreeModal` en [`UIController.luau`](src/client/Controllers/UIController.luau) (remotos `OpenMagicTree` y `PurchaseMagicUpgrade` en [`Net.luau`](src/shared/Net.luau), abierta al hacer clic directo o usar el `ProximityPrompt` de `ArbolMagico_1`) e iluminación progresiva de `MagicNode_*`, atributos `BranchProgress_*` y `PointLight` en `ArbolMagico_1`.
- **Validación:** `./scripts/check.sh --fix` **4/4 en verde** (`rojo build`, **104/104** tests en Lune, 0 errores/warnings en Selene, StyLua OK). Pendiente prueba en Play por el autor.

## 2026-12-24 — Arte del valle y limpieza de la granja

- Se guardaron el concepto aprobado, el lote de Blender con 15 mallas y las capturas de Studio en el [catálogo](docs/ASSETS_CATALOG.md). La versión visible en Edit utiliza plantillas nativas. La subida del GLB cuenta con autorización del usuario y espera que Studio admita la carpeta de exportación. No se publicó el Place.
- Se montaron dos bosques, barreras persistentes, niebla y 30 jardines del pueblo. Se conservaron el claro y el árbol mágico. Se desactivó el pasto automático y se trasladaron las tarimas de muestra de NPC a ServerStorage durante Play.
- La limpieza de la vegetación usa validación del servidor, una sola selección de objetivo en el cliente y los identificadores de ClearedDebris. Una prueba con clones y perfil temporal comprobó distancia, herramienta, recompensas y retiros. Las 106 pruebas de Lune pasaron junto con build, Selene y StyLua.
- En Studio con Galaxy A06 simulado, calidad 4 y viewport de 705 × 338, las vistas de granja, salida y borde del pueblo dieron 217504, 141634 y 37280 triángulos sin sombras. Son muestras puntuales con streaming. Falta medir rendimiento en hardware real.

## 2026-12-24 — Subida de assets por Open Cloud

- Se creó `scripts/upload-asset.py` para que Claude y Codex suban modelos, imágenes y audio con una API key, sin depender de Studio. Motivo: el selector de carpetas de Studio bajo Wine antepone `C:` a las rutas de Linux.
- La key vive en `.env` (ignorado por Git). `--check` la validó con `asset:read` y `asset:write`. Primer asset subido: `Valle.glb` → `rbxassetid://78668420562387` (aprobado, aún sin insertar en el mapa).
- Los IDs subidos quedarán en `assets/uploads.json`, que evita duplicar contenido idéntico.
- Archivos: `scripts/upload-asset.py`, `CLAUDE.md`, `AGENTS.md`, `pending_task.md`.
- Las instrucciones de agentes pasaron de `claude.md` y `Codex.md` a `CLAUDE.md` y `AGENTS.md`, los nombres que Claude Code y Codex cargan solos. Se actualizaron sus referencias en la documentación.

## 2026-12-24 — Integración del modelo aprobado Valle

- Se validó el acceso de Open Cloud con `./scripts/upload-asset.py --check`. La huella del GLB coincidió con el registro en `assets/uploads.json`. Se reutilizó el modelo `78668420562387` con textura `112671041095044` sin nuevas subidas. El registro quedó en el índice de Git.
- El paquete original permanece en `ServerStorage.Valle`. [import.luau](assets/environment/import.luau) prepara las copias locales a escala de juego, centradas, ancladas y sin el tinte gris de la importación. Se actualizaron los [montajes y capturas](docs/ASSETS_CATALOG.md), incluyendo las cuatro palmeras y los seis montones mixtos. Los cambios se hicieron en Edit, sin publicar el Place ni intervenir en el claro mágico.
- Las 15 mallas se usan en 772 instancias. Se eliminaron 85 copas redundantes del fondo. Galaxy A06 simulado, calidad 4, 705 × 338, triángulos sin sombras de las tres cámaras antes y después del ajuste del bosque, con el GLB en ambos casos. Granja 266006 → 254682, salida 144202 → 126934, pueblo 43030 → 37138. Se restauró el simulador. Falta medir en dispositivo físico.
- Las 106 pruebas pasaron. Se comprobó el arranque, la selección de herramienta, la distancia y la limpieza en clones con un perfil temporal. Las barreras conservan apoyo en el terreno y no se detectaron colisiones nuevas en el punto de aparición. Se observó un aviso de tipo incorrecto para el ID 203785492, que no figura entre los IDs de estas mallas y su textura.

## 2026-12-24 — Lote Aldea rescatado y agua del valle

- Codex se quedó sin uso tras subir e importar `Aldea.glb` y escribir `village.luau` sin ejecutarlo. Se retomó desde ahí, sin subidas nuevas.
- **Corrección:** el importador había girado 180° las 100 mallas (puertas y toldos hacia atrás, muebles sin coincidir con su colisión). Se corrigió en Studio y en `aldea.luau` / `village.luau`. También se apartó la mercancía de puertas y comerciantes, se adelantó el túnel 4 studs y se ocultó el rótulo de desarrollo de la mina.
- **Agua:** ríos, lagos, mar, rápidos y cuatro caídas en `Workspace.AguaValle`. `water.luau` consolida el montaje hecho en dos pasos; pasa el formateador, pero no se ha vuelto a ejecutar completo desde cero.
- **Pruebas en Play:** 100 plantillas de piezas y etapas con arte, 12 puentes y rampas rotos con su barricada, canasta de carga y casa de prueba de dos plantas. 106 pruebas de Lune y las 4 puertas en verde. No se probó reparar un puente ni construir desde la interfaz.
- El aviso de tipo de contenido `203785492` sigue apareciendo y es anterior a este lote.
- Archivos: `assets/environment/{aldea,village,water}.luau`, `docs/ASSETS_CATALOG.md`, `docs/ROADMAP_V1.md`, `pending_task.md`.

## 2026-12-24 — Cordillera, pueblo decorado y arboleda

- Commit `5a8ec86` en la rama `arte-valle-aldea` con todo el trabajo anterior. Sin push.
- **Montañas:** cordillera de 13 cumbres (120 pinos y arbustos en las repisas). Los 26 pinares del borde norte quedaron archivados en `ServerStorage.MontanasOriginales`.
- **Galería `NPC_Modelos` y `NPC_place`:** desplazadas 140 studs al norte porque la montaña las tapaba. `npc_builder.luau` usa las coordenadas nuevas.
- **Pueblo:** caminos hasta las puertas, cuatro puestos, banderines, faroles, setos, huertos, molino, estanque, invernadero y arboledas.
- **Granja:** 91 árboles y 165 plantas nuevas, todas retirables salvo 2 en zonas protegidas.
- **Lote Árboles** modelado en Blender, sin subir. Los árboles nuevos se ven de momento como frondosos.
- **Pruebas:** Play sin errores nuevos. `townlife.luau`, `grove.luau` y `arboles.luau` cambiaron después de la última ejecución (orillas con sauces y versiones ligeras) y no se han ejecutado en su forma final.
- Archivos: `assets/environment/{mountains,townlife,grove,arboles}.luau`, `assets/blender/arboles.py`, `assets/exports/Arboles.*`, `assets/npcs/npc_builder.luau`, `docs/`, `pending_task.md`.

## 2026-12-24 — Árboles nuevos y optimización

- Subido `Arboles.glb` con permiso del autor: `rbxassetid://103119866454383`, 19 mallas.
- Cerezos, abedules y sauces colocados: 99 árboles y 183 plantas en la granja, y 95 árboles más los de los caminos en el pueblo.
- Versiones ligeras de frondoso, manzano, pinar, pino de montaña, flores, macizo, jardinera y cultivos, también en las plantillas que clona el juego.
- 736 piezas bajas sin sombra. `StreamingTargetRadius` pasa de 1024 a 704.
- **Medidas en PC, mismas condiciones, solo mallas y sombras:** avenida 862 → 547 mil, playa 726 → 546, lago 560 → 420, pueblo 305 → 222, granja 232 → 170.
- **Con el personaje en cada sitio, radio 1024 → 704:** avenida 513 → 463 mil, playa 533 → 338, lago 394 → 301. La granja y la plaza apenas cambian.
- `RenderFidelity` se probó y no cambia el recuento.
- **Pruebas:** Play sin errores nuevos y las 7 plantillas de cultivo maduro revisadas de cerca. No se probó en móvil ni talar un árbol nuevo.
- Archivos: `assets/environment/{arboles,optimize,townlife,grove}.luau`, `assets/blender/arboles.py`, `assets/exports/Arboles.*`, `assets/uploads.json`, `docs/`, `pending_task.md`.

## 2026-12-24 — Claro del Árbol Mágico

- Subido `Magico.glb` con permiso del autor: `rbxassetid://117771038573175`, 15 mallas.
- Terreno: la zanja y los huecos del claro pasan a ser un estanque vadeable, con sendero y rampa de entrada más suave.
- Árbol gigante con 32 frutos de luz, 6 hongos gigantes, 8 luminosos recolectables, 15 árboles antiguos, roca, troncos, nenúfares y luciérnagas. Flora espera de pie junto a su roca.
- Código: `MagicForestController` (luz del claro y cinta de luz), `MagicForestConfig`, `MagicForestMath`. `MagicTreeService` enciende los frutos según el progreso de cada rama.
- La distancia para usar el árbol pasa de 26 a 34 studs y se mide solo en `MagicTreeService`. El claro entero queda como zona sin construcción.
- **Pruebas en Play:** recorrido completo del sendero y del estanque, menú de mejoras por aviso y por clic, luz normal al volver a la granja. Entre 73 y 213 mil triángulos y 60 FPS en PC. `110/110` tests.
- **Sin probar:** compra de una mejora, recoger un hongo luminoso y móvil real.
- Archivos: `assets/blender/magico.py`, `assets/exports/Magico.*`, `assets/environment/magico.luau`, `src/client/Controllers/MagicForestController.luau`, `src/shared/{Config,Core}/MagicForest*.luau`, `src/server/Services/{MagicTreeService,ResourceService}.luau`, `src/shared/Config/{GridConfig,MagicTreeConfig}.luau`, `tests/`, `docs/`.

## 2026-12-24 — Base de los habitantes (NPC)

- 19 NPC activos con tres comportamientos: fijos en su puesto, con rutina por horas y compañeros (Mia y Lucas) que acompañan por todo el mapa y riegan. Gabriel, Santiago y Manolín quedan definidos y apagados.
- Diálogos fijos por personaje que no se repiten hasta agotar el repertorio, según hora, conversaciones previas y estado de la granja. Las anécdotas de una sola vez se guardan en la partida (`NPCTalks`, `NPCSeen`).
- Los comerciantes abren su tienda desde la conversación y Flora, ya sentada, abre las mejoras del árbol. Las figuras inmóviles se retiran al jugar.
- Cuadro de diálogo con cámara de conversación, saludos en burbuja y miradas. El HUD muestra la parte del día; el reloj del valle dura 24 minutos y no cambia la luz.
- **Pruebas en Play:** conversación, tienda de Claudia, mejoras desde Flora, Mia y Lucas acompañando (también al pueblo y tras reaparecer), 7 cultivos regados y Luna de noche en la granja. Todos los lugares de las rutinas son alcanzables a pie. Ocho habitantes a la vista suman unos 85 mil triángulos; 60 FPS en PC. `123/123` tests.
- **Sin probar:** móvil real y las tiendas de Alfred y Juan desde la conversación.
- Para probar en Studio sin tocar la partida: `workspace:SetAttribute("PruebaSinGuardar", true)` en el servidor durante Play.
- Archivos: `src/server/Services/{NPCService,CropService,DataService,MagicTreeService}.luau`, `src/server/Modules/NPCRig.luau`, `src/client/Controllers/{NPCController,UIController}.luau`, `src/client/UI/DialoguePanel.luau`, `src/shared/Config/{NPCConfig,NPCDialogueConfig,WorldClockConfig}.luau`, `src/shared/Core/{WorldClock,NPCRoutine,DialogueMath,SaveSchema}.luau`, `src/shared/Placement/PlacementRules.luau`, `src/shared/Net.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-24 — Día y noche visibles y animación de reposo configurable

- El cielo sigue la hora del valle: amanecer, día, atardecer y noche con luna. La luz de día es la misma que en Studio. Los 52 faroles se encienden al anochecer.
- `ValleyLightController` es la única que toca `Lighting`; `MagicForestController` solo informa de cuánto está el jugador dentro del claro.
- Reposo de las chicas elegido por el autor (`NPCConfig.Idles`): Estilosa para Claudia y Sara, Burbujeante para Mia y Sofía, Natural para Luna, Amelia, Madeline y Flora.
- Para revisar la luz en Studio: `workspace:SetAttribute("PruebaHora", 22)` durante Play.
- **Pruebas en Play:** atardecer y noche en pueblo, granja y claro, 60 FPS en PC, 52 de 52 faroles. `126/126` tests. Reposo comprobado en Mia, Claudia, Sara y Amelia. Sin probar en móvil.
- Archivos: `src/client/Controllers/{ValleyLightController,MagicForestController}.luau`, `src/shared/Core/DayLight.luau`, `src/shared/Config/{WorldClockConfig,NPCConfig}.luau`, `src/server/{Modules/NPCRig,Services/NPCService}.luau`, `tests/`, `docs/`.

## 2026-12-25 — Propuesta narrativa para los 22 habitantes

- A solicitud del autor se preparó [Historias del valle](docs/NPC_STORIES.md), a partir del cómic, las fichas, los diálogos provisionales y las rutas actuales. Se consultaron ejemplos de Terraria, Stardew Valley, Majora’s Mask y Fields of Mistria. El documento enlaza las fuentes y explica las adaptaciones.
- Se priorizaron Mia, Lucas y Luna, con historias compartidas y personajes de apoyo más breves. Se reservó al autor el origen de la pérdida de visión de Sofía. El guion incluye reacciones, cambios visibles, horarios y encuentros recuperables.
- Se enlazó la propuesta en [NPCS.md](docs/NPCS.md) y se actualizó [pending_task.md](pending_task.md). Queda pendiente la revisión del autor y la adaptación de las escenas elegidas al juego. Los cambios de esta tarea son documentales.

## 2026-12-25 — Granja y pueblo unidos por un camino a pie

- Se retira el teletransporte. El camino va de la salida oeste de la granja a la calle este del pueblo, con una curva suave, 9 faroles, pinares y barreras invisibles a los lados. Del Mercado a la mesa de carga se tarda 65 segundos.
- La zona (granja o pueblo) sale de la posición del personaje en el servidor. Vender, comprar y soltar la canasta siguen dependiendo de ella.
- Los habitantes cruzan caminando por `NPCConfig.Road`.
- El suelo del pasillo de la granja estaba hueco y dejaba un reborde visible en la unión: se rellenó por debajo.
- Los letreros solo señalan la dirección. La avenida oeste del pueblo queda cerrada, reservada como camino a la ciudad.
- Lo retirado del mapa está en `ServerStorage.CaminoOriginales`. `road.luau` se ejecuta siempre al final.
- **Pruebas en Play, sin guardar:** ida y vuelta a pie con la canasta, venta y compra en el pueblo, rechazo de vender fuera del pueblo y de soltar la canasta fuera de la granja, Mia acompañando, Lucas bajando solo al pueblo a las 14 h y barreras en 12 puntos. `129/129` tests.
- **Sin probar:** móvil real y triángulos del camino.
- Archivos: `assets/environment/{road,perimeter,townlife,village,optimize}.luau`, `src/shared/Config/{WorldAreaConfig,NPCConfig,GridConfig,GameConfig,ShopConfig}.luau`, `src/shared/Core/{WorldArea,InteractionRules}.luau`, `src/shared/Net.luau`, `src/server/Services/{EconomyService,NPCService}.luau`, `src/client/Controllers/InteractionController.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-25 — Luna y las luciérnagas, segunda propuesta narrativa

- El autor definió la timidez de Luna, las primeras huidas mientras captura insectos y la liberación de una luciérnaga junto a otras en una zona elevada. Se propone Escalera_6 hacia el Lago Superior, con reconocimiento de reparaciones previas.
- Se reescribieron las 22 historias en [NPC_STORIES.md](docs/NPC_STORIES.md) con gestos, acciones, cambios de rutina, texto breve y ejemplos de Genshin Impact junto a las referencias previas. Se revisaron la ficha y la actuación de Luna en NPCS.md y NPC_VISUAL_DESIGN.md.
- Se actualizó pending_task.md con la revisión y el piloto pendiente. El cambio es de guion y diseño. Falta comprobar el acceso, el acompañamiento y el desenlace en Studio al implementar las escenas.

## 2026-12-25 — Revisión y aprobación completa del guion narrativo de los 22 NPC (57 misiones)

- Se auditó [docs/NPC_STORIES.md](docs/NPC_STORIES.md) junto al autor para reforzar el enganche, los diálogos interactivos, las recompensas tangibles y el uso de las mecánicas y zonas de exploración del mapa (`Colina de flores`, `Montaña Mirador`, `Lago norte`, `RocaPascua_1`, `CuevaPueblo_1`, `BosqueHongos_1`, `EntradaMina_1`/`Cantera_1`, `PlayaMuelle_1`, `CaminoPueblo` y cultivos).
- **Cambios de trasfondo aprobados en [docs/GDD.md](docs/GDD.md) y [docs/NPCS.md](docs/NPCS.md):**
  - Los abuelos de **Mia** eran los **dueños originales** de la granja (la abuela falleció antes de nacer Mia; tras morir el abuelo, la granja fue embargada y rifada por deudas).
  - En el Acto 3 de Mia (*El secreto del abuelo*), al descansar comiendo manzanas junto al estanque del Bosque de Hongos, **Flora** se revela y explica que una empresa quiso capturarla para experimentos, arruinó económicamente al abuelo y él dio todo —hasta su vida— para protegerla; les entrega el **Árbol Mágico** y una **foto de los abuelos comiendo manzanas en ese mismo estanque**.
- **Estructura definitiva aprobada en [docs/NPC_STORIES.md](docs/NPC_STORIES.md) (18 fichas · 22 personajes · 57 misiones, 3–4 por ficha):**
  - **Casa y granja:** Mia (3), Lucas (4: puente/bolsa, fantasma nocturno, vigas de la mina y encuentro con Flora), Luna (3: *La luz que faltaba* intacta + *La polilla de las dos lunas* + *La constelación de La Cuchara*).
  - **Pueblo y bosque:** Sofía (3, manteniendo reservado al autor el origen de su pérdida de visión), Madeline (3), Alfred (3), Nicolás (3), Lucien (3), Amelia (3), Flora (4, incluida *La prima del bosque* donde baja disfrazada al pueblo con su atuendo casual B `NPC_Flora_B`), Claudia (3), trío inseparable Moe/Larry/Curly (3), Juan (3), Sara (3), dúo de hermanos Mei Wei y Chen Bao (3, culminando en el **Gran Aniversario del Pueblo — *La olla de bienvenida*** desbloqueado al completar al menos la 2.ª misión de los NPC activos, con invitados dinámicos) y Víctor (3).
  - **Expansión P2:** Gabriel (3) y dúo inseparable Santiago y Manolín (4).
- Cambios exclusivamente documentales; pendiente pasar diálogos, misiones y recompensas a Luau en el `Bloque J`. Archivos: `docs/NPC_STORIES.md`, `docs/GDD.md`, `docs/NPCS.md`, `Memory.md`, `pending_task.md`.

## 2026-12-25 — Sistema de misiones y primera misión de Mia

- El autor aprobó empezar las misiones ya, y que los objetos nuevos sean cajas simples con su medida (graybox), sin modelar ni subir nada.
- **Sistema:** misiones escritas como datos en `src/shared/Config/Quests/`, con escenas de 2 o 3 respuestas, pasos, recompensas y guardado de avance y respuestas. En pantalla hay resumen, diario, marcador del objetivo y `!` sobre quien tiene algo que contar. Guía en [NPCS.md](docs/NPCS.md#misiones).
- **Mia 1, La revancha de la inspectora:** reunir 3 frutas y 3 cultivos, llenar la canasta, ir con Mia al Mercado, vender, hablar con Claudia y compartir una manzana de un árbol plantado. Cuenta lo ya reunido. Da 60 monedas y la insignia, y aparece la caja n.º 3.
- La caja n.º 3 salía como recompensa de Mia 1 y de Claudia 1: con Mia queda a prueba y con Claudia pasa a ser fija.
- **Recuerdos:** piezas del catálogo que se ganan (`Keepsake`), sin costo y sin poder duplicarlas.
- El cuadro de diálogo pone las respuestas de una escena una debajo de otra y las opciones normales en filas de tres.
- Un compañero que te sigue ya no tapa el aviso de "Hablar" de la persona a la que visitas.
- En pantallas estrechas el resumen espera a que termine el aviso dorado, y abrir el diario lo cierra.
- Pendiente: el autor revisa el tono de los diálogos. Flora y el Árbol Mágico se ocultarán en partidas nuevas con Mia 3. Sigue Luna 1.
- **Pruebas en Play, sin guardar:** la misión completa con el perfil del autor, rechazar y aceptar después, respuesta repetida sin doble pago, insignia colocada y segunda copia rechazada, y pantalla de un Galaxy A06 simulado. `137/137` tests.
- **Sin probar:** guardar a media misión y volver a entrar con la partida real (solo cubierto por pruebas automáticas), y teléfono físico.
- Archivos: `src/shared/Core/{QuestMath,Keepsakes,SaveSchema}.luau`, `src/shared/Config/{QuestConfig,Quests/Mia,NPCConfig,NPCDialogueConfig,HouseCatalogConfig,PieceRecipes,GameConfig}.luau`, `src/shared/Placement/PlacementRules.luau`, `src/server/Services/{QuestService,NPCService,EconomyService,CropService,DataService}.luau`, `src/server/Modules/PlacementHandler.luau`, `src/client/Controllers/{QuestController,NPCController,PlacementController,UIController}.luau`, `src/client/UI/{QuestPanel,DialoguePanel,CatalogPanel}.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-25 — Propuesta de línea de tiempo de las misiones

- El autor pidió repartir las misiones en varios días, no necesariamente seguidos, para no saturar al jugador.
- [NPC_TIMELINE.md](docs/NPC_TIMELINE.md): 50 misiones en 82 días del valle (24 minutos cada uno), en 5 capítulos, con días libres, máximo una misión nueva por día y dos en marcha. Gabriel, Santiago y Manolín van aparte. Pendiente de aprobación; no hay código nuevo.
- Las pruebas en Studio pasan a un escritorio virtual (`agent-desktop`), para que el autor use el equipo a la vez.
- Archivos: `docs/{NPC_TIMELINE,NPC_STORIES}.md`, `pending_task.md`, `Memory.md`.

## 2026-12-25 — Calendario de misiones y Luna 1

- El autor aprobó la [línea de tiempo](docs/NPC_TIMELINE.md); la jugará para ver si necesita ajustes.
- **Calendario:** el día del jugador sube a las 6:00 mientras juega (tras una ausencia, solo uno). Como máximo aparece una misión nueva por día y hay dos en marcha, con días libres. Las partidas guardadas siguen desde el día 1 y conservan lo hecho.
- **Luna 1, La luz que faltaba:** dos huidas (días 5 y 8), la ventana, la rampa, la subida y la suelta (día 13), y la red y el cuaderno (día 14). Las luciérnagas vuelven cada noche al Lago Superior. Si amanece a mitad, la cita se repite la noche siguiente.
- **Luna cambia:** atuendo gótico de 18:00 a 5:00. Hasta terminar la misión es tímida, y de noche solo se la ve en sus encuentros.
- **Cambio respecto al guion:** tras la ventana, Luna espera al pie de la rampa mientras el jugador la repara, y ya no hay escena de planificación en la cafetería.
- **Ayudas de prueba en Studio:** `PruebaMision`, `PruebaDia` y `PruebaAdelanto` ([guía](docs/DEV_SETUP.md#probar-misiones-sin-esperar)).
- **Pruebas en Play** (escritorio virtual, sin guardar): misión completa de principio a fin en partida nueva, reparando la rampa con materiales recogidos, quedarse atrás en la subida, y amanecer a mitad con reintento. `144/144` tests.
- **Sin probar:** teléfono, casa remodelada, colocar los dos recuerdos en la casa y guardar a media misión con la partida real.
- Archivos: `src/shared/{ValleyClock,ValleyPlaces,Net}.luau`, `src/shared/Core/{StoryCalendar,QuestMath,WorldClock,SaveSchema}.luau`, `src/shared/Config/{Quests/Luna,Quests/Mia,QuestConfig,NPCConfig,NPCDialogueConfig,FireflyConfig,HouseCatalogConfig,PieceRecipes,WorldClockConfig,GameConfig}.luau`, `src/server/Services/{QuestService,NPCService,HouseService,PlotService,DataService}.luau`, `src/server/Modules/NPCRig.luau`, `src/client/Controllers/{QuestController,NPCController,FireflyController,ValleyLightController}.luau`, `src/client/UI/QuestPanel.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-25 — Tanda 1 de misiones completa: Mia, Lucas, Luna y Flora

- El autor jugará las misiones cuando estén todas; mientras tanto se sigue programando sin parar a revisar.
- **Doce misiones nuevas** (14 en total): Mia 2 y 3, Lucas 1 a 4, Luna 2 y 3 y Flora 1 a 4, en los días de la [línea de tiempo](docs/NPC_TIMELINE.md). Textos nuevos a partir del guion aprobado, objetos en cajas simples y 12 recuerdos (9 de casa y 3 de exterior).
- **El claro duerme en partidas nuevas:** sin luz, sin esencia, sin mejoras y sin Flora hasta Mia 3. Quien ya tenía mejoras lo encuentra despierto.
- **Sistema:** escenas con varios personajes, escenas encadenadas, objetivos `Clear`, `Visit` y `Upgrade`, horario de aparición, premios en materiales y semillas, y rutinas que cambian tras una misión.
- **Subidas que faltaban:** no se podía llegar a pie a la Colina de flores ni a la Montaña Mirador del pueblo. Ahora tienen rampas provisionales.
- **Fallos corregidos al probar:** el aviso de la tienda tapaba el de su tendero, y el de un vecino tapaba el de la persona de la misión. Una escena podía empezar a mitad de camino o antes de llegar a su sitio.
- **Jugador automático** (`src/shared/Dev/QuestBot.luau`, solo Studio) para recorrer las misiones siguiendo el calendario ([guía](docs/DEV_SETUP.md#probar-misiones-sin-esperar)).
- **Sin hacer:** la captura nocturna de insectos con Luna como actividad repetible.
- **Sin probar:** teléfono, ritmo y caminos a pie con una persona, y guardar a media misión con la partida real.
- Archivos: `src/shared/Config/{Quests/Mia,Quests/Lucas,Quests/Luna,Quests/Flora,QuestConfig,NPCConfig,TownRampConfig,HouseCatalogConfig,BuildConfig,PieceRecipes,GameConfig}.luau`, `src/shared/Core/{QuestMath,StoryCalendar,ForestStory}.luau`, `src/shared/Dev/QuestBot.luau`, `src/server/Services/{QuestService,NPCService,HouseService,PlotService,ResourceService,MagicTreeService}.luau`, `src/server/Modules/{NPCRig,TownRamps}.luau`, `src/client/Controllers/{QuestController,NPCController,MagicForestController,MagicGlowController}.luau`, `src/client/UI/DialoguePanel.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-25 — Casa siempre en pie, gemas y rescate tras el apagón

- **Cabaña plantilla:** es la casa inicial, y vuelve a aparecer si el jugador se aleja de su parcela sin dejar ningún cuarto. Trae cama, mesa, cocina, tablero y lámpara. Va en su sitio de siempre o en el hueco libre más cercano, sin tocar lo que haya en el patio. Una terraza no cuenta como casa.
- **Gemas:** la casa se paga con gemas y la granja con monedas. Se empieza con 10; dan 3 la primera venta de cada día del valle y 10 o 15 cada misión. No dependen de la cantidad vendida.
- **Sin trucos:** lo que viene con la cabaña no devuelve gemas al quitarlo, y los muebles regalados que se saquen al patio no se repiten.
- **Partidas guardadas:** conservan sus monedas y reciben las 10 gemas iniciales. Desaparece `HouseInitialized`.
- **Apagón:** `HouseCabin.luau` quedó en 0 bytes. El original se recuperó del autoguardado de Studio en la nube; el resto de `src/` coincidía. Se corrigieron dos variables sin definir, en `PlacementRules` y `UIController`.
- **Pruebas en Play, sin guardar:** cabaña en la partida real, quitarla dos veces sin ganar gemas, compra y reembolso, compra sin gemas suficientes, farol pagado con monedas, y ventas en dos días. `155/155` tests.
- **Sin probar:** teléfono (el indicador de gemas es nuevo) y guardar y volver a entrar con gemas en la partida real.
- Archivos: `src/shared/Core/{HouseCabin,RepairMath,SaveSchema,PlacementGrid,QuestMath}.luau`, `src/shared/Config/{HouseCatalogConfig,GameConfig,Quests/Mia,Quests/Lucas,Quests/Luna,Quests/Flora}.luau`, `src/shared/Placement/PlacementRules.luau`, `src/server/Services/{HouseService,EconomyService,DataService,QuestService}.luau`, `src/server/Modules/PlacementHandler.luau`, `src/client/Controllers/{UIController,PlacementController}.luau`, `src/client/UI/CatalogPanel.luau`, `tests/`, `docs/`, `pending_task.md`.

## 2026-12-25 — Tanda 2 de misiones completa: el pueblo

- **Dieciocho misiones nuevas** (32 en total): Claudia, Alfred, el trío del Mercado, Juan, Sofía y Madeline, 1 a 3, en los días de la [línea de tiempo](docs/NPC_TIMELINE.md). Objetos en cajas simples y 15 recuerdos (7 de casa y 8 de granja).
- **El pueblo cambia con las misiones:** cartel de tu granja en el Mercado, dos sillas en el Vivero, banco y flores en el mirador, cerca arreglada, cartel de Amelia y cuaderno de Madeline con lo que eligió el jugador.
- **La flor de Alfred** crece en dos días junto a la puerta de la casa, como objeto de misión. No es un cultivo nuevo.
- **Sistema:** un objeto puede depender de una respuesta (`Choice`), verse solo un rato (`ToStep` con `AfterStep`) y girarse (`Yaw`). Los vecinos tienen 17 frases nuevas que solo salen al terminar una misión.
- **Cambios respecto al guion:** los premios que piden sistemas sin hacer (recetas, bebidas, descuentos, bonos y flor exclusiva) se cambiaron por monedas, gemas, semillas, materiales y recuerdos. Alfred y Víctor cuentan gallinas de pie, no sentados.
- **Corregido al probar:** un sitio de la Cafetería caía dentro de una jardinera, la cerca cortaba el camino y dos carteles miraban al lado contrario.
- **Pruebas en Play, sin guardar:** las 18 recorridas por el jugador automático. En Claudia 1 empezó tras la venta: cargar y vender solo lo cubren las pruebas automáticas. `157/157` tests.
- **Sin probar:** teléfono, ritmo y caminos a pie con una persona, colocar los recuerdos nuevos en la casa y la granja, y guardar a media misión con la partida real.
- Archivos: `src/shared/Config/{Quests/Claudia,Quests/Alfred,Quests/Trio,Quests/Juan,Quests/Sofia,Quests/Madeline,Quests/TownProps,QuestConfig,NPCConfig,NPCDialogueConfig,HouseCatalogConfig,BuildConfig,PieceRecipes,GameConfig}.luau`, `src/shared/Core/QuestMath.luau`, `src/shared/ValleyPlaces.luau`, `src/shared/Dev/QuestBot.luau`, `src/server/Services/{QuestService,NPCService}.luau`, `src/client/Controllers/QuestController.luau`, `tests/{QuestMath,NPCConfig}.spec.luau`, `docs/`, `pending_task.md`.

## 2026-12-25 — Tanda 3 de misiones: la vida del pueblo y el Gran Aniversario (`v0.1.6-aniversario`)

- **18 misiones nuevas:** Nicolás, Lucien, Amelia, Sara, Víctor, y Mei Wei y Chen Bao, 1 a 3. Con ellas están las 50 de esta versión (de 57; las 7 restantes esperan a la mina y la costa).
- **Gran Aniversario (día 82):** pide la segunda misión de todos. La escena final reúne a 18 habitantes alrededor de la olla, y a Flora disfrazada si el jugador terminó Flora 4. Nicolás toca la canción con el nombre que el jugador eligió en Nicolás 1.
- **Sistema:** `Recall.Quest` (recuerda una respuesta de otra misión), `Scene.Guest` (páginas de un invitado), `Stage.Needs` (acude solo si se terminó una misión). Quien actúa en una misión tiene prioridad para aparecer, y `MaxAwake` solo se supera si la escena es mayor.
- **El pueblo recuerda:** quedan puestos la mesa reservada de Amelia, su pizarra con la miel elegida, el cartel del duelo, la butaca reservada, la pieza de Lucien, la lupa de Luna, el banco de Sara, Pepa, el comedero, el pollito con su nombre y la placa del Aniversario.
- **19 recuerdos** (13 de casa y 6 de granja) y **24 frases** nuevas de los vecinos. Nicolás se pone el traje de escenario a las 18:00.
- **Prueba en Studio**, sin guardar en la partida: el jugador automático terminó las 18. Se comprobó que hay camino a pie a la cueva, la Colina y la Roca de Pascua. Tras ver las escenas se movieron la butaca (la tapaba una jardinera) y la pizarra de la miel (escondía la mesa).
- **Pruebas automáticas:** 159, con dos nuevas (invitados y sitio para todos en el Aniversario); el calendario se simula hasta el día 86.
- **Archivos:** `Config/Quests/{Nicolas,Lucien,Amelia,Sara,Victor,Hermanos,ValleyProps}.luau`, `Config/{QuestConfig,NPCConfig,NPCDialogueConfig,HouseCatalogConfig,BuildConfig,PieceRecipes,GameConfig}.luau`, `Core/QuestMath.luau`, `Dev/QuestBot.luau`, `Services/{QuestService,NPCService}.luau`, `tests/{QuestMath,StoryCalendar}.spec.luau`, `docs/{ASSETS_CATALOG,NPCS,NPC_TIMELINE,ROADMAP_V1,DEV_SETUP,ARCHITECTURE}.md`, `pending_task.md`.

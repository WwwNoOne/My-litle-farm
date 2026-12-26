# Plan de Ejecución por Bloques — V1 (`docs/ROADMAP_V1.md`)

Hoja de ruta viva del núcleo jugable **V1 (MVP)** de **My Little Farm**. Cada bloque se marca como completado `[x]` únicamente cuando su código pasa `./scripts/check.sh`, sus placeholders están registrados en [`docs/ASSETS_CATALOG.md`](ASSETS_CATALOG.md) y su funcionamiento fue validado en Roblox Studio.

---

## Base Completada (Previo a los Bloques)

- [x] **Capa 1 — Terreno (`Valle de la Estrella`):** Terreno cúbico con saltos fijos de `20 studs`, curvas solo en playa/ríos y cauces vacíos para agua custom.
- [x] **Capa 2 — Estructuras Fijas Placeholder:** `CercaGranja_1` en `ZonaCasa_1`, `ZonaCarga_1`/`MesaCarga_1`, Mina, Ferrocarril, Muelles, `Puente_1..6`, `Escalera_1..6` y `LetreroPueblo_1` *(casa inicial migrada a modular y granero/molino/silo/gallinero pasados a Modo Construcción)*.
- [x] **Capa 3 — Vegetación e Interacción Directa:** Huerta frutal, 5 manchas de bosque renovables, Bosque de Hongos con `ArbolMagico_1`, hitboxes táctiles PC/móvil y `Highlight` filtrado por herramienta (`InteractionRules`).
- [x] **Cultivos Data-Driven (`8 × 8`) + UI Contextual + `TerrainPaint`:** Categorías reutilizables (`TilledCrop`, `BushCrop`, `TreeCrop`), 6 herramientas fijas, carruseles paginados y recorte limpio de césped 3D con conteo de referencias y protección de zonas fijas.

---

## Bloques Activos — Núcleo Jugable V1

### [x] Bloque A — Capa 4 (Escombros Iniciales) + Reparación de Puentes y Rampas
- [x] **Configuración y lógica pura (`DebrisConfig`, `RepairConfig`, `RepairMath`, `InteractionRules` + tests Lune):**
  - Tipos de obstáculos permanentes: `Maleza`, `Hojas`, `Ramas`, `Troncos` (`10–12` golpes), `Piedras` (`10–12` golpes), `Escombros` (`15` golpes).
  - Catálogo de estructuras reparables fijas: `Puente_1..6` y `Escalera_1..6` con requisitos de materiales (`Wood`, `Stone`, `Coins`), estado bloqueado/reparado y validación pura (`30/30` pruebas en Lune).
- [x] **Capa 4 y Granja Abandonada en Studio (`Parcela_Capa4_Escombros` + `Parcela_Capa3_Vegetacion`):**
  - Distribuidos `60` escombros iniciales + `50` árboles talables dispersos (`ArbolTalable_26..75`, 3 tamaños de `10/12/15` golpes) + `15` manzanos silvestres regados (`Manzano_10..24`), manteniendo libre el recorrido inicial (`SpawnLocation`, `ZonaCasa_1`, `Salida`).
  - Retirados `Granero_1`, `Molino_1` y `Gallinero_1` del inicio para que los construya el jugador en el Bloque B.
  - Cada pieza nombrada `NombreGeneral_id` y catalogada en [`docs/ASSETS_CATALOG.md`](ASSETS_CATALOG.md).
- [x] **Estado bloqueado/reparable en Puentes y Rampas (`Puente_1..6`, `Escalera_1..6`):**
  - En Edit se mantienen intactos para fácil edición; en runtime (`PlotService`) arrancan semi-transparentes con barricadas físicas en ambos extremos, `TapHitbox` amplio y `BillboardGui` con el destino y los materiales requeridos.
- [x] **Servidor y Cliente (`PlotService`, `ResourceService`, `DataService`, `InteractionRules`, `InteractionController`, `CropService`, `UIController`):**
  - Limpieza permanente y tala con `10–15` golpes por tamaño/tipo, vibración ligera por golpe, bloqueo de labrado bajo escombros y reparación por clic de los 12 accesos.
- [x] **Ajuste de interacción contextual:** resuelta selección automática dentro del grupo **`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`** al tocar árboles talables, troncos, rocas, escombros, hojas o maleza (mostrando temporalmente la herramienta en la mano del avatar y volviendo al estado previo). Conservada selección manual estricta para **`Azada`, `Regadera` y `Pala`**, con protección de árboles frutales productivos (exigen Hacha deliberado para retirarlos).
- [x] **Validación:** `./scripts/check.sh` 4/4 en verde (`30/30` tests Lune) + verificado visualmente en Studio.

---

### [x] Bloque B — Modo Construcción (`8 × 8`) + Caminos + Semillas de Árbol
- [x] **Sistema de colocación en grilla `8 × 8` (`BuildService` + `BuildMath` + `FarmController` + `UIController`):**
  - Conectado el menú **Construir** (`Edificios`, `Cercas`, `Caminos`, `Maquinaria`, `Decoración exterior`) con preview fantasma verde/rojo + indicador frontal de orientación, y botones visibles directamente en la barra activa: **`Rotar (R)`**, **`Mover`** (sin coste extra), **`Quitar`** (reembolso `100%`), **`Catálogo`** y **`X`**.
  - Limpieza automática del césped 3D bajo cada estructura mediante `TerrainPaint.ClearGrassForStructure` y restauración limpia al demoler/mover.
- [x] **Caminos colocables:**
  - Al colocar `CaminoTierra` o `CaminoPiedra` se pinta `Enum.Material.Ground` debajo (bloqueando el labrado encima) y otorga bono de velocidad (`+15% WalkSpeed`) al caminar sobre ellos.
- [x] **Árboles y bosques propios:**
  - Retiro definitivo de tocones de árboles talables con la **Pala (`Shovel`)** (`+2 Madera` y libera la celda para siempre).
  - Talar árboles entrega `+1 Semilla de Pino` (`TimberTree`) plantable desde el carrusel de Semillas en cualquier casilla libre de pasto (`1×1`), madurando a un árbol talable real.
- [x] **Validación:** `./scripts/check.sh` 4/4 en verde (`36/36` tests Lune) + aprobado en Studio; animación de armado y materiales volando desde el jugador anotados para el agente de Arte en [`docs/ASSETS_CATALOG.md`](ASSETS_CATALOG.md) y [`docs/MECHANICS.md`](MECHANICS.md).

---

### [x] Bloque C — Pueblo Central (Greybox) + Camino + Tiendas V1 y Logística de Cosechas
- [x] **Pueblo Central (Greybox en Studio, fiel a `docs/references/pueblo.jpeg`):**
  - Terreno aislado (`X = -1120..-480, Z = 80..720`), avenida Oeste ampliada (`68 studs` para futuros camiones), `PlazaCentral_1` con `FuentePlaza_1`, 3 tiendas V1 activas (**Mercado de Claudia**, **Vivero de Alfred**, **Ferretería de Juan** con NPC placeholders), comercios futuros (`Panaderia_1` con `NPC_ChenBao_1`, `Cafeteria_1`, `Restaurante_1`, `Herreria_1`, `Carpinteria_1`, `TiendaAnimales_1`, `Sastreria_1`), áreas sociales (`Teatro_1`, `Alcaldia_1`, `Iglesia_1`, `CasaPueblo_1..10`), 3 puentes sobre el río vacío y puntos de exploración (`RocaPascua_1`, `CuevaPueblo_1`, montaña mirador, lago y colina de flores), todo registrado en [`docs/ASSETS_CATALOG.md`](ASSETS_CATALOG.md).
- [x] **Camino a pie granja ↔ pueblo (`Workspace.CaminoPueblo`):**
  - Sustituye al TP desde el 25 de diciembre de 2026. La canasta se lleva en mano todo el trayecto.
- [x] **Economía V1 (`EconomyService` + `ShopConfig` + Modal de Tiendas en `UIController`):**
  - **Vivero:** compra de semillas (`×1` y `×5`) para todos los cultivos y pinos de `CropConfig`.
  - **Ferretería:** compra de Madera ×10, Piedra ×10 y mejoras de transporte (`Caja de Cosecha Cap. 24` y `Carrito Manual Cap. 96`).
  - **Mercado:** venta individual o en lote (`Vender toda la carga`) de cosechas y frutos transportados en mano.
- [x] **Logística de cosechas V1 (`ZonaCarga_1` + `MesaCarga_1` + `TransportConfig` + `LogisticsMath`):**
  - Nueva zona fija **`ZonaCarga_1`** (`76×82` en `X=0..76, Z=351..433`) con **`MesaCarga_1`** y canastas (`CanastaMesa_1..3`). Al hacer clic en la canasta se abre un **menú lateral derecho** con filtros por **Tienda (`Todas`, `Mercado`, `Restaur.`)** y **orden por Precio (`Precio ↓ / ↑`)**.
  - Al depositar un producto, **sale visualmente en arco desde el jugador hacia la canasta sobre la mesa** y se acumula adentro (`Canasta 12 → Caja 24 → Carrito Manual 96`).
  - Al pulsar **`Llevar en mano`**, el personaje sostiene **`CanastaMano_1`**, el dock pasa a **1 único slot bloqueando herramientas/siembra/construcción**, conserva la canasta al caminar al Pueblo y se libera al vender en el Mercado o soltarla en la Mesa.
- [x] **Validación:** `./scripts/check.sh` 4/4 en verde (`40/40` tests Lune) + aprobado en Studio.

---

### [x] Bloque D — Persistencia Real (`DataStoreService`)
- [x] **Esquema y lógica pura (`SaveSchema.luau` + `SaveSchema.spec.luau`):**
  - Migración segura por versión (`SchemaVersion = 1`), sanitización de números/mapas, validación de session lock (`CanAcquireLock`) y conversión de timestamps Unix para crecimiento offline (`UnixToClockTime`, `FutureUnixToClockTime`).
- [x] **Guardado y carga en `DataService`:**
  - `DataStoreService` (`MyLittleFarm_Profile_v1`, clave `MLF_Player_<UserId>`) con **session locking vía `UpdateAsync`** (3 reintentos + TTL 180s), **autosave cada 60s**, guardado al salir (`PlayerRemoving`), cierre seguro (`game:BindToClose`) y degradación limpia en Studio si *Enable Studio Access to API Services* no está activado.
- [x] **Hidratación completa del mundo (`PlotService`, `ResourceService`, `BuildService`, `CropService`, `EconomyService`):**
  - Restaura al reconectar: monedas, madera, piedra, nivel/día, niveles de herramientas, inventario, semillas, transporte y carga (mesa o mano), escombros limpiados, tocones retirados, puentes/rampas reparados, estructuras y caminos colocados (con `TerrainPaint`), y casillas labradas + cultivos con **progreso real offline**.
- [x] **Validación:** `./scripts/check.sh` 4/4 en verde (`44/44` tests Lune) + probado en vivo en Studio (labrado, obstáculos y perfil guardan y recargan). *(Nota: pruebas de estrés multijugador quedan anotadas en `pending_task.md` para antes del lanzamiento).*

---

## Bloques Posteriores (Post-Núcleo V1)

- [x] **Bloque E — Editor de Casa (`ZonaCasa_1`):** *(rediseñado por cuartos enteros; sistema aprobado por el autor)*
  - Se retiró la pieza estática `CasaGranja_1` de Capa 2 y la cabaña inicial (`32 × 24`, con cama, mesa, cocina, tablero y lámpara) se genera como piezas 100% modulares editables de `HouseService` (`HouseCatalogConfig.CabinTemplate` + `Core/HouseCabin`). Vuelve a aparecer si el jugador se aleja sin dejar ningún cuarto.
  - Grilla fina `4 × 4 studs` acotada a `ZonaCasa_1` con **soporte de hasta 4 plantas** (`MaxFloorLevel = 4`, altura `12 studs`/planta), selector **`▼ Piso 1/4 ▲`** (y `PageUp`/`PageDown`), plano virtual por planta para construir pisos altos, corte automático de plantas superiores + toggle `Techo: OFF / ON`, 5 capas compatibles (`Floor`, `Rug`, `Wall`, `Object`, `Roof`), 17 artículos (incluyendo `TechoTeja` y **`EscaleraInterior`** transitable con rampa suave, además de estaciones `HouseStation` listas para el agente de NPCs: `Kitchen`, `TaskBoard`, `Bed`, `DiningTable`), controles `Rotar (R)` / `Mover` (incluso entre plantas) / `Quitar (100%)` y persistencia real en `DataStoreService` (`profile.HouseItems` con `Level`, `profile.HouseInitialized`).
  - `./scripts/check.sh` 4/4 en verde (`49/49` tests Lune).
  - **Renovación de construcción (granja y casa):** lista maestra de medidas ([MEASURES.md](MEASURES.md)), 36 piezas de granja y 34 de casa, paredes y cercas en el borde, catálogo y barra comunes, flujo táctil con **Colocar** y conversión de partidas anteriores. Sustituye al selector de 5 pestañas y al toggle `Techo: OFF / ON`. Probado en Play por el agente; pendiente la confirmación del autor. `73/73` tests.
  - **Rediseño por cuartos enteros:** 6 cuartos y 6 terrazas sustituyen a las piezas sueltas de piso, pared, techo y baranda. Paredes con estilo por tramo, tejado automático, selector de planta general, cámara de edición y botón Casa limitado a su zona. Reemplaza a la casa modular descrita arriba. Diseño en [2026-12-24-casa-cuartos-design.md](superpowers/specs/2026-12-24-casa-cuartos-design.md). `100/100` tests.
- [~] **Bloque F — Compañeros NPC + 5 Encargos por Ciclo:** Rutinas iniciales de los 2 compañeros residentes, asignación de 2 tareas delegables y 3 para el jugador. *(Hecha la base de los 19 NPC activos: rutinas, diálogos, acompañar y encargo de riego. Falta el ciclo de 5 encargos.)*
- [~] **Bloque G — Árbol Mágico de Mejoras (P1):** *(implementado en `BosqueHongos_1`, pendiente prueba en Play para cerrar `[x]`)*
  - `MagicTreeConfig.luau` + `MagicTreeMath.luau` (+ tests Lune) + `MagicTreeService.luau` + persistencia `profile.MagicUpgrades` en `SaveSchema`/`DataService`.
  - 2 ramas activas P1 (`Cultivos`: Crecimiento Acelerado `+10/20/30%`, Cosecha Abundante `15/30/50% +1`, Frutos Generosos `+15/30/45%`; `Restauración`: Golpe Vigoroso `+1/2/3`, Aprovechamiento Natural `+1/2/3` materiales, Bosque Vivo `+15/30/45%`) + 2 ramas en vista previa bloqueada (`Animales V2`, `Exploración P3`).
  - Bonos aplicados en vivo en `CropService` (incluso offline), `ResourceService` y `PlotService`, hitos automáticos de `MagicEssence` cada 10 escombros / 12 cosechas, modal `MagicTreeModal` en `UIController` (abierto por clic directo o `ProximityPrompt` en `ArbolMagico_1`) e iluminación progresiva de `MagicNode_*` + `PointLight` en `ArbolMagico_1`.
  - `./scripts/check.sh` 4/4 en verde (`104/104` tests Lune).
- [ ] **Bloque H — Pruebas de Estrés de Persistencia + Preparación Social (Sub-Place Feria Agrícola opcional):** Modelo oficial V1 fijado en **1 jugador por servidor (`MaxPlayers = 1`: granja + pueblo personal)**; validar estrés de `DataStoreService` y dejar listo el acceso futuro vía `TeleportService` al Sub-Place compartido de Feria Agrícola.
- [ ] **Bloque I — Fase de Arte 3D, Agua Custom, Iconos UI y Audio/SFX.**
  - [x] Primera pasada de entorno con las 15 mallas de Blender, limpieza de parcela, bosques, niebla y jardines. [Lote de Blender y capturas](ASSETS_CATALOG.md).
  - [x] Lote Aldea: pueblo, casa, construcciones, cultivos, puentes, mina, tren y muelles.
  - [x] Agua custom, primera versión: ríos, lagos, mar y cascadas.
  - [x] Árbol Mágico y su claro según la referencia del autor.
  - [ ] Animación del agua, iconos de UI y audio.
- [ ] **Bloque J — Capa Final Narrativa (Intro Estilo Cómic `IntroComicController`, Misiones, Diálogos y Animaciones de Historia):** *(en marcha desde el 25 de diciembre de 2026: el autor aprobó empezar las misiones ya).* Hecho: sistema de misiones, calendario por días y las Tandas 1, 2 y 3 completas (50 misiones). Falta que el autor las juegue. Siguen las mejoras de herramientas y la cocina; las 7 misiones de mina y costa esperan a esas zonas.

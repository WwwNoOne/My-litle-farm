# Tareas y Decisiones Pendientes (`pending_task.md`)

> **Seguimiento activo por bloques V1:** véase [`docs/ROADMAP_V1.md`](docs/ROADMAP_V1.md) (Bloques A → D del núcleo jugable y bloques posteriores).

---

## Para retomar en la próxima sesión · anotado el 25 de diciembre de 2026
- [x] **Sistema de misiones y Mia 1** (*La revancha de la inspectora*), con objetos en graybox. Falta que el autor la juegue y revise el tono.
- [x] **[Línea de tiempo de las misiones](docs/NPC_TIMELINE.md)** aprobada y calendario por días programado. El autor lo jugará para ajustar el ritmo.
- [x] **Luna 1** (*La luz que faltaba*), con objetos en graybox. Falta que el autor la juegue y revise el tono y el ritmo.
- [ ] **Revisión del autor, al final:** jugará las misiones cuando estén todas, para ver los errores que salen al juntarlas (decisión del 25 de diciembre de 2026). Entonces se ajustan ritmo y tono. No parar a pedirle revisión entre misiones.
- [x] **Tanda 1 completa:** Mia 1-3, Lucas 1-4, Luna 1-3 y Flora 1-4 (14 misiones), recorridas en Studio por un jugador automático.
- [x] **Casa siempre en pie y gemas aparte** (`v0.1.4-gemas`): cabaña plantilla automática y casa pagada con gemas. Probado en Studio.
- [ ] **Revisar los números de las gemas** al jugar: 10 al empezar, 3 por la primera venta de cada día y 10 o 15 por misión. Los precios son los antiguos divididos entre 10. Son propuesta de Claude.
- [x] **Tanda 2 completa** (`v0.1.5-pueblo`): Claudia, Alfred, trío, Juan, Sofía y Madeline, 1 a 3 (18 misiones), recorridas en Studio por un jugador automático.
- [x] **Tanda 3 completa** (`v0.1.6-aniversario`): Nicolás, Lucien, Amelia, Sara, Víctor, y Mei Wei y Chen Bao, 1 a 3 (18 misiones, con el Gran Aniversario), recorridas en Studio por un jugador automático. Son 50 de 57; las 7 de Gabriel, Santiago y Manolín esperan a la mina y la costa.
- [ ] **Siguiente:** que el autor juegue las 50 misiones (las de esta versión ya están todas). Después, las mejoras de herramientas y la cocina.
- [ ] **Medir el Gran Aniversario en un teléfono:** la escena final reúne a 19 habitantes, unos 20 mil triángulos cada uno. Si va lento, aligerar a los de la fila de atrás.
- [ ] **Premios del guion que piden sistemas sin hacer** (Tanda 2): recetas y bebidas con bono, descuentos en Vivero y Ferretería, bono al cultivo del cartel, bono de ventas, semilla de flor exclusiva, regalar flores a Sofía y notas de Madeline en el camino. De momento se dan monedas, gemas, semillas, materiales y recuerdos. Decidir cuáles se hacen junto a la cocina.
- [ ] **Premios del guion que piden sistemas sin hacer** (Tanda 3): bonos temporales, recetas, descuentos, ropa para el avatar, caja de música que suene, mejora gratis de una herramienta y cariño de los animales. De momento se dan monedas, gemas, semillas, materiales y recuerdos. El pollito y la «mejor cría» que promete Víctor esperan al sistema de animales.
- [ ] **Datos inventados en los diálogos de la Tanda 3**, para que el autor los confirme: Amelia llegó al pueblo porque perdió un tren, un caballo del abuelo de Mia se llamaba Trueno, la esposa de Alfred probó la primera sopa de los hermanos, y Luna durmió once horas tras tres noches en vela.
- [ ] **Carteles del pueblo:** la Panadería, el Restaurante, la Cafetería y la Herrería aún dicen «Próximamente», aunque sus vecinos ya tienen misiones. Decidir si se cambia el texto.
- [ ] **Datos inventados en los diálogos de la Tanda 2**, para que el autor los confirme: el abuelo de Mia le vendió a Juan su primer nivel, la esposa de Alfred lo conoció en la cuesta del mirador, y Curly llegó al pueblo de fuera.
- [ ] **Captura nocturna de insectos con Luna** como actividad repetible tras Luna 2: sin hacer, solo está la de la misión.
- [ ] **Rampas a la Colina de flores y la Montaña Mirador:** son cajas provisionales. Decidir su aspecto final.
- [ ] Probar Luna 1 en un teléfono, con la casa remodelada, y guardando a media misión con la partida real.
- [x] **El claro del Árbol Mágico duerme en partidas nuevas** hasta Mia 3 (día 19), y quien ya compró mejoras lo encuentra despierto. Es propuesta de Claude: el autor puede cambiarla.
- [ ] **Animaciones de reposo:** Estilosa, Burbujeante y Natural ya están puestas, pero el reparto entre las chicas es una propuesta. Confirmarlo con el autor. Falta ver quietas a Sofía, Madeline y Luna.
- [ ] **Camino granja ↔ pueblo:** hecho directo y corto, como pidió el autor. Decidir más adelante si lleva paisaje o cosas que encontrar. Falta medirlo en móvil.

---

## Tareas Pendientes — V1 (MVP)

### Arte del entorno · 24 de diciembre de 2026
- [x] Primera pasada de vegetación, limpieza, límites, niebla y jardines con [modelos nativos](docs/ASSETS_CATALOG.md) en Edit.
- [x] Subir `assets/exports/Valle.glb` con `./scripts/upload-asset.py`: `rbxassetid://78668420562387`.
- [x] Integrar el modelo y comprobar la paleta compartida en la granja, los jardines y el bosque. Validar en simulación de Galaxy A06.
- [ ] Medir la versión de Blender en un teléfono físico. Investigar por separado el aviso de tipo de contenido de `203785492`, ajeno a los IDs del lote.
- [x] Rescatar e integrar el lote `Aldea.glb` de Codex (100 mallas) y colocar el agua del valle y el pueblo.
- [x] Cordillera norte más alta, caminos y decoración del pueblo, y arboleda de la granja.
- [x] Subir `Arboles.glb`, colocar cerezos, abedules y sauces, y cambiar las mallas pesadas por versiones ligeras.
- [ ] Seguir reduciendo triángulos: lago 301 mil, playa 338 mil y avenida del pueblo entre 415 y 463 mil en PC. Candidatos: comerciantes (unos 20 mil cada uno), fachadas (2894) y arbustos (628). Falta medir en un móvil real.
- [ ] Animar la corriente del agua y añadir espuma de orilla. Decidir qué ocurre si el jugador cae al río (los cauces tienen 12 studs de fondo y el agua no tiene colisión).
- [x] Árbol Mágico y su claro según `docs/references/arbol_magico.jpeg`: lote `Magico.glb`, estanque, sendero, hongos, ambiente y Flora.
- [ ] Comprar una mejora en Play y ver encenderse los frutos de su rama (no se probó para no gastar la partida del autor).
- [x] Sentar a Flora en su roca y darle conversación con el sistema de NPC.

### Habitantes (NPC) · 24 de diciembre de 2026
- [x] Base del sistema: fijos, con rutina y compañeros; diálogos fijos, hora del valle y guardado ([detalle](docs/NPCS.md#7-sistema-de-npc-en-el-juego)).
- [x] Preparar la [propuesta narrativa de los 22 habitantes](docs/NPC_STORIES.md) con presentaciones, anécdotas, misiones, rutinas y encuentros entre vecinos a petición del autor.
- [x] Replantear el guion de los 22 habitantes con pistas visibles, acciones del jugador y diálogos cortos. Incorporar la historia de Luna y las luciérnagas e investigar Genshin Impact.
- [x] Revisar y aprobar con el autor el guion definitivo de los 22 habitantes en [docs/NPC_STORIES.md](docs/NPC_STORIES.md) (18 fichas, **57 misiones** de 3–4 por personaje/grupo, diálogos interactivos, recompensas, uso de zonas de exploración, trasfondo actualizado de los abuelos de Mia/Flora en [docs/GDD.md](docs/GDD.md) y [docs/NPCS.md](docs/NPCS.md), Flora disfrazada con `NPC_Flora_B` y el **Gran Aniversario del Pueblo**).
- [x] Sistema de misiones, diálogos con respuestas y recompensas (`Bloque J`).
- [x] Escribir las misiones de la Tanda 1 (Luna, Mia, Lucas y Flora). Hechas: todas, 14.
- [x] Ventana, ruta a la orilla por `Escalera_6` y reintento tras el amanecer comprobados en Studio.
- [ ] Regalos y actuaciones del pueblo.
- [ ] Pasado de Sofía: reservado al autor.
- [ ] Encargos 5/2/3 completos. Hoy Mia y Lucas solo saben regar y acompañar.
- [x] Día y noche visibles según la hora del valle, con faroles que se encienden al anochecer.
- [x] Animación de reposo de las chicas: Estilosa, Burbujeante y Natural, repartidas por personalidad.
- [ ] Probar diálogos y compañeros en un móvil real.

### 0. Arranque Inicial en Studio
- [x] Confirmar que el plugin de **Rojo** está instalado en Roblox Studio y conectar `rojo serve` (`./scripts/start-dev.sh`) para ver el build stamp en Output.
- [x] Guardar el Place base del proyecto (en la nube o local) para trabajar el prototipo de 1 parcela + pueblo. *(Guardado en Roblox Cloud: `Mi pequeña granja`, `placeId: 100504777900720`.)*

### 1. Mapa y Greybox (1 Parcela + Pueblo)
- [x] **Capa 1 (Valle de la Estrella — Cúbico 20 studs):** Terreno greybox `1472 × 880 studs` con paredes lisas cúbicas/ortogonales y altura fija de `20 studs` por nivel (`0 / 20 / 40 / 60 / 80`), curvas solo en playa y ríos/lagos, rampas transitables y cauces de agua vacíos (para agua custom en fase de Arte). **Aprobado como mapa base.**
- [x] **Capa 2:** Estructuras fijas placeholder (`NombreGeneral_id`) en Studio ordenadas y validadas (`CercaGranja_1` en `ZonaCasa_1`, `ZonaCarga_1`/`MesaCarga_1`, 6 puentes nivelados/piloteados, 6 escaleras/rampas, mina, ferrocarril completo con viaducto y túnel en roca, cabaña/muelle de playa, letrero al pueblo; casa inicial migrada a modular y granero/molino/silo/gallinero pasados a Modo Construcción).
- [x] **Capa 3:** Vegetación placeholder, `50` árboles talables dispersos, `15` manzanos silvestres y recursos renovables con selección automática de Hacha/Pico desde Mano y `10–15` golpes por tamaño/tipo.
- [x] **Capa 4:** 60 obstáculos de limpieza permanente colocados en Studio (`Workspace.Parcela_Capa4_Escombros`) y catalogados en `docs/ASSETS_CATALOG.md`.
- [x] Diseñar el layout greybox del **Pueblo Central** (fiel a `docs/references/pueblo.jpeg`: entrada amplia para camión, plaza central + 3 tiendas activas: Mercado, Vivero, Ferretería + locales "Próximamente" incluyendo `Panaderia_1` con `NPC_ChenBao_1` + áreas sociales, 10 casas decorativas y puntos de exploración).
- [x] Conectar la parcela al pueblo con un **camino a pie** (`Workspace.CaminoPueblo`), que sustituye al TP desde el 25 de diciembre de 2026.

### 2. Gameplay Core (Servidor + Cliente)
Consultar el [backlog de mecánicas priorizado](docs/MECHANICS.md), organizado por programación, arte, animaciones y sonidos.

- [x] **Sistema de cultivos reutilizable por categorías (Grilla `8 × 8`):** Implementado `CropConfig` (`TilledCrop` anual/perenne, `BushCrop`, `TreeCrop`, `TimberTree`), `GridConfig`, `GridMath`, `CropMath`, `CropService`, `FarmController` (preview fantasma verde/rojo), `UIController` (barra de semillas) y kit de herramientas iniciales (`Azada`, `Regadera`, `Pala`, `Hacha`, `Pico`, `Rastrillo`).
- [x] Implementar reparación/desbloqueo de **puentes (`Puente_1..6`) y rampas (`Escalera_1..6`)** con materiales en inventario (madera, piedra, monedas) para abrir nuevas zonas del valle.
- [x] Implementar limpieza de escombros en `PlotService` + `InteractionController` (recompensa inmediata de monedas/madera/piedra/fibra, grupo automático `Mano ↔ Hacha ↔ Pico ↔ Rastrillo` y dureza `10–15` golpes).
- [x] Ajustar las reglas de interacción de limpieza, tala y minería para selección automática dentro del grupo (`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`), manteniendo selección manual en Azada, Regadera y Pala, y protegiendo árboles frutales productivos.
- [x] Implementar compra/venta en `EconomyService` (Mercado, Vivero y Ferretería).
- [x] Implementar la logística de cosechas V1 (Zona de Carga fija `MesaCarga_1`, menú derecho con filtros por tienda/precio, vuelo de productos a la canasta, 1 slot bloqueado al llevar en mano, conservación durante el camino y venta en el Mercado).
- [x] **Renovación de construcción (granja y casa):** lista maestra de medidas en [`docs/MEASURES.md`](docs/MEASURES.md), catálogo y barra comunes, flujo táctil y conversión de partidas.
- [x] **Casa por cuartos enteros:** cuartos y terrazas, tejado automático, selector de planta, cámara de edición y botón Casa solo en su zona.
- [x] Sistema de construcción (granja y casa por cuartos) aprobado por el autor. Medidas de los cuartos ajustables si lo pide.
- [ ] Probar en un teléfono real, sobre todo los gestos de dos dedos de la cámara de la casa.
- [ ] Vehículos: conducción y carga (hoy se colocan estacionados).
- [ ] Diseñar las rutinas y primeras interacciones de los dos NPC compañeros. Prototipar cinco encargos disponibles por ciclo y la asignación de uno a cada NPC, manteniendo tres opciones de trabajo para el jugador.
- [x] Implementar persistencia real con `DataStoreService` en `DataService` (session locking + autosave + guardado al salir + `BindToClose` + hidratación completa con crecimiento offline).
- [ ] Ejecutar **pruebas de estrés de persistencia** (muchos cultivos/construcciones/casa de 4 plantas simultáneos y reconexiones rápidas) antes de publicar V1.

### 3. UI e Intro Estilo Cómic
- [x] **Definir los accesos y funciones de la UI contextual:** HUD/mano libre, herramientas, bolsa de semillas, construcción (incluye una categoría de decoración exterior), editor de casa dentro de `ZonaCasa_1` e inventario. Documentado en [`docs/UI_DESIGN.md`](docs/UI_DESIGN.md).
- [ ] Preparar y aprobar las seis previsualizaciones gráficas de la UI contextual. Mantener un escenario despejado y recoger los selectores al elegir herramienta, semilla u objeto; conservar un indicador compacto de la selección y controles de cambio/colocación cuando corresponda.
- [x] Implementar la nueva UI contextual en `UIController` (lógica completa con slots fijos, carrusel de semillas, 6 herramientas fijas, construcción, editor de casa e inventario libro de 15 slots por página; lista para sustituir iconos por arte final).
- [ ] Diseñar y producir viñetas 2D (estilo *Zenless Zone Zero*) en `assets/comic/` para la Historia v2 *(reservado para la capa final de historia/animaciones/misiones una vez que todas las mecánicas estén completas)*.
- [ ] Implementar `IntroComicController` (10–15s ágiles + botón **Saltar**) y capa de historia/misiones *(fase final post-mecánicas)*.

### 4. Pulido V1 y Expansión Social Futura
- [x] **Modelo de servidor definido:** Place principal fijado en **1 jugador por servidor (`MaxPlayers = 1`: granja + pueblo personal)**; la **Feria Agrícola compartida (`20+` jugadores)** irá en un **Sub-Place independiente** vía `TeleportService`.
- [x] **5 zonas de exploración del pueblo (greybox):** río/lago norte, montaña con vista NW, roca Isla de Pascua (`RocaPascua_1`), colina de flores NE y cueva (`CuevaPueblo_1`) colocados en `Pueblo_Central` (pendiente detallar arte y eventos).
- [ ] Crear miniatura personalizada del juego antes de publicar.

---

## Decisiones Pendientes

- [x] **Nombres de los compañeros de granja:** Mia y Lucas, y del equipo del Mercado: Moe, Larry y Curly.
- [ ] **Dos compañeros de granja:** Definir las personalidades ampliadas de Mia y Lucas, la historia y momento de incorporación de Lucas y el comportamiento de ambos NPC residentes en la casa. Diseñar el catálogo inicial de encargos, cantidades y presentación del flujo de cinco tareas disponibles, dos delegables y tres para el jugador.
- [ ] **Actividades de la casa:** Diseñar cocina, recetas, conversación, convivencia y organización de tareas. Definir el catálogo y los beneficios de las comidas compartidas.
- [ ] **Estructuras funcionales:** Concretar las funciones del granero/almacén, silo, molino y estructuras existentes, y el orden de desbloqueo de establo, garaje y futuras ampliaciones. Mantener las compras y mejoras de herramientas y los suministros de construcción en los comercios del pueblo. Véase [`docs/GDD.md`](docs/GDD.md#25-la-casa-y-estructuras-funcionales-de-la-granja).
- [ ] **Vehículos de recolección:** Diseñar qué implementos y tareas pueden ejecutar los vehículos cuando el jugador los conduce manualmente. Mantener la ayuda de los dos NPC como asistencia limitada de labores.
- [ ] **Pesca y minería:** Definir especies, minerales, disponibilidad, herramientas, interacciones y productos. Utilizar los muelles y la mina/cantera existentes en el Valle de la Estrella.
- [ ] **Minijuego de planeador:** Diseñar un recorrido original de aros desde la montaña, sus controles y las recompensas de monedas. Validar la dificultad y la economía.
- [x] **Elenco inicial de comerciantes y visitantes:** Registrar a Claudia, Alfred, Juan, Sara, Mei Wei, Chen Bao, Víctor, Gabriel, Santiago y Manolín en [NPCS.md](docs/NPCS.md).
- [x] **Elenco principal:** Confirmados los 21 personajes iniciales de [NPCS.md](docs/NPCS.md), incluida la cafetería con Luna y Amelia. Se fijaron las personalidades de Gabriel, Madeline, Santiago, Manolín y Víctor. Con la incorporación de Flora, el elenco suma 22 personajes.
- [ ] **Flora, druida del Bosque de Hongos:** Diseñar su aspecto, aura mágica, historia, primer encuentro y diálogos. Evaluar su papel como guía de las mejoras del árbol.
- [ ] **Diseño y diálogos de NPC:** Completar las personalidades de Moe, Larry y Curly, los diseños visuales, misiones de llegada de Gabriel y de los pescadores, catálogos y rutinas. Evaluar las funciones adicionales de Alcaldía y Carpintería según las áreas previstas en el GDD.
- [ ] **Bases visuales R15 para los 22 NPC:** producir las variantes de rostro, cabello y los dos atuendos por personaje descritos en [NPC_VISUAL_DESIGN.md](docs/NPC_VISUAL_DESIGN.md).
  - [x] Cuerpos vigentes en `Workspace`: `chica_v1`, `chica_v2`, `chico_v1`, `chico_v2` y `Chico_v3`, R15, con animaciones propias y compatibles con ropa en capas. Reemplazan a las dos bases iniciales. `Chico_v3` es el más bajo y delgado (6.05 studs). Aprobada para Víctor, Juan y Chen Bao: variante robusta de `chico_v2` ampliando ancho y fondo a 1.2.
  - [x] Piloto de Mia, Lucas y Luna (atuendos A y B) aprobado por el autor, junto con el reparto de cuerpos.
  - [x] Grupo 1, Gabriel, Santiago y Manolín (atuendos A y B): aprobado por el autor. Avance total: 6 de 22 personajes, 12 de 44 atuendos.
  - [x] Grupo 2, Claudia, Moe, Larry y Curly (atuendos A y B): aprobado por el autor, con uniforme de camisa verde, vaqueros y gorra. Avance total: 10 de 22 personajes, 20 de 44 atuendos.
  - [x] Grupo 3, Alfred, Juan, Sara, Mei Wei, Chen Bao, Víctor y Lucien (atuendos A y B): aprobado por el autor, sin delantales. Avance total: 17 de 22 personajes, 34 de 44 atuendos.
  - [x] Grupo 4, Amelia, Sofía, Madeline, Nicolás y Flora (atuendos A y B), y nuevo atuendo B de Luna: aprobados. Avance total: 22 de 22 personajes, 44 de 44 atuendos.
  - [x] Revisión del autor. Correcciones aplicadas: cuerpo alto en Mia, Sara y Sofía, y rostros nuevos de Claudia y Amelia.
  - [x] Comprobar los 44 modelos en Play: cargan, caminan y conservan sus accesorios.
  - [ ] **Siguiente:** decidir dónde se guardarán y reemplazar los NPC provisionales del pueblo. Retirar después las tarimas de muestra.
- [ ] **Sofía, Madeline y Luna:** Diseñar la vivienda y las interacciones de Sofía con las flores, desarrollar la dinámica familiar con Madeline y concretar el descubrimiento nocturno, horarios y actividades de Luna. Desarrollar el trasfondo de Sofía cuando el autor lo indique. Véase [NPCS.md](docs/NPCS.md#4-habitantes-y-visitantes-con-actividades-propias).
- [ ] **Lucien y Nicolás:** Diseñar la sastrería y el pequeño teatro del pueblo. Definir los atuendos, el catálogo y las interacciones de Lucien y las actuaciones, horarios y visitas de Nicolás a la sastrería. Véase [NPCS.md](docs/NPCS.md).
- [ ] **Cafetería:** Diseñar el local, horarios e interacciones cotidianas de Luna y Amelia. Desarrollar la personalidad tranquila de Amelia y su afición por la miel. Véase [NPCS.md](docs/NPCS.md).
- [ ] **Catálogo exacto V1 de la Ferretería:** Definir qué materiales/mejoras iniciales venderá la Ferretería (ej. vallas, reparaciones de puente/casa, desbloqueo de zona alta).
- [ ] **Economía y tiempos exactos:** Ajustar en `src/shared/Config/CropConfig.luau`, `BuildConfig.luau`, `RepairConfig.luau` y `GameConfig.luau` los precios, materiales requeridos de construcción/reparación y duraciones de los cultivos rápidos vs. cultivos de varios días.
- [ ] **Calendario y clima:** Reloj día/noche sincronizado por UTC entre los servidores personales de granja y pueblo. Priorizar eventos climáticos y cultivo libre durante todo el año. Definir duración del día, alcance de los eventos climáticos y posible calendario individual de cada granja.
- [x] **Progresión de transporte de cosechas:** Canasta → caja → carrito manual → carreta de caballo → pickup → camión. Primeras tres etapas para V1.
- [x] **Alimentación de animales V2:** Guardar comida en el inventario y colocar comederos compatibles desde construcción. La interacción directa selecciona y deposita automáticamente el alimento correspondiente. Implementación pendiente con los animales.
- [ ] **Balance del transporte:** Ajustar capacidad, costes, desbloqueos, velocidades y tiempos de carga/descarga de cada transporte. Confirmar las capacidades iniciales del [GDD](docs/GDD.md#transporte-y-progresión-logística-de-las-cosechas) mediante pruebas de juego.
- [x] **Ubicación del `.rbxl` / Place en Roblox Cloud:** Definido en Roblox Cloud (`Mi pequeña granja`, `placeId: 100504777900720`, `universeId: 10793413476`).
- [ ] **Árbol mágico de mejoras:** Definir el acceso al claro, el recurso para adquirir mejoras, los requisitos y los niveles de bonificación iniciales. Validar las mejoras de cultivo y restauración después del bucle básico V1 (P1) y la rama animal durante V2 (P2). Véase [Mecánicas](docs/MECHANICS.md#árbol-mágico-de-mejoras--bosque-de-hongos).
- [x] **Distribución de recursos renovables y modelo de construcción:** Confirmado **Modelo Híbrido Escalonado sobre Grilla `8 × 8`** — puentes/rampas fijos desbloqueables con materiales; `ZonaCasa_1` fija con construcción custom (paredes/muebles/decoración); resto del mapa con colocación libre de estructuras prefabricadas (sin requisito obligatorio de caminos; caminos opcionales con bono de velocidad), cultivos (`1×1`) y árboles talables con **tocón regenerable / retiro permanente de tocón + semillas de árbol**. Véase [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) y [`docs/MECHANICS.md`](docs/MECHANICS.md).
- [ ] **Balance de recursos renovables:** Definir cantidad y ubicación de manchas, especies recolectables, tiempos de regeneración, rendimientos y precio de la madera comprada.

### Experiencia individual y zona social — decisión confirmada

- **Experiencia V1 oficial (`MaxPlayers = 1`):** Granja (`Valle de la Estrella`) y pueblo (`Pueblo_Central`) personales en un servidor de **1 jugador**. El progreso, los 22 NPC, las conversaciones, la casa de hasta 4 plantas y los acontecimientos pertenecen a esa partida con rendimiento óptimo en PC y móvil.
- **Componente social futuro (Sub-Place):** Feria agrícola compartida (`20+` jugadores) en un Sub-Place independiente dentro de la misma experiencia vía `TeleportService` para exhibir logros, concursar y convivir. Las visitas por invitación a granjas personales quedan como ampliación opcional.
- **Visibilidad en espacios compartidos:** En el futuro Sub-Place social, ofrecer la opción «Ocultar otros jugadores» en ajustes para reducir distracciones. Las relaciones, diálogos, transacciones y misiones de los NPC se guardan siempre por jugador.

#### Feria agrícola compartida — propuesta

- **Concepto:** recinto de feria rural al que los jugadores pueden viajar voluntariamente desde su mundo personal para exhibir logros de la granja, conocer a otros jugadores y disfrutar de actividades de feria.
- **Exposiciones agrícolas y ganaderas por categoría:** calabaza más grande, cerdo más grande, huevo de oro más valioso y otros logros como cosechas de calidad, flores, peces o productos animales especiales. Organizar las muestras en pabellones o corrales de exposición con el nombre del jugador y los datos del ejemplar.
- **Concursos amistosos:** probar categorías rotativas y tiempos de inscripción amplios, con reconocimientos al récord personal o a los ejemplares destacados. Evaluar medallas, cintas, trofeos y decoración para la granja como recompensas. Preservar un ritmo relajado y la posibilidad de participar simplemente como visitante.
- **Actividades de feria propuestas:** noria, juegos de puntería, carreras de sacos, laberinto de maíz, puestos de comida y zonas para fotografías y encuentros.
- **Programación futura:** registrar medidas, calidad, valor y rareza de los ejemplares según sus sistemas de cultivo y crianza; validar las inscripciones en el servidor mediante el perfil del propietario. Evaluar exhibiciones mediante una copia visual del ejemplar registrado, mientras el original permanece en la granja. Definir la frecuencia, criterios y recompensas de los concursos, junto con el viaje de ida y vuelta al recinto social.
- **Prioridad:** ampliación posterior al bucle principal de agricultura y animales. Reservar el diseño detallado del recinto y sus atracciones para una fase específica.

### Calendario y clima del valle — propuesta revisada

- **Día y noche:** un reloj común sincronizado por UTC entre los servidores personales de granja y pueblo. Como referencia de prueba, un día completo dura 24 minutos reales, con transiciones suaves al amanecer, atardecer y noche. El reloj se calcula desde una referencia temporal UTC compartida entre servidores para mantener los horarios al entrar o cambiar de servidor.
- **Cultivo libre:** admitir todas las especies durante todo el año. Cada parcela conserva sus fechas de plantación, crecimiento, animales, desbloqueos y restauración. Se mantiene el crecimiento por tiempo transcurrido durante las ausencias.
- **Eventos climáticos:** incorporar eventos temporales, como lluvia, días soleados, viento, niebla, nevadas o noches de estrellas fugaces. Pueden aportar cambios visuales y sonoros, pequeñas ventajas temporales o recursos especiales. Se definirán sus duraciones, frecuencia y ámbito (todo el valle o una zona de parcela). El clima preserva el estado de las construcciones y cultivos.
- **Posibles estaciones individuales:** si se incorpora un calendario estacional personal más adelante, cada granja podrá tener su propio progreso y ambiente estacional, separado de la hora universal. Sus efectos serán locales a la parcela, con variantes de vegetación y decoración de terreno, y compatibles con el cultivo libre. El pueblo conservará su propio clima compartido.
- **Ambiente y NPC:** el servidor determina la hora utilizada por las rutinas de habitantes. Luna conserva su horario nocturno y Nicolás sus actuaciones según el horario compartido. Los eventos climáticos pueden activar oportunidades de exploración o interacciones concretas.
- **UI:** mostrar la hora global y el clima actual de la zona en el HUD de forma compacta. El posible calendario estacional individual y los días de progreso pertenecen a la granja del jugador.
- **Implementación orientativa:** calcular la hora común mediante una marca temporal inicial y duraciones configurables. Usar tiempo autenticado por el servidor para el gameplay y sincronizar la iluminación local con [`Workspace:GetServerTimeNow()`](https://create.roblox.com/docs/reference/engine/classes/Workspace#GetServerTimeNow) y [`Lighting.ClockTime`](https://create.roblox.com/docs/reference/engine/classes/Lighting#ClockTime). Los efectos climáticos pueden gestionarse por zona, mientras el reloj continúa compartido. El eventual calendario personal se calcula a partir de una referencia guardada en el perfil.

### Obstáculos iniciales y vegetación — propuesta para la fase actual

- Definir primero los obstáculos de restauración inicial que el jugador tendrá que retirar: maleza, hojas acumuladas, ramas, troncos caídos, piedras y escombros. Distribuirlos en zonas recuperables y accesos, dejando un recorrido inicial cómodo hasta los primeros objetivos.
- Reservar tanto las posiciones de obstáculos como las áreas útiles, y después distribuir la vegetación ambiental y los recursos talables/recolectables. Validar los espacios y colisiones de ambas capas antes de fijar su colocación final.
- Distinguir mediante nombres e identificadores de placeholder los escombros permanentes, árboles talables, árboles decorativos, árboles frutales y plantas silvestres recolectables. Registrar sus dimensiones y requisitos en el catálogo de assets al crearlos.
- Comportamiento acordado: los escombros iniciales se guardan como retirados de forma definitiva. Distribuir pequeñas manchas de bosque para árboles talables, arbustos y plantas recolectables, con regeneración en puntos naturales controlados. La vegetación decorativa permanece fija únicamente en zonas reservadas y en el perímetro. Las superficies restauradas destinadas a cultivar, construir o caminar quedan libres de reapariciones automáticas.
- Propuesta de economía: madera de la limpieza inicial y la tala renovable, con compra opcional en la Ferretería. Definir rendimientos, coste y tiempos de regeneración durante el balance del prototipo.

### Bosque de Hongos — zona mágica del mapa actual

- **Ubicación:** claro apartado al suroeste del Valle de la Estrella, ya reservado en Studio como `BosqueHongos_1`. Referencia espacial en el [mapa de Valle de la Estrella](docs/references/Gemini_Generated_Image_2629d9e4a77e7421.jpeg).
- Reservar el centro del claro para el árbol mágico de mejoras, con un sendero accesible y espacio libre suficiente para aproximarse e interactuar. Incorporar el árbol, los hongos estilizados y la ambientación durante la capa 3 de vegetación.
- Las ramas de mejoras previstas son cultivo, restauración, animales y exploración. El resultado adquirido se guarda con el progreso individual de la granja. Las bonificaciones exactas y la forma de obtener el recurso mágico permanecen pendientes de balance.
- Mantener el área mágica como un espacio propio de exploración y descanso con pequeñas luces, esporas flotantes, reacciones visuales del árbol y ambientación sonora tranquila.

### Parcela — diseño de referencia V1

**Estado:** referencia espacial inicial de 960 × 768 studs conservada como antecedente del diseño. El mapa base aprobado actualmente es Valle de la Estrella, de 1472 × 880 studs y terrazas cúbicas de 20 studs. La distribución definitiva de las zonas se ajusta al terreno actual en Studio.

![Plano de referencia inicial V1 del terreno, río y zonas de la parcela](docs/references/parcela_v1_greybox.png)

#### Orden de construcción por capas

| Capa | Trabajo | Criterio para pasar a la siguiente |
|---|---|---|
| **1. Terreno (greybox)** | Modelar únicamente el terreno, sus alturas, pendientes, terrazas, cauce y reservas de zonas. Sin estructuras, árboles, vegetación ni escombros. Marcar superficies cultivables, zonas edificables y futuros accesos con referencias de plano. | Validar escala, colisiones del terreno, recorridos, pendientes, acceso entre zonas, profundidad del río y superficies disponibles. Ajustar el terreno hasta que el jugador pueda desplazarse cómodamente. |
| **2. Estructuras** | Colocar casa, puentes, caminos, establos, gallineros, cercas y demás estructuras previstas. Usar placeholders y registrar medidas en [ASSETS_CATALOG.md](docs/ASSETS_CATALOG.md). | Comprobar ajuste al relieve, colisiones, entradas, espacio de interacción y recorridos antes de añadir vegetación. |
| **3. Vegetación** | Incorporar árboles, arbustos, césped, flores y ambientación natural. Reservar las superficies libres para que posteriormente el jugador elija los cultivos. | Comprobar espacio alrededor de troncos, senderos, estructuras y zonas de cultivo. Mantener accesibles sus entradas y puntos de interacción. |
| **4. Obstáculos y elementos interactivos** | Distribuir hojas, maleza limpiable, ramas, troncos, rocas, escombros, accesos bloqueados y otros objetos de restauración. Ajustar sus identificadores, tamaños, colisiones y puntos de interacción. | Verificar que cada obstáculo sea alcanzable y que retirarlo habilite o restaure el espacio esperado. Comprobar que las capas anteriores encajen entre sí. |

El montaje secuencial permite detectar y corregir problemas de terreno, espacio y colisiones antes de colocar la capa siguiente. Las marcas del plano de referencia representan reservas espaciales. Su construcción física llegará en la capa correspondiente.

#### Relieve y río

| Elemento | Medida o cota de referencia |
|---|---|
| Parcela completa | 960 × 768 studs |
| Zona inicial accesible | 320 × 256 studs |
| Terraza baja | Y de 0 a +8 studs |
| Terraza intermedia | Y de +16 a +24 studs |
| Terraza alta | Y de +40 a +56 studs |
| Mirador | Punto elevado que puede llegar a Y +76, sujeto al greybox |
| Río | Ancho de referencia de 32 studs, ajustable entre 24 y 40 según el tramo |
| Ribera | Franja de transición de aproximadamente 12 studs por lado |
| Cruces previstos (estructuras en capa 2) | Puentes de referencia de 44–64 × 12 studs |
| Caminos | Principales de 12–16 studs, secundarios de 6–10 studs |

- El río nace en el extremo noroeste de la zona alta y desciende en diagonal hasta el extremo sureste de la zona baja. Su trazado forma **dos curvas completas en S** y divide naturalmente las áreas de la granja.
- El perfil vertical de referencia desciende aproximadamente de la cota Y +48 a Y −4, con transiciones ajustables y posibilidad de pequeños saltos de agua. Se validarán visualmente el cauce, la profundidad y la continuidad del agua.
- Dar al terreno una silueta natural de colina y terrazas comunicadas mediante pendientes transitables. Las zonas cultivables y las reservas para edificios serán superficies suficientemente niveladas, con espacio de circulación entre ellas. Mantener una separación libre entre el cauce y los terrenos cultivables.
- Conservar una entrada al sur de la zona inicial, donde más adelante se integrará la conexión natural al pueblo. Reservar puntos de cruce del río para los puentes de la segunda capa.

#### Zonas de la parcela

| Zona | Ubicación preliminar / función |
|---|---|
| Inicial | Suroeste. Reserva de entrada, casa futura, terreno inicial y primeras acciones de restauración. |
| Cultivos | Distribuidas en las terrazas bajas, intermedias y altas, en superficies generosas y conectadas mediante caminos. |
| Reserva agrícola | Sur y centro de la parcela, destinada a futuras ampliaciones. |
| Reservas edificables | Zona inicial y zona intermedia oriental. La distribución exacta de edificios corresponde a la segunda capa. |
| Pradera | Parte alta oriental, espacio reservado para corrales y animales futuros. |
| Zona de exploración | Parte alta occidental, con espacio para caminos ocultos, bosque futuro o gruta. |
| Mirador | Punto elevado con vistas de la granja. |
| Ribera | Zona baja oriental, con espacio para futuras actividades recreativas. |

#### Superficies agrícolas genéricas

Las áreas marcadas **Cultivo** son zonas de plantación de libre elección. El jugador decide qué especie cultivar y dónde colocarla dentro de los espacios habilitados. Los nombres numerados de la tabla identifican superficies de terreno.

| Zona de cultivo | Posición aproximada X, Z (studs, origen noroeste) | Medidas (studs) |
|---|---:|---:|
| Cultivo inicial | 158, 640 | 80 × 64 |
| Cultivo 01 | 12, 300 | 112 × 96 |
| Cultivo 02 | 136, 300 | 112 × 96 |
| Cultivo 03 | 12, 412 | 112 × 96 |
| Cultivo 04 | 136, 412 | 112 × 96 |
| Cultivo 05 | 324, 460 | 112 × 96 |
| Cultivo 06 | 448, 460 | 112 × 96 |
| Cultivo A | 470, 30 | 180 × 144 |
| Cultivo B | 460, 270 | 96 × 56 |
| Cultivo C | 612, 270 | 128 × 112 |
| Reserva de cultivo | 328, 612 | 208 × 112 |

- Superficie agrícola de referencia, incluidas zonas adicionales y reserva: aproximadamente **138 560 studs²**. La huerta inicial y los seis campos principales ofrecen capacidad espacial para hasta **768 casillas estándar**, utilizando casillas de 6 × 6 studs, una separación de 2 studs y caminos perimetrales. Es una capacidad de diseño que se habilitará gradualmente y se ajustará en el greybox.
- Las especies que necesiten más espacio podrán utilizar superficies o casillas más grandes. Se validará que el terreno permita combinar diferentes tamaños de cultivos cómodamente.
- La numeración, ubicación, dimensiones y cota de cada zona pueden cambiar antes de aprobar el terreno de la capa 1.

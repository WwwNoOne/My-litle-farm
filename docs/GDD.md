# My Little Farm — Game Design Document (GDD)

> **Estado:** V1 (MVP en preparación)  
> **Plataforma:** Roblox  
> **Género:** Cozy Farming Simulator / Restauración / Social Co-play  
> **Estilo Visual:** Diorama / Cozy estilizado (Blender limpio, bordes biselados, paleta cálida)

---

## 1. Historia e Introducción (Historia v2)

### Premisa
El protagonista, que solía vivir en un apartamento desordenado y sin trabajo, un día gana la lotería por suerte. ¿El premio? **Una granja** que fue rifada tras quedar embargada por las deudas de su antiguo dueño. Emprende su viaje para recibirla y llega a un pueblo aislado de la ciudad, caracterizado por sus talleres artesanales (carpintería, costura, panadería, restaurantes, etc.).

En el pueblo lo recibe Mia, una linda chica que lo saluda y le dice que lo llevará a la granja. Tras cruzar el pueblo, llegan finalmente a la granja abandonada: el lugar se cae a pedazos.

### Guion de la Escena Inicial
- **Mia:** *"Solía ser un hermoso lugar... recuerdo venir aquí de pequeña, jugaba con los caballos y comía manzanas por la tarde. Qué buenos tiempos."*
- *(Silencio)*
- **Mia:** *"Perdona, me he puesto nostálgica. Esta era la granja de mi abuelo; cuando venía de vacaciones siempre me traía acá. Tras su fallecimiento la rifaron por unas deudas..."*
- **Protagonista:** *"Ya veo..."*
- **Mia:** *"En fin, seguramente lo más sensato para ti sea vender este lugar."*
- **Protagonista:** *"Eso parece..."*
- **Mia:** *"Bueno, no te molesto más, te dejo."* *(Se aleja; su mirada muestra nostalgia y una profunda tristeza).*
- **Protagonista:** *"¡Espera!"*
- *(La chica se gira y lo mira directo a los ojos. El protagonista ve sus ojos lagrimosos y titubea, muy nervioso y sonrojado).*
- **Protagonista:** *"¿Quieres ayudarme a arreglar la granja? Podemos dejar este lugar muy bonito... claro, si no quieres puedes irte."*
- *(La chica sonríe, se abalanza sobre él y lo abraza).*
- **Mia:** *"¡Claro, me encantaría!"*
- *(La chica se da cuenta de que lo está abrazando demasiado, lo suelta nerviosa).*
- **Mia:** *"Bueno... ¿por dónde empezamos?"*
- **Protagonista:** *"Primero limpiemos este lugar."*
- **Mia:** *"¡Claro!"* *(Sonríe).*

### Arranque Jugable
Los dos protagonistas inician su gran aventura:
1. Limpian una pequeña parte de la granja y recolectan frutas de algunos árboles que aún quedan en pie (como el manzano).
2. Van al pueblo, venden las frutas y compran las primeras semillas.
3. Regresan a la granja, las cultivan y continúan limpiando mientras crecen.

### Presentación de la Intro (Estilo Cómic)
- **Formato:** Viñetas dinámicas de cómic inspiradas en *Zenless Zone Zero*, usando ilustraciones 2D o renders estilizados con transiciones ligeras en la UI.
- **Ventaja de producción:** Permite transmitir expresiones (sonrojo, ojos lagrimosos, sonrisas) sin rigging facial complejo en Blender.
- **Ritmo:** Intro ágil de **10–15 segundos** (o interactiva por clic) y **botón de Saltar** siempre visible para evitar abandono inicial.
- **Marketing orgánico:** Las mismas viñetas se reutilizan para clips cortos / cómics en TikTok y YouTube Shorts.

### Compañeros de la granja

Mia, la chica de la introducción, y Lucas, el segundo compañero trabajador, serán los dos NPC compañeros del jugador. Ambos residirán en la casa de la granja, tendrán personalidades propias y participarán en la recuperación del lugar.

- Mia conserva su vínculo directo con la granja: sus abuelos eran los dueños originales (su abuela falleció antes de que Mia naciera, por lo que solo conoció a su abuelo en vacaciones; tras la muerte del abuelo, la granja fue rifada por deudas cuyo verdadero origen —proteger a Flora de una empresa— se revela en su arco junto a la druida). Lucas es un trabajador práctico del pueblo familiarizado con labores rurales, materiales y reparaciones que se une a la restauración tras el arranque y termina haciendo de la granja su hogar.
- El jugador puede conversar e interactuar con ambos, compartir comidas y conocer sus historias. Sus personalidades detalladas y momentos de incorporación se definirán en el desarrollo narrativo.
- Los dos compañeros ayudan con labores concretas que el jugador les asigna. Su participación mantiene una parte de las tareas disponibles para la intervención directa del jugador.

---

## 2. Mundo y Ubicaciones

### 2.1 Terreno General
- Terreno con relieve natural de **montañas y colinas** (nunca completamente plano).
- Un **río integrado** atraviesa el pueblo y también cruza la parcela de cada jugador (con un puente de madera).

### 2.2 La Parcela (Granja del Jugador — Valle de la Estrella)
- **Sin terraforming libre:** El terreno de la parcela es fijo (`Workspace.Terrain` cúbico en niveles de `20 studs`), evitando guardar mapas de altura en `DataStoreService`.
- **Modelo Híbrido Escalonado (Grilla `8 × 8 studs`):**
  - **Puentes (`Puente_1..6`) y rampas (`Escalera_1..6`) fijos desbloqueables:** se reparan/construyen haciendo clic con materiales para abrir nuevas zonas del valle.
  - **Área de la Casa (`ZonaCasa_1`):** única zona con construcción por cuartos enteros (**hasta 4 plantas**: cuartos y terrazas con paredes y tejado automáticos, escaleras interiores, y muebles y decoración libres en grilla `4 × 4` dentro del rectángulo asignado).
  - **Zona de Carga Fija (`ZonaCarga_1` + `MesaCarga_1`):** espacio reservado junto a la salida al pueblo para cargar cosechas en canastas/cajas y escalar hasta vehículos.
  - **Resto del valle libre en grilla `8 × 8`:** el jugador administra libremente dónde cultivar (`1×1`), colocar estructuras prefabricadas (`Granero`, `Gallinero`, `Molino`, `Silo`, cercas, maquinaria — sin requisito obligatorio de caminos, con caminos opcionales que dan bono de velocidad) y gestionar sus árboles (dejar tocón para regenerar madera o quitar tocón para despejar espacio y plantar semillas de árbol donde prefiera).

### 2.3 El Pueblo (Pueblo Personal del Jugador)
Tiene una **plaza central** rodeada de comercios funcionales y estructuras de ambientación (casas, iglesia, alcaldía, teatro y talleres artesanales).

| Comercio | Función | Estado en V1 (MVP) |
|---|---|---|
| **Mercado** | Compra cualquier cultivo o fruta al precio base | **Activo en V1** |
| **Vivero** | Venta de semillas y plantas | **Activo en V1** |
| **Ferretería** | Venta de materiales de construcción, suministros, herramientas básicas y mejoras iniciales de transporte (caja y carrito manual) | **Activo en V1** |
| **Herrería** | Creación y mejora de herramientas | Próximamente (V2) |
| **Restaurante** | "Órdenes del día" con mejor pago o bonificaciones | Próximamente (V2) |
| **Panadería** | Panes, pasteles y encargos de harina (Chen Bao) | Próximamente (V2) |
| **Tienda de Animales** | Compra de animales de granja | Próximamente (V2) |

El pueblo concentra la compra y mejora de herramientas, los suministros de construcción y la venta de productos. La granja se orienta a obtener materias primas, cultivar, cuidar animales, transportar productos, construir y decorar. Las reparaciones y colocaciones se realizan con los materiales y suministros correspondientes desde el inventario y el modo construcción. La forja se mantiene en la Herrería del pueblo y la adquisición de materiales de construcción en la Ferretería.

#### Áreas sociales y artesanales para el reparto de NPC

Además de los comercios definidos, el pueblo cuenta con la plaza, viviendas y edificios de ambientación (alcaldía, iglesia, pequeño teatro y talleres artesanales). Estas áreas permiten desarrollar habitantes con actividades e historias propias.

| Área | Función o propuesta pendiente |
|---|---|
| Plaza central | Encuentro social, conversaciones y futuros eventos. |
| Alcaldía | Información del pueblo, encargos comunitarios y avisos. |
| Carpintería | Propuesta de taller artesanal para muebles terminados, decoración y planos ampliables. |
| Sastrería | Tienda de Lucien, que ofrece atuendos y personalización cosmética a jugadores y habitantes del pueblo. |
| Panadería | Local de Chen Bao (`Panaderia_1`), con futura oferta y encargos de panes, pasteles y productos de harina. |
| Cafetería | Local de Luna y Amelia, con bebidas, momentos de descanso e interacciones con sus trabajadoras. |
| Pequeño teatro | Espacio para las actuaciones musicales de Nicolás y posibles eventos culturales del pueblo. |
| Iglesia y viviendas | Ambientación y lugares donde los habitantes tienen sus propias rutinas. |

El [elenco principal de personajes](NPCS.md) registra a la Sra. Claudia y sus tres empleados Moe, Larry y Curly en el Mercado, Alfred en el Vivero, Juan en la Ferretería, Sara en la Herrería, Mei Wei en el Restaurante, su hermano Chen Bao en la Panadería y Víctor en la Tienda de Animales. También incluye a Sofía y su tía Madeline, residentes del pueblo, a Luna y Amelia, trabajadoras de la cafetería, y a Lucien, el sastre que recibe regularmente a Nicolás, músico del pequeño teatro, para preparar sus atuendos de actuación. Luna disfruta de las estrellas e insectos durante la noche y Amelia es tranquila y aficionada a la miel. Con la incorporación de Flora en la granja, el elenco suma 22 personajes con nombre. Quedan por desarrollar los diseños, rutinas y diálogos definitivos.

### 2.4 Zonas de Exploración (Fuera del Pueblo, Compartidas)
El pueblo está rodeado por bosques y montañas con puntos de interés visitables (sin mecánica obligatoria en V1, pensados para exploración social y futuras expansiones):
1. **Río que lleva a un lago**
2. **Montaña con vista panorámica al pueblo**
3. **Roca con forma de cabeza de Isla de Pascua**
4. **Colina de flores**
5. **Cueva**

### 2.5 La casa y estructuras funcionales de la granja

La casa es el hogar del jugador y de los dos NPC compañeros. Además de decorar sus interiores, el jugador puede cocinar con ingredientes de la granja, conversar con sus compañeros y organizar las tareas que realizarán. Se propone incorporar dormitorios, cocina, comedor y una zona común amueblable. Las comidas compartidas, recetas y momentos de convivencia aportan actividades tranquilas dentro de la casa.

Las estructuras de la granja tienen una función relacionada con la producción y el cuidado de los animales. La siguiente distribución es una propuesta que se ajustará según las necesidades del prototipo.

| Estructura | Función propuesta |
|---|---|
| Casa | Cocina, convivencia, decoración y organización de tareas con los NPC. |
| Granero / almacén | Guardar cosechas, materias primas, suministros y cajas. Puede incorporar una zona de empaquetado y carga. |
| Silo | Almacenar grano y alimento animal para su uso en los comederos mediante las interacciones previstas. |
| Molino | Procesar pequeñas tandas de grano en harina o alimento, mediante una interacción iniciada por el jugador. |
| Gallinero y corrales | Alojamiento y cuidado de animales, con comederos, nidos y áreas de pastoreo correspondientes. |
| Establo | Alojamiento de caballos y espacio para la carreta de transporte. |
| Garaje o cobertizo de vehículos | Guardar los medios de transporte y los vehículos de recolección que se desbloqueen. |
| Compostera | Aprovechar los residuos de animales y limpieza para producir fertilizante. |
| Invernadero | Espacio de cultivo adicional de libre elección del jugador, sujeto a balance de futuras ampliaciones. |
| Mina y cantera | Obtención de piedras, minerales y materiales mediante el pico. |
| Muelles de pesca | Pesca en el Lago Superior y la playa, con capturas para utilizar o vender en el pueblo. |

La construcción de nuevas estructuras debe aportar una actividad o comodidad a la granja. Las praderas, huertas, manchas de bosque, caminos, río y espacios decorables completan el paisaje y dejan margen para ampliar la propiedad.

### 2.6 Actividades complementarias de la granja

- **Pesca:** aprovechar los muelles existentes del Lago Superior y la playa. El jugador utiliza una caña y realiza una interacción corta y relajada para capturar peces que podrá llevar al Mercado o utilizar en recetas.
- **Minería:** acceder a la mina y la cantera del Valle de la Estrella para extraer piedra y minerales con el pico. Los recursos pueden utilizarse en construcciones o llevarse al pueblo para comerciar y mejorar herramientas en la Herrería, según catálogo.
- **Llegada de Gabriel:** tras restaurar la mina, el jugador puede contactar con el minero Gabriel, que llega en tren trayendo minerales. Se convierte en un nuevo contacto comercial de la granja.
- **Llegada de Santiago y Manolín:** unos días después de desbloquear la costa, el jugador encuentra a estos dos pescadores tras un naufragio. Al ayudarles a reparar el barco, se habilita el comercio de artículos de pesca con ellos.
- **Minijuego de planeador:** aprovechar la montaña de la parcela como punto de salida de un recorrido aéreo original con aros. El jugador dirige manualmente el planeador, atraviesa tantos aros como pueda y obtiene monedas adicionales de acuerdo con el resultado. El diseño concreto del recorrido, recompensa y disponibilidad queda pendiente de pruebas de balance.
- **Bosque de Hongos:** claro mágico donde se encuentra el árbol de mejoras de la granja y Flora, una druida de fantasía, misteriosa y protectora. Se propone que Flora guíe al jugador en el descubrimiento del árbol y sus mejoras.

Estas actividades amplían las opciones del jugador para que pueda alternar la agricultura con pesca, minería, exploración y descanso. El acceso a cada actividad se realiza desde el lugar correspondiente dentro de la granja.

---

## 3. Estructura de Servidor (Mundo Personal + Feria Agrícola Social)

- **Place principal (`MaxPlayers = 1`):** Cada jugador juega en su propio servidor con **1 granja (`Valle de la Estrella`) + 1 pueblo personal (`Pueblo_Central`)** y sus 5 zonas de exploración. Esto garantiza máximo rendimiento en PC y teléfonos (1 sola copia de los 22 NPCs, la casa de hasta 4 plantas y las construcciones en memoria) y permite eventos narrativos, diálogos y progreso 100% personales sin conflictos.
- **Conexión natural:** Granja y pueblo son un mismo mapa, unido por un **camino a pie** (`Workspace.CaminoPueblo`) entre la salida oeste de la granja y la calle este del pueblo. No hay teletransporte.
- **Componente social (Sub-Place futuro — Feria Agrícola):** Para jugar con amigos, exhibir récords (calabaza más grande, animales destacados), participar en concursos y socializar, el jugador viajará opcionalmente vía `TeleportService` a un **Sub-Place compartido (`20+` jugadores)** dentro de la misma experiencia. Más adelante también se podrán evaluar visitas por invitación al mundo personal.
- **Progreso individual:** La intro de cómic, limpieza, cultivos, construcciones, casa y relaciones con los 22 NPC se guardan de forma personal en `DataStoreService`.

---

## 4. Ritmo de Juego y Bucle Principal (Core Loop)

```
Plantar semillas
    ↓
Limpiar y arreglar escombros (dopamina rápida: monedas, madera, semillas/frutas + cambio visual inmediato)
    ↓
Cargar la cosecha y transportarla al pueblo (Mercado / Vivero / Ferretería) a vender y comprar mejoras
    ↓
Volver a la granja y ver crecer los cultivos por etapas → Cosechar y expandir
```

### Diseño de Cultivos y Progresión
- **Crecimiento por etapas:** Los cultivos avanzan visualmente por fases.
- **Doble ritmo:**
  - *Sesión rápida (inicio):* Frutas de árboles existentes (manzano) y cultivos rápidos para dar recompensa en los primeros minutos.
  - *Retención a días:* Cultivos de ciclo más largo y mayor valor que motivan a regresar al día siguiente.
- **Mercado vs. Restaurante (V2):** El Mercado siempre compra todo a precio base; el Restaurante ofrecerá órdenes del día con multiplicadores/bonos.

### Transporte y progresión logística de las cosechas

El jugador comienza transportando pequeñas cosechas a mano y mejora su capacidad de carga conforme crece la granja. Las seis etapas de transporte forman parte de la progresión del juego.

| Etapa | Transporte | Capacidad de referencia |
|---|---|---:|
| 1 | Canasta | 12 productos |
| 2 | Caja | 24 productos |
| 3 | Carrito manual | 4 cajas (96 productos) |
| 4 | Carreta de caballo | 8 cajas (192 productos) |
| 5 | Pickup | 16 cajas (384 productos) |
| 6 | Camión | 32 cajas (768 productos) |

- Las capacidades son valores iniciales para el balance. La canasta, la caja y el carrito manual se incorporarán durante V1. La carreta de caballo, el pickup y el camión forman parte de las ampliaciones progresivas del transporte.
- La cosecha se recoge en un contenedor. El jugador puede observar cómo se llena la canasta, transferir productos a una caja, cargar cajas en carritos y vehículos y entregar la carga en el Mercado.
- Cada transferencia y entrega tiene una respuesta visual y sonora satisfactoria, con pequeños sonidos *pop*, movimiento de los productos, cajas apiladas y confirmaciones de venta.
- El transporte entre la granja y el pueblo aprovecha la conexión natural existente. La carga y su propietario conservan su estado durante el camino.

### Reparto de tareas y progresión activa

El jugador realiza directamente las actividades de la granja y utiliza la ayuda de sus dos NPC compañeros para mantener un ritmo relajado. Se plantea un conjunto de **cinco tareas disponibles por ciclo de trabajo**, en el que cada NPC puede asumir una tarea y el jugador conserva las otras tres para elegir libremente qué hacer.

- El jugador decide a qué dos labores asignar los compañeros. Cada encargo tiene un objetivo y un alcance definidos. Al completarlo, el NPC vuelve a su rutina y queda disponible para un nuevo encargo.
- Las tareas disponibles se adaptan al estado de la granja y pueden incluir plantar, regar, cosechar, limpiar, recolectar madera y otros materiales, cargar cosechas o cuidar animales cuando estén habilitados.
- Las mejoras de herramientas y los futuros vehículos de recolección aumentan el ritmo y área de trabajo de las acciones ejecutadas por el jugador. La maquinaria se acciona o conduce manualmente. La progresión conserva la participación del jugador y la ayuda de los dos compañeros como sistema de asistencia limitado.

---

## 5. Alcance V1 (MVP)

1. **Mundo personal (`MaxPlayers = 1`):** 1 granja completa (`Valle de la Estrella`) conectada al Pueblo Central y sus 5 zonas de exploración (Feria Agrícola social reservada como Sub-Place aparte).
2. **Intro estilo cómic** ágil (10–15s) + botón de Saltar.
3. **Limpieza de escombros** con recompensa inmediata y cambio visual en la parcela.
4. **Sistema de cultivos básico** (manzano inicial + semillas del Vivero + crecimiento por etapas + cosecha).
5. **3 tiendas activas en el pueblo:** Mercado, Vivero y Ferretería (las demás marcadas como *"Próximamente"*).
6. **Camino a pie** entre parcela y pueblo.
7. **Persistencia** en `DataStoreService` (monedas, gemas, inventario, progreso de limpieza, cultivos plantados y estado de la carga de cosechas).
8. **Transporte inicial de productos:** canasta, caja y carrito manual, con carga, desplazamiento y entrega en el Mercado.

---

## 6. Estilo Visual y Dirección de Arte

- **Estética:** Diorama / cozy estilizado, trabajado en Blender limpio.
- **Geometría del terreno:** Paredes y terrazas **cúbicas/ortogonales con bordes suavemente biselados** y **altura fija por nivel de `20 studs`** (`Playa 0` → `Valle 20` → `Terraza Alta 40` → `Cordillera 60` → `Cimas 80`). Las únicas zonas con trazado curvo en el terreno son la **playa** y los **ríos/lagos**.
- **Agua custom (fase de Arte):** No se usa agua voxel de Roblox Terrain; los cauces de ríos, lagos, cascadas y el mar se dejan excavados y vacíos en greybox para aplicar **agua estilizada custom** (mallas/planos/shaders adaptados al terreno) en la etapa de arte.
- **Color:** Paleta cálida y sólida (inspirada en cómo *Stardew Valley* maneja el relieve, colores acogedores y ríos fijos).

---

## 7. Estrategia de Descubrimiento y Retención en Roblox

- **Primeros 30 segundos sin fricción:** Acción inmediata, poco texto bloqueante, objetivo visual claro (limpiar/recolectar).
- **Miniatura personalizada obligatoria** antes de publicar.
- **Métricas objetivo para algoritmo (Prometedoras):**
  - Bajo abandono en los primeros minutos.
  - Buen tiempo de sesión (alternar limpieza + cultivos + pueblo).
  - Retención D1/D7 (cultivos por etapas y expansión de zona alta).
  - **Co-play social:** Visitar el pueblo y las granjas/zonas de exploración con amigos.

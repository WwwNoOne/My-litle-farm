# Mecánicas de juego y prioridades de producción — My Little Farm

**Estado:** recopilación de diseño para implementación progresiva.  
**Objetivo:** una granja cozy, restaurable y ampliable en la que cultivar, limpiar y cuidar animales sea agradable por la interacción, la transformación visual y la respuesta sonora de cada acción.

El alcance de lanzamiento se mantiene definido en el [GDD](GDD.md). El plano preliminar, sus dimensiones y el orden de construcción del terreno se encuentran en [Tareas y Decisiones Pendientes](../pending_task.md#parcela--diseño-de-referencia-v1).

Las interfaces de interacción, herramientas, semillas, construcción, decoración interior y exterior e inventario están especificadas en [UI_DESIGN.md](UI_DESIGN.md).

## 1. Prioridades

| Prioridad | Alcance |
|---|---|
| **P0 — Núcleo V1** | Interacción, limpieza inicial, cultivo y cosecha, economía básica, guardado y primer acceso a nuevas áreas. Validar primero con placeholders en una parcela. |
| **P1 — Profundidad y pulido V1** | Más variedad, recolección continua, herramientas, restauración por zonas, primera rama de mejoras del árbol mágico y respuesta audiovisual satisfactoria. |
| **P2 — Animales y expansión V2** | Crianza, productos animales, nuevas actividades, corrales, zonas de expansión y mejoras mágicas de cuidado y producción animal. |
| **P3 — Futuras ampliaciones** | Mecánicas opcionales por validar, procesamiento de productos, crías, monturas avanzadas y exploración adicional. |

El orden de las tablas indica la secuencia sugerida dentro de cada disciplina. P0 debe funcionar en el prototipo antes de ampliar sistemas. El arte definitivo se incorpora según la secuencia de capas del mapa. Las animaciones y sonidos de prueba pueden utilizarse para evaluar el tacto de las interacciones tempranas.

## 2. Programación

### P0 — Núcleo V1

| Sistema | Mecánica | Trabajo |
|---|---|---|
| Sistemas comunes | Interacción con objetos | **Clic o toque directo sobre el objeto en rango** (PC y teléfono, sin saturar la pantalla con botones flotantes). Se selecciona el **árbol frutal completo** y el **arbusto de bayas completo**; los cultivos son individuales al inicio y amplían cantidad con herramientas. Dentro del grupo automático **`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`**, el sistema resuelve automáticamente la herramienta adecuada al objetivo. |
| Sistemas comunes | Autoridad y validaciones | El servidor confirma propietario, tipo de objetivo, rango, estado, herramienta requerida y cooldown. Cada acción válida entrega su recompensa una sola vez. |
| Sistemas comunes | Inventario y economía | Registrar semillas, frutos, cosechas, monedas, madera, piedra y demás materiales. Comprar semillas en el Vivero, vender productos en el Mercado y adquirir materiales básicos en la Ferretería. |
| Sistemas comunes | Viaje al pueblo | Conectar granja y pueblo con una interacción natural de desplazamiento. Validar el destino y permitir regresar a la propia parcela tras vender o comprar. |
| Transporte de cosechas | Canasta y caja | Equipar una canasta para recoger la cosecha y transferir productos a una caja. Validar cantidades, capacidad y propietario en cada movimiento, y actualizar la ocupación visual del recipiente. |
| Transporte de cosechas | Entrega en el Mercado | Transportar la carga al pueblo mediante el acceso natural, conservar su contenido al atravesar el TP y vender los productos entregados mediante una transacción confirmada. |
| Sistemas comunes | Persistencia | Guardar progresión de la parcela, escombros retirados, cultivos, monedas, inventario y zonas desbloqueadas. Calcular crecimiento por tiempo transcurrido al regresar a la granja. Preparar el esquema para incorporar animales en V2. |
| Sistemas comunes | Respuesta audiovisual | Tras confirmar una acción, emitir un evento de presentación que identifica la interacción, su objetivo, material y resultado. Facilita sincronizar animación, partículas, sonido y recompensa. |
| Cultivo | Arquitectura por categorías (Data-Driven) | Una sola lógica general (`CropService` + `CropMath` + `GridMath`) lee precios, tiempos, rebrote, huella y prefijo de modelo desde la tabla única `CropConfig.luau`. Tres categorías: **`TilledCrop`** (en casilla labrada `1×1`, anuales o perennes como fresa/tomate), **`BushCrop`** (arbustos en pasto `1×1`, rebrotan solos) y **`TreeCrop`** (árboles frutales en pasto `2×2`, rebrotan solos). En fase de Arte solo se colocan modelos en `ReplicatedStorage.Assets.Crops/<ModelPrefix>_<Stage>`. |
| Cultivo | Labrado, plantación y riego cozy | Labrar pasto plano (`8×8`) con **Azada (`Hoe`)**, plantar semilla en casilla labrada (`TilledCrop`) o directo en pasto (`BushCrop`/`TreeCrop`). Crecimiento continuo por tiempo (incluso offline); **regar (`WateringCan`)** es bono cozy opcional (`+50%` velocidad). |
| Cultivo | Cosecha, rebrote y retiro con herramienta | Anuales dejan la casilla labrada lista para replantar. Perennes (fresa, tomate, arbustos y árboles frutales) **rebrotan solos**; para quitarlos (o restaurar tierra a pasto) se requiere herramienta dedicada (**Pala `Shovel`** o **Hacha `Axe`**). |
| Cultivo | Cosecha manual | Detectar madurez. Permitir arrancar vegetales de raíz, recoger cultivos y cosechar frutas del manzano inicial. Entregar el producto y actualizar la casilla o el árbol según su ciclo. |
| Cultivo | Dos ritmos de crecimiento | Cultivos rápidos para los primeros minutos y cultivos de ciclo más largo y mayor valor. Los árboles pueden producir nuevas frutas según su configuración. |
| Cultivo | Recolección satisfactoria | Mostrar confirmación inmediata de la cosecha y del ingreso al inventario mediante una animación breve, efecto visual y sonido suave. |
| Limpieza y restauración | Maleza | Arrancarla directamente. Retirar el obstáculo y entregar la recompensa configurada. |
| Limpieza y restauración | Ramas y residuos pequeños | Recogerlos mediante una interacción breve y obtener materiales, por ejemplo madera. |
| Limpieza y restauración | Piedras pequeñas y escombros | Retirarlos según su tamaño, herramienta y resistencia. Todas las acciones deben modificar visualmente la parcela. |
| Limpieza y restauración | Recompensa inmediata | Entregar monedas, madera, piedra u otros recursos configurados al retirar cada obstáculo. Las semillas o frutas pueden aparecer como recompensas de algunos escombros. |
| Limpieza y restauración | Limpieza permanente | Registrar los identificadores de los obstáculos retirados para reconstruir la parcela restaurada al volver a jugar. |
| Limpieza y restauración | Selección contextual de herramienta | Dentro del grupo automático **`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`**, el sistema resuelve automáticamente la herramienta que requiere el objetivo de limpieza, tala, barrido o minería, la muestra temporalmente durante la acción y conserva el modo activo al terminar. Fuera de este grupo (**`Azada`, `Regadera`, `Pala`**) nunca hay cambio automático; retirar árboles frutales cultivados exige equipar Hacha deliberadamente. |
| Desbloqueo de zonas y exploración | Progreso inicial de la parcela | Activar la zona de inicio y trabajar secciones pequeñas. Identificar nuevas áreas mediante límites naturales, caminos y elementos de escenario. |
| Desbloqueo de zonas y exploración | Primera ampliación agrícola | Abrir una zona de cultivo adicional al cumplir un requisito sencillo de limpieza. Guardar el desbloqueo individual. |

### P1 — Profundidad y pulido V1

| Sistema | Mecánica | Trabajo |
|---|---|---|
| Cultivo | Cosecha continua | Mantener presionado el control para cosechar objetivos válidos consecutivos al desplazarse por el campo. Cada planta se procesa individualmente, con su propia confirmación y recompensa. |
| Cultivo | Diversidad y tamaños | Admitir hortalizas, raíces, plantas de fruto, cereales, flores, legumbres, bayas, árboles y otras especies. Las plantas voluminosas pueden ocupar varias casillas. Permitir combinarlas libremente en espacios compatibles. |
| Cultivo | Cosecha de árboles y arbustos completos | Al tocar un árbol frutal completo o un arbusto de bayas completo se cosechan sus frutos en una sola acción (manzanas caen y flotan hacia el jugador; bayas flotan una por una). El tiempo de regeneración se controla por configuración. |
| Cultivo | Mejora de herramientas | Incrementar velocidad, alcance o área de trabajo de manera progresiva, según el catálogo aprobado de herramientas. |
| Cultivo | Riego y cuidado | Evaluar un riego sencillo y relajado, con herramientas cómodas para áreas grandes. Su impacto en crecimiento y necesidad de regar serán decisiones de balance. |
| Transporte de cosechas | Carrito manual | Cargar varias cajas, empujar el carrito y descargarlo en el Mercado. Permitir aumentar la cantidad de producto transportada en una sola visita. |
| Limpieza y restauración | Hojas | Recoger pequeños montones manualmente y, al disponer de rastrillo, arrastrarlos o agruparlos mediante un barrido continuo. Mostrar reducción visible de la acumulación. |
| Limpieza y restauración | Troncos | Cortarlos en varias acciones con hacha. Reducir su resistencia y producir madera al terminar. |
| Limpieza y restauración | Rocas grandes | Romperlas con pico. Mostrar progreso de golpes y entregar piedra u otros materiales al completar la acción. |
| Limpieza y restauración | Escombros de distintos tamaños | Algunos obstáculos requieren herramientas de mayor capacidad. Configurar dureza y rendimiento por tipo. |
| Limpieza y restauración | Progreso de restauración | Calcular el avance de limpieza por zona y reconocer la culminación de una tarea o área sin presión de tiempo. |
| Limpieza y restauración | Herramientas y continuidad | Permitir recoger o limpiar objetivos consecutivamente. Las mejoras pueden modificar área, alcance o resistencia máxima de materiales. |
| Limpieza y restauración | Rendimiento de la escena | Agrupar elementos pequeños y distinguir el estado de gameplay de los efectos visuales abundantes. Simular solo los elementos necesarios para la interacción activa. |
| Vegetación y recursos | Tala de árboles | Habilitar árboles talables en pequeñas manchas de bosque. Entregar madera, dejar un tocón y permitir que el árbol vuelva a crecer en etapas en su punto de recurso. |
| Vegetación y recursos | Vegetación recolectable | Reponer los hongos, frutos silvestres, flores o hierbas recogibles en puntos naturales reservados, con tiempos configurables. |
| Vegetación y recursos | Compra de madera | Propuesta: añadir madera al catálogo de la Ferretería como fuente complementaria cuando el jugador necesite materiales inmediatamente. |
| Desbloqueo de zonas y exploración | Reparación de accesos | Entregar madera, piedra, monedas u otros materiales para reparar puentes, caminos o accesos deteriorados. Cambiar la geometría habilitada según el estado confirmado por el servidor. |
| Desbloqueo de zonas y exploración | Despeje de accesos naturales | Retirar un tronco, roca o maleza grande que bloquea una ruta. Validar los requisitos de herramienta y progreso. |
| Desbloqueo de zonas y exploración | Ampliación de campos | Habilitar más terreno sembrable y reservas agrícolas a medida que el jugador restaura su finca. Las nuevas áreas permiten plantar libremente. |
| Desbloqueo de zonas y exploración | Recompensa de exploración | Reconocer la entrada en lugares ocultos y otorgar recursos, semillas, decoraciones o descubrimientos únicos según configuración. Registrar los hallazgos individuales. |
| Árbol mágico | Descubrimiento del Bosque de Hongos | Habilitar la interacción con el árbol mágico al descubrir el claro suroeste de la granja. Se propone vincular el acceso inicial a un hito de restauración. |
| Árbol mágico | Mejoras permanentes | Permitir seleccionar y desbloquear nodos por ramas, con requisitos, costes, niveles máximos, beneficios visibles y persistencia individual. Incorporar primero mejoras de cultivo y restauración. |
| Compañeros de granja | Dos NPC residentes | Incorporar a Mia y Lucas en la casa y la granja. Darles rutinas, diálogo, desplazamiento e interacciones con el jugador. |
| Mundo compartido | Ciclo día/noche | Propuesta: sincronizar la hora del valle entre servidores personales mediante una marca temporal UTC compartida. Las rutinas de los NPC utilizan ese horario y la iluminación cambia gradualmente en cada cliente. |
| Mundo compartido | Eventos climáticos | Incorporar cambios climáticos temporales con ambiente propio y posibles beneficios o recursos especiales. Mantener los cultivos disponibles durante todo el año y preservar su progreso durante los eventos. |
| Compañeros de granja | Reparto de tareas 5/2/3 | Ofrecer cinco encargos válidos por ciclo de trabajo, asignar hasta uno a cada NPC y mantener las tres labores restantes disponibles para el jugador. Cada encargo tiene alcance y duración definidos. La ejecución utiliza las mismas validaciones y recompensas que el trabajo manual. |
| Casa | Cocina e interacción social | Permitir seleccionar recetas compatibles con los ingredientes del inventario, cocinar mediante una interacción breve y conversar o compartir las comidas con los compañeros. Definir los beneficios opcionales de las recetas y el progreso de convivencia. |

### P2 — Animales y expansión V2

Las especies se incorporan por tandas. Se propone comenzar con gallinas y vacas para validar los sistemas de cuidado y productos. Cada nueva especie reutiliza los sistemas comunes.

| Sistema | Mecánica | Trabajo |
|---|---|---|
| Cultivo | Fertilización | Aprovechar compost obtenido en la granja para mejorar el resultado de los cultivos según un balance definido. |
| Desbloqueo de zonas y exploración | Habitats y establos | Restaurar instalaciones o abrir terrenos de pastoreo antes de habilitar la adquisición y cuidado de animales. |
| Desbloqueo de zonas y exploración | Zona alta y mirador | Recuperar caminos hacia las praderas superiores y el mirador, con nuevas áreas útiles y espacios de descanso. |
| Animales de granja | Adquisición y alojamiento | Comprar animales mediante la Tienda de Animales, asignar alojamiento compatible, capacidad de corral, identidad y estado persistente. |
| Animales de granja | Alimentación mediante comederos | Colocar comederos compatibles desde el modo construcción y asignarlos a los animales o corrales correspondientes. La comida se guarda en el inventario general. Al interactuar directamente con el comedero, seleccionar automáticamente el alimento compatible y rellenarlo hasta la capacidad disponible utilizando la cantidad necesaria del inventario. Los animales consumen el alimento de su comedero y actualizan su bienestar. |
| Animales de granja | Acariciar y ganar confianza | Permitir acariciar animales, observar sus reacciones y aumentar gradualmente la confianza. La confianza y el cuidado pueden mejorar la calidad de los productos. |
| Animales de granja | Bienestar relajado | Registrar bienestar y producción. Propuesta de balance: si el jugador se ausenta, limitar o pausar la producción hasta recibir cuidados y permitir recuperación sencilla al regresar. |
| Animales de granja | Nombres | Permitir nombres personalizados mediante el sistema de filtrado adecuado de Roblox y guardar cada nombre junto a su animal. |
| Animales de granja | Comportamiento ambiental | Animales que pasean dentro de sus corrales, comen, beben, descansan, duermen, pastan, juegan entre ellos y reaccionan al jugador. Usar interacciones cortas y limitar la simulación innecesaria. |
| Animales de granja | Gallinas | Recoger huevos individualmente de los nidos. Alimentar, acariciar y observar las aves. |
| Animales de granja | Vacas | Ordeñar mediante una interacción corta y rítmica, con llenado visible de un cubo y recompensa de leche. |
| Animales de granja | Ovejas | Esquilar la lana por secciones o con una acción breve repetida. Actualizar el aspecto del pelaje, entregar lana y registrar el crecimiento de nueva lana. |
| Animales de granja | Cerdos | Cepillar, bañar o retirar manchas de barro de manera progresiva. El cuidado aumenta el bienestar. |
| Animales de granja | Patos | Alimentar, recoger huevos y darles acceso a una zona compatible con agua. |
| Animales de granja | Caballos | Alimentar, cepillar, acariciar y mejorar confianza. Preparar su comportamiento en pradera y establo. |
| Animales de granja | Limpieza de corrales | Recoger residuos y obtener compost utilizable como fertilizante, vinculando limpieza, animales y cultivo. |
| Compañeros de granja | Encargos de animales | Incorporar el rellenado de comederos, el cuidado y la limpieza de corrales a los posibles encargos de los dos compañeros cuando se desbloqueen estas mecánicas. |
| Árbol mágico | Rama de animales | Incorporarla al desbloquear la crianza. Permitir mejoras de velocidad de producción, adquisición de confianza y calidad de productos, según balance. |
| Transporte de cosechas | Carreta de caballo | Desbloquear un medio de transporte con mayor capacidad, movimiento de caballo y puntos de carga de cajas. |
| Pesca | Capturas en los muelles | Utilizar una caña al interactuar en los puntos de pesca del Lago Superior y la playa. Prototipar una interacción de picada y recogida de línea, con especies, cantidades y valores configurables. |
| Minería | Mina y cantera | Permitir extraer piedra y minerales mediante golpes de pico. Usar diferentes resistencias, herramientas requeridas y regeneración definida para depósitos renovables. Los materiales se destinan a construcciones, ventas o mejoras de herramientas en el pueblo. |
| Minería | Llegada de Gabriel | Al restaurar la mina, habilitar el contacto con Gabriel, su llegada en tren y su comercio de minerales. Registrar el evento y desbloqueo en la parcela individual. |
| Pesca | Llegada de Santiago y Manolín | Tras desbloquear la costa y el tiempo de espera definido, activar el acontecimiento del naufragio. Permitir reparar el barco con materiales y habilitar el comercio de pesca después de completar el encargo. |

### P3 — Futuras ampliaciones

| Sistema | Mecánica | Trabajo |
|---|---|---|
| Cultivo y recolección | Vehículos de trabajo manual | Evaluar un tractor pequeño o maquinaria de recolección conducida por el jugador. Equipar implementos para trabajar varias casillas de suelo, regar o cosechar mediante control directo. |
| Vegetación y recursos | Variedad de árboles plantables | *(Ya implementado en V1 el pino maderero `TimberTree` desde talado y Vivero).* Evaluar nuevas especies forestales ornamentales o madereras en el Vivero para ampliar los bosques propios del jugador. |
| Desbloqueo de zonas y exploración | Bosque, gruta y ribera | Explorar rutas secundarias, pequeños escondites o grutas, recursos renovables y descubrimientos naturales. |
| Minijuegos | Planeador de montaña | Iniciar un recorrido desde una zona elevada de la granja, controlar el planeador y registrar aros válidos atravesados. Otorgar monedas al finalizar según el resultado, con controles sencillos y recompensa configurable. |
| Mundo compartido | Estaciones individuales | Evaluar un calendario cosmético y de oportunidades independiente por parcela, manteniendo el reloj día/noche global y el cultivo libre. Véase el [calendario y clima propuestos](../pending_task.md#calendario-y-clima-del-valle--propuesta-revisada). |
| Desbloqueo de zonas y exploración | Recuerdos de la granja | Encontrar objetos del abuelo de la coprotagonista que revelen fragmentos de la historia y recompensas opcionales. |
| Animales de granja | Abejas | Cuidar colmenas y recolectar miel cuando esté lista, con feedback de llenado y recogida. |
| Animales de granja | Crías y reproducción | Evaluar crianza, crecimiento de crías y condiciones de reproducción de especies compatibles. |
| Animales de granja | Monturas | Montar caballos, recorrer senderos, desmontar y llamar al caballo en función de su confianza. |
| Animales de granja | Llamadas amistosas | Evaluar una interacción sonora tranquila, por ejemplo un silbido o melodía corta, para llamar a animales que confíen en el jugador. |
| Animales de granja | Procesamiento y mejoras | Evaluar productos derivados como queso, mantequilla o miel envasada. Una interacción de preparación relajada, por ejemplo movimientos suaves o pequeñas burbujas, puede aportar una recompensa audiovisual propia. |
| Árbol mágico | Rama de exploración | Evaluar mejoras que ofrezcan pistas de secretos cercanos o favorezcan la obtención de recursos naturales. |
| Transporte de cosechas | Pickup y camión | Incorporar vehículos de capacidad creciente con espacios visibles para cajas, interacción de carga/descarga y continuidad del estado de transporte entre la parcela y el pueblo. |

### Herramientas — selección contextual y manual

Se mantienen las seis herramientas del catálogo fijo. La selección contextual permite que el jugador recolecte recursos y elimine obstáculos sin abrir repetidamente el selector de herramientas.

| Objetivo o actividad | Interacción |
|---|---|
| Maleza pequeña, ramas y otros objetos de recogida directa | Clic/toque dentro del grupo automático (`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`), recogida manual breve. |
| Árbol de recurso talable y tronco caído | Clic/toque dentro del grupo automático con selección contextual del hacha (`10–15` golpes según tamaño/tipo). |
| Piedra, escombro mineral y depósito de la mina/cantera | Clic/toque dentro del grupo automático con selección contextual del pico (`10–15` golpes según tamaño/tipo). |
| Hojas acumuladas y barrido de maleza | Clic/toque dentro del grupo automático con selección contextual del rastrillo (o equipando rastrillo manualmente). |
| Preparar tierra | Seleccionar azada (manual estricto; no cambia automáticamente a otras herramientas). |
| Regar cultivos | Seleccionar regadera (manual estricto). |
| Retirar tocones, plantas sembradas y restaurar tierra | Seleccionar pala deliberadamente (manual estricto). |
| Retirar árbol frutal cultivado | Seleccionar el hacha deliberadamente. La interacción en modo Mano permite cosechar su fruto cuando está listo. |

- Al interactuar en modo Mano, el servidor determina la herramienta efectiva según el objetivo y la disponibilidad del jugador, además de validar alcance, propiedad, estado y cooldown. Usar la potencia real del hacha o pico elegido.
- La herramienta contextual se muestra durante el golpe o la acción y el jugador continúa en modo Mano. Los seis slots siguen disponibles para equipar herramientas deliberadamente y consultar sus mejoras.
- Los modos de siembra, construcción, edición de casa y herramientas especializadas conservan su propia interacción. El resaltado del objetivo refleja las acciones válidas del modo activo.
- Resolver la herramienta y la acción en una sola petición de gameplay, con confirmación audiovisual. Si la herramienta requerida no está disponible, mostrar un aviso contextual de lo que hace falta.

### Compañeros de la granja, casa y división de tareas

El hogar se comparte con Mia, la chica de la introducción, y Lucas, el trabajador que se incorpora a la historia. Ambos tienen diálogo y comportamiento ambiental y pueden ayudar activamente en las labores rurales. La distribución de roles y personalidades se desarrollará con sus respectivos guiones.

| Ejemplo de ciclo de tareas | Acción |
|---|---|
| 1 | Plantar una hilera de semillas disponibles. |
| 2 | Regar una zona de cultivos. |
| 3 | Cosechar productos maduros y llenar una canasta. |
| 4 | Retirar un conjunto de escombros o recolectar madera. |
| 5 | Rellenar comederos o preparar cajas para el transporte, según progreso de la granja. |

La lista de cinco encargos se genera a partir de actividades que sean posibles y útiles en la parcela actual. El jugador puede asignar dos de ellas, una a cada compañero, y dejar las otras tres para realizar personalmente o elegir la que más le interese. Los NPC tienen encargos acotados, consumen los recursos que corresponda y al finalizar vuelven a su rutina. El jugador puede consultar su estado y asignarles otro encargo cuando exista un nuevo ciclo de trabajo.

La progresión mejora la eficacia del trabajo activo, por ejemplo, ampliando el área de recolección mediante herramientas y vehículos de conducción manual. El sistema de compañeros es la asistencia de la granja y su límite de dos encargos preserva la variedad de labores disponibles para el jugador.

#### Actividades de la casa

- **Cocina:** elegir una receta, entregar ingredientes de la propia cosecha y realizar una preparación breve. Las recetas y beneficios de las comidas se definirán por balance. Se propone utilizar las comidas para consumo propio, convivencia y pequeñas bonificaciones opcionales.
- **Convivencia:** conversar con ambos NPC, descubrir sus historias, compartir comidas y desarrollar su relación mediante interacciones opcionales.
- **Organización:** encargar y consultar las labores de los dos compañeros mediante el diálogo o una mesa/tablero común de la casa.
- **Decoración:** personalizar dormitorios, cocina, comedor y zonas comunes en el editor de casa.

#### Función de las estructuras y relación con el pueblo

- El **pueblo** concentra Mercado, Vivero, Ferretería, Herrería y futuros comercios. Las herramientas básicas y suministros de construcción se adquieren allí, y las mejoras especializadas corresponden a la Herrería. Los prefabricados se adquieren y colocan conforme al catálogo de construcción y a los materiales disponibles en el inventario.
- En la **granja**, el granero/almacén reúne almacenamiento y empaquetado de cosechas; el silo almacena grano y alimento; el molino puede preparar pequeñas tandas de harina o alimento mediante una interacción manual.
- Gallineros, corrales y establos sirven para criar animales. Compostera, invernadero y garaje/cobertizo son ampliaciones propuestas para fertilizantes, superficies de cultivo y alojamiento de los diferentes vehículos.
- Los vehículos de recolección se conducen manualmente. Sus mejoras pueden ampliar la superficie trabajada por cada acción del jugador, de forma análoga a mejorar un hacha o azada, según el tipo de implemento.

### Alimentación de animales mediante comederos

- Cada tipo de comedero define los animales y alimentos compatibles en la configuración. Se coloca y asigna desde la categoría de corrales del modo construcción.
- La comida permanece en el inventario general. Al hacer clic o tocar un comedero, el servidor selecciona automáticamente su alimento compatible. Si admite varios tipos, utiliza un orden de prioridad configurable.
- Rellenar únicamente el espacio disponible y consumir del inventario la cantidad depositada. Mostrar brevemente el resultado, por ejemplo `+6 alimento`, `Comedero lleno` o `Falta alimento compatible`.
- El alimento depositado se consume cuando corresponda al ciclo de cuidado de los animales asignados. Guardar el estado de los comederos y validar propiedad, capacidad y cantidades al rellenarlos.
- El comedero sirve como acceso directo a la acción de alimentar. Así el jugador interactúa con su corral sin abrir un selector de comida ni añadir un acceso permanente a la UI.

### Transporte de cosechas — progresión confirmada

El jugador comienza recogiendo cosechas en una canasta, puede transferirlas a cajas y progresivamente desbloquea medios de mayor capacidad. El orden completo y las capacidades de referencia están en el [GDD](GDD.md#transporte-y-progresión-logística-de-las-cosechas).

- **V1:** canasta (12 productos), caja (24) y carrito manual (4 cajas).
- **Ampliaciones:** carreta de caballo (8 cajas), pickup (16) y camión (32). Capacidades pendientes de balance.
- Mostrar el contenido de los recipientes y las cajas cargadas en cada transporte. Permitir transferir productos con interacciones breves y consecutivas.
- Mantener el mismo contenido durante la carga, descarga, almacenamiento, viaje al pueblo y regreso. El servidor valida propiedad, capacidad y cantidades para que cada producto se contabilice exclusivamente en su contenedor actual y solo pueda venderse una vez.
- Registrar la carga y el medio de transporte en el perfil correspondiente para recuperar su estado al volver a jugar. Ajustar las transiciones del teletransporte natural para que los jugadores puedan entregar y recuperar su carga.

### Vegetación, construcción libre y recursos renovables (Grilla `8 × 8`)

Modelo confirmado (**Híbrido Escalonado** sobre `Valle de la Estrella`):
- **Puentes y rampas fijos desbloqueables:** clicar con los materiales en inventario para reparar/construir y desbloquear nuevas zonas.
- **Casa custom acotada (`ZonaCasa_1`):** única área con construcción libre de paredes, muebles y decoración.
- **Colocación libre en grilla `8 × 8`:** estructuras prefabricadas (`Granero`, `Gallinero`, `Molino`, `Silo`, cercas, maquinaria) y cultivos (`1×1`) se colocan libremente sin obligar conexión a caminos (caminos opcionales dan bono de velocidad `+15%`).
- **Árboles por el mapa con tocón y semillas:** talar deja **tocón** que vuelve a crecer (`Tocón → Brote → Joven → Adulto`) y puede soltar **semillas de árbol**; **quitar el tocón** libera permanentemente la celda para sembrar/construir y el jugador decide dónde plantar su propio cultivo de madera.

| Tipo de objeto | Comportamiento propuesto | Ubicación |
|---|---|---|
| Escombros de inicio | Se eliminan una sola vez y permanecen retirados. | Parcelas abandonadas, accesos bloqueados y superficies que el jugador puede recuperar. |
| Árboles talables | Tras la tala entregan madera y pasan por tocón, brote, árbol joven y árbol adulto. El crecimiento se calcula por el tiempo transcurrido. | Puntos de recurso identificados en sectores forestales reservados. |
| Árboles decorativos | El hacha equipada retira frondosos y palmeras fuera de las zonas fijas. | Bordes de parcela, calles, miradores y zonas de conservación. |
| Árboles y arbustos frutales | La mano recoge los frutos. El hacha retira el manzano y la pala arranca el arbusto en la parcela editable, incluso durante la regeneración. | Áreas donde crecen plantas productivas. |
| Hongos, bayas, hierbas y flores silvestres recolectables | Pueden recogerse y volver a crecer en sus puntos naturales. | Bosques y claros reservados, incluido el Bosque de Hongos para los recursos mágicos. |
| Césped, flores y arbustos decorativos | El césped es textura de terreno. La pala retira hierbas, flores y arbustos en la parcela editable. El perímetro y los jardines del pueblo son fijos. | Áreas verdes, bordes de caminos y decoración. |

**Obtención de madera:** el jugador comienza recibiendo madera de ramas y troncos de la limpieza inicial. Después puede talar árboles renovables o comprar madera en la Ferretería cuando le convenga. Como hipótesis de prueba, la regeneración completa de un árbol pequeño podría tomar entre 20 y 40 minutos reales, con tiempos mayores para árboles grandes. Se ajustará según el ritmo de juego, los costes de mejoras y las recompensas.

- Reservar puntos de reaparición fuera de casillas de cultivo, futuras estructuras, senderos y accesos recuperados. La regeneración de árboles y plantas se limita a estos puntos naturales y a las plantaciones elegidas por el jugador.
- Distribuir las manchas en pequeños claros naturales que el jugador pueda visitar durante sus recorridos. Cada una puede combinar varios árboles, arbustos, hongos y plantas, con tiempos de regeneración independientes. Como referencia preliminar, un claro de unos 64 × 64 studs puede albergar aproximadamente cinco árboles pequeños, varios arbustos y plantas recolectables, sujeto a la separación y colisiones reales de los modelos.
- Registrar por separado el estado definitivo de los obstáculos retirados y el estado temporal de los recursos renovables. Guardar el momento de tala o recolección para recuperar la etapa correcta al regresar, incluyendo tiempo desconectado.
- Proteger los árboles que forman el perímetro, el árbol mágico, los elementos narrativos y la vegetación ornamental de las zonas de interés. El objetivo talable puede identificarse con la indicación de interacción y una silueta reconocible.
- La regeneración debe ser cómoda de observar y recoger. La limpieza completada de una zona agrícola permanece visible y los recursos renovables vuelven a estar disponibles en sus zonas propias.

### Árbol mágico de mejoras — Bosque de Hongos

El árbol será un punto de interés en el claro mágico del Bosque de Hongos existente al suroeste del Valle de la Estrella. Su progreso refleja cómo la granja vuelve a la vida y ofrece mejoras permanentes vinculadas a la propiedad del jugador.

Flora, la druida misteriosa y protectora del claro, habita junto al árbol. Se propone que sus diálogos introduzcan la esencia mágica y las ramas de mejoras cuando el jugador descubra el lugar. Véase [NPCS.md](NPCS.md#flora--druida).

**Bucle propuesto:** descubrir el claro, reunir esencia mágica mediante pequeños hongos luminosos e hitos de cultivo, restauración o cuidado animal, visitar el árbol y elegir la mejora deseada. Cada rama del árbol se ilumina y crece visualmente según el progreso adquirido. La esencia mágica es un recurso de diseño provisional, cuyo nombre y obtención deberán balancearse.

| Rama | Mejoras propuestas | Prioridad |
|---|---|---|
| Cultivos | Crecimiento más rápido de plantas, regeneración más rápida de frutas, mayor rendimiento y calidad de cosecha. | P1 |
| Restauración | Limpieza más rápida y mejor aprovechamiento de materiales al retirar los obstáculos. | P1 |
| Animales | Producción más rápida de huevos, leche o lana, mayor calidad de productos y confianza obtenida con menos interacciones de cuidado. | P2 |
| Exploración | Pistas sutiles de objetos ocultos y mejora de la recolección de recursos naturales. | P3 |

Las mejoras se organizan en niveles y rutas de elección. Como punto de partida para el balance, un nodo de velocidad de crecimiento podría ofrecer niveles sucesivos de **+10 %, +20 % y +30 % de velocidad total**, y otro nodo de producción animal podría ofrecer **+5 %, +10 % y +15 % de velocidad total**. Son valores de prueba, pendientes de validar con la economía y las duraciones de crecimiento.

- Reutilizar la agricultura, limpieza y cuidado existentes para obtener progreso del árbol durante una sesión normal.
- Mostrar en la interacción el efecto actual, el próximo nivel, el coste, sus requisitos y el estado de cada mejora. Permitir elegir la rama de interés.
- Guardar los niveles adquiridos con el perfil de la granja. El servidor valida los costes y prerrequisitos y deriva los modificadores desde la configuración de mejoras.
- Al adquirir una mejora de velocidad, conservar el progreso ya acumulado de cultivos o ciclos de producción activos y aplicar la nueva velocidad a partir de su adquisición. Calcular el progreso por tiempo transcurrido también tras la desconexión.
- Mantener límites de nivel y modificadores de balance configurables. Las acciones manuales, las herramientas y las mejoras del árbol deben complementar la progresión agrícola.

### Integración técnica

- Lógica de negocio pura en `src/shared/Core/` con pruebas en `tests/`. Valores de balance en `src/shared/Config/`.
- Reutilizar `PlotService`, `CropService`, `EconomyService`, `DataService` y los controladores existentes. Declarar las peticiones y eventos de gameplay en `Net.luau`.
- Incorporar los sistemas de animales y expansión mediante módulos según lo requiera la arquitectura, validando el estado persistido antes de mostrarlo.
- Estado de gameplay autoritativo en el servidor. Animaciones, VFX y sonidos de presentación se ejecutan de forma asíncrona y protegida, con advertencias cuando fallen.
- Probar el bucle completo en el servidor individual (`MaxPlayers = 1`), validar las cuatro puertas de `scripts/check.sh` después de cambios de Luau y mantener el estado desacoplado para el futuro Sub-Place de Feria Agrícola.

## 3. Arte y modelado 3D

El modelado de escenario sigue las capas de terreno, estructuras, vegetación y obstáculos establecidas en las [decisiones de la parcela](../pending_task.md#parcela--diseño-de-referencia-v1).

| Prioridad | Entregables |
|---|---|
| P0 | Placeholders de casillas de tierra, semillas, brotes, manzano, frutas y plantas iniciales en sus etapas de crecimiento. |
| P0 | Placeholders de maleza, ramas, piedras pequeñas y materiales recogibles. Distinción clara entre objeto disponible, recogido y espacio restaurado. |
| P0 | Herramientas básicas y elementos de interacción coherentes con el tamaño del avatar. Señales de progreso y objetivos de la parcela. |
| P0 | Canastas y cajas con puntos de agarre, carga y descarga, modelos capaces de mostrar su ocupación con productos representativos. |
| P1 | Modelos definitivos de cultivos originales con etapas distinguibles, variedad de frutas, tierra sembrada, árboles frutales, arbustos y plantas trepadoras. |
| P1 | Rastrillo, hacha, pico y variantes de herramientas mejoradas. Modelos de montones de hojas, troncos, rocas y escombros grandes, con versiones intacta y parcialmente retirada cuando proceda. |
| P1 | Árboles de recurso en sus etapas de tocón, brote, joven y adulto, vegetación silvestre recolectable con estados de disponibilidad y especies ornamentales para mantener la identidad del mapa. |
| P1 | Puentes, caminos, cercas, estructuras restaurables y accesos. Suficientes espacios de interacción para la transición entre niveles del terreno. |
| P1 | Carrito manual con ruedas, agarres y espacio para apilar cajas. |
| P1 | VFX de pequeñas partículas de tierra, hojitas, fragmentos, destellos de recompensa y señales de avance. Paleta cálida, siluetas simples y bordes suaves. |
| P1 | Árbol mágico original del Bosque de Hongos, con ramas diferenciables, raíces visibles, hongos luminosos de tamaños variados y un claro acogedor. Preparar una apariencia visual progresiva según las mejoras y un punto de interacción accesible. |
| P1 | Diseñar a Mia y Lucas, con rigs aptos para diálogos, rutinas domésticas y labores rurales. |
| P1 | Módulos y props interactivos de casa, cocina, utensilios, mesa de comedor, camas y estación de encargos de los NPC, según el diseño interior aprobado. |
| P2 | Modelos originales de gallinas, vacas, ovejas, cerdos, patos y caballos. Rigs y puntos de anclaje adecuados a las acciones de cada especie. |
| P2 | Huevos, nidos, comederos, bebederos, cubos de leche, lana, cepillos, esquiladoras, manchas de barro, burbujas y materiales de compost. |
| P2 | Establos, gallineros, corrales, puertas y pastizales. Modelos en estado deteriorado y restaurado cuando corresponda. |
| P2 | Carreta de caballo con enganche y puntos de sujeción para las cajas. |
| P2 | Caña de pescar, flotador, peces originales, bancos de pesca y depósitos de minerales diferenciados. Aprovechar las referencias existentes de muelles, cabaña minera, entrada de mina y cantera. |
| P3 | Crías, variantes de animales, monturas, colmenas, instalaciones de procesamiento, muelle, grutas y objetos narrativos de la granja. |
| P3 | Pickup y camión estilizados con zonas de carga y anclajes de cajas. |
| P3 | Tractor u otros vehículos de recolección conducidos manualmente, implementos agrícolas y cobertizo/garaje correspondiente, según catálogo aprobado. |
| P3 | Planeador estilizado, plataforma de salida en la montaña, aros del recorrido y elementos visuales de finalización. |

Registrar cada placeholder y su sustitución en [ASSETS_CATALOG.md](ASSETS_CATALOG.md) con el nombre `NombreGeneral_id`, medidas en studs, colisiones, puntos de interacción, rig y requisitos de animación.

## 4. Animaciones y movimiento de efectos visuales

| Prioridad | Actividad | Animación/VFX esperado |
|---|---|---|
| P0 | Plantar | Gesto corto hacia el suelo, semilla que entra en la tierra, pequeña reacción de la superficie. |
| P0 | Crecimiento | Aparición progresiva de las etapas, expansión suave del brote y cambio de tamaño o malla. |
| P0 | Arrancar cultivos de raíz | Pequeña resistencia, extracción hacia arriba, rebote suave y transferencia visual al inventario. |
| P0 | Cosechar frutos | Al tocar el árbol frutal completo, las manzanas se desprenden, **caen brevemente** y luego **flotan hacia el jugador** con sonido pop satisfactorio. En arbustos de bayas, al tocar el arbusto completo, las bayas **flotan una por una hacia el jugador** con sonido pop escalonado. |
| P0 | Retirar maleza y ramas | Movimiento breve de agarre y retirada, pequeñas partículas naturales y transición al terreno despejado. |
| P0 | Recompensa | Aparición corta del producto o icono, confirmación de ingreso al inventario y desaparición natural. |
| P0 | Cargar canastas y cajas | Mostrar los productos entrando y acumulándose en el recipiente. Animar la transferencia de cosechas y su descarga final al vender. |
| P1 | Barrer hojas | Movimiento del rastrillo en barridos continuos, hojas desplazándose hacia el montón y desapareciendo al recogerlas. |
| P1 | Cortar troncos | Balanceo del hacha, reacción del tronco a cada golpe, astillas suaves y retirada del último fragmento. |
| P1 | Talar árboles | Reacción del tronco a cada golpe, caída breve y controlada, fragmentos y recogida de madera. Transición al tocón y crecimiento suave por etapas. |
| P1 | Recoger vegetación silvestre | Desprendimiento suave de la planta o fruto, pequeña reacción de hojas y aparición posterior de un brote al comenzar el siguiente ciclo. |
| P1 | Romper rocas | Golpe de pico, vibración o fisuras progresivas, fragmentos que se dispersan y recogida. |
| P1 | Cosecha continua | Repetir la extracción a un ritmo fluido durante el desplazamiento, evitando animaciones que bloqueen toda la sesión de trabajo. |
| P1 | Restaurar accesos | Transición visual entre estados deteriorado y reparado, materiales saliendo del jugador hacia la obra, armado progresivo y reconocimiento de zona habilitada. |
| P1 | Construir estructuras y caminos | Al colocar una construcción o camino, los **materiales (madera, piedra, monedas) salen en arco desde el jugador hacia la obra** y la estructura ejecuta una **animación de armado progresivo** con rebote elástico, pequeña nube de polvo y sonido cálido de ensamblaje. |
| P1 | Descubrir lugares | Revelación discreta del acceso, cambio de señal visual y reacción del personaje o cámara cuando aporte valor. |
| P1 | Carrito manual | Empujar el carrito, giro de las ruedas, cajas que se colocan y retiran progresivamente. |
| P1 | Árbol mágico | Al desbloquear una mejora, iluminar las raíces y la rama correspondiente con una pulsación cálida, hojas que brotan y pequeñas esporas luminosas flotando. Mantener idle ambiental suave del árbol y los hongos. |
| P1 | Compañeros y cocina | Gestos de conversación, expresiones, comer y beber, rutinas de hogar y animaciones de plantación, riego, cosecha y limpieza adaptadas a ambos compañeros. Preparaciones breves de ingredientes y platos. |
| P2 | Animales en reposo | Respirar, parpadear, mover cola/orejas, descansar, pastar, beber, dormir y caminar dentro del área asignada. |
| P2 | Alimentar y acariciar | Mostrar el llenado progresivo del comedero al interactuar y a los animales acercándose, comiendo y reaccionando de forma tranquila. Las caricias producen inclinación de cabeza, reacción de afecto y señal discreta de confianza. |
| P2 | Gallinas y patos | Picotear, caminar, colocar o recoger huevos y nadar con ondas superficiales en el caso de los patos. |
| P2 | Ordeñar | Movimiento rítmico breve, leche entrando al cubo y cambio visible en el nivel del líquido. |
| P2 | Esquilar | Retirada progresiva de lana, mechones que aparecen y cambio de apariencia del pelaje. |
| P2 | Cerdos y caballos | Cepillado con reacciones de relajación. En los cerdos, retirar manchas de barro gradualmente al limpiar. |
| P2 | Limpiar corrales | Recoger residuos y depositar los materiales de compost de forma visualmente limpia. |
| P2 | Carreta de caballo | Movimiento sincronizado entre caballo y carreta, giro de ruedas y cajas estables durante el desplazamiento. |
| P2 | Pesca y minería | Lanzamiento y recogida de la caña, ondas de picada, aparición del pez y recogida. Golpes del pico, fisuras y desprendimiento de fragmentos de mineral. |
| P3 | Crianza y monturas | Nacimiento o crecimiento en etapas, interacción con crías, reacción a una llamada amistosa, montar, desmontar y ciclos de movimiento del caballo. |
| P3 | Colmenas y procesamiento | Vuelo discreto de abejas, llenado y extracción de miel, cambios de producto y pequeñas reacciones satisfactorias durante la preparación. |
| P3 | Pickup y camión | Desplazamiento del vehículo, giro de ruedas y carga y descarga de cajas de su superficie de transporte. |
| P3 | Vehículos de recolección manual | Conducción, giro y accionamiento de implementos, sincronizados con la superficie que trabaja el jugador. |
| P3 | Planeador | Apertura de alas, inclinación suave durante el vuelo y pulso visual al atravesar un aro o completar el recorrido. |

Las animaciones repetitivas deben ser breves, permitir encadenar acciones y tener puntos de confirmación consistentes. La recompensa de gameplay se sincroniza con el momento de éxito.

## 5. Sonidos (SFX)

Dirección sonora general: agradable, orgánica, suave y con pequeñas variaciones. La cosecha debe transmitir la satisfacción de un **pop corto, redondo y ligeramente burbujeante**, tomando como referencia la sensación descrita de *Quadrillion Carrots* mediante sonidos originales para el proyecto.

| Prioridad | Actividad | SFX solicitado |
|---|---|---|
| P0 | Arrancar vegetales | Pop/plop suave, con un componente sutil de tierra, sincronizado con la extracción. |
| P0 | Recoger fruta | Pop más ligero al separar la fruta, seguido de confirmación delicada al recogerla. |
| P0 | Plantar semilla | Toque suave, sonido granular de tierra y pequeño cierre satisfactorio. |
| P0 | Arrancar maleza | Fibras vegetales y tierra con un final corto. |
| P0 | Recoger ramas y piedras | Contactos de madera y piedra ligeros, específicos de cada material. |
| P0 | Recompensa e inventario | Sonido breve, redondo y cálido al confirmar el ingreso de recursos. |
| P0 | Carga y venta de cosechas | Pops consecutivos suaves al llenar recipientes y transferir productos. Contacto amortiguado de cajas y confirmación cálida al completar una venta. |
| P1 | Barrer hojas | Crujido de hojas secas y roce del rastrillo, en capas suaves durante el movimiento. |
| P1 | Cortar troncos | Golpes de madera amortiguados, astillas y sonido final de separación. |
| P1 | Talar árboles | Golpes amortiguados, crujido corto de madera y sonido suave al recoger los recursos. |
| P1 | Recolectar plantas silvestres | Pop suave con pequeños roces de hojas o fibras, adaptado al tipo de planta. |
| P1 | Romper piedras | Impactos suaves, grieta y breve cascada de piedritas. |
| P1 | Riego | Agua ligera y salpicadura pequeña. |
| P1 | Restauración y desbloqueo | Sonidos de colocación de madera o piedra, señal musical corta al desbloquear una zona y confirmación de descubrimiento. |
| P1 | Ambiente | Río corriendo, viento, pájaros e insectos en volumen discreto, con transiciones entre zonas. |
| P1 | Carrito manual | Rodadura y roce de madera suaves, adaptados al movimiento y superficie. |
| P1 | Bosque de Hongos y árbol mágico | Ambiente tenue con brisa y tonos cristalinos distantes. Pop burbujeante suave al recoger esencia y breve arpegio cálido al activar una nueva rama o mejora. |
| P1 | Casa, NPC y cocina | Sonidos suaves de casa habitada, pasos, conversación estilizada, ingredientes al cortar o mezclar, cocción y confirmación agradable de plato preparado. |
| P2 | Alimentar animales | Grano que cae, mordiscos y masticación suaves según especie. |
| P2 | Acariciar y cepillar | Roce de pelaje, cepillo, respiración o reacción contenta, y un toque cálido de confianza. |
| P2 | Gallinas y huevos | Cacareos puntuales, pequeño pop al recoger un huevo y contacto suave con el nido. |
| P2 | Ordeñar vacas | Pulsos rítmicos de líquido, resonancia tenue del cubo y sonido final de llenado. |
| P2 | Esquilar ovejas | Cortes breves y suaves de lana, desprendimiento esponjoso y balido discreto. |
| P2 | Limpiar cerdos | Burbujas pequeñas, salpicaduras y gruñidos contentos. |
| P2 | Patos | Graznidos suaves, pequeñas ondas y salpicaduras de agua. |
| P2 | Caballos | Respiración, relinchos discretos, cepillado y pisadas según superficie. |
| P2 | Carreta de caballo | Pisadas, rodadura suave y pequeños crujidos de la carreta. |
| P2 | Pesca y minería | Lanzamiento, agua suave, picada, carrete y confirmación de captura. Impactos de pico, pequeños fragmentos de roca y sonido cristalino al obtener mineral. |
| P2 | Limpiar corrales | Recogida discreta, pequeños sonidos de material orgánico y confirmación de compost. |
| P3 | Colmenas y miel | Zumbido suave, líquido viscoso y señal breve de recolección. |
| P3 | Llamada a animales | Silbido o notas cortas y agradables, con una respuesta suave de la especie que se aproxima. |
| P3 | Elaboración de productos | Burbujeo, movimientos líquidos y confirmación final del producto preparado. |
| P3 | Pickup y camión | Motor y movimiento de ruedas de volumen moderado, con sonidos suaves de carga y descarga. |
| P3 | Vehículos de recolección manual | Motor amortiguado y respuesta del implemento al labrar, regar o cosechar, con sonidos de recogida de recursos. |
| P3 | Planeador | Brisa durante el vuelo y campanadas cortas y suaves al cruzar los aros, con confirmación al finalizar. |

### Reproducción y sincronización

- Producir varias versiones cortas de los sonidos de alta frecuencia, especialmente cosecha, hojas y recogida de recursos.
- Variar ligeramente tono, volumen y elección de muestra para mantener una respuesta agradable en series largas.
- Limitar la acumulación de voces simultáneas durante cosecha o limpieza continua. Ajustar ambiente y efectos según su distancia e importancia.
- Sincronizar el SFX de éxito con la extracción, recogida, golpe o reparación confirmada. Probar las interacciones repetitivas con sonido en sesiones de varios minutos.

## 6. Referencias investigadas

### Cultivo y recolección

- [Quadrillion Carrots — Steam](https://store.steampowered.com/app/5152560/Quadrillion_Carrots/) y [video aportado por el usuario](https://youtu.be/vp9tbUlDKbA). Extracción manual, herramientas de recolección y referencia del sonido pop. La inspección directa del audio del video aportado está pendiente. [Gameplay sin comentarios](https://www.youtube.com/watch?v=SimQA3JoC_E).
- [A Game About Picking Fruits](https://store.steampowered.com/app/5243280/A_Game_About_Picking_Fruits/). Recogida individual de frutas y mejora de herramientas.
- [Grow a Garden](https://www.roblox.com/games/126884695634066/Grow-a-Garden). Plantación sencilla, crecimiento y cosecha, incluso después de ausentarse.
- [Farm Together 2](https://store.steampowered.com/app/2418520/). Superficies de cultivo, expansión y comodidad al trabajar campos grandes.

### Limpieza y restauración

- [Clean All the Leaves](https://www.roblox.com/games/92637789841354/Clean-all-the-Leaves). Limpieza cooperativa de hojas y progreso visible.
- [Leaf it Alone](https://store.steampowered.com/app/3981100/Leaf_it_Alone/) y [gameplay sin comentarios](https://www.youtube.com/watch?v=aunOXywsVgk). Rastrillos, agrupación de hojas y mejoras de herramientas.
- [No Place Like Home](https://store.steampowered.com/app/1472660/No_Place_Like_Home/). Restauración de una granja y reutilización de materiales.
- [Fresh Start Cleaning Simulator](https://store.steampowered.com/app/1856030/). Cambio visual de espacios deteriorados al limpiar.
- [PowerWash Simulator](https://store.steampowered.com/app/1290000/PowerWash_Simulator/). Progreso de limpieza visible y respuesta al completar una zona.
- [Loddlenaut](https://store.steampowered.com/app/1644940/Loddlenaut/). Efectos de burbujas y recuperación del entorno.

### Animales

- [Story of Seasons](https://www.storyofseasons.com/sos/farm6.html). Productos de ganado, huevos, ordeño y esquila.
- [The Ranch of Rivershine](https://store.steampowered.com/app/1559600/). Cepillado, alimentación, confianza y cuidado de caballos.
- [Paleo Pines](https://store.steampowered.com/app/1202200/). Confianza, alimentos favoritos y reacciones de animales.
- [Tiny Pasture](https://store.steampowered.com/app/3167550/). Comportamiento ambiental, crianza y cuidados.
- [Roots of Pacha](https://rootsofpacha.wiki.gg/wiki/Ranching). Interacciones musicales y afinidad con animales.
- [Run A Cheese Farm](https://www.roblox.com/games/92089687898009/Run-A-Cheese-Farm). Producción de leche y confirmaciones mediante burbujas.

### Exploración y desbloqueo

- [Stardew Valley — Secret Woods](https://stardewvalleywiki.com/Secret_Woods). Accesos naturales que requieren retirar obstáculos y descubrir rutas.
- [A Short Hike](https://store.steampowered.com/app/1055540/A_Short_Hike/). Relieve, senderos, miradores y tesoros escondidos.
- [No Place Like Home](https://store.steampowered.com/app/1472660/No_Place_Like_Home/). Recuperación del terreno abandonado mediante limpieza progresiva.

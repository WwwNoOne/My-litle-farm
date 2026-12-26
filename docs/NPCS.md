# Personajes y habitantes — My Little Farm

**Estado:** elenco principal de 22 personajes nombrados con la incorporación de Flora. El arco narrativo completo, las misiones por personaje/grupo (3–4 por ficha), los diálogos interactivos y las recompensas fueron definidos y aprobados por el autor en [NPC_STORIES.md](NPC_STORIES.md).

Las [historias, misiones y rutinas aprobadas para los 22 NPC](NPC_STORIES.md) desarrollan esta ficha y sirven como guía directa para la implementación en `Bloque J`.

## Dirección visual del elenco

Las fichas de apariencia y los dos atuendos propuestos para cada personaje están en [Diseño visual y vestuario de NPC](NPC_VISUAL_DESIGN.md).

- Reutilizar los cinco cuerpos estilizados R15 elegidos por el autor, dos femeninos y tres masculinos, como plantillas para los personajes del elenco. El reparto y el avance están en [NPC_VISUAL_DESIGN.md](NPC_VISUAL_DESIGN.md#8-producción-de-las-variantes).
- Derivar cada NPC de una copia de su plantilla. Diferenciar sus apariencias mediante el rostro, el peinado, el color del cabello, la vestimenta y los accesorios según su personalidad y ocupación.
- Conservar la estructura del rig para facilitar el uso de animaciones comunes. Comprobar los IDs de animación de los avatares de referencia y adaptar su reproducción a los NPC.
- Pendiente de recibir las dos bases definitivas guardadas en Studio y aprobar la apariencia de los primeros personajes antes de desarrollar el resto.

## 1. Compañeros residentes en la granja

| Personaje | Papel | Estado |
|---|---|---|
| **Mia** | Coprotagonista cuyos abuelos eran los dueños originales de la granja (su abuela falleció antes de que Mia naciera; solo conoció a su abuelo en vacaciones y, tras su muerte, la granja fue rifada por deudas). Acepta ayudar a restaurarla y vive en la casa de la granja. | Historia de 3 actos aprobada (incluye revelación del abuelo y Flora); diálogos definitivos pendientes de pasar a Luau. |
| **Lucas** | Segundo compañero residente, carpintero y trabajador práctico del pueblo que llega a ayudar con reparaciones y termina adoptando la granja como su hogar. | Historia de 4 misiones aprobada (puente/bolsa, fantasma nocturno, mina y encuentro con Flora); pendiente de pasar a Luau. |

Ambos colaboran con el jugador mediante el sistema de encargos definido en el [GDD](GDD.md#reparto-de-tareas-y-progresión-activa).

## 2. Personajes que llegan al restaurar la granja

### Gabriel — Minero

- **Ocupación:** minero y contacto comercial de minerales.
- **Introducción:** cuando el jugador termina de arreglar y habilitar la mina, puede contactar con Gabriel. Él llega en tren, trayendo minerales.
- **Interacción:** habilita una nueva posibilidad de comerciar y abastecerse de minerales en el área minera. Los productos, precios y frecuencia de llegada se definirán.
- **Personalidad:** joven, enérgico y apasionado por las rocas. Su llegada en tren puede convertirse en una escena reconocible de la restauración del valle.

### Santiago y Manolín — Pescadores

- **Ocupación:** pescadores y comerciantes de objetos relacionados con la pesca.
- **Introducción:** el jugador desbloquea la zona costera. Unos días después encuentra a Santiago y Manolín tras un naufragio en la costa de la granja.
- **Evento:** el jugador los ayuda a reparar su barco. La ayuda permite establecer el nuevo contacto comercial y recuperar la embarcación.
- **Interacción:** tras reparar el barco, se habilita el comercio de artículos de pesca con ambos personajes.
- **Santiago:** algo mayor, humilde, solitario y perseverante.
- **Manolín:** leal, tierno y siempre dispuesto a servir y ayudar.
- **Dinámica de historias:** Santiago y Manolín funcionan siempre como **dúo inseparable** en sus 4 misiones compartidas ([ver arco en NPC_STORIES.md](NPC_STORIES.md#1213--santiago-y-manolín--los-pescadores-inseparables)).
- **Pendiente:** definir el balance numérico de días tras desbloquear la costa, catálogo de pesca y programación del evento de naufragio (P2).

Los acontecimientos de llegada y sus requisitos se registran por parcela del jugador, de modo que cada jugador pueda vivir el descubrimiento en función de su propio progreso. El estado de las misiones y el acceso comercial deben persistir.

## 3. Comerciantes del pueblo

| Personaje | Lugar / ocupación | Personalidad, historia y relaciones |
|---|---|---|
| **Sra. Claudia** | Mercado | Mujer de carácter fuerte que dirige el mercado y cuenta con tres empleados: Moe, Larry y Curly. Sus decisiones, forma de expresión y relación con su equipo definirán el tono del comercio. |
| **Alfred** (el viejo Alfred) | Vivero | Hombre mayor que cuida sus flores en memoria de su esposa fallecida, a quien le encantaban las flores. Este recuerdo es su motivación para mantener el vivero. |
| **Juan** | Ferretería | Vendedor serio, dedicado a vender suministros, materiales y herramientas. |
| **Sara** | Herrería | Mujer proactiva, trabajadora y que siempre está ocupada. Atiende la creación y mejora de las herramientas en el pueblo. |
| **Mei Wei** | Restaurante | Chef reconocido por preparar la mejor comida del pueblo. Se mudó al pueblo junto con su hermano hace años. |
| **Chen Bao** | Panadería | Panadero del pueblo y hermano de Mei Wei. Mientras su hermano prepara los mejores platillos, Chen Bao prepara los mejores panes, pasteles y panecillos. |
| **Víctor** | Tienda de Animales | Vendedor de animales de granja. Hombre de pocas palabras, tranquilo y amable. Sus vínculos con los demás habitantes se definirán. |
| **Lucien** | Sastrería | Sastre joven, elegante y carismático. Su tienda ofrece atuendos y opciones de personalización. Nicolás acude a él para adquirir ropa destinada a sus actuaciones. |
| **Luna y Amelia** | Cafetería | Compañeras de trabajo. Luna conserva su interés por las estrellas e insectos. Amelia es tranquila, trabaja a su propio ritmo y le encanta la miel. |

### Empleados del Mercado

La Sra. Claudia tiene tres empleados: **Moe, Larry y Curly**, que actúan siempre como **trío cómico inseparable** (al estilo *Los Tres Chiflados*): Moe se cree el jefe del pasillo, Larry lleva listas obsesivas y Curly maneja a su carretilla *Ramona*. Sus 3 misiones en equipo están aprobadas en [NPC_STORIES.md](NPC_STORIES.md#1517--moe-larry-y-curly--el-trío-del-mercado).

## 4. Habitantes y visitantes con actividades propias

### Sofía

- **Apariencia:** joven de cabello rubio, vestido celeste y estilo elegante de familia acomodada.
- **Historia:** vive con su tía Madeline, su único familiar. Una experiencia triste de su pasado hizo que Sofía perdiera la visión. Los detalles de esa historia quedan reservados por el autor para su desarrollo posterior.
- **Personalidad:** alegre, amable y aficionada a las flores. Conserva el recuerdo de sus aromas y disfruta reconociéndolas mediante el olfato.
- **Interacción definida:** el jugador puede regalarle flores. Se propone que reaccione a cada variedad por su aroma y comparta comentarios o recuerdos propios, con diálogos que expresen también sus demás intereses y su personalidad.
- **Posible desarrollo:** visitar el vivero o un jardín aromático y descubrir nuevas flores a través de los regalos del jugador. Su relación con Alfred queda como una posible conexión narrativa a explorar.

### Madeline

- **Relación:** tía de Sofía, con quien vive y que constituye su único vínculo familiar actual.
- **Lugar:** vivienda compartida con Sofía en el pueblo.
- **Personalidad:** amable, protectora y cariñosa.
- **Pendiente:** definir su apariencia, ocupación, historia y dinámica familiar con Sofía.

### Luna

- **Ocupación.** Cajera de la cafetería junto a Amelia. De noche cambia su uniforme por el atuendo gótico.
- **Carácter e intereses.** Tímida, curiosa y paciente con los insectos. Le gusta mirar las estrellas, capturar insectos para observarlos, dibujarlos y devolverlos a su entorno.
- **Primeros encuentros.** Se escapa al descubrir que el jugador la está mirando. En una visita nocturna a la casa, se queda para enseñarle una luciérnaga a punto de salir de su pupa. Quiere liberarla con las demás en lo alto de la granja.
- **La luz que faltaba.** Tras habilitar la rampa, el jugador acompaña a Luna a soltar la luciérnaga. Se propone utilizar la Rampa del Lago y la orilla del Lago Superior. Si el camino ya está abierto, se reconoce ese progreso. Véase [el guion del encuentro](NPC_STORIES.md#03--luna--la-noche-de-las-luciérnagas).
- **Arco completo aprobado (3 misiones).** Misión 1: *La luz que faltaba* (huidas, ventana, frasco, `Escalera_6` al Lago Superior y liberación). Misión 2: *La polilla de las dos lunas* (estreno de la segunda red y cuaderno compartido con Curly y Amelia). Misión 3: *La constelación de La Cuchara* (noche de estrellas en el Mirador). Véase [NPC_STORIES.md](NPC_STORIES.md#03--luna--la-noche-de-las-luciérnagas).
- **Por validar en Studio:** ruta de subida por `Escalera_6`, punto de liberación, alternativa desde el umbral en casas personalizadas y comportamiento al cambiar de horario.

### Amelia

- **Ocupación:** trabaja en la cafetería junto a Luna.
- **Personalidad:** tranquila, relajada y acostumbrada a hacer las cosas a su propio ritmo.
- **Gusto favorito:** la miel.
- **Interacción propuesta:** conversar con ella o regalarle miel de la granja. La cafetería puede ofrecer bebidas y dulces con miel como una conexión entre su afición y las actividades del jugador.
- **Pendiente:** definir su apariencia, historia, horarios y diálogos con Luna y los clientes.

### Nicolás

- **Ocupación:** músico de un pequeño teatro del pueblo.
- **Concepto visual y personalidad de referencia:** joven adulto de estilo bohemio, cabello largo recogido, tranquilo y alegre. El diseño final, instrumento y personalidad detallada se definirán más adelante.
- **Rutinas:** dar actuaciones musicales en el teatro y visitar la sastrería de Lucien para adquirir atuendos con los que presentarse en el escenario.
- **Interacciones propuestas:** escuchar sus actuaciones, conversar con él sobre música y encontrarlo durante los preparativos de sus presentaciones.

### Lucien — Sastre

- **Ocupación:** administrar la sastrería y ofrecer atuendos personalizables al jugador y los habitantes del pueblo.
- **Concepto visual y personalidad de referencia:** joven adulto elegante, con cabello plateado y accesorios refinados. Carismático, seguro de sí mismo y con un trato juguetón.
- **Relación con Nicolás:** el músico visita su tienda para buscar atuendos de actuación. Se pueden mostrar encuentros y conversaciones entre ambos en la sastrería o el teatro.
- **Pendiente:** definir su diseño final, horarios, catálogo de atuendos y diálogos de atención.

### Flora — Druida

- **Lugar:** el claro del Bosque de Hongos, junto al árbol mágico de mejoras de la granja.
- **Papel:** druida de fantasía, protectora del árbol y de su entorno natural.
- **Personalidad:** misteriosa y protectora, con un aura mágica que transmite serenidad y respeto por el bosque.
- **Historia y vínculo con el abuelo de Mia:** Flora conoció a los abuelos de Mia. Una empresa descubrió su existencia e intentó capturarla para experimentos; al atacar económicamente al abuelo para forzarlo a entregar la tierra, él dio todo —hasta su vida— para protegerla, causando las deudas que llevaron a la rifa de la granja. En el Acto 3 de Mia, Flora se revela junto al estanque y les muestra el Árbol Mágico y la foto de los abuelos.
- **Misiones aprobadas (4):** tras abrir el claro, protagoniza *El último hongo rebelde*, *Tesoros del mundo humano*, *Las huellas del bosque* y *La prima del bosque* (donde baja **disfrazada al pueblo usando su atuendo casual B `NPC_Flora_B`** haciéndose pasar por familiar del protagonista). Véase [NPC_STORIES.md](NPC_STORIES.md#10--flora--la-druida-del-bosque-de-hongos).

## 5. Desarrollo de personalidades y relaciones

Las siguientes son propuestas de dirección narrativa, pendientes de elección por el usuario.

| Personaje | Idea para expresar su personalidad en juego |
|---|---|
| Claudia | Directa y exigente con su trabajo, capaz de reconocer el esfuerzo del jugador cuando entrega productos de buena calidad. |
| Alfred | Paciente y nostálgico, habla de flores especiales y comparte recuerdos en conversaciones ocasionales. |
| Juan | Reservado y preciso. Ayuda al jugador explicando qué material necesita o cuánto cuesta. |
| Sara | Enérgica, aparece trabajando en distintas piezas y explica con entusiasmo las posibilidades de una nueva herramienta. |
| Mei Wei y Chen Bao | Compartir anécdotas de sus años en el pueblo y mostrar una rivalidad amistosa por sus especialidades culinarias. |
| Víctor | Hablar con frases cortas y trato amable mientras cuida los animales, transmitiendo serenidad y experiencia. |
| Gabriel | Compartir con entusiasmo los descubrimientos minerales y sus rocas favoritas durante las visitas en tren. |
| Santiago y Manolín | Expresar la perseverancia y humildad de Santiago y la lealtad y ternura de Manolín durante la reparación del barco y el comercio de pesca. |
| Sofía | Mostrar su alegría y curiosidad a través de sus diálogos e intereses. Identificar flores por su aroma y compartir recuerdos cuando recibe un ramo del jugador. |
| Madeline | Mostrar su carácter cariñoso y protector mediante conversaciones y gestos cotidianos en su hogar con Sofía. |
| Luna | En los primeros encuentros se escapa. Luego enseña el frasco y pide compañía para subir. Tras la liberación, es ella quien se acerca con una segunda red. |
| Amelia | Atender con calma a los visitantes de la cafetería, mostrar su afición por la miel y compartir conversaciones cotidianas con Luna. |
| Lucien | Recomendar combinaciones de ropa, atender con encanto a los habitantes y ayudar a Nicolás a preparar sus atuendos de escenario. |
| Nicolás | Ensayar, interpretar música y conversar con el jugador sobre sus actuaciones. Sus visitas a Lucien vinculan dos lugares del pueblo. |
| Flora | Revelar gradualmente los secretos del bosque mediante conversaciones y reaccionar a la recuperación de la naturaleza y del árbol mágico. |

Los personajes pueden tener pequeños hábitos visibles, reacciones a los avances de la granja y momentos de diálogo vinculados a los acontecimientos del mundo. La recepción de nuevas personalidades se evaluará mediante escenas breves y pruebas con jugadores.

## 6. Detalles pendientes del elenco principal

- Diseños, personalidades ampliadas y rutinas de Mia, Lucas, Moe, Larry y Curly.
- Apariencias definitivas, diálogos, rutinas y catálogo de Lucien, así como el repertorio y las actuaciones de Nicolás.
- Apariencia y ocupación de Madeline. Revisar las escenas de Luna y reservar al autor la historia de Sofía.
- Apariencia, historia, horarios y catálogo de interacciones de Amelia y Luna en la cafetería.
- Apariencia, historia, primer encuentro e interacciones de Flora junto al árbol mágico.

## 7. Sistema de NPC en el juego

Todo se escribe como datos; no hace falta tocar el código para añadir una anécdota o cambiar una rutina.

| Clase (`Kind`) | Quiénes | Qué hacen |
|---|---|---|
| `Fixed` | Flora, Claudia, Alfred, Juan, Chen Bao, Mei Wei, Sara, Víctor, Lucien, Amelia | Atienden en su puesto. |
| `Routine` | Luna, Sofía, Madeline, Nicolás, Moe, Larry, Curly | Cambian de lugar según la hora. Luna viaja a la granja por la noche. |
| `Companion` | Mia, Lucas | Rutina propia, acompañan al jugador por todo el mapa y aceptan encargos (por ahora, regar). |

Gabriel, Santiago y Manolín están definidos con `Enabled = false` hasta que exista su acontecimiento de llegada.

- **Rutinas y lugares:** `src/shared/Config/NPCConfig.luau`. `Places` son puntos del mapa y `Routine` indica desde qué hora se usa cada grupo. `Inside = true` lo hace entrar en un edificio.
- **Entre granja y pueblo:** van a pie por el camino, por los puntos de `NPCConfig.Road`, de este a oeste.
- **Diálogos:** `src/shared/Config/NPCDialogueConfig.luau`. Cada personaje recorre todo su repertorio antes de repetir. Una línea puede depender de la parte del día (`Period`), de las conversaciones previas (`MinTalks`) o del estado del juego (`Flag`). El id de una misión también vale como `Flag`: la línea aparece al terminarla.
- **Invitados y recuerdos entre misiones:** `Stage.Needs` trae a alguien solo si se terminó esa misión (Flora en el Aniversario), `Scene.Guest` añade sus páginas y `Recall.Quest` recuerda una respuesta de otra misión (el nombre de la canción).
- **Escenas con mucha gente:** quien actúa en una misión tiene cuerpo antes que los demás. `MaxAwake` (8) solo se supera si la escena reúne a más personas, como el Aniversario (hasta 19).
- **Anécdotas:** una línea con `Once = "Mia_Columpio"` tiene prioridad, se cuenta una sola vez y queda guardada en la partida.
- **Hora del valle:** 24 minutos reales por día (`WorldClockConfig`), igual en todos los servidores. También mueve el cielo: atardece sobre las 17:30 y los faroles se encienden a las 17:48.
- **Animación de reposo:** el campo `Idle` de cada personaje elige una de `NPCConfig.Idles`. Estilosa: Claudia y Sara. Burbujeante: Mia y Sofía. Natural: Luna, Amelia, Madeline y Flora. Hay una comparación en `docs/references/ReposoChicas.jpg`.
- **Rendimiento:** solo tienen cuerpo los 8 más cercanos a menos de 120 studs. Los demás siguen su rutina sin modelo.
- `tests/NPCConfig.spec.luau` avisa si una línea es demasiado larga, un lugar no existe o un personaje se queda sin nada que decir.

Los textos actuales son un borrador basado en las personalidades de este documento, pendiente de revisión del autor.

### Misiones

Una misión es una lista de pasos en `src/shared/Config/Quests/<Personaje>.luau`. El sistema no necesita código nuevo mientras use los objetivos existentes.

| Objetivo (`Kind`) | Cuándo se cumple |
|---|---|
| `Own` | Tiene esos productos en el inventario o la canasta. Cuenta lo reunido antes de aceptar. |
| `Cargo` | Están en la canasta. |
| `Sell` | Los vendió en el Mercado después de aceptar. |
| `Event` | El servidor lo anota: un encuentro (`Stage`) o un objeto que se mira (`Props` con `Event`). |
| `Repair` | Esa estructura ya está reparada, aunque lo estuviera antes de la misión. Con `Structures` vale cualquiera de la lista. |
| `Clear` | Quitó esos obstáculos del mapa. Cuenta los ya quitados. |
| `Visit` | Llegó a menos de 20 studs de ese lugar. |
| `Upgrade` | Tiene esas mejoras del Árbol Mágico. |
| `Talk` | Responde en la escena (`Scene`) de ese paso, con 2 o 3 respuestas. |

- **Escenas:** como máximo 3 páginas de 130 letras. `Choice` guarda la respuesta y `Recall` la recuerda en una escena posterior. `Take` quita productos.
- **Pasos:** `Follow` hace que un compañero se una, `SkipWhen` salta el paso si el jugador se adelantó y `GiftSeed` regala una semilla si no tiene cómo cumplirlo.
- **Días y horas:** `Day` es el día más temprano de la misión. En un paso, `WaitDays` pide días de espera y `Hours` un horario; si se pasa la hora, la cita se repite al día siguiente. `RestHint` es la nota del diario mientras se espera.
- **Sin agobiar:** `Quiet` deja solo una nota en el diario, sin objetivo ni marcador. `Secret` no enseña nada durante esos días. Una misión sin `Offer` empieza sola.
- **Varios en escena:** `With` coloca a otros personajes. Una página que empieza por `@Mia` la dice Mia. `Chain` une la escena con la siguiente de la misma persona.
- **Lugar de la escena:** solo se puede hablar cuando el personaje ha llegado a su sitio. Si hay varios juntos, el aviso que sale es el de la persona de la misión, y junto a un tendero se calla el de su tienda.
- **Después:** `Unlocks` en `NPCConfig` suma lugares a una rutina al terminar una misión.
- **Actuaciones (`Stage`):** `Wait` espera en un lugar, `Meet` huye al ver al jugador siguiendo `Beats`, y `Lead` lo guía y lo espera si se queda atrás.
- **Calendario:** `Core/StoryCalendar` reparte las misiones según la [línea de tiempo](NPC_TIMELINE.md). El día del jugador sube a las 6:00 mientras juega; tras una ausencia, solo uno.
- **Antes y después:** `Before` en `NPCConfig` da otra rutina y otros diálogos hasta terminar una misión. `Evening` pone el segundo atuendo por horas.
- **Recompensas:** monedas, materiales, semillas y recuerdos (de casa o de exterior). Un recuerdo es una pieza del catálogo con `Keepsake = true`: no cuesta nada, solo aparece al ganarla y se coloca tantas veces como se ganó.
- **Objetos del mapa:** `QuestConfig.Props` los muestra al superar un paso (`AfterStep`) o solo durante él (`Step`). `Anchor` los pone en la ventana o junto a la puerta reales de la casa. `ToStep` limita hasta qué paso se ven, `Choice` los muestra solo si el jugador eligió esa respuesta y `Yaw` los gira. Son cajas con la medida del modelo final, que las sustituye si existe en `ReplicatedStorage.Assets.Quests/<Id>`.
- **Guardado:** `Quests` y `Keepsakes` en el perfil. Si el jugador se aleja a mitad de una escena, vuelve a empezar al hablar otra vez.
- **Piezas:** `Core/QuestMath` (reglas), `QuestService` (servidor), `QuestController` y `QuestPanel` (resumen, diario, marcador y avisos).
- `tests/QuestMath.spec.luau` revisa los textos, productos, lugares y recompensas de todas las misiones.

- **El claro dormido:** en partidas nuevas, el Árbol Mágico, su esencia y Flora no aparecen hasta que Mia 3 los despierta (`Core/ForestStory`). Quien ya tenía mejoras lo encuentra despierto.

**Hechas:** Mia 1 a 3, Lucas 1 a 4, Luna 1 a 3 y Flora 1 a 4 (Tanda 1); Claudia, Alfred, el trío, Juan, Sofía y Madeline, 1 a 3 (Tanda 2); Nicolás, Lucien, Amelia, Sara, Víctor, y Mei Wei y Chen Bao, 1 a 3 (Tanda 3). Son 50 de 57; las 7 que faltan son de Gabriel, Santiago y Manolín y esperan a la mina y la costa. Para probarlas sin esperar días: [DEV_SETUP.md](DEV_SETUP.md#probar-misiones-sin-esperar).

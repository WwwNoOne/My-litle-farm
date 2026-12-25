# Diseño de interfaz contextual — My Little Farm

**Estado:** lógica completa implementada en `UIController.luau` con slots fijos y carruseles paginados. Pendiente reemplazo de iconos/ilustraciones definitivas en fase de Arte.

El objetivo es una interfaz cozy, limpia y cómoda en PC y teléfono. El jugador dispone de seis accesos principales durante la partida. Las herramientas y modos de trabajo abren su interfaz contextual al seleccionarlos. Una vez elegida la acción, el panel se recoge y deja visible el escenario y los controles necesarios para continuar.

## 1. HUD y mano libre

- Indicadores compactos de monedas y de gemas (solo para la casa) y acceso a la mochila/inventario en la parte superior de la pantalla.
- Barra inferior con los accesos a mano libre, herramientas, bolsa de semillas, construcción y editor de casa.
- Resaltar la herramienta o modo activo de manera discreta y mantener los iconos reconocibles.
- La mano libre permite recoger frutos, plantas silvestres, recursos y escombros pequeños mediante clic o toque directo.
- **Grupo de selección automática (`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`):** si el jugador tiene cualquiera de estas cuatro herramientas/modos activos, el sistema cambia temporalmente a la herramienta necesaria según el objetivo (Hacha para árboles/troncos, Pico para piedras/escombros/depósitos, Rastrillo para hojas/maleza, Mano para recolección directa), la muestra durante la acción y luego regresa al estado anterior.
- **Selección manual estricta (`Azada`, `Regadera`, `Pala`):** fuera del grupo automático nunca hay cambio automático (por ejemplo, con Pala equipada no se puede talar un árbol); además, retirar árboles frutales cultivados sigue requiriendo equipar Hacha deliberadamente.
- Mostrar una confirmación breve de cada recompensa, como el icono del recurso acompañado de la cantidad obtenida.

## 2. Herramientas (6 Slots Fijos)

- Abrir un selector compacto de **6 slots fijos** encima del dock al activar el acceso de herramientas.
- **Regla fija:** siempre serán exactamente **6 herramientas** (`Azada`, `Regadera`, `Pala`, `Hacha`, `Pico` y `Rastrillo`). Nunca habrá más de 6: el progreso consiste en mejorar su nivel (`Nv.1` → `Nv.5`).
- Al seleccionar una herramienta, cerrar el panel y conservar un indicador compacto de la herramienta equipada (`Regadera (Nv.1) · Cambiar`).
- Aplicar la interacción mediante clic o toque directo sobre objetivos válidos. Mostrar un resaltado sutil cuando el objetivo esté en rango y sea compatible con la herramienta.
- Dentro del grupo automático (**`Mano ↔ Hacha ↔ Pico ↔ Rastrillo`**), la herramienta requerida se resuelve y muestra automáticamente durante la acción y vuelve al estado previo. Fuera de este grupo, **`Azada`, `Regadera` y `Pala`** son de selección manual estricta; retirar árboles frutales cultivados exige equipar **Hacha** deliberadamente.

## 3. Bolsa de semillas (Carrusel de Slots Fijos)

- Abrir un **carrusel de 5 slots fijos con botones `<` / `>` y paginación** al equipar la bolsa de semillas. Conforme se agreguen nuevas semillas en `CropConfig.luau`, se añaden automáticamente nuevas páginas sin modificar la UI.
- Organizar el contenido en tarjetas con icono/ilustración, nombre y cantidad en el inventario.
- Al elegir una semilla, ocultar el catálogo y mostrar un indicador compacto de la selección activa, su cantidad y el botón **Cambiar** (ej. `Fresa × 4 · Cambiar`).
- Conservar la última selección al alternar entre herramientas, siempre que siga disponible. Informar de forma breve cuando se agoten las semillas.
- Utilizar la previsualización verde/roja de la superficie de plantación para indicar dónde puede plantar el jugador, conforme a la huella y categoría del cultivo.

## 4. Modo construcción y editor de casa

La granja y la casa comparten catálogo, barra y reglas. Las categorías, los tamaños y las piezas están en [MEASURES.md](MEASURES.md).

### Catálogo

- Una pestaña por categoría; una categoría sin piezas no se muestra (Corral, hasta V2).
- Filtro **Todos / Pequeño / Mediano / Grande**, solo con los tamaños que tenga la categoría.
- 5 huecos fijos por página con miniatura 3D, nombre, medida y coste (verde si alcanza, rojo si no).
- Accesos directos a **Mover** y **Quitar**.
- En pantallas de menos de 480 px de alto ocupa también el sitio de la barra de modos.

### Barra de construcción

Botones siempre en el mismo sitio: **Colocar**, **Rotar (R)**, **Mover**, **Quitar**, **Catálogo** y **Salir**. La casa añade **Estilo**. Encima se leen la pieza, su medida y el estado: qué hacer o por qué no se puede colocar.

### Colocación

- La previsualización es la pieza real translúcida, centrada en el puntero: verde si se puede colocar, roja si no, siempre con el motivo.
- **Ratón:** un clic coloca. **Táctil:** tocar ubica la pieza y **Colocar** confirma; nada se compra antes.
- Cuadros y apliques toman la orientación de la pared a la que se apunta. Los adornos de mesa van sobre muebles con superficie.
- **Quitar** devuelve todo el coste, también el de lo que la pieza sostenía. Para **mover** una pieza hay que retirar antes lo que sostiene.
- Lo que está oculto no se puede tocar.

### Editor de la casa

- **Botón Casa:** solo dentro de `ZonaCasa_1`. Fuera se ve apagado y avisa «Acércate a tu casa». Alejarse o reaparecer cierra el editor.
- **Cuartos y terrazas:** se colocan enteros y se pegan solos a los vecinos. Mover un cuarto lleva sus muebles; quitarlo pide un segundo toque y devuelve todo el coste, también el de lo que tiene dentro.
- **Estilo:** tocar un tramo de pared ofrece Lisa, Ventana, Puerta o Arco (en plantas altas, hacia fuera, solo Lisa o Ventana). Tocar una baranda ofrece Baranda o, en la planta 1, Abierto, y tocar el piso, Tablones o Piedra. Cambiarlo no cuesta.
- **Piso 1 · 2 · 3 · 4** (columna izquierda, `RePág` / `AvPág`): elige la planta en la que ocurre todo. Las superiores se ocultan.
- **Tejado:** automático, sin botón. Se oculta al editar y vuelve al salir.
- **Cámara** (columna derecha): `<` y `>` pasan por cuatro esquinas y **Arriba** da la vista cenital. El personaje queda quieto y las paredes que tapan la vista se ocultan.
  - PC: clic derecho gira, rueda acerca, `WASD` desplaza, `Q` / `E` cambian de esquina.
  - Táctil: un dedo desplaza; dos acercan y giran.
- En pantallas de menos de 480 px de alto se ocultan la barra de modos, el inventario y la canasta mientras se edita.

## 6. Inventario (mochila)

- Abrir la mochila mediante un acceso visible en el HUD.
- Organizar los objetos en categorías de materiales, cosechas, semillas, herramientas y objetos especiales.
- Almacenar los alimentos para animales en el inventario general. Los comederos toman el alimento compatible automáticamente al interactuar con ellos.
- Mostrar una cuadrícula de iconos ilustrados con cantidades legibles. Al seleccionar un objeto, mostrar su nombre, descripción breve y los datos que permitan utilizarlo.
- Permitir equipar los objetos que correspondan a una herramienta o acción de gameplay y consultar los recursos disponibles para construir, reparar o plantar.
- Al equipar un recipiente de cosecha o interactuar con un transporte, mostrar un indicador contextual de carga, por ejemplo `Canasta 8/12`, junto a la acción correspondiente para transferir productos o cajas. La capacidad disponible se actualiza al confirmar cada operación.
- Cerrar el inventario para volver al modo de interacción activo.

## 7. Interfaces activadas en el mundo

Las tiendas del pueblo, la venta de productos, el árbol mágico, los productos animales y otros puntos de interés abren sus interfaces al interactuar con el establecimiento, objeto o animal correspondiente. La barra de acceso rápido se centra en las actividades de la granja disponibles al jugador durante el recorrido habitual.

**Zona de carga (mesa con canastas):** al tocar la canasta en `MesaCarga_1` se abre un **panel compacto a la derecha** (sin tapar la mesa ni al personaje) con los productos vendibles del inventario, botones de **filtro por tienda** (`Todas`, `Mercado`, `Restaurante`) y **orden por precio** (`Precio ↓ / ↑`). Al hacer clic en un producto, este sale visualmente del jugador hacia la canasta. Al elegir **Llevar en mano**, el dock inferior pasa a **1 único slot** bloqueando herramientas, semillas, construcción y editor de casa hasta vender la carga en el Mercado o soltarla en la mesa.

**Comederos (V2):** se colocan desde construcción y se asignan a los animales compatibles. Un clic o toque directo rellena el comedero con el alimento correspondiente del inventario, con un indicador breve de llenado, alimento faltante o cantidad depositada. La propia interacción determina el alimento automáticamente.

**Casa y compañeros:** la conversación con cada NPC, la cocina y la organización de sus encargos se activan mediante las interacciones del mundo. El panel contextual de encargos muestra cinco labores posibles, permite asignar una a cada uno de los dos compañeros y permite consultar su avance; las tres restantes quedan disponibles para el jugador. La cocina muestra recetas, ingredientes disponibles y la acción de preparar el plato. Estas interfaces se abren desde su objeto o personaje, respetando la distribución principal del HUD.

**Pesca, minería y planeador:** las actividades se activan al interactuar con los puntos de pesca, depósitos minerales y zona de salida de la montaña, respectivamente. La pesca utiliza indicaciones contextuales de picada y recogida, la minería muestra el progreso del objetivo seleccionado y el recorrido aéreo presenta aros superados y recompensa obtenida. Sus controles aparecen únicamente durante la actividad correspondiente.

### Misiones y conversaciones

- **Resumen:** debajo del estado, arriba a la izquierda, con la misión actual y sus objetivos. Al tocarlo se abre el diario. Se oculta al conversar, construir o abrir un panel.
- **Diario:** una misión por página, las activas primero. Sin desplazamiento. Una misión en espera deja solo una nota y no aparece en el resumen.
- **Notas:** lo que el jugador mira (una servilleta, una huella) usa el cuadro de conversación, con un botón «Cerrar».
- **Marcadores:** `!` sobre quien tiene una misión nueva y `▼` con la distancia sobre el objetivo.
- **Respuestas de una escena:** una debajo de otra, a todo el ancho. Las opciones normales van en filas de tres.

## 8. Dirección visual y controles

- Estética cozy coordinada con el entorno tipo diorama. La previsualización propone crema, marrón madera, verde salvia y detalles dorados suaves.
- Paneles compactos, bordes redondeados, transparencias ligeras, iconos ilustrados y tipografía legible. Textos de interfaz en español.
- Transiciones cortas y suaves. Sonidos de selección y recompensas discretos, acordes con la dirección sonora de [`MECHANICS.md`](MECHANICS.md).
- Mantener una disposición adaptable a PC y teléfono, con botones táctiles cómodos y posiciones que respeten los controles de movimiento, salto y las áreas seguras de la pantalla.
- Cuando un panel contextual esté abierto, dirigir el clic o toque a sus botones. Al cerrarlo, devolver el control a la interacción directa con el mundo.
- Usar una jerarquía visual consistente en todos los catálogos y reutilizar componentes de tarjetas, indicadores de selección y controles de colocación.

## 9. Previsualizaciones pendientes

Solicitar y comparar seis previsualizaciones en Nano Banana con una identidad visual coherente, en español y con el mismo estilo de escenario y personaje:

1. HUD principal con mano libre.
2. Selector de herramientas.
3. Selector de semillas y selección activa.
4. Catálogo de construcción por categorías y previsualización de colocación.
5. Editor de casa con previsualización de un mueble en el interior.
6. Inventario organizado por categorías.

Los diseños visuales definitivos se guardarán en `assets/ui/` para sustituir los iconos placeholder de `UIController.luau` durante la fase de Arte sin modificar la lógica ya implementada.

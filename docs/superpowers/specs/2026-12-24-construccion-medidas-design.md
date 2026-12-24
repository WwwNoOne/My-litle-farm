# Lista maestra de medidas y nuevo sistema de construcción — diseño aprobado (2026-12-24)

**Objetivo.** Una sola lista de medidas para todas las piezas de la granja y la casa, y un sistema de colocación común que la use. Aprobado por el autor en conversación.

**Fuera de alcance.** Conducir vehículos, funciones de las máquinas, animales (Corral queda con medidas y sin piezas), arte final y sonido.

## Decisiones aprobadas

- Módulo base de **4 studs**. Cultivos y caminos siguen encajando en 8 × 8.
- La lista vive en `src/shared/Config/MeasureConfig.luau`. Cada pieza declara un `SizeId`; no declara medidas propias.
- Paredes, barandas, cercas, portones y setos van en el **borde** de la casilla.
- Lámparas, arreglos florales, decoración, vehículos y corral se pueden poner **encima de caminos**. Estructuras, maquinaria, árboles y estanques, no.
- La acostada mide el doble de largo que la cúbica, salvo la estructura grande (40 × 32, por el Granero).
- Vista previa con la forma real, centrada en el cursor, verde o roja, con el motivo cuando no se puede.
- En táctil: tocar ubica la pieza y **Colocar** confirma.
- Catálogo con una pestaña por categoría y filtro por tamaño. Una categoría sin piezas no se muestra.
- Las partidas guardadas se convierten; lo que no quepa se reembolsa.

## Enfoques considerados

1. **Una rejilla de 4 studs común, con reglas puras compartidas por cliente y servidor (elegido).** La vista previa y el servidor dan siempre la misma respuesta.
2. Mantener dos rejillas y añadir excepciones: menos cambios, pero conserva los huecos en las esquinas y la duplicación.
3. Colocación libre sin rejilla: más flexible, pero las piezas no encajan entre sí y complica el guardado.

## Reglas de colocación

| Montaje | Dónde va | Necesita |
|---|---|---|
| `Cell` | Casillas del suelo | Casillas libres en su capa |
| `Edge` | Línea entre casillas | Que ningún objeto cruce esa línea |
| `Wall` | Cara de una pared lisa | La pared detrás |
| `Surface` | Encima de una mesa | Un mueble con superficie |
| `Ceiling` | Colgada del techo | Techo, o piso de la planta superior |

- Quitar un soporte quita también lo que sostiene, con reembolso. Moverlo se bloquea hasta retirar lo que sostiene.
- El servidor repite todas las comprobaciones, el alcance y el coste.

## Archivos

| Archivo | Responsabilidad |
|---|---|
| `shared/Config/MeasureConfig.luau` | Lista maestra |
| `shared/Config/BuildConfig.luau`, `HouseCatalogConfig.luau` | Piezas, con `SizeId` |
| `shared/Config/PieceRecipes.luau` | Forma provisional de cada pieza, solo datos |
| `shared/Core/PlacementGrid.luau` | Encaje, ocupación y soportes. Pura |
| `shared/Core/LayoutMigration.luau` | Conversión de partidas v1 a v2. Pura |
| `shared/Placement/PlacementRules.luau` | Terreno, obstáculos y altura |
| `shared/Placement/PieceBuilder.luau` | Construye el modelo (o clona el arte final) |
| `client/Controllers/PlacementController.luau` | Vista previa, toques y confirmación |
| `client/UI/{Theme,CatalogPanel,PlacementToolbar}.luau` | Catálogo y barra comunes |

## Plan

- [x] 1. `MeasureConfig` y catálogos con `SizeId`. Test: toda pieza tiene medida válida y receta; toda receta cabe en su medida.
- [x] 2. `PlacementGrid`. Tests: encaje centrado, bordes, capas, objeto que cruza pared, soportes y dependientes.
- [x] 3. `LayoutMigration`. Tests: cercas y edificios no se mueven, la cabaña inicial queda cerrada en las esquinas, nada se pierde.
- [x] 4. `PieceBuilder`, `PlacementRules`, `BuildService` y `HouseService`.
- [x] 5. `PlacementController`, catálogo y barra.
- [x] 6. `./scripts/check.sh`, prueba en Play (ratón y táctil) y documentación.

## Casos a vigilar

- Partida antigua con paredes giradas a mano: ninguna pieza debe desaparecer.
- Posiciones no numéricas o enormes enviadas al servidor: se ignoran.
- Quitar una mesa con adornos encima: se reembolsa todo.
- Cerca junto a un cultivo: permitida en el borde, no por el medio.
- Camino quitado bajo un farol: no debe quedar una mancha de tierra.

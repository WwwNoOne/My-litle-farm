# Casa por cuartos enteros — diseño aprobado (2026-12-24)

**Objetivo.** Sustituir pisos, paredes, techos y barandas sueltos por cuartos enteros, con techo automático, selector de planta general y cámara de edición. Aprobado por el autor en conversación. La granja no cambia.

## Decisiones aprobadas

- **Cuartos** (piso, paredes y techo) y **Terrazas** (piso y baranda, sin techo), en seis medidas: 16×16, 24×24, 32×32, 24×16, 32×24 y 48×32.
- Los cuartos vecinos comparten **una** pared, con un paso abierto por defecto.
- Se toca un tramo de pared y se elige **Lisa, Ventana, Puerta o Arco**. Piso por cuarto: tablones o piedra.
- Techo único a cuatro aguas, automático; no se compra ni se coloca y se oculta al editar.
- Botones fijos de planta **1 · 2 · 3 · 4**. Un cuarto de arriba necesita cuartos debajo. La escalera abre sola el hueco.
- Cámara de edición: cuatro esquinas y vista desde arriba; el personaje se queda quieto.
- El botón Casa solo funciona dentro de `ZonaCasa_1`.
- Mover un cuarto lleva sus muebles. Quitarlo devuelve todo.

## Enfoques considerados

1. **Guardar solo los cuartos y calcular muros, cielos y techo (elegido).** Una sola fuente de verdad: es imposible dejar huecos o paredes dobles.
2. Que cada cuarto genere piezas sueltas como las de antes: reutiliza más código, pero al mover o unir cuartos quedarían paredes repetidas o huérfanas.
3. Modelos completos por cuarto: sencillo, pero sin unión entre cuartos ni techo para formas en L o T.

## Cómo funciona

- Todos los cuartos caen en la misma retícula de **8 studs** (`OffsetX = 1` módulo, la de la cabaña inicial). Por eso siempre encajan tramo con tramo.
- Un **tramo** de pared mide 8 studs. Clave: `{planta}:{V|H}:{gx},{gz}`. El perfil guarda `HouseWalls[clave] = estilo`; lo que falta es Lisa (muro) o Baranda.
- Entre dos terrazas no hay nada; entre terraza y cuarto hay muro; entre cuarto y vacío, muro exterior.
- Puerta y Arco no se permiten en un muro que da al vacío en pisos altos. Una baranda del primer piso puede quedar Abierta.
- Techo: altura = distancia al borde × 0.5, sobre las casillas de cuartos sin nada encima. Sirve para cualquier forma.
- Con un cuarto o terraza encima no se puede mover ni quitar el de abajo.
- Cambiar el estilo de pared o el piso es gratis: va incluido en el cuarto.

## Archivos

| Archivo | Responsabilidad |
|---|---|
| `shared/Core/HouseLayout.luau` | Muros, estilos, uniones, contenido, mover y quitar cuartos. Pura |
| `shared/Core/RoofMath.luau` | Techo a cuatro aguas y unión de casillas en rectángulos. Pura |
| `shared/Core/LayoutMigration.luau` | Partidas v2 → v3. Pura |
| `server/Modules/HouseShell.luau` | Construye muros, cielos, techo y pisos |
| `server/Services/HouseService.luau` | Remotes, guardado y movimiento de cuartos |
| `client/Controllers/HouseCameraController.luau` | Cámara de edición |
| `client/UI/HouseHud.luau` | Plantas, cámara y menú de estilo |

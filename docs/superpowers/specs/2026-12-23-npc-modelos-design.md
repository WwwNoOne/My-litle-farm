# Modelos de NPC — diseño aprobado (2026-12-23)

**Objetivo.** Crear la apariencia de los 22 NPC con sus atuendos A y B según [`NPC_VISUAL_DESIGN.md`](../../NPC_VISUAL_DESIGN.md).

**Fuera de alcance.** IA, rutinas, interacciones, diálogos y misiones. No se toca `src/`.

**Restricciones**
- Los cuerpos son `chica_v1`, `chica_v2`, `chico_v1`, `chico_v2` y `Chico_v3` de `Workspace`, elegidos por el autor. Sustituyen a las dos bases iniciales. No se modifican; se trabaja sobre copias.
- Se conservan el rig R15 y las animaciones de cada base.

**Enfoques considerados**
1. **Piezas del catálogo de Roblox sobre las bases (elegido).** Conserva cuerpos y animaciones. Los colores y prendas son los más parecidos disponibles, y las piezas dependen de sus creadores.
2. Generación con IA: cada NPC saldría con un cuerpo distinto.
3. Modelado en Blender: el más fiel, pero son 44 atuendos. Se reserva para piezas sin equivalente en el catálogo.

**Entregas**
1. Piloto: Mia, Lucas y Luna (`NPC_<Nombre>_A` y `NPC_<Nombre>_B`), con los ID de sus piezas guardados como atributos.
2. Revisión del autor.
3. Los otros 19 personajes, por grupos, tras su aprobación.

**Comprobación.** Capturas de frente y espalda, en reposo y al caminar, sin prendas que se atraviesen de forma visible.

## Cómo continuar

**Estado.** Los 44 atuendos están construidos y revisados por el autor (2026-12-24), con sus correcciones aplicadas. Todas las chicas usan `chica_v1`. El reparto de cuerpos y los grupos están en [`NPC_VISUAL_DESIGN.md`](../../NPC_VISUAL_DESIGN.md#8-producción-de-las-variantes).

**Proceso por grupo**
1. Buscar piezas con `AvatarEditorService:SearchCatalog` en modo Edit. El calzado y los rostros se venden como paquetes (`BundleType.Shoes` y `BundleType.DynamicHead`).
2. Elegirlas viendo sus miniaturas, añadir la receta a `assets/npcs/npc_builder.luau` y ejecutar el archivo en Studio. Reemplaza los modelos del mismo nombre; con `ONLY` se limita a los indicados y no se rehacen los aprobados.
3. Añadir una tarima por cada seis modelos y su Z en `ROWS`. La muestra está sobre `Workspace.NPC_place`, la zona que preparó el autor (X de 339 a 687, Z de −185 a −49). Las filas usan −76, −60, −92, −108, −124, −140, −156 y −172; la fila 8 tiene cuatro huecos libres.
4. Revisar de frente, de espalda y caminando. Borrar las copias de prueba, actualizar los documentos y pedir la aprobación del autor.

**Cuerpo robusto.** `Width = 1.2` en la receta amplía el ancho y el fondo.

**Aprendizajes**
- Si el tipo de accesorio no coincide con el del catálogo, la pieza no carga y no avisa.
- El calzado va antes que el pantalón, salvo las botas de goma con pantalón estrecho.
- El tinte multiplica la textura: funciona mejor sobre prendas blancas y no puede aclarar ni desaturar.
- Los gorros necesitan una escala de 1.1 a 1.2 y subir un poco para cubrir el cabello.
- Los delantales del catálogo son rígidos y quedan abultados; el autor los descartó para el Mercado y el grupo 3. El café de Luna A y Amelia A sí está aprobado; con falda recta debajo abulta menos que con pantalón.
- Usar cabezas de forma cúbica redondeada, como las de Moe o Lucas. Las de forma humana, con orejas, desentonan con el elenco.
- Mirar de cerca cada pieza: algunos cabellos traen una cara incrustada y algunas camisas, cruces o colgantes que no se ven en la miniatura.
- El buscador público (`catalog.roblox.com/v2/search/items/details`) devuelve piezas, tipos y paquetes sin pasar por Studio; con más de dos peticiones a la vez empieza a rechazarlas.
- Juzgar los rostros de frente y de cerca, sobre el modelo: la miniatura no muestra la separación de los ojos ni los dientes sueltos. Buscar por creador (`creatorTargetId`) da rostros del mismo estilo.
- Fijar `HipHeight` y desactivar `AutomaticScalingEnabled` antes de colocar el modelo. Con el escalado automático, Roblox puede dejarlo cerca de 0 al colocarlo o clonarlo, y el NPC se hunde al desanclarlo.
- `Push` adelanta un accesorio rígido y `Scale` admite un `Vector3`.
- Una prenda superior que va antes que el pantalón queda por dentro.
- La ropa en capas tarda unos segundos en ajustarse; una captura inmediata puede mostrarla suelta.
- Al devolver nombres del catálogo por MCP hay que quitar los caracteres no ASCII o no recortarlos: un carácter partido bloquea la respuesta hasta agotar el tiempo.
- Los rostros con cabeza `14618207727` usan maquillaje aparte; conviene elegir los que tienen ID propio.

**Piezas neutras para teñir o reutilizar**

| Pieza | ID |
|---|---|
| Camisa blanca remangada | 114587731826475 |
| Camisa blanca abotonada | 16141023678 |
| Camiseta blanca | 136121012730023 |
| Chaleco blanco con bolsillos | 79818107490803 |
| Pantalón beige con cinturón | 84686856958118 |
| Pantalón carbón | 82771586418021 |
| Delantal café | 12294385012 |
| Pañuelo para teñir | 126734861036373 |
| Gorra verde lisa | 81940141751750 |
| Vaqueros rectos | 112226869293470 |
| Cuello alto blanco | 16202732049 |

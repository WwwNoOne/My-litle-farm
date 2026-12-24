# Lista Maestra de Medidas

Medidas fijas, en studs, de todas las piezas de construcción de la granja y la casa. La fuente única es [`MeasureConfig.luau`](../src/shared/Config/MeasureConfig.luau); esta tabla es su copia para consulta. Un test falla si una pieza no declara una de estas medidas o si su forma provisional se sale de ella.

- El módulo base es de **4 studs**. Cultivos y caminos siguen en casillas de 8 × 8.
- **Paredes y cercas** van en la línea entre casillas: su fondo es solo el grosor.
- **Acostada** mide el doble de largo que la cúbica. La única excepción es la estructura grande (40 × 32).
- El **frente** de cada modelo mira a `-Z` y su base está en `Y = 0`. Los vehículos miran a `-X`.
- **Pieza nueva:** se añade al catálogo (`BuildConfig` o `HouseCatalogConfig`) con el `SizeId` que le toque, y su forma provisional a `PieceRecipes`.
- **Arte final:** un modelo llamado como el `ModelName` en `ReplicatedStorage.Assets.Buildings` (granja) o `Assets.House` (casa) reemplaza a la forma provisional.
- Una medida sin piezas está reservada. La categoría **Corral** no se muestra hasta V2.

## Granja

| Categoría | Medida (`SizeId`) | Tamaño | Ancho × fondo × alto | Piezas (`ModelName`) |
|---|---|---|---|---|
| Estructuras | `Estructura_P_Cubo` | Pequeño | 16 × 16 × 16 | Cobertizo (`Cobertizo_1`) |
| Estructuras | `Estructura_P_Largo` | Pequeño | 32 × 16 × 16 | Invernadero (`Invernadero_1`) |
| Estructuras | `Estructura_P_Alto` | Pequeño | 16 × 16 × 34 | Molino (`Molino_1`), Silo (`Silo_1`) |
| Estructuras | `Estructura_M_Cubo` | Mediano | 24 × 24 × 24 | Gallinero (`Gallinero_1`) |
| Estructuras | `Estructura_M_Largo` | Mediano | 48 × 24 × 24 | Establo (`Establo_1`) |
| Estructuras | `Estructura_G_Largo` | Grande | 40 × 32 × 24 | Granero (`Granero_1`), Garaje (`Garaje_1`) |
| Estructuras | `Estructura_G_Cubo` | Grande | 32 × 32 × 32 | — |
| Maquinaria | `Maquina_P_Cubo` | Pequeño | 8 × 8 × 8 | Compostador (`Compostador_1`) |
| Maquinaria | `Maquina_P_Largo` | Pequeño | 16 × 8 × 8 | Mesa de Empaque (`Empacadora_1`) |
| Maquinaria | `Maquina_M_Cubo` | Mediano | 12 × 12 × 12 | — |
| Maquinaria | `Maquina_M_Largo` | Mediano | 24 × 12 × 12 | — |
| Maquinaria | `Maquina_G_Cubo` | Grande | 16 × 16 × 16 | — |
| Maquinaria | `Maquina_G_Largo` | Grande | 32 × 16 × 16 | — |
| Vehículos | `Vehiculo_P` | Pequeño | 8 × 4 × 6 | Carrito Manual (`CarritoExterior_1`) |
| Vehículos | `Vehiculo_M` | Mediano | 16 × 8 × 10 | Tractor (`Tractor_1`), Pickup (`Pickup_1`), Remolque (`Remolque_1`) |
| Vehículos | `Vehiculo_G` | Grande | 24 × 12 × 14 | Camión (`Camion_1`), Carreta (`Carreta_1`) |
| Caminos | `Camino` | Único | 8 × 8 × 0.3 | Sendero Tierra (`CaminoTierra_1`), Baldosa Piedra (`CaminoPiedra_1`) |
| Cercas | `Cerca_Tramo` | Mediano | 8 × 0.9 × 4 | Cerca de Madera (`CercaGranja_1`) |
| Cercas | `Cerca_Puerta` | Mediano | 8 × 0.9 × 5 | Puerta de Madera (`PuertaCerca_1`) |
| Cercas | `Cerca_Porton` | Grande | 16 × 0.9 × 6 | Portón Vehículos (`PortonCerca_1`) |
| Lámparas | `Lampara_Baja` | Pequeño | 4 × 4 × 4 | Farol Bajo (`FarolBajo_1`) |
| Lámparas | `Lampara_Alta` | Grande | 4 × 4 × 12 | Farol de Jardín (`FarolExterior_1`) |
| Flores | `Flores_P` | Pequeño | 4 × 4 × 4 | Maceta Floral (`MacetaExterior_1`) |
| Flores | `Flores_M` | Mediano | 8 × 4 × 4 | Jardinera (`JardineraExterior_1`) |
| Flores | `Flores_G` | Grande | 8 × 8 × 6 | Macizo Floral (`MacizoFlores_1`) |
| Árboles y setos | `Seto` | Pequeño | 8 × 0.9 × 4 | Seto (`SetoJardin_1`) |
| Árboles y setos | `Arbol` | Grande | 8 × 8 × 24 | Árbol de Sombra (`ArbolSombra_1`) |
| Estanques | `Estanque_M` | Mediano | 16 × 16 × 2 | Estanque (`EstanquePequeno_1`) |
| Estanques | `Estanque_G` | Grande | 32 × 16 × 2 | Estanque Grande (`EstanqueGrande_1`) |
| Decoración | `Deco_P_Cubo` | Pequeño | 4 × 4 × 4 | Barril (`BarrilExterior_1`) |
| Decoración | `Deco_P_Alto` | Pequeño | 4 × 4 × 8 | Cartel (`CartelExterior_1`) |
| Decoración | `Deco_P_Largo` | Pequeño | 8 × 4 × 4 | Banco de Madera (`BancoExterior_1`) |
| Decoración | `Deco_M_Alto` | Mediano | 8 × 4 × 12 | Pérgola (`PergolaExterior_1`) |
| Decoración | `Deco_M_Cubo` | Mediano | 8 × 8 × 8 | Mesa de Picnic (`MesaPicnic_1`) |
| Decoración | `Deco_M_Largo` | Mediano | 16 × 8 × 8 | — |
| Decoración | `Deco_G_Cubo` | Grande | 16 × 16 × 16 | Fuente (`FuenteExterior_1`) |
| Decoración | `Deco_G_Largo` | Grande | 32 × 16 × 16 | — |
| Corral | `Corral_P` | Pequeño | 4 × 4 × 6 | — |
| Corral | `Corral_M` | Mediano | 8 × 4 × 4 | — |

## Casa

| Categoría | Medida (`SizeId`) | Tamaño | Ancho × fondo × alto | Piezas (`ModelName`) |
|---|---|---|---|---|
| Cuartos | `Cuarto_P_Cuadrado` | Pequeño | 16 × 16 × 12 | Cuarto (`Cuarto_P_Cuadrado_1`) |
| Cuartos | `Cuarto_P_Largo` | Pequeño | 24 × 16 × 12 | Cuarto Largo (`Cuarto_P_Largo_1`) |
| Cuartos | `Cuarto_M_Cuadrado` | Mediano | 24 × 24 × 12 | Cuarto (`Cuarto_M_Cuadrado_1`) |
| Cuartos | `Cuarto_M_Largo` | Mediano | 32 × 24 × 12 | Cuarto Largo (`Cuarto_M_Largo_1`) |
| Cuartos | `Cuarto_G_Cuadrado` | Grande | 32 × 32 × 12 | Cuarto (`Cuarto_G_Cuadrado_1`) |
| Cuartos | `Cuarto_G_Largo` | Grande | 48 × 32 × 12 | Cuarto Largo (`Cuarto_G_Largo_1`) |
| Terrazas | `Terraza_P_Cuadrado` | Pequeño | 16 × 16 × 4 | Terraza (`Terraza_P_Cuadrado_1`) |
| Terrazas | `Terraza_P_Largo` | Pequeño | 24 × 16 × 4 | Terraza Larga (`Terraza_P_Largo_1`) |
| Terrazas | `Terraza_M_Cuadrado` | Mediano | 24 × 24 × 4 | Terraza (`Terraza_M_Cuadrado_1`) |
| Terrazas | `Terraza_M_Largo` | Mediano | 32 × 24 × 4 | Terraza Larga (`Terraza_M_Largo_1`) |
| Terrazas | `Terraza_G_Cuadrado` | Grande | 32 × 32 × 4 | Terraza (`Terraza_G_Cuadrado_1`) |
| Terrazas | `Terraza_G_Largo` | Grande | 48 × 32 × 4 | Terraza Larga (`Terraza_G_Largo_1`) |
| *Automático* | `Muro` | Único | 8 × 1 × 12 | Lisa, Ventana, Puerta y Arco; no se compra |
| *Automático* | `Baranda` | Único | 8 × 1 × 4 | Baranda y Abierto; no se compra |
| Escaleras | `Escalera` | Único | 4 × 12 × 12 | Escalera (`EscaleraCasa_1`) |
| Muebles | `Mueble_P` | Pequeño | 4 × 4 × 6 | Sillón Cozy (`SillonCasa_1`) |
| Muebles | `Mueble_M` | Mediano | 8 × 4 × 8 | Sofá de Madera (`SofaCasa_1`), Cocina Rústica (`CocinaCasa_1`), Estantería (`EstanteriaCasa_1`), Tablero Tareas (`TableroCasa_1`) |
| Muebles | `Mueble_M_Alto` | Mediano | 8 × 4 × 11 | Armario (`ArmarioCasa_1`), Chimenea (`ChimeneaCasa_1`) |
| Muebles | `Mueble_G` | Grande | 8 × 8 × 8 | Mesa Comedor (`MesaComedor_1`), Cama Cozy (`CamaCasa_1`) |
| Muebles | `Mueble_G_Largo` | Grande | 12 × 8 × 8 | Mesa Larga (`MesaLarga_1`) |
| Lámparas | `Lampara_Pared` | Pequeño | 2 × 1 × 3 | Aplique (`LamparaPared_1`) |
| Lámparas | `Lampara_Techo` | Mediano | 4 × 4 × 4 | Lámpara Techo (`LamparaTecho_1`) |
| Lámparas | `Lampara_Pie` | Mediano | 4 × 4 × 8 | Lámpara Pie (`LamparaCasa_1`) |
| Alfombras | `Alfombra_M` | Mediano | 8 × 8 × 0.2 | Alfombra (`AlfombraCasa_1`) |
| Alfombras | `Alfombra_G` | Grande | 12 × 8 × 0.2 | Alfombra Grande (`AlfombraGrande_1`) |
| Plantas | `Planta` | Pequeño | 4 × 4 × 6 | Planta Maceta (`PlantaCasa_1`) |
| Adornos de mesa | `Adorno_Mesa` | Pequeño | 2 × 2 × 2 | Jarrón (`JarronMesa_1`), Frutero (`FruteroMesa_1`), Trofeo (`TrofeoMesa_1`) |
| Adornos de pared | `Adorno_Pared` | Pequeño | 4 × 0.5 × 4 | Cuadro (`CuadroCasa_1`) |

### Cuartos y terrazas

- Encajan cada **8 studs**. Dos cuartos pegados comparten una sola pared, con un arco abierto entre ellos.
- Las paredes, barandas, techos interiores y tejado se deducen de los cuartos (`HouseLayout`, `RoofMath`); no son piezas del catálogo.
- El tejado es a cuatro aguas y sube **2 studs** por cada módulo de 4 que se aleja del borde.
- Cada planta mide **12 studs**. Un cuarto de arriba necesita cuartos debajo en toda su huella.

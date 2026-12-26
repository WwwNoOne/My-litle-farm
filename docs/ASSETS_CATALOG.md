# Catálogo de Assets 3D (`docs/ASSETS_CATALOG.md`)

Registro oficial de piezas placeholder (`Part` / `Model`) usadas durante la programación y el greybox por **Antigravity (`Agy`)**, para que después otro agente de arte/modelado 3D (Blender) reemplace cada pieza por su modelo final sin romper el código ni el layout.

---

## Convención de Nombres y Formato

- **Nombre en Studio / código:** `NombreGeneral_id` (ej. `Arbol_1`, `Arbol_2`, `Escombro_1`, `Puente_1`).
- **Formato por entrada:**
  - **`NombreGeneral_id`** — Medidas | Tipo / objeto | Requisitos adicionales (rigs, animaciones, colisión, puntos de interacción) | Descripción visual *(breve durante el MVP; se detallará mejor cuando el juego ya funcione)*.

---

## Valle de la Estrella · primer lote de entorno

[Concepto aprobado](references/valle-arte-aprobado.png) · [Huerta en Studio](references/ValleHuerta.jpg) · [Bosque](references/ValleBosque.jpg) · [Plaza](references/VallePlaza.jpg) · [Prueba de Blender](../assets/blender/Prado.png)

- [Valle.blend](../assets/blender/Valle.blend) y [Valle.glb](../assets/exports/Valle.glb) contienen 15 mallas con una paleta UV de 128 × 256 compartida. [Valle.json](../assets/exports/Valle.json) registra dimensiones en studs, centros y triángulos. Regenerar con Blender 5 en segundo plano mediante `blender -b --factory-startup --python-exit-code 1 -P assets/blender/valle.py -P assets/blender/preview.py`.
- Se integró el [modelo aprobado](../assets/uploads.json) `rbxassetid://78668420562387` con la textura `rbxassetid://112671041095044`. El paquete vinculado se conserva en `ServerStorage.Valle`. Las 15 plantillas de `ServerStorage.ValleArte` corrigen la conversión de 0,28 metros por stud, la orientación y el tinte. Son copias locales. Actualizar el paquete no actualiza el montaje.
- Para reproducirlo en el Place base, insertar el modelo como `ServerStorage.Valle`. Ejecutar en Edit [import](../assets/environment/import.luau), [dress](../assets/environment/dress.luau), [perimeter](../assets/environment/perimeter.luau) y [town](../assets/environment/town.luau) en ese orden. No se ejecutan en partida. Los originales se conservan en `ServerStorage.ValleOriginales`. La alternativa [native](../assets/environment/native.luau) solo se utiliza en ausencia de `ValleArte`.
- El montaje contiene 772 instancias de las 15 mallas. Hay 284 en vegetación, 60 en escombros, 308 en el bosque y 120 en jardines. Las medidas de la plantilla de pinar son 68,07 × 52,93 × 33,62 studs. En la huerta los manzanos ocupan 12 × 16 × 12 studs, con tres manzanas independientes. Los seis montones mixtos conservan sus tablones.
- `Workspace.BosquePerimetral` agrupa 83 tramos de pinar en la granja y 48 en el pueblo. Cada pinar reúne ocho árboles. Las 28 barreras persistentes cubren también el mar y dejan ambos puntos de viaje dentro del mapa. La niebla comienza a 72 studs. `Pueblo_Central.JardinesValle` contiene 30 jardines.
- La limpieza en la parcela se guarda por identificador en `ClearedDebris`. Se respetan la reserva del árbol mágico, las zonas protegidas de la grilla, la mina, la cantera, el muelle y la isla. La numeración histórica incluye huecos. En Play se registraron 55 árboles con Hacha, 58 plantas con Pala y 75 pinos renovables.

## Aldea · segundo lote (edificios, casa, construcción, cultivos e infraestructura)

[Lote en Blender](../assets/blender/Aldea.png) · [Plaza](references/AldeaPlaza.jpg) · [Casa de prueba](references/AldeaCasa.jpg) · [Cascada](references/ValleCascada.jpg) · [Playa](references/VallePlaya.jpg)

- [Aldea.glb](../assets/exports/Aldea.glb) contiene 100 mallas con una paleta compartida. Modelo `rbxassetid://99495854469815`, textura `rbxassetid://121334944622668`. Medidas en [Aldea.json](../assets/exports/Aldea.json). Se genera con `lune run assets/blender/recipes` y después [aldea.py](../assets/blender/aldea.py) en Blender.
- **Giro del importador:** Roblox importa estas mallas giradas 180°. [aldea.luau](../assets/environment/aldea.luau) lo corrige en `ServerStorage.AldeaArte`. Toda copia debe conservar la rotación de su plantilla.
- Orden de montaje en Edit, después del lote Valle: insertar el modelo como `ServerStorage.Aldea`, ejecutar [aldea](../assets/environment/aldea.luau) (recibe `Aldea.json` como tabla), [village](../assets/environment/village.luau) y [water](../assets/environment/water.luau).
- `ReplicatedStorage.Assets` recibe `House` (39), `Buildings` (36) y `Crops` (31). El juego los usa automáticamente en lugar de las formas provisionales.
- En el mapa, cada estructura guarda su arte en una carpeta `ArteAldea`. Las piezas originales siguen debajo, invisibles, como colisión. Las copias de respaldo están en `ServerStorage.AldeaOriginales`.
- **Agua:** `Workspace.AguaValle`, con planos sin colisión en Y = 38, 18 y 0, tres cascadas de 20 studs y una caída a la playa. La malla `Cascada` del lote no se usa porque su patrón parecía una tela a cuadros.

## Cordillera, vida del pueblo y arboleda

[Cordillera](references/CordilleraMina.jpg) · [Garganta de la cascada](references/CordilleraCascada.jpg) · [Pueblo](references/PuebloVista.jpg) · [Lote Árboles](../assets/blender/Arboles.png)

- **Cordillera:** [mountains](../assets/environment/mountains.luau) eleva el norte de la granja (Z < 146) hasta unos 238 studs, con escalones biselados, repisas verdes y nieve. No cambia la mina, la vía ni las cascadas. El terreno original está en `ServerStorage.MontanasOriginales`.
- **Pueblo:** [townlife](../assets/environment/townlife.luau) crea `Pueblo_Central.VidaPueblo` y pinta los caminos. El suelo original está en `ServerStorage.PuebloSueloOriginal`.
- **Granja:** [grove](../assets/environment/grove.luau) crea `Parcela_Capa3_Vegetacion.ArboledaNueva` con modelos retirables numerados desde 101. Respeta cultivos previstos, casa, carga, cantera y claro mágico. La partida guarda los retirados por nombre, así que no se debe cambiar la semilla después de publicar.
- **Lote Árboles:** [Arboles.glb](../assets/exports/Arboles.glb), generado por [arboles.py](../assets/blender/arboles.py). Son 19 mallas: cerezo, abedul, sauce y 16 versiones ligeras. Modelo `rbxassetid://103119866454383`, textura `rbxassetid://88052966754805`. [arboles](../assets/environment/arboles.luau) cambia las mallas pesadas en el mapa y en `ReplicatedStorage.Assets`.
- **Rendimiento:** [optimize](../assets/environment/optimize.luau) quita la sombra a las piezas bajas y fija `StreamingTargetRadius` en 704.
- **Lote Mágico:** [Magico.glb](../assets/exports/Magico.glb), generado por [magico.py](../assets/blender/magico.py) según [arbol_magico.jpeg](references/arbol_magico.jpeg). Son 15 mallas. Modelo `rbxassetid://117771038573175`. Gema, sombrero, láminas y motas no llevan textura: se tiñen con `MeshPart.Color`.
- **Claro del Árbol Mágico:** [magico](../assets/environment/magico.luau) talla el estanque, la rampa y el sendero, y monta el árbol, los hongos, el bosque antiguo y a Flora. El terreno anterior está en `ServerStorage.ClaroOriginal`. El ambiente al entrar lo pone `MagicForestController`.
- Orden: `mountains` → insertar el lote como `ServerStorage.Arboles` → `arboles` → `townlife` → `grove` → insertar `ServerStorage.Magico` → `magico` → `optimize` → `road`. Si se repite `aldea`, `dress`, `town`, `perimeter`, `village` o `mountains`, hay que repetir también `arboles` y `optimize`. `road` va siempre al final: `perimeter` y `townlife` vuelven a cerrar o tapar el camino.

## Árboles

*(Capa 3 — `Workspace.Parcela_Capa3_Vegetacion`)*

- **`ArbolMagico_1`**: Medidas `73 × 62 × 77 studs` | Árbol mágico central de mejoras en `BosqueHongos_1` | Requisitos: protegido (no talable), 4 nodos de ramas diferenciables (`MagicNode_Cultivos`, `MagicNode_Restauracion`, `MagicNode_Animales`, `MagicNode_Exploracion`) que escalan brillo/tamaño y actualizan atributos `BranchProgress_<Rama>` (`0..1`) + `TotalUpgradeLevels` + `PointLight` en runtime (`MagicTreeService`), raíces visibles, interacción por clic directo (`TapHitbox`) y `ProximityPrompt` (`Ver Mejoras`) | Descripción visual: roble gigante con raíces arqueadas sobre el estanque, musgo, lianas y 32 frutos de luz: 4 mayores (`MagicNode_<Rama>`, los lee `MagicTreeService`) y 28 menores (`OrbeRama`, atributos `Rama` y `Orden`) que se encienden con las mejoras.
- **`Manzano_1` a `Manzano_9`** (huerta) y **`Manzano_10` a `Manzano_24`** (silvestres dispersos en `ManzanosSilvestres`): Medidas `11.5–12 × 15–16 × 11.5–12 studs` | Árboles frutales de manzanas (`ResourceType = "FruitTree"`) | Requisitos: colisión solo en tronco, `TapHitbox` amplio (clic/toque al árbol completo, sin `ProximityPrompt`), 3 `FrutaManzana_*` recolectables que caen y flotan hacia el jugador y regeneran por ciclo; retiro deliberado solo con Hacha | Descripción visual: manzano redondeado de copa verde cálida con manzanas rojas (detallar en fase de Arte).
- **`ArbolTalable_1` a `ArbolTalable_25`** (`ManchaBosque_1..5`) y **`ArbolTalable_26` a `ArbolTalable_75`** (`ArbolesDispersos`): Medidas en 3 tamaños (`Pequeño` 0.82× / `10` golpes, `Mediano` 1.0× / `12` golpes, `Grande` 1.24× / `15` golpes, base `11 × 22 × 11 studs`) | Árboles renovables talables (`ResourceType = "ChoppableTree"`) | Requisitos: colisión solo en tronco, `TapHitbox` amplio (tala automática con Hacha dentro del grupo `Mano ↔ Hacha ↔ Pico ↔ Rastrillo`), 4 etapas visuales (`Tocón` → `Brote` → `Joven` → `Adulto`), regeneración controlada por tiempo, entrega Madera + `Semilla de Pino`, retiro permanente del tocón solo con Pala | Descripción visual: conífera/pino por capas que lo distingue visualmente de los árboles decorativos (detallar en fase de Arte).
- **`ArbolDecorativo_1` a `ArbolDecorativo_32`**: Medidas `13 × 21 × 13 studs` | Árboles frondosos retirables con Hacha salvo en zonas fijas | Colisión solo en tronco | Descripción visual: árbol frondoso redondeado de paisaje (detallar en fase de Arte).
- **`PalmeraPlaya_1` a `PalmeraPlaya_4`**: Medidas `12 × 16 × 12 studs` | Palmeras costeras retirables con Hacha salvo en zonas fijas | Colisión solo en tronco | Descripción visual: palmera inclinada con 5 frondas (detallar en fase de Arte).

## Cultivos y Plantas

*(Capa 3 — vegetación silvestre recolectable, hongos y ornamentos; los cultivos sembrables usan `CropConfig.luau` + hook `ReplicatedStorage.Assets.Crops/<ModelPrefix>_<Stage>`)*

- **`HongoGigante_1` a `HongoGigante_6`**: Medidas de `10` a `17 studs` de alto | Hongos gigantes decorativos en `BosqueHongos_1` | Requisitos: protegidos, colisión solo en tallo | Descripción visual: sombrero turquesa, azul, magenta, naranja o violeta con motas claras y láminas luminosas.
- **`HongoLuminoso_1` a `HongoLuminoso_8`**: Medidas `3.4 × 3.5 × 3.4 studs` | Hongos luminosos recolectables (`ItemId = "MagicEssence"`) en `BosqueHongos_1` | Requisitos: `CanCollide = false`, `Respawnable = true`, clic directo con `TapHitbox` | Descripción visual: grupo de tres hongos cian luminosos.
- **`ArbustoBayas_1` a `ArbustoBayas_15`**: Medidas `5.5 × 4.2 × 5.5 studs` (3 por cada `ManchaBosque_1..5`) | Arbustos silvestres de bayas (`ItemId = "WildBerry"`) | Requisitos: `CanCollide = false`, `Respawnable = true`, clic directo al arbusto completo con `TapHitbox` (las bayas flotan una por una al jugador) | Descripción visual: arbusto redondeado con frutos rojos/rosados (detallar en fase de Arte).
- **`PlantaSilvestre_1` a `PlantaSilvestre_15`**: Medidas `3.2 × 3.0 × 3.2 studs` (3 por cada `ManchaBosque_1..5`) | Hierbas/plantas silvestres recolectables (`ItemId = "WildHerb"`) | Requisitos: `CanCollide = false`, `Respawnable = true`, clic directo con `TapHitbox` | Descripción visual: mata verde con flor dorada (detallar en fase de Arte).
- **`ArbustoDecorativo_1` a `ArbustoDecorativo_16`** y **`FlorDecorativa_1` a `FlorDecorativa_18`**: Medidas `4–5 studs` | Vegetación retirable con Pala fuera de zonas fijas | `CanCollide = false` | Descripción visual: arbustos bajos y grupos de flores de colores cálidos (detallar en fase de Arte).

## Estructuras Fijas de la Parcela (Capa 2)

*(Capa 2 — `Workspace.Parcela_Capa2_Estructuras`. Nota: la casa inicial es ahora 100% modular en `Parcela_Casa_Interior` y `Granero`/`Molino`/`Silo`/`Gallinero`/cercas exteriores se construyen desde el Modo Construcción en `Parcela_Construcciones`.)*

### Edificios Fijos (`Edificios/`)
- **`CabanaMina_1`**: Medidas `28 × 18 × 20 studs` | Cabaña de la zona minera (Terraza Alta `Y = 42`) | Requisitos: colisión exterior, entrada orientada al sur | Descripción visual: cabaña rústica de madera oscura (detallar en fase de Arte).
- **`EntradaMina_1`**: Medidas `18 × 16 × 10 studs` | Portal de entrada a la mina empotrado en el muro de `Y = 62` | Requisitos: punto de interacción / futuro TP de mina | Descripción visual: marco de vigas de madera y boca oscura en la roca (detallar en fase de Arte).
- **`CabanaPlaya_1`**: Medidas `26 × 18 × 20 studs` | Cabaña pesquera de playa (`Y = 2`) | Requisitos: alineada con la entrada del muelle | Descripción visual: caseta costera clara con techo azul (detallar en fase de Arte).

### Puentes (`Puentes/`)
- **`Puente_1`**: Medidas `96 × 5 × 14 studs` | Puente madera Río Oeste norte | Requisitos: tablero transitable (`Y = 22`), barandales laterales y pilotes hasta cauce | Descripción visual: puente rústico de tablones (detallar en fase de Arte).
- **`Puente_2`**: Medidas `110 × 5 × 14 studs` | Puente Isla Central ↔ Orilla Este | Requisitos: tablero transitable (`Y = 22`), barandales y pilotes | Descripción visual: puente rústico de tablones (detallar en fase de Arte).
- **`Puente_3`**: Medidas `98 × 5 × 14 studs` | Puente Granja Oeste ↔ Isla Central | Requisitos: tablero transitable (`Y = 22`), barandales y pilotes | Descripción visual: puente rústico de tablones (detallar en fase de Arte).
- **`Puente_4`**: Medidas `98 × 5 × 14 studs` | Puente horizontal (`Y = 22`) cruzando el cañón sur del Río Oeste sobre la playa | Requisitos: tablero horizontal transitable, barandales y pilotes anclados hasta el cauce (`-12`) | Descripción visual: puente rústico de tablones (detallar en fase de Arte).
- **`Puente_5`**: Medidas `90 × 5 × 14 studs` | Puente Río Este Norte | Requisitos: tablero transitable (`Y = 22`), barandales y pilotes | Descripción visual: puente rústico de tablones (detallar en fase de Arte).
- **`Puente_6`**: Medidas `90 × 5 × 14 studs` | Puente Río Este Sur | Requisitos: tablero transitable (`Y = 22`), barandales y pilotes | Descripción visual: puente rústico de tablones (detallar en fase de Arte).

### Escaleras y Rampas (`EscalerasYRampas/` — 6 rampas reparables)
- **`Escalera_1` y `Escalera_2`**: Medidas `28 × 20 × 56 studs` | Rampas de piedra con bordillos (`Y = 22 ↔ 42`) hacia Terraza Alta | Requisitos: colisión continua tipo rampa (sin trabar avatar), reparables en runtime mediante `RepairConfig` | Descripción visual: escalinata/rampa de piedra con bordillo de madera (detallar en fase de Arte).
- **`Escalera_3`**: Medidas `28 × 20 × 52 studs` | Rampa hacia Colinas Verdes (`Y = 22 ↔ 42`) | Requisitos: colisión continua caminable, reparable en runtime | Descripción visual: igual a `Escalera_1` (detallar en fase de Arte).
- **`Escalera_4` y `Escalera_5`**: Medidas `28 × 20 × 62 studs` | Rampas Valle (`Y = 22`) ↔ Playa (`Y = 2`) | Requisitos: colisión continua caminable, reparables en runtime | Descripción visual: rampa/escalinata costera de piedra y madera (detallar en fase de Arte).
- **`Escalera_6`**: Medidas `29.8 × 5.9 × 63.4 studs` en `(100, 32.9, 353.8)` | Rampa de madera/piedra hacia Lago Superior | Requisitos: transitable, reparable en runtime mediante `RepairConfig` | Descripción visual: rampa rústica del mismo estilo que `Escalera_1..5` (detallar en fase de Arte).

### Ferrocarril y Muelles (`Ferrocarril/` y `Muelles/`)
- **`ViaTren_1`**: Medidas `716 × 1 × 11 studs` (`X = 740..1456`, `Z = 222`, `Y = 42`) | Vía férrea continua Este-Oeste desde `EntradaMina_1` hasta `TunelTren_1` | Requisitos: durmientes y balasto `CanCollide = false` para caminar fluido | Descripción visual: rieles metálicos sobre durmientes y balasto de grava (detallar en fase de Arte).
- **`TopeTren_1`**: Medidas `5 × 4.5 × 11 studs` | Tope ferroviario al extremo oeste (`X = 739`) | Requisitos: colisión sólida | Descripción visual: viga de madera con soportes metálicos (detallar en fase de Arte).
- **`VagonMina_1`**: Medidas `10 × 6 × 6.5 studs` | Vagón minero sobre las vías cerca de `CabanaMina_1` | Requisitos: prop/futuro elemento interactivo de minería | Descripción visual: vagón metálico con mineral (detallar en fase de Arte).
- **`PuenteTren_1`**: Medidas `92 × 32 × 16 studs` | Puente ferroviario sobre cañón del Río Este | Requisitos: arco inferior despejado para paso del río custom | Descripción visual: viaducto de piedra con arco (detallar en fase de Arte).
- **`PuenteTren_2`**: Medidas `260 × 24 × 15 studs` | Viaducto de piedra este sobre el borde norte de `Cantera_1` conectando con `TunelTren_1` | Requisitos: pilares asentados en el terreno, sin vías flotantes | Descripción visual: viaducto de piedra con pilares (detallar en fase de Arte).
- **`TunelTren_1`**: Medidas `14 × 18 × 22 studs` | Boca de túnel ferroviario empotrada en roca cúbica al borde este (`X = 1450`) | Requisitos: boca alineada hacia `-X` con `ViaTren_1` | Descripción visual: arco de piedra con interior oscuro incrustado en la montaña (detallar en fase de Arte).
- **`MuelleLago_1`**: Medidas `14 × 16 × 24 studs` | Muelle pequeño de pesca en Lago Superior (`Y = 42`) | Requisitos: plataforma transitable y pilotes al fondo | Descripción visual: muelle rústico de madera (detallar en fase de Arte).
- **`MuellePlaya_1`**: Medidas `38 × 18 × 82 studs` (en forma de T) | Muelle principal de playa (`Y = 4.5`) | Requisitos: rampa desde arena (`Y = 2`), plataforma transitable, pilotes hasta `-12` | Descripción visual: muelle costero de tablones (detallar en fase de Arte).
- **`Bote_1`**: Medidas `16 × 14 × 8 studs` | Bote amarrado junto a `MuellePlaya_1` | Requisitos: decorativo / futuro prop de pesca | Descripción visual: bote de madera con mástil pequeño (detallar en fase de Arte).

## Props y Señalización

- **`CercaGranja_1`**: Altura `3.8 studs`, tramos modulares | Cerca fija del perímetro de `ZonaCasa_1` (las demás cercas se colocan desde el Modo Construcción) | Requisitos: colisión en vallas, pasos abiertos de `≥ 16 studs` | Descripción visual: cerca baja de postes y travesaños de madera (detallar en fase de Arte).
- **`LetreroPueblo_1`**: Letrero de `3 × 8 × 9 studs` en `Workspace.Salida` que señala el camino al pueblo | Sin interacción | Descripción visual: poste y letrero de madera rústico.
- **`CaminoPueblo`**: Camino de tierra de unos `350 studs` (`X = -140..-486`), con 18 studs de tierra, orillas de césped, 9 faroles, pinares y barreras invisibles a ambos lados. Lo crea [road](../assets/environment/road.luau). Los portales y piezas retiradas están en `ServerStorage.CaminoOriginales`.

## Personajes y Criaturas

*(El diseño visual y vestuario de los 22 NPC R15 se documenta en [`docs/NPC_VISUAL_DESIGN.md`](NPC_VISUAL_DESIGN.md) y [`docs/NPCS.md`](NPCS.md); los animales V2 se registrarán al iniciar su implementación.)*

### Modelos de NPC (`Workspace.NPC_Modelos`) — en producción por grupos

- **`NPC_Mia_A`, `NPC_Mia_B`, `NPC_Lucas_A`, `NPC_Lucas_B`, `NPC_Luna_A`, `NPC_Luna_B`**: un modelo R15 por atuendo, creados sobre los cuerpos `chica_v1` (Mia y Luna) y `chico_v1` (Lucas) con piezas del catálogo de Roblox. Aprobados | Solo apariencia: sin IA, interacciones ni misiones | Fichas en [`NPC_VISUAL_DESIGN.md`](NPC_VISUAL_DESIGN.md).
- **`NPC_Gabriel_A`, `NPC_Gabriel_B`, `NPC_Santiago_A`, `NPC_Santiago_B`** (`chico_v2`) y **`NPC_Manolin_A`, `NPC_Manolin_B`** (`Chico_v3`): grupo 1, aprobado.
- **`NPC_Claudia_A`, `NPC_Claudia_B`** (`chica_v1`), **`NPC_Moe_A`, `NPC_Moe_B`, `NPC_Larry_A`, `NPC_Larry_B`** (`chico_v2`) y **`NPC_Curly_A`, `NPC_Curly_B`** (`Chico_v3`): grupo 2, aprobado. En `TarimaMuestra_3` y `TarimaMuestra_4`. Toda la muestra está sobre `Workspace.NPC_place`.
- **`NPC_Alfred_A/B`, `NPC_MeiWei_A/B`, `NPC_Lucien_A/B`** (`chico_v1`), **`NPC_Juan_A/B`, `NPC_ChenBao_A/B`, `NPC_Victor_A/B`** (`chico_v2` robusto) y **`NPC_Sara_A/B`** (`chica_v1`): grupo 3, aprobado. En `TarimaMuestra_4`, `TarimaMuestra_5` y `TarimaMuestra_6`.
- **`NPC_Amelia_A/B`, `NPC_Sofia_A/B`, `NPC_Madeline_A/B`, `NPC_Flora_A/B`** (`chica_v1`) y **`NPC_Nicolas_A/B`** (`Chico_v3`): grupo 4, aprobado. En `TarimaMuestra_6`, `TarimaMuestra_7` y `TarimaMuestra_8`.
- **Origen de las piezas:** los ID y tintes están en [`assets/npcs/npc_builder.luau`](../assets/npcs/npc_builder.luau) y en los atributos `Cabeza` y `Piezas` de cada modelo. Las piezas pertenecen a sus creadores del catálogo.
- **`TarimaMuestra_1` a `TarimaMuestra_8`**: plataformas temporales para revisar los modelos. Retirarlas al colocar a los personajes en sus lugares definitivos.

---

## Guías Invisibles de Terreno — Valle de la Estrella (`Workspace.ValleEstrella_Capa1_Referencias`)

El mapa base aprobado es **`Valle de la Estrella`** (`1472 × 880 studs`, terrazas cúbicas de `20 studs`, grilla `8 × 8` exterior y `4 × 4` en `ZonaCasa_1`). Las placas de referencia de zonas fijas (`ZonaCasa_1`, `ZonaCarga_1`, `BosqueHongos_1`, `IslaCentral_1`, `EntradaMina_1`, `Cantera_1`, `PlayaMuelle_1`) se conservan transparentes (`Transparency = 1`, `CanQuery = false`) como guía de coordenadas y protección `NoBuildZones`. *(El borrador descartado `960 × 768` fue reemplazado completamente por este mapa).*

---

## Agua Custom — Fase de Arte (primera versión colocada; falta animar la corriente y la espuma de orilla)

Por decisión de diseño, los cauces de ríos, lagos, cascadas y océano del terreno (`Workspace.Terrain`) se dejan **vacíos (sin agua voxel)** para colocar agua custom estilizada en la etapa de Arte:

- **`AguaOceano_1`**: Cuenca sur (`Y = 0` línea de playa, fondo `-12`) | Superficie de mar custom | Requisitos: sin colisión sólida o zona de nado/límite, shader/textura estilizada con espuma en orilla curva | Descripción visual: mar turquesa estilizado (detallar en fase de Arte).
- **`AguaRioOeste_1` y `AguaRioEste_1`**: Cauces curvos (`44` y `40 studs` ancho, profundidad `12 studs` bajo terraza) | Ríos del valle (`Y ≈ 16–18` en valle, `Y ≈ 36–38` en terraza alta) | Requisitos: adaptarse a curvas y cascadas entre niveles de `20 studs` | Descripción visual: agua estilizada con corriente animada (detallar en fase de Arte).
- **`AguaLagoSuperior_1`, `AguaEstanqueNorte_1` y `AguaLagoCentral_1`**: Cuencas excavadas (`12 studs` prof.) | Lagos y estanques | Requisitos: borde suave alrededor de `IslaCentral_1` | Descripción visual: agua clara estilo diorama (detallar en fase de Arte).
- **`AguaCascada_1`, `AguaCascada_2` y `AguaCascada_3`**: Saltos verticales de `20 studs` (NW, Lago Superior → Valle, y Río Este) | Cascadas custom | Requisitos: malla + partículas/espuma en base | Descripción visual: cascadas estilizadas (detallar en fase de Arte).

---

## Capa 4 — Obstáculos Iniciales de Limpieza (`Workspace.Parcela_Capa4_Escombros`) y Barricadas de Reparación

- **`Maleza_1`..`Maleza_14`**: ~`5 × 2.8 × 5 studs` (con `TapHitbox` `6.4 × 5.5 × 6.4`) | Maleza limpiable (`DebrisType = Maleza`) | Requisitos: `CanCollide = false`, limpieza permanente dentro del grupo automático (`1` golpe), suelta monedas + `Fiber` | Descripción visual: matojo irregular de hierba silvestre (detallar en fase de Arte).
- **`Hojas_1`..`Hojas_12`**: ~`5.4 × 0.8 × 5.0 studs` (con `TapHitbox` `6.6 × 5.0 × 6.6`) | Montón de hojas (`DebrisType = Hojas`) | Requisitos: `CanCollide = false`, limpieza permanente con Rastrillo dentro del grupo automático (`1` golpe), suelta monedas + `Fiber` | Descripción visual: hojas secas ocres/otoñales agrupadas en el suelo (detallar en fase de Arte).
- **`Ramas_1`..`Ramas_10`**: ~`5.2 × 0.9 × 4.2 studs` (con `TapHitbox` `6.5 × 5.0 × 6.5`) | Ramas caídas (`DebrisType = Ramas`) | Requisitos: `CanCollide = false`, limpieza permanente dentro del grupo automático (`1` golpe), suelta monedas + Madera | Descripción visual: ramas secas cruzadas sobre el pasto (detallar en fase de Arte).
- **`Tronco_1`..`Tronco_8`**: ~`8.2 × 2.6 × 2.6 studs` (con `TapHitbox` `9.0 × 6.0 × 6.5`) | Tronco caído con musgo (`DebrisType = Tronco`) | Requisitos: `CanCollide = true`, limpieza permanente con Hacha dentro del grupo automático (`10–12` golpes según tamaño), suelta monedas + Madera | Descripción visual: tronco derribado con parches de musgo (detallar en fase de Arte).
- **`Piedra_1`..`Piedra_10`**: ~`5.5 × 3.2 × 4.5 studs` (con `TapHitbox` `7.2 × 6.0 × 7.2`) | Roca de granja (`DebrisType = Piedra`) | Requisitos: `CanCollide = true`, limpieza permanente con Pico dentro del grupo automático (`10–12` golpes según tamaño), suelta monedas + Piedra | Descripción visual: grupo de rocas redondeadas grises/pizarra (detallar en fase de Arte).
- **`Escombro_1`..`Escombro_6`**: ~`6.0 × 2.8 × 5.0 studs` (con `TapHitbox` `8.2 × 6.2 × 8.2`) | Montón mixto de escombros (`DebrisType = Escombro`) | Requisitos: `CanCollide = true`, limpieza permanente con Pico dentro del grupo automático (`15` golpes), suelta monedas + Madera + Piedra | Descripción visual: piedras rotas y tablones viejos apilados (detallar en fase de Arte).
- **Piezas de Modo Construcción (`Workspace.Parcela_Construcciones` en runtime, hook `ReplicatedStorage.Assets.Buildings/<ModelName>`):** 36 piezas en 10 categorías. Nombre de modelo y medida exacta de cada una en [MEASURES.md](MEASURES.md). Todas tienen forma provisional en `PieceRecipes.luau` y admiten reemplazo automático por modelos Blender en fase de Arte.
- **Requisitos de Animación y VFX para el Agente de Arte (Construcción y Reparación):**
  - **Materiales saliendo del jugador:** Al construir un prefabricado (`Granero`, `Gallinero`, `Molino`, `Silo`, cercas, caminos, decoración) o reparar un puente/rampa, los materiales gastados (tablones de madera, piedras, monedas) deben **salir físicamente en arco desde el jugador hacia el sitio de la obra**.
  - **Animación de armado progresivo:** La estructura no aparece de golpe en la versión final — debe tener una **animación de armado cozy** (piezas ensamblándose / escala elástica con nube suave de polvo y destello final + sonido de madera/piedra encajando). Preparar los modelos Blender en sub-grupos lógicos (base, paredes, techo/detalles) facilita animar el armado por fases.

---

## Pueblo Central — Greybox (`Workspace.Pueblo_Central`, ref. `docs/references/pueblo.jpeg`)

Ubicado en `X = -1120..-480, Z = 80..720` (unido a `Valle de la Estrella` por `CaminoPueblo`). Cauce de río y lago norte excavados vacíos para agua custom en fase de Arte.

- **`PlazaCentral_1` y `FuentePlaza_1`**: `124 × 0.6 × 124 studs` + fuente circular `22 studs` con pilar/estatua central, 4 jardineras con árboles y 4 faroles con `PointLight` | Plaza empedrada central | Requisitos: transitable, faroles nocturnos | Descripción visual: plaza acogedora con fuente clásica y bancas (detallar en fase de Arte).
- **`Mercado_1`** (ACTIVO V1 — Sra. Claudia): `38 × 15 × 24 studs` + `NPC_Claudia_1` | Tienda de venta de cosechas (`ShopId = Market`) | Requisitos: `TapHitbox` + `ProximityPrompt`, mostrador de cajas/frutas | Descripción visual: mercado con toldo rojo y puestos de frutas/verduras (detallar en fase de Arte).
- **`Vivero_1`** (ACTIVO V1 — Alfred): `30 × 13 × 22 studs` + `NPC_Alfred_1` | Invernadero de semillas (`ShopId = Nursery`) | Requisitos: `TapHitbox` + `ProximityPrompt`, cristal translúcido | Descripción visual: invernadero acristalado lleno de flores y macetas (detallar en fase de Arte).
- **`Ferreteria_1`** (ACTIVO V1 — Juan): `34 × 15 × 24 studs` + `NPC_Juan_1` | Ferretería y transportes (`ShopId = Hardware`) | Requisitos: `TapHitbox` + `ProximityPrompt` | Descripción visual: tienda con techo azul verdoso, tablones y cajas en la entrada (detallar en fase de Arte).
- **Comercios "Próximamente" y edificios sociales:** `Panaderia_1` (`24×14×20` + `NPC_ChenBao_1` junto a `Restaurante_1`, Chen Bao), `Cafeteria_1` (`24×14×20`), `Restaurante_1` (`26×16×22`), `Herreria_1` (`30×14×22`), `Carpinteria_1` (`28×13×20`), `Teatro_1` (`34×18×24`), `Alcaldia_1` (`28×17×22`), `Iglesia_1` (`24×22×34`), `TiendaAnimales_1` (`28×14×22`), `Sastreria_1` (`26×14×20`), **`CasaPueblo_1..10`** (`22..24×13..14×18`, 10 casas residenciales decorativas con chimenea) | Requisitos: colisión sólida y espacio de interacción frontal | Descripción visual: arquitectura cozy tipo aldea europea/diorama según `docs/references/pueblo.jpeg` (detallar en fase de Arte).
- **`PuentePueblo_1..3`**: `56..62 × 1.4 × 12 studs` con barandillas | 3 puentes peatonales sobre el río del pueblo | Requisitos: transitables, agua custom debajo | Descripción visual: puentes arqueados de piedra/madera (detallar en fase de Arte).
- **Puntos de Exploración (`Workspace.Pueblo_Central.Exploracion`):** `RocaPascua_1` (Moái `12×22×11` en acantilado NE), `CuevaPueblo_1` (entrada de cueva con vigas al Este), montaña mirador NW y colina de flores NE | Requisitos: hitos visibles desde la plaza | Descripción visual: paisajes de exploración fieles a `pueblo.jpeg` (detallar en fase de Arte).
- **`LetreroGranja_1`**: Señal «Granja →» en la entrada este, junto al camino. La avenida Oeste (`68 studs`, para futuro camión/pickup) queda reservada como camino a la ciudad y sigue cerrada.

---

## Zona de Carga Fija en la Granja (`Workspace.Parcela_Capa2_Estructuras.ZonaCarga`)

- **`MesaCarga_1` y guía invisible `ZonaCarga_1`**: Patio amplio `76 × 82 studs` (`X=0..76, Z=351..433`, guía invisible en `ValleEstrella_Capa1_Referencias.ZonaCarga_1` y protegida en `GridConfig.NoBuildZones`) con mesa fija `12 × 8.5 × 6 studs` en `(38, 22, 386)` (espacio reservado para evolucionar de Canasta → Caja → Carrito → Carreta → Pickup → Camión) | Mesa fija de carga con toldo y letrero (`ResourceType = LoadingTableBasket`) | Requisitos: `TapHitbox` amplio, espacio visible superior para canastas/cajas y acumulación visual de productos depositados | Descripción visual: mesa rústica de madera bajo un pequeño toldo acogedor junto al camino de salida al pueblo (detallar en fase de Arte).
- **`CanastaMesa_1..3` y `CanastaMano_1`**: Canastas de mimbre/madera (`2.4..3.2 × 1.5 × 2.0..2.6 studs`) | `CanastaMesa_1` es la canasta activa que se llena visualmente al depositar productos desde el jugador; `CanastaMano_1` se suelda frente al torso/manos del avatar al tomarla (`CarryingCargo = true`, evolucionando visualmente a Caja y Carrito Manual) | Requisitos: puntos de agarre de manos/rig para sostenerla al caminar, y animación de productos saliendo en arco del jugador hacia la canasta | Descripción visual: canasta tejida acogedora que deja ver los frutos/cosechas adentro (detallar en fase de Arte).

---

## Editor de Casa (`ZonaCasa_1`)

- **Casa inicial:** cuando no hay ningún cuarto (partida nueva, o al alejarse tras quitarlos), `HouseService` coloca un `Cuarto_M_Largo` (`32 × 24`) con puerta, ventanas, cama, mesa, cocina, tablero y lámpara en `Workspace.Parcela_Casa_Interior`. Las paredes, barandas, techos y tejado se generan en `Workspace.Parcela_Casa_Estructura`.
- **Artículos del Editor de Casa (hook automático `ReplicatedStorage.Assets.House/<ModelName>`):** 33 piezas (12 cuartos y terrazas, y 21 muebles y adornos), con medidas en [MEASURES.md](MEASURES.md). Plantas de `12 studs` (hasta 4). Los tramos automáticos también admiten arte: `Muro_Lisa`, `Muro_Ventana`, `Muro_Puerta`, `Muro_Arco`, `Baranda_Baranda` y `Baranda_Abierto`. `HouseStation`: `CocinaCasa_1` (`Kitchen`), `MesaComedor_1` (`DiningTable`), `CamaCasa_1` (`Bed`), `TableroCasa_1` (`TaskBoard`).
  - *Nota para el agente de NPCs (Mia y Lucas):* los objetos funcionales colocados dentro de `Workspace.Parcela_Casa_Interior` exponen el atributo `HouseStation` (`"Kitchen"`, `"TaskBoard"`, `"Bed"`, `"DiningTable"`).
- **Barricadas de Reparación (`RepairOverlay` en runtime sobre `Puente_1..6` y `Escalera_1..6`)**: Caballetes de obra + travesaños + `BillboardGui` de coste generados por `PlotService` mientras el acceso esté bloqueado | Requisitos: desaparecen al reparar con materiales | Descripción visual: caballetes de madera rústica con cartel de obra cozy (detallar en fase de Arte).

---

## Objetos de misiones (graybox)

Cajas simples con la medida final, sin modelar por decisión del autor (25 de diciembre de 2026). Se sustituyen poniendo un modelo con ese nombre en la carpeta indicada.

| Id | Medida (studs) | Dónde aparece | Carpeta del modelo final | Descripción visual |
|---|---|---|---|---|
| `CajaMercado_3` | 4 × 2.4 × 3 | Mercado, a la izquierda de Claudia, en X −821, Z 331 (Mia 1) | `ReplicatedStorage.Assets.Quests` | Cajón de fruta como los tres del puesto, con el número 3. |
| `InsigniaInspectora_1` | 1.4 × 1.4 × 0.4 | Encima de una mesa de la casa (recompensa de Mia 1) | `ReplicatedStorage.Assets.House` | Insignia casera de cartón o madera con una manzana mordida. |
| `Servilleta_1` | 1.4 × 0.15 × 1.4 | Plaza oeste (Luna 1) | `ReplicatedStorage.Assets.Quests` | Servilleta de la cafetería con unas alas de polilla dibujadas. |
| `Escarabajo_1` | 0.8 × 0.5 × 1.1 | Detrás de la granja, de noche (Luna 1) | `ReplicatedStorage.Assets.Quests` | Escarabajo verde oscuro. |
| `Huella_1` | 1 × 0.12 × 1.8 | Detrás de la granja (Luna 1) | `ReplicatedStorage.Assets.Quests` | Huella de botín en barro. |
| `CintaLuna_1` | 0.5 × 2.4 × 0.3 | Ventana trasera de la casa (Luna 1) | `ReplicatedStorage.Assets.Quests` | Cinta violeta enganchada. |
| Red de Luna | Mango 0.15 × 3.6 × 0.15, aro 1.3 × 1.3 × 0.15 | A su espalda (Luna 1) | Sin carpeta: `NPCRig.Carry` | Red de insectos de mango largo. |
| Frasco de Luna | 0.6 × 0.8 × 0.6 | En su mano (Luna 1) | Sin carpeta: `NPCRig.Carry` | Frasco con agujeros en la tapa y una luz dentro. |
| `RedInsectos_1` | 1.4 × 3.8 × 0.25 | Pared de la casa (recompensa de Luna 1) | `ReplicatedStorage.Assets.House` | Red pequeña de mango de madera. |
| `CuadernoLuna_1` | 1.2 × 0.3 × 1.6 | Encima de una mesa (recompensa de Luna 1) | `ReplicatedStorage.Assets.House` | Cuaderno compartido con dibujos de insectos. |
| `PiedraMerienda_1`, `_2` | 2 × 1.4 × 2 | Isla del río (Mia 2) | `ReplicatedStorage.Assets.Quests` | Piedras planas que hacían de silla. |
| `BancoIsla_1` | 7 × 1.8 × 2.2 | Isla del río, se queda (Mia 2) | `ReplicatedStorage.Assets.Quests` | Tabla sobre las dos piedras. |
| `MarcaMapa_1` | 1.6 × 2.4 × 1.6 | Detrás de la casa (Mia 3) | `ReplicatedStorage.Assets.Quests` | Tocón con una flecha y una vaca mal dibujada. |
| `MarcaMapa_2` | 1.8 × 2.6 × 1.2 | Sendero del bosque (Mia 3) | `ReplicatedStorage.Assets.Quests` | Piedra con dos iniciales y una flecha. |
| `GanchoBolsa_1` | 1.6 × 4.4 × 1 | Junto a la puerta de la casa, se queda (Lucas 1) | `ReplicatedStorage.Assets.Quests` | Gancho de hierro con la bolsa vacía de Lucas. |
| `TablaFloja_1` | 3 × 0.3 × 1 | Delante de la puerta (Lucas 2) | `ReplicatedStorage.Assets.Quests` | Tabla suelta. |
| `RastroErizo_1` | 2.4 × 0.12 × 1 | Orilla del río (Lucas 2) | `ReplicatedStorage.Assets.Quests` | Huellas diminutas y una marca de arrastre. |
| `Erizo_1`, `ErizoClavo_1` | 1.2 × 0.9 × 1.5 | Detrás de la casa; el segundo se queda (Lucas 2) | `ReplicatedStorage.Assets.Quests` | Erizo con una manzana en la espalda. |
| `VigaMina_1`, `_2` | 1.6 × 12 × 1.6 | A los lados de la mina, se quedan (Lucas 3) | `ReplicatedStorage.Assets.Quests` | Vigas de refuerzo con pernos. |
| `CajaAbuelo_1` | 2.4 × 1.4 × 1.4 | Detrás de la vagoneta (Lucas 3) | `ReplicatedStorage.Assets.Quests` | Caja de herramientas roja con polvo e iniciales. |
| `BancoEstanque_1` | 5 × 1.8 × 2 | Estanque del claro, se queda (Lucas 4) | `ReplicatedStorage.Assets.Quests` | Banco recto y sencillo. |
| `FlorTablon_1` | 0.6 × 0.9 × 0.6 | Sobre ese banco, se queda (Lucas 4) | `ReplicatedStorage.Assets.Quests` | Florecita con luz. |
| `Ramona_1` | 3 × 2.6 × 5 | Plaza (Luna 2) | `ReplicatedStorage.Assets.Quests` | La carretilla de Curly. |
| `PolillaNoche_1`, `_2`, `_3` | hasta 0.9 × 0.2 × 0.8 | Plaza, colina y granja (Luna 2) | `ReplicatedStorage.Assets.Quests` | Polillas claras; la tercera, con dos manchas como lunas. |
| `RaizLuz_1`, `_2`, `_3` | 3 × 0.6 × 1.2 | Del claro al campo del sur (Flora 1) | `ReplicatedStorage.Assets.Quests` | Raíz que late con luz. |
| `MarcaRuna_1`, `_2`, `_3` | 2.4 × 2.6 × 1.4 | Sendero, isla y lago (Flora 3) | `ReplicatedStorage.Assets.Quests` | Piedra tallada: tres trazos y una raya. |
| Sombrero de Flora | Ala 2.8 × 0.2 × 2.8, copa 1.5 × 0.7 × 1.5 | En su cabeza (Flora 4) | Sin carpeta: `NPCRig.Carry` | Sombrero de paja. |
| `FotoAbuelos_1` | 2.4 × 1.9 × 0.25 | Pared (recompensa de Mia 3) | `ReplicatedStorage.Assets.House` | Foto antigua de los abuelos con manzanas. |
| `BancoTrabajo_1` | 7 × 3.4 × 3.2 | Suelo de la casa (Lucas 1) | `ReplicatedStorage.Assets.House` | Banco de carpintero. |
| `CampanillaPuerta_1` | 0.9 × 1.4 × 0.4 | Pared (Lucas 2) | `ReplicatedStorage.Assets.House` | Campanilla de latón. |
| `CajaHerramientas_1` | 1.8 × 1 × 1 | Mesa (Lucas 3) | `ReplicatedStorage.Assets.House` | La caja del abuelo, limpia. |
| `CuadroPolilla_1` | 2.2 × 2.8 × 0.25 | Pared (Luna 2) | `ReplicatedStorage.Assets.House` | Dibujo enmarcado de la polilla. |
| `ProyectorEstrellas_1` | 1.2 × 1.2 × 1.2 | Mesa (Luna 3) | `ReplicatedStorage.Assets.House` | Caja con agujeros y luz dentro. |
| `HongoLuminosoMesa_1` | 1.2 × 1.4 × 1.2 | Mesa (Flora 1) | `ReplicatedStorage.Assets.House` | Hongo pequeño que brilla. |
| `FarolEsporas_1` | 1 × 1.8 × 1 | Mesa (Flora 2) | `ReplicatedStorage.Assets.House` | Farol con esporas de luz. |
| `SombreroFlora_1` | 2.4 × 2.4 × 0.4 | Pared (Flora 4) | `ReplicatedStorage.Assets.House` | El sombrero del disfraz. |
| `BancoMerienda_1` | 7 × 1.8 × 2.2 | Granja (Mia 2) | Como las piezas de construcción | Tabla sobre dos piedras. |
| `BancoFlorido_1` | 6 × 1.8 × 2 | Granja (Lucas 4) | Como las piezas de construcción | Banco con una flor de luz. |
| `NenufarRunico_1` | 3 × 1.2 × 3 | Granja (Flora 3) | Como las piezas de construcción | Piedra baja con la marca encendida. |
| `MesaVieja_1` | 2 × 1.6 × 2 | Mercado, junto a la caja 3 (Claudia 1) | `ReplicatedStorage.Assets.Quests` | Mesita gastada con dos cajas viejas. |
| `CartelGranja_1`, `_2`, `_3` | 3.8 × 1.4 × 0.3 | Sobre la caja 3, se queda (Claudia 1) | `ReplicatedStorage.Assets.Quests` | Cartel pintado: nabos, fresas o manzanas de tu granja, según la respuesta. |
| `FrutaGolpeada_1` | 3 × 2 × 2.4 | Delante del Mercado (Claudia 2) | `ReplicatedStorage.Assets.Quests` | Caja de fruta con golpes. |
| `BotonFlor_1`, `_2` | 0.6 × 1.6 × 0.6 | Vivero (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Botones de flor cerrados. |
| `HuecoTierra_1`, `_2` | 1.6 × 0.3 × 1.6 | Junto a la puerta de la casa (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Montoncito de tierra; el segundo, ya sembrado. |
| `BroteValiente_1`, `_2` | 0.4 × 0.8 (y 1.2) × 0.4 | Sobre esa tierra (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Brote torcido, y más alto al día siguiente. |
| `FlorValiente_1` | 1 × 0.6 × 1 | Sobre el brote (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Flor blanca con un pétalo torcido. |
| `SillaAlfred_1`, `_2` | 2 × 3 × 2 | Vivero, se quedan (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Dos sillas de madera juntas. |
| `MacetaValiente_1` | 1.4 × 2 × 1.4 | Delante de las sillas, se queda (Alfred 1) | `ReplicatedStorage.Assets.Quests` | Maceta con la flor blanca. |
| `FloresMirador_1`, `_2` | 4 × 1 × 3 | Montaña Mirador; el segundo se queda (Alfred 2) | `ReplicatedStorage.Assets.Quests` | Corro de flores blancas silvestres. |
| `BancoMirador_1` | 2 × 1.8 × 5 | Montaña Mirador, se queda (Alfred 2) | `ReplicatedStorage.Assets.Quests` | Banco mirando al valle. |
| `LetreroVivero_1` | 2.4 × 2.6 × 0.4 | Vivero (Alfred 3) | `ReplicatedStorage.Assets.Quests` | Letrero «Vuelvo en 5 minutos». |
| `Gallina_1`, `_2`, `_3` | 1 × 1.2 × 1.4 | Tienda de Animales (Alfred 3) | `ReplicatedStorage.Assets.Quests` | Tres gallinas: crema, marrón y blanca. |
| `Ramona_2` a `Ramona_5` | 3 × 2.6 × 5 | Mercado y camino; la quinta se queda (Trío 1 y 2) | `ReplicatedStorage.Assets.Quests` | La misma carretilla que `Ramona_1`. |
| `PeraFreno_1` | 0.8 × 1 × 0.8 | Bajo la rueda (Trío 1) | `ReplicatedStorage.Assets.Quests` | Pera golpeada. |
| `TacoRueda_1` | 1 × 0.8 × 0.8 | Bajo la rueda (Trío 1) | `ReplicatedStorage.Assets.Quests` | Taco de madera con cara de pera. |
| `FrutaRodada_1`, `_2`, `_3` | 1.6 × 0.8 × 1.6 | Plaza, puente y entrada (Trío 2) | `ReplicatedStorage.Assets.Quests` | Manzanas, peras y una calabaza en el suelo. |
| `CartelOfertas_1` | 5 × 3 × 0.4 | Mercado (Trío 3) | `ReplicatedStorage.Assets.Quests` | Cartel amarillo «OFERTAS LOCAS». |
| `CercaFloja_1`, `_2`, `CercaFirme_1` | 9 × 2.4 (y 2.8) × 0.6 | Borde oeste de la plaza; la firme se queda (Juan 3) | `ReplicatedStorage.Assets.Quests` | Tramo de cerca, suelto y arreglado. |
| `MataColina_1`, `_2`, `_3` | 2 × 1.8 × 2; la tercera 1.2 × 1 × 1.2 | Colina de flores (Sofía 1) | `ReplicatedStorage.Assets.Quests` | Mata áspera, mata lisa y mata pequeña rosa. |
| `EtiquetaJabon_1` | 2.6 × 2 × 0.3 | Vivero, se queda (Sofía 1) | `ReplicatedStorage.Assets.Quests` | Etiqueta «Jabón común. Florece en los baños». |
| `CartelAmelia_1`, `_2`, `_3` | 3.6 × 2.8 × 0.4 | Cafetería, se queda (Sofía 2) | `ReplicatedStorage.Assets.Quests` | Pizarra con el nombre que eligió el jugador. |
| `RamoVivero_1` | 1.2 × 1.6 × 1.2 | Vivero (Sofía 3) | `ReplicatedStorage.Assets.Quests` | Ramo de lavanda y romero. |
| `HojaCuaderno_1`, `_2`, `_3` | 1.2 × 0.1 × 1.6 | Dos puentes y la orilla del lago (Madeline 3) | `ReplicatedStorage.Assets.Quests` | Hoja de cuaderno escrita a mano. |
| `CuadernoMadeline_1`, `_2`, `_3` | 1.4 × 2.4 × 1.4 | Cafetería, se queda (Madeline 3) | `ReplicatedStorage.Assets.Quests` | Cuaderno abierto en un atril, con la nota del jugador. |
| `TacoPera_1` | 1.2 × 1 × 1 | Mesa (Trío 1) | `ReplicatedStorage.Assets.House` | Taco con cara de pera sonriente. |
| `EstanteHerramientas_1` | 3.4 × 2.4 × 0.4 | Pared (Juan 1) | `ReplicatedStorage.Assets.House` | Estante con herramientas en orden. |
| `JarronAromatico_1` | 0.9 × 1.7 × 0.9 | Mesa (Sofía 1) | `ReplicatedStorage.Assets.House` | Jarrón con flores de la Colina. |
| `TarroGalletas_1` | 1.1 × 1.4 × 1.1 | Mesa (Sofía 3) | `ReplicatedStorage.Assets.House` | Tarro de galletas con tapa de tela. |
| `OllaMadeline_1` | 1.6 × 1.1 × 1.6 | Mesa (Madeline 1) | `ReplicatedStorage.Assets.House` | Olla roja pequeña. |
| `CestaMadeline_1` | 1.8 × 1.2 × 1.2 | Mesa (Madeline 2) | `ReplicatedStorage.Assets.House` | Cesta de mimbre con comida. |
| `EstanteRecetas_1` | 3.4 × 5.6 × 1.6 | Suelo de la casa (Madeline 3) | `ReplicatedStorage.Assets.House` | Estante con libros de cocina. |
| `CajaRustica_1` | 3.2 × 2.2 × 2.6 | Granja (Claudia 1) | Como las piezas de construcción | Caja de fruta de madera. |
| `PizarraPrecios_1` | 3 × 4 × 0.6 | Granja (Claudia 2) | Como las piezas de construcción | Pizarra de pie. |
| `ToldoMercado_1` | 7.6 × 6.9 × 6 | Granja (Claudia 3) | Como las piezas de construcción | Mostrador con toldo rojo. |
| `SillaJardin_1` | 2.2 × 3.4 × 2.2 | Granja (Alfred 1) | Como las piezas de construcción | Silla como las de Alfred. |
| `MaceteroRustico_1` | 7 × 2.8 × 2.4 | Granja (Alfred 3) | Como las piezas de construcción | Macetero largo con flores. |
| `BanderinesMercado_1` | 7.7 × 10 × 0.5 | Granja (Trío 3) | Como las piezas de construcción | Dos postes con banderines. |
| `PilaMadera_1` | 7.4 × 2.4 × 3 | Granja (Juan 2) | Como las piezas de construcción | Tablones rectos apilados. |
| `FarolRustico_1` | 1.4 × 7 × 1.4 | Granja (Juan 3) | Como las piezas de construcción | Farol de madera, muy recto. |
| `PanalColina_1` | 1.4 × 1.2 × 1.4 | Colina de flores (Amelia 2) | `ReplicatedStorage.Assets.Quests` | Panal viejo que gotea miel. |
| `MesaReservada_1` | 3 × 2.6 × 3 | Junto a la Cafetería, se queda (Amelia 3) | `ReplicatedStorage.Assets.Quests` | Mesita de café con dos platitos. |
| `MigasPan_1` | 1.6 × 0.2 × 1.6 | Delante del Restaurante (Mei Wei y Chen Bao 1) | `ReplicatedStorage.Assets.Quests` | Migas de corteza en el suelo. |
| `CucharonCaldo_1` | 0.8 × 0.6 × 2.4 | Panadería (Mei Wei y Chen Bao 1) | `ReplicatedStorage.Assets.Quests` | Cucharón de sopa. |
| `MoldeGigante_1` | 6 × 1.4 × 6 | Panadería (Mei Wei y Chen Bao 2) | `ReplicatedStorage.Assets.Quests` | Molde redondo con cuatro asas. |
| `PastelGigante_1` | 6 × 2.4 × 6 | Panadería (Mei Wei y Chen Bao 2) | `ReplicatedStorage.Assets.Quests` | Pastel de calabaza enorme, un poco torcido. |
| `OllaGigante_1` | 5 × 4 × 5 | Sur de la plaza (Aniversario) | `ReplicatedStorage.Assets.Quests` | Olla de sopa gigante sobre su soporte. |
| `MesaFiesta_1` | 7 × 3 × 3 | Sur de la plaza (Aniversario; también `_2`) | `ReplicatedStorage.Assets.Quests` | Mesa larga con tacitas. |
| `Farolito_1` | 1 × 1.2 × 1 | Sobre las mesas (Aniversario; también `_2`) | `ReplicatedStorage.Assets.Quests` | Farolito de papel con alas de polilla. |
| `PlacaAniversario_1` | 4.4 × 2.6 × 0.4 | Sur de la plaza, se queda (Aniversario) | `ReplicatedStorage.Assets.Quests` | Placa de madera «Aquí hubo sopa para todos». |
| `Partitura_1` | 1.2 × 0.1 × 1.6 | Junto a la fuente (Nicolás 2) | `ReplicatedStorage.Assets.Quests` | Hoja de música mojada. |
| `Butaca_1` | 2.2 × 3.4 × 2.2 | Delante del Teatro (Nicolás 2) | `ReplicatedStorage.Assets.Quests` | Butaca de teatro burdeos. |
| `ButacaReservada_1` | 2.2 × 3.4 × 2.2 | Delante del Teatro, se queda (Nicolás 2) | `ReplicatedStorage.Assets.Quests` | La misma butaca, con «Reservada». |
| `GrietaCueva_1` | 1.2 × 3.4 × 0.6 | Entrada de la cueva (Nicolás 3) | `ReplicatedStorage.Assets.Quests` | Grieta en la roca. |
| `RanasRoca_1` | 2.4 × 0.8 × 1.8 | Detrás de la Roca de Pascua (Nicolás 3) | `ReplicatedStorage.Assets.Quests` | Charco con cinco ranas y dos grillos. |
| `HiloBurdeos_1` | 2 × 0.1 × 0.4 | Sastrería (Lucien 3) | `ReplicatedStorage.Assets.Quests` | Hilo burdeos en el suelo. |
| `HiloBurdeos_2` | 2 × 0.1 × 0.4 | Teatro (Lucien 3) | `ReplicatedStorage.Assets.Quests` | Hilo burdeos en el suelo. |
| `LupaPrueba_1` | 1.8 × 3.6 × 1.8 | Herrería (Sara 1; también `_2`) | `ReplicatedStorage.Assets.Quests` | Lupa grande sobre un soporte. |
| `LupaLuna_1` | 1.8 × 3.6 × 1.8 | Cafetería, se queda (Sara 1) | `ReplicatedStorage.Assets.Quests` | La lupa terminada. |
| `TroncoPrueba_1` | 4 × 1.6 × 1.6 | Granja, al este de la casa (Sara 2; también `_2`) | `ReplicatedStorage.Assets.Quests` | Tronco tumbado. |
| `PiedraPrueba_1` | 2.4 × 1.8 × 2.4 | Granja (Sara 2) | `ReplicatedStorage.Assets.Quests` | Piedra mediana. |
| `ChatarraPrueba_1` | 2.6 × 1.2 × 2.2 | Granja (Sara 2) | `ReplicatedStorage.Assets.Quests` | Montón de chatarra. |
| `BancoSara_1` | 5 × 1.8 × 2 | Herrería, se queda (Sara 3) | `ReplicatedStorage.Assets.Quests` | Banco de madera, nivelado. |
| `Pepa_1` | 1 × 1.2 × 1.4 | Plaza, entrada y Tienda de Animales (Víctor 1; también `_2` y `_3`, que se queda) | `ReplicatedStorage.Assets.Quests` | Gallina blanca y curiosa. |
| `Comedero_1` | 5 × 1.4 × 1.6 | Tienda de Animales, se queda (Víctor 2; también `_2`) | `ReplicatedStorage.Assets.Quests` | Comedero de madera. |
| `Bebedero_1` | 3 × 1.2 × 1.6 | Tienda de Animales (Víctor 3) | `ReplicatedStorage.Assets.Quests` | Bebedero con agua. |
| `LavandaNoche_1` | 1.4 × 1.4 × 1.4 | Vivero (Víctor 3) | `ReplicatedStorage.Assets.Quests` | Ramo de lavanda atado. |
| `AtrilNicolas_1` | 1.6 × 3.2 × 1 | Teatro (Víctor 3) | `ReplicatedStorage.Assets.Quests` | Atril de música. |
| `MenuAmelia_1` a `_3` | 3.6 × 2.8 × 0.4 | Cafetería, se queda (Amelia 2) | `ReplicatedStorage.Assets.Quests` | Pizarra con la miel que eligió el jugador. |
| `CartelDuelo_1` a `_3` | 4 × 2.8 × 0.4 | Entre Restaurante y Panadería, se queda (Mei Wei y Chen Bao 1) | `ReplicatedStorage.Assets.Quests` | Cartel con el ganador del duelo. |
| `VitrinaLucien_1` a `_3` | 2.4 × 5.4 × 1.4 | Sastrería, se queda (Lucien 2) | `ReplicatedStorage.Assets.Quests` | Maniquí con la pieza azul, roja o dorada. |
| `Pollito_1` a `_3` | 0.8 × 0.9 × 0.9 | Tienda de Animales, se queda (Víctor 2) | `ReplicatedStorage.Assets.Quests` | Pollito amarillo con el nombre elegido. |
| `JuegoTazas_1` | 1.7 × 0.8 × 1.2 | Mesa (Amelia 1) | `ReplicatedStorage.Assets.House` | Dos tazas con platito. |
| `TarroMiel_1` | 1 × 1.4 × 1 | Mesa (Amelia 2) | `ReplicatedStorage.Assets.House` | Tarro de miel. |
| `MesaCafe_1` | 3.4 × 2.6 × 3.4 | Suelo de la casa (Amelia 3) | `ReplicatedStorage.Assets.House` | Mesita redonda de café. |
| `CajaMusica_1` | 1.5 × 1 × 1.1 | Mesa (Nicolás 1) | `ReplicatedStorage.Assets.House` | Caja de música con manivela. |
| `PosterTeatro_1` | 2.4 × 3.4 × 0.2 | Pared (Nicolás 2) | `ReplicatedStorage.Assets.House` | Póster de la función. |
| `ManiquiPlumas_1` | 2.4 × 5 × 1.6 | Suelo de la casa (Lucien 1) | `ReplicatedStorage.Assets.House` | Maniquí con capa de plumas. |
| `TapizValle_1` | 3.4 × 3.4 × 0.2 | Pared (Lucien 2) | `ReplicatedStorage.Assets.House` | Tapiz azul, rojo y dorado. |
| `EspejoSastre_1` | 3 × 5.6 × 0.8 | Suelo de la casa (Lucien 3) | `ReplicatedStorage.Assets.House` | Espejo de cuerpo entero. |
| `LamparaForja_1` | 1.1 × 1.8 × 1.1 | Mesa (Sara 1) | `ReplicatedStorage.Assets.House` | Lámpara de hierro forjado, con luz. |
| `MenuHermanos_1` | 2.6 × 3.2 × 0.2 | Pared (Mei Wei y Chen Bao 1) | `ReplicatedStorage.Assets.House` | Menú enmarcado con dos firmas. |
| `ExhibidorPasteles_1` | 3.4 × 4.6 × 3 | Suelo de la casa (Mei Wei y Chen Bao 2) | `ReplicatedStorage.Assets.House` | Vitrina de pastelería. |
| `TazaAniversario_1` | 0.9 × 0.9 × 0.9 | Mesa (Aniversario) | `ReplicatedStorage.Assets.House` | Taza conmemorativa. |
| `CuadroAniversario_1` | 3.8 × 2.8 × 0.2 | Pared (Aniversario) | `ReplicatedStorage.Assets.House` | Foto de todo el pueblo. |
| `MiniRoca_1` | 2.4 × 5.4 × 2.4 | Granja (Nicolás 3) | Como las piezas de construcción | Roca de Pascua en pequeño. |
| `MiniYunque_1` | 3 × 2.4 × 1.4 | Granja (Sara 2) | Como las piezas de construcción | Yunque sobre un tocón. |
| `BraseroForja_1` | 2.6 × 2.2 × 2.6 | Granja (Sara 3) | Como las piezas de construcción | Brasero de hierro con brasas y luz. |
| `NidoGallina_1` | 3 × 2.4 × 3 | Granja (Víctor 1) | Como las piezas de construcción | Nido con una gallina. |
| `FardoHeno_1` | 3.6 × 2.4 × 2.6 | Granja (Víctor 2) | Como las piezas de construcción | Fardo de heno. |
| `FarolEstablo_1` | 1.4 × 6.8 × 1.4 | Granja (Víctor 3) | Como las piezas de construcción | Farol de establo, con luz. |
| `RampaColina_1` | 10 de ancho, sube 20 en 47 | Colina de flores del pueblo | `ReplicatedStorage.Assets.Town` | Camino en cuesta. Antes no había forma de subir. |
| `RampaMirador_1`, `_2` | 10 de ancho, suben 20 en 48 y en 46 | Montaña Mirador del pueblo | `ReplicatedStorage.Assets.Town` | Dos tramos de camino en cuesta. Antes no había forma de subir. |

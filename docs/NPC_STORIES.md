# Historias del valle · Guion Narrativo de los 22 Habitantes

**Estado:** Aprobado por el autor (25 de diciembre de 2026) · **18 fichas · 22 personajes · 57 misiones**  
**Estructura garantizada:** Cada personaje o grupo tiene entre **3 y 4 misiones** con gancho claro, uso del mapa y mecánicas reales, diálogos interactivos con opciones de respuesta, momento de cariño/humor, recompensa tangible y huella visible en el mundo.

[Mapa general de misiones](#mapa-general-de-misiones) · [Casa y granja](#casa-y-granja) · [Vivero y plaza](#vivero-y-plaza) · [Teatro, sastrería y café](#teatro-sastrería-y-café) · [Bosque, mina y costa](#bosque-mina-y-costa) · [Mercado y oficios](#mercado-y-oficios) · [Encuentros entre vecinos](#encuentros-entre-vecinos) · [Producción y notas técnicas](#producción-y-notas-técnicas)

**Cuándo aparece cada misión:** [Línea de tiempo](NPC_TIMELINE.md).  
**Referencias base:** [Introducción e historia v2](GDD.md#1-historia-e-introducción-historia-v2) · [Elenco de 22 NPC](NPCS.md) · [Vestuario A/B](NPC_VISUAL_DESIGN.md) · [Mecánicas](MECHANICS.md).  
**Reserva del autor:** El origen de la pérdida de visión de **Sofía** queda reservado exclusivamente para cuando el autor decida desarrollarlo.

---

## Mapa general de misiones

| # | Ficha / Grupo | Misiones | Zonas y mecánicas principales | Dependencia clave |
|---|---|---:|---|---|
| 01 | **Mia** | 3 | Limpieza, cultivos, `MesaCarga_1`, `CaminoPueblo`, puente/prado, `BosqueHongos_1` (Árbol Mágico) | Intro del juego (Acto 3 desbloquea arco de Flora) |
| 02 | **Lucas** | 4 | Tala/piedra, puentes, noche en granja, `EntradaMina_1`/`Cantera_1`, `BosqueHongos_1` | Primera venta; M4 tras Acto 3 de Mia |
| 03 | **Luna** | 3 | Reloj nocturno (`20:00`), `Escalera_6` (`Rampa del Lago`), Lago Superior, red/cuaderno, Colina de flores, Mirador | Noche en pueblo/granja |
| 04 | **Sofía** | 3 | Colina de flores, Vivero, cultivos, Plaza, Cafetería, Panadería | Pueblo accesible |
| 05 | **Madeline** | 3 | Mercado, Restaurante, cultivos, visita a granja, puentes y Lago norte del pueblo | Pueblo accesible |
| 06 | **Alfred** | 3 | `Azada` + `Regadera` en granja, Montaña Mirador del pueblo, Tienda de Animales | Primera siembra |
| 07 | **Nicolás** | 3 | Tour por tu granja, Teatro, Sastrería, Plaza, `RocaPascua_1` y `CuevaPueblo_1` | Pueblo accesible |
| 08 | **Lucien** | 3 | Sastrería, cultivos coloridos (arándano/fresa/tomate/calabaza), Plaza, Mercado | Lucas instalado (M1) |
| 09 | **Amelia** | 3 | Cafetería, Panadería, Herrería, frutas de granja, Colina de flores, noche con Luna | Pueblo accesible |
| 10 | **Flora** | 4 | `BosqueHongos_1`, `MagicEssence`, Árbol Mágico, limpieza de granja, **pueblo disfrazada (`NPC_Flora_B`)** | Tras Acto 3 de Mia |
| 11 | **Gabriel** *(P2)* | 3 | Tren (`ViaTren_1`), Pico en `Cantera_1` y `CuevaPueblo_1`, Herrería, Vivero | Habilitar mina y contactar tren |
| 12–13 | **Santiago y Manolín** *(dúo, P2)* | 4 | Costa (`PlayaMuelle_1`), madera/Ferretería, pesca en `MuellePlaya_1` y `MuelleLago_1`, farol nocturno | Desbloquear costa (`Escalera_4`/`Puente_4`) |
| 14 | **Sra. Claudia** | 3 | `MesaCarga_1`, `CaminoPueblo`, Mercado, negociación por el pueblo, gestión del puesto | Primera venta |
| 15–17 | **Moe, Larry y Curly** *(trío)* | 3 | Mercado, `CaminoPueblo`, cultivos propios, comedia de ventas | Primera venta |
| 18 | **Juan** | 3 | Ferretería, Panadería, Herrería, tala/Pinos propios, inspección de puente/obra en granja | Primera compra/reparación |
| 19 | **Sara** | 3 | Herrería, piedra/madera, prueba de herramienta en granja, entregas nocturnas | Pueblo accesible |
| 20–21 | **Mei Wei y Chen Bao** *(dúo)* | 3 | Restaurante, Panadería, cultivos (tomate/zanahoria/fresa/calabaza) y **Gran Aniversario del Pueblo** | M3: M1–M2 + ≥2.ª misión de los NPC activos |
| 22 | **Víctor** | 3 | Tienda de Animales, Plaza sin correr, cultivos (zanahoria/nabo/manzana), noche de luna llena | Pueblo accesible (potencia V2) |

---

## Casa y granja

### 01 · Mia — El legado de los abuelos

**Trasfondo oficial:** Los abuelos de Mia eran los **dueños originales** de la granja. Su abuela falleció antes de que Mia naciera, por lo que solo conoció a su abuelo durante sus vacaciones en el valle. Al morir él, la granja quedó embargada por deudas y terminó rifada en la lotería que ganó el protagonista ([GDD.md](GDD.md#1-historia-e-introducción-historia-v2)).  
**Presentación:** Se conserva íntegro el cómic de la introducción. Al retirar el primer obstáculo cerca del manzano, Mia se pone de puntillas por costumbre, la rama le roza la frente y se ríe (*«Antes necesitaba los hombros de mi abuelo»*).

#### Misión 1 · La revancha de la inspectora
- **Gancho:** De pequeña, su abuelo la nombró «inspectora de manzanas» y perdió el puesto el primer día por morder todas para comprobar si estaban dulces. Ahora quiere demostrarle a la **Sra. Claudia** (y a ti) que ya es una granjera seria llevando la primera gran cosecha al pueblo.
- **Qué haces en el mapa:** Cosechas fruta y tus primeros cultivos junto a Mia, llenan la canasta en `MesaCarga_1` y caminan juntos por `CaminoPueblo` hasta el Mercado de Claudia.
- **Diálogo interactivo de muestra:**
  > **Mia:** ¿Todas enteras? Qué profesional… aunque esa roja de arriba me está mirando raro.  
  > **Opciones:** `[1] Ni se te ocurra morderla antes de llegar` · `[2] Quédate una, inspectora` · `[3] Si Claudia nos ve, corremos`  
  > *(Si eliges 2, Mia se ríe y se guarda la manzana para compartirla al volver; si eliges 1, jura solemnemente con la mano en el pecho no tocar la canasta).*
- **Momento de cariño/risa:** Tras venderle a Claudia, le das permiso (o ella te reta) a probar una manzana de un árbol que plantaste tú; vuelve a sonreír como niña y te entrega una pequeña insignia casera de inspector.
- **Recompensa:** **Monedas extra** + desbloquea la **caja #3** de exhibición en el Mercado, a prueba (pasa a ser fija y con el letrero de tu granja en la Misión 1 de Claudia) + **Insignia de inspectora** (recuerdo en casa).

#### Misión 2 · El rincón de los caballos
- **Gancho:** Mia recuerda el prado/mirador donde jugaba con los caballos de niña y merendaba con su abuelo a las cuatro, pero el acceso está roto y tapado por maleza y troncos. Quiere dejarlo listo para cuando la granja vuelva a tener animales.
- **Qué haces en el mapa:** Despejas obstáculos concretos con hacha/pico, reparas un puente/acceso hacia la zona alta o la **Isla Central** (`Puente_3` u otro acceso) y colocan una tabla sobre dos piedras planas donde caía la sombra de la tarde.
- **Diálogo interactivo de muestra:**
  > **Mia:** Cuando llegaste pensé que venderías este sitio al día siguiente…  
  > **Opciones:** `[1] Ni loco, esto apenas empieza` · `[2] Me quedé porque te vi con ganas de arreglarlo` · `[3] ¡Aún nos faltan los caballos!`
- **Momento de cariño/risa:** Se sientan a ver el atardecer comiendo manzanas y Mia te confiesa que tenía miedo de que te aburrieras y te fueras, pero ahora siente que volvió a tener un hogar.
- **Recompensa:** **Banco de merienda** (decoración exterior para la granja) + **Semillas surtidas** + el rincón queda como lugar favorito de Mia por la tarde.

#### Misión 3 · El secreto del abuelo *(con Flora en el Bosque de Hongos)*
- **Gancho:** Al avanzar la restauración, Mia encuentra un mapa arrugado dibujado por su abuelo con pistas hacia el suroeste del valle (`BosqueHongos_1`) y una nota que habla de «el verdadero tesoro de la granja».
- **Qué haces en el mapa:** Sigues las pistas con Mia por la granja hasta entrar al claro del **Bosque de Hongos**. Al principio **no ven nada mágico**; decepcionados y cansados, se sientan a descansar y **comen unas manzanas junto al estanque** frente al árbol grande.
- **Momento de cariño/risa (Clímax):** Tras un momento de silencio, los hongos y el **Árbol Mágico** empiezan a brillar y aparece **Flora, la druida**. Ella revela que conoció a los abuelos de Mia y cuenta la verdad detrás de las deudas: una empresa descubrió su existencia y quiso capturarla para experimentos; al atacar económicamente al abuelo para obligarlo a ceder la tierra, él **dio todo —hasta su vida— para protegerla**, causando las deudas que llevaron a rifar la granja. Entonces Flora les muestra el verdadero tesoro: el **Árbol Mágico** y una **fotografía antigua** donde se ve al **abuelo y la abuela comiendo manzanas junto a ese mismo estanque**, exactamente igual a lo que acaban de hacer el protagonista y Mia.
- **Diálogo interactivo de muestra:**
  > **Flora:** El árbol los reconoció antes que yo. Llevaba años esperando volver a ver dos personas compartiendo manzanas aquí.  
  > **Opciones:** `[1] Abrazar a Mia en silencio` · `[2] Prometerle a Flora que protegeremos el claro` · `[3] Preguntar por los abuelos`
- **Recompensa:** **Desbloqueo narrativo del Árbol Mágico y del arco de Flora** + **Foto de los abuelos** (cuadro decorativo único para la casa) + **Plantón de Manzano**.

**Rutina:** De 6 a 16 revisa cultivos y `MesaCarga_1`. Desde las 16 descansa en su banco de merienda o pasea por el sendero del bosque (y visita el claro tras M3). A las 20 descansa en el porche y a las 22 entra en casa.

---

### 02 · Lucas — Una bolsa que al fin se cuelga

**Personalidad:** Trabajador práctico, directo, buen carpintero y de humor seco; acostumbrado a ir de trabajo en trabajo, **nunca deshace su bolsa de herramientas** hasta sentir que tiene un hogar.

#### Misión 1 · El último encargo *(con Juan y opcionalmente Sara)*
- **Gancho:** Tras tu primera venta, Lucas llega al porche con una tabla torcida que **Juan** le juró que servía. Se propone ayudarte a reparar un puente importante de la granja (`Puente_1` o `Puente_2`) como su «último trabajo» antes de seguir su camino.
- **Qué haces en el mapa:** Talan madera y pican piedra juntos, bajan al pueblo a conseguir los refuerzos exactos con **Juan** (y un ajuste con **Sara** si hace falta) y reparan el puente de la granja.
- **Diálogo interactivo de muestra:**
  > **Lucas:** El puente ya aguanta. Bueno… ¿qué día tengo que dejar libre el cuarto?  
  > **Opciones:** `[1] Entregarle una placa con su nombre para la puerta` · `[2] Señalarle un rincón para su banco de trabajo` · `[3] «¿De qué hablas? Te quedas aquí»`
- **Momento de cariño/risa:** Lucas titubea sorprendido y, al día siguiente, por primera vez cuelga su **bolsa abierta y vacía** en un gancho junto a la entrada: *«Entonces mañana compro la caja grande de clavos.»*
- **Recompensa:** **Banco de trabajo / placa de puerta** (mueble para la casa) + **Madera y piedra** + mejora de eficiencia en encargos de Lucas.

#### Misión 2 · El fantasma de la granja *(con Mia, nocturna)*
- **Gancho:** Ya viviendo juntos, de noche se escuchan golpes rítmicos en la granja. **Mia** jura que es un fantasma; Lucas afirma muy serio que *«los fantasmas no existen»*, pero agarra su martillo con las manos tensas y te pide acompañarlo a revisar.
- **Qué haces en el mapa:** A partir de las 20:00 siguen 3 pistas por la parcela (una vibración en el marco/porche, unas huellas junto al río y un ruido detrás de los árboles).
- **Diálogo interactivo de muestra:**
  > **Lucas:** Quédate detrás de mí. No estoy nervioso, es… postura de carpintero.  
  > **Opciones:** `[1] Hacer «¡BUU!» en broma` · `[2] Seguir en modo detectives serios` · `[3] Preguntarle a Mia si trajo una linterna`
- **Momento de cariño/risa:** El «fantasma» resulta ser una causa ridícula y tierna (una tabla floja chocando con una rama o un animalito robando manzanas), y descubren que Lucas le tiene un poco de cosa a la oscuridad. Entre risas confiesa que nunca había tenido compañeros con los que quedarse.
- **Recompensa:** **Campanilla de puerta / farol cálido** para tu casa + **Monedas**.

#### Misión 3 · Las vigas de la mina *(con Juan y cameo de Gabriel si ya llegó)*
- **Gancho:** Lucas inspecciona la vieja mina de tu granja (`EntradaMina_1` y `ViaTren_1`), escucha crujir las vigas y ve una vagoneta descarrilada: *«No te dejo picar ahí abajo hasta que esto aguante hasta un terremoto.»*
- **Qué haces en el mapa:** Reúnes madera resistente (pinos) y piedra en `Cantera_1`, consigues pernos con **Juan** y refuerzan las vigas y la vagoneta *(si **Gabriel** ya está activo, se suma emocionado vigilando las vetas)*.
- **Diálogo interactivo de muestra:**
  > **Lucas:** Listo, ya no cruje. ¿Viste que no me asustan los túneles?  
  > **Opciones:** `[1] «Claro, igual que el fantasma»` · `[2] «Quedó impecable, maestro»` · `[3] «¿Qué es esa caja detrás de la roca?»`
- **Momento de cariño/risa:** Al mover una roca detrás de la vagoneta hallan una vieja caja de herramientas del abuelo de Mia. Lucas la limpia con respeto: *«Trabajaba la madera y la piedra de verdad. Ya entiendo por qué todo el valle lo quería.»*
- **Recompensa:** **Piedra, Madera y Monedas** + **Linterna de minero / caja de herramientas vintage** para tu casa + la entrada de la mina queda visualmente reforzada.

#### Misión 4 · El escéptico y la druida *(tras Acto 3 de Mia, con Flora en `BosqueHongos_1`)*
- **Gancho:** Lucas nota que tú y **Mia** desaparecen seguido hacia el suroeste hablando de «un árbol que brilla». Convencido de que es un truco con faroles escondidos, te sigue al **Bosque de Hongos** con su martillo para destapar la broma.
- **Qué haces en el mapa:** Lo guías al claro del **Árbol Mágico**. Al encenderse los hongos y aparecer **Flora**, Lucas se queda congelado mirando su martillo. Para recuperar la compostura, se ofrece a arreglar con madera tuya un banco/pasarela resbaladizo junto al estanque.
- **Diálogo interactivo de muestra:**
  > **Lucas:** *(En voz bajísima)* Dime que esos hongos tienen pilas. Por favor.  
  > **Opciones:** `[1] «Preséntate bien, es Flora»` · `[2] «Tranquilo, cierra la boca que entran luciérnagas»` · `[3] «¿Quieres arreglar el banco para calmarte?»`
- **Momento de cariño/risa:** Cuando Flora toca agradecida la madera seca que Lucas reparó, **brota una florecita luminosa** del tablón. A Lucas le da cortocircuito mental (*«La madera seca no florece. Eso va contra las reglas de Juan»*). Flora ríe y cuenta que el abuelo de Mia puso la misma cara; desde entonces Lucas guarda el secreto de Flora con total lealtad.
- **Recompensa:** **Esencia Mágica (`MagicEssence`) + Madera** + **Banquito de madera con flores luminosas** para tu granja/casa + nuevos diálogos cómicos intentando explicarse la magia sin delatar a Flora.

**Rutina:** De 6 a 12 recorre los campos y la casa. A las 14 camina al pueblo a visitar a Juan y comprar pan. A las 17 vuelve a `MesaCarga_1` y cuelga su bolsa al regresar. A las 22 entra en casa.

---

### 03 · Luna — La noche de las luciérnagas

**Personalidad:** Cajera de la cafetería junto a Amelia (uniforme A de día; atuendo gótico B de noche). Tímida al inicio, curiosa, observadora de estrellas e insectos: los captura suavemente con red, los dibuja y los devuelve libres.

#### Misión 1 · La luz que faltaba *(Arco original del autor, en 6 actos)*
1. **I · La chica de la red:** Al caer la tarde cerca de la plaza oeste, Luna levanta su red frente a un farol para liberar una polilla. Al verte la esconde tras la espalda y huye por la esquina (la red sobresale sobre su cabeza todo el camino). Deja una servilleta de cafetería con un dibujo de alas.
2. **II · Otra vez tú:** Otra noche (desde las 20:00), ves una pequeña luz detrás de la granja. Luna sigue a un escarabajo; al reconocerte sale corriendo, pero vuelve dos pasos a mitad de huida para apartar al escarabajo del camino y luego huye. Queda una huella de barro en el escalón.
   - *Pista diurna:* En la cafetería reconoces el dibujo en su cuaderno; Luna se tapa la cara con el menú y **Amelia** se lo baja un poco para que vea la caja.
3. **III · La ventana:** Una noche posterior, el escarabajo se coló por tu ventana (o umbral si la casa modular no tiene ventana trasera) y la cinta de la bolsa de Luna quedó enganchada en la cortina. Si apartas la cortina, el escarabajo vuela libre; Luna ya puede escapar, pero **se queda** y saca un frasco ventilado con una pupa de luciérnaga a punto de nacer. En su cuaderno muestra la orilla del **Lago Superior** llena de luces y un dibujo de la **Rampa del Lago (`Escalera_6`)** rota.
   > **Luna:** Es una luciérnaga. Ya va a salir… Quiero soltarla con las demás. ¿Me acompañas?  
   > **Opciones:** `[1] «Claro, vamos a reparar la rampa»` · `[2] «Te espero en la cafetería para organizarlo»` · `[3] «¿No vas a salir corriendo esta vez?»`
4. **IV · El camino al Lago Superior:** Si `Escalera_6` sigue rota, la reparas con el sistema habitual (8 madera, 4 piedra, 15 monedas según `RepairConfig.luau`). Si ya la habías reparado antes, Luna dobla la esquina de la página admirada (*«¿Tú hiciste esto? Entonces… ¿subimos?»*). Desde las 20:00 eliges «Subir con Luna»; si te rezagas te espera y te tiende la mano al cruzar la primera tabla.
5. **V · Abre la mano:** En la orilla del Lago Superior, Luna abre el frasco; la luciérnaga camina hasta su dedo y acerca su mano a la tuya (ofreces el dedo o apartas una hoja). La luciérnaga vuela, todo queda oscuro un instante y luego **responde una luz, después cinco y al final toda la orilla se ilumina**. Luna aguanta tu mirada y sonríe: *«¿Nos quedamos un poquito más?»*
6. **VI · Otra salida:** Al terminar su siguiente turno, Luna sale de la cafetería buscándote con una **segunda red más pequeña**: *«Esta es para ti. Yo te enseño.»*
- **Recompensa:** **Segunda red de insectos** + **Cuaderno compartido** + **Luciérnagas permanentes** en el Lago Superior de noche + Luna deja de esconderse y te sonríe en la cafetería.

#### Misión 2 · La polilla de las dos lunas *(con Curly y Amelia)*
- **Gancho:** Ya con confianza y tu propia red, Luna te invita a inaugurar el cuaderno compartido buscando una polilla rara de dos manchas que solo aparece de noche.
- **Qué haces en el mapa:** Salen juntos desde las 20:00 revisando 3 puntos: los faroles de la plaza (donde **Curly** frena en seco a *Ramona* para no espantar una polilla posada en la rueda), la **Colina de flores** y el borde de tu granja. Observan la polilla con la red, la dibujan y la liberan.
- **Diálogo interactivo de muestra:**
  > **Luna:** Nunca había dibujado tan rápido… ¿cómo la llamamos en el cuaderno?  
  > **Opciones:** `[1] «La viajera»` · `[2] «Dos lunas»` · `[3] «Estrellita»`
- **Momento de cariño/risa:** Luna te pide firmar la primera página del cuaderno compartido. Al día siguiente en la cafetería, **Amelia** ya conoce el nombre exacto de la polilla y te sonríe cómplice porque Luna no paró de hablar de la salida.
- **Recompensa:** **Colección nocturna de insectos desbloqueada** + **Cuadro de polilla dibujado por Luna** para tu casa + **Monedas**.

#### Misión 3 · La constelación de La Cuchara *(en la Montaña Mirador, con Mia / mención a Flora)*
- **Gancho:** Luna te confiesa que inventa sus propias constelaciones (como *«La Cuchara»*) porque las de los libros le aburren, y te invita a una noche despejada en la **Montaña Mirador del pueblo** — y de paso pregunta intrigada por un resplandor que vio en el **Bosque de Hongos** (*«No era una estrella… ¿fuiste tú?»*).
- **Qué haces en el mapa:** Llevan dos tazas calientes de **Amelia** y panecillos de **Chen Bao** hasta la **Montaña Mirador** (donde **Mia** puede sumarse mirando el cielo con un cartón perforado de estrellas). En diálogo eliges cómo responder sobre el brillo del bosque (guardar el secreto con humor o sonreír misteriosamente) e inventan juntos una constelación nueva.
- **Momento de cariño/risa:** Luna se ríe muchísimo con el nombre que le pusiste a la nueva constelación y dice en voz tranquila: *«Antes siempre miraba el cielo a solas. Contigo ya no me dan ganas de esconderme.»*
- **Recompensa:** **Lámpara / proyector de estrellas** para tu casa + **Monedas** + la constelación queda dibujada en el cuaderno y puedes invitar a Luna a paseos nocturnos cuando quieras.

**Rutina por confianza:** De 11 a 18 trabaja en la cafetería y plaza norte (traje A). A las 18 cambia a traje B y revisa faroles en la plaza sur y oeste. De 20 a 5 pasea detrás de la granja, en el mirador y (tras M1) en el Lago Superior.

---

## Vivero y plaza

### 04 · Sofía — El jardín de los aromas

**Personalidad:** Joven alegre, amable, curiosa y amante de las flores; vive con su tía **Madeline** y reconoce cada planta por su aroma y textura. *(El origen de su pérdida de visión queda reservado para el autor).*

#### Misión 1 · La flor de la Colina *(con Alfred)*
- **Gancho:** Sofía escucha de **Alfred** que en la **Colina de flores** del pueblo brota al atardecer una flor rara cuyo aroma recuerda de niña, pero su tía Madeline no la deja subir sola.
- **Qué haces en el mapa:** Acompañas a Sofía hasta la **Colina de flores**. Arriba examinan 3 matas usando pistas de aroma y textura hasta hallar la flor correcta.
- **Diálogo interactivo de muestra:**
  > **Sofía:** Oye… ¿de qué color está el cielo hoy? Descríbemelo como si fuera un sabor o un sonido.  
  > **Opciones:** `[1] «Como fresas con miel al atardecer»` · `[2] «Como una canción suave de Nicolás»` · `[3] «Como pan recién salido del horno»`
- **Momento de cariño/risa:** Al oler la flor se emociona y te regala una; al bajar al vivero le juegan una broma a **Alfred** envolviéndole un jabón como ramo (*«¡Alfred! Hasta el romero huele a baño»*).
- **Recompensa:** **Semillas de flor exclusiva** para plantar en tu granja + **Jarrón aromático** para tu casa + desbloquea regalarle flores con reacciones únicas por variedad.

#### Misión 2 · El reto de los ojos cerrados *(en la plaza, con Nicolás y vecinos)*
- **Gancho:** Sofía organiza un juego divertido en la plaza: poner nombres graciosos a plantas y frutas según su olor (*«Sopa de gala»*, *«Domingo de sábanas»*, *«Limón con cosquillas»*) y retar a **Nicolás**, **Curly** y vecinos a adivinar con los ojos cerrados.
- **Qué haces en el mapa:** Llevas muestras del vivero y de tus cultivos de la granja (fresa, manzana, tomate), eliges los nombres de las tarjetas y diriges el reto en la plaza.
- **Diálogo interactivo de muestra:**
  > **Sofía:** Ahora te toca a ti cerrar los ojos. Esta vez yo tengo la respuesta.  
  > **Opciones:** `[1] Adivinar en serio por las pistas` · `[2] Decir «jabón de Alfred» en broma` · `[3] Pedir una pista de textura`
- **Momento de cariño/risa:** Los vecinos sueltan disparates divertidísimos mientras Sofía acierta todo solo por olores y pasos; al final elige una flor especial solo para ti.
- **Recompensa:** **Monedas** + el nombre que elegiste aparece en el cartel del vivero/cafetería + **Bebida especial** en la cafetería.

#### Misión 3 · Misión secreta para la tía Madeline *(con Madeline, Chen Bao y Amelia)*
- **Gancho:** Sofía nota que su tía **Madeline** vive tan pendiente de ella que nunca descansa ni se da un gusto. Te recluta como cómplice para montarle una tarde libre sorpresa.
- **Qué haces en el mapa:** Consigues un pan dulce con **Chen Bao**, reservas la mesa junto a la ventana con **Amelia** y llevas flores frescas del vivero o tu granja. Si te cruzas con Madeline por la plaza, eliges excusas graciosas en diálogo para no delatar la sorpresa.
- **Momento de cariño/risa:** Llevan a Madeline a la cafetería con una excusa y Sofía le regala un **separador de tela hecho a mano** para su libro (porque siempre usaba una galleta aplastada). Madeline se emociona y ambas te tratan como familia.
- **Recompensa:** **Monedas + pastel/receta casera** + desde ese día Madeline pasa tardes descansando en la cafetería.

**Rutina:** De 8 a 13 visita el vivero y la plaza oeste. De 13 a 19 pasea por la plaza norte/sur y participa en charlas. A las 19 vuelve a casa con Madeline.

---

### 05 · Madeline — Una tarde para ella

**Personalidad:** Tía de Sofía; cariñosa, protectora, excelente cocinera y «tía regañona buena onda» que siempre pregunta si comiste y llevas agua.

#### Misión 1 · El ingrediente secreto de Mei Wei *(con Mei Wei y Claudia)*
- **Gancho:** Madeline te confiesa en secreto que **Mei Wei** le dio su receta de caldo… pero sospecha que le escondió el ingrediente clave a propósito. Te recluta como «espía culinario».
- **Qué haces en el mapa:** Preguntas en el Mercado a **Claudia** qué verduras le aparta a Mei Wei, cosechas **Tomates y Zanahorias** en tu granja y vas al Restaurante a sacarle la verdad a **Mei Wei**.
- **Diálogo interactivo de muestra:**
  > **Mei Wei:** ¿Un ingrediente secreto? Yo solo cocino con respeto.  
  > **Opciones:** `[1] Halagarlo exageradamente como el mejor chef del mundo` · `[2] «Chen Bao dice que su pan sabe mejor que tu caldo»` · `[3] Pedírselo con honestidad para Madeline`
- **Momento de cariño/risa:** Mei Wei cae en la trampa (o se ríe al notar el plan) y revela el truco (un toque de manzana/paciencia). Madeline los invita a probar el caldo perfecto en su casa.
- **Recompensa:** **Receta de Caldo Especial** para tu cocina (con bono temporal) + **Olla decorativa** para tu casa + **Monedas**.

#### Misión 2 · Inspección de tía *(visita a tu granja con Mia y Lucas)*
- **Gancho:** Madeline se entera de que trabajas horas bajo el sol y aparece de visita en tu granja con una cesta de comida para «inspeccionar» si tú, **Mia** y **Lucas** están comiendo bien y ordenando la casa.
- **Qué haces en el mapa:** Le das un tour por tu granja (casa, cultivos y zona de carga) mientras Mia y Lucas intentan quedar bien con respuestas divertidas.
- **Diálogo interactivo de muestra:**
  > **Madeline:** A ver ese campo… ¿seguro que beben suficiente agua los tres?  
  > **Opciones:** `[1] Presumir tus cultivos recién regados` · `[2] «Lucas solo toma café y clavos»` · `[3] Invitarla a comer manzanas en el banco de Mia`
- **Momento de cariño/risa:** Al ver cuánto se cuidan entre los tres, se ablanda y confiesa que tras todo lo que pasó con Sofía le daba miedo soltarla, pero la calidez de tu granja le devuelve la paz.
- **Recompensa:** **Cesta de comidas caseras** + **Mantel/decoración hogareña** para tu casa + Madeline a veces deja notas cariñosas o comida cerca del camino.

#### Misión 3 · Las páginas voladas *(puentes y Lago norte del pueblo, con Curly o Luna)*
- **Gancho:** Una ráfaga de viento en la plaza arranca varias páginas del viejo cuaderno de recetas y recuerdos de Madeline y las vuela hacia el **río y el lago norte del pueblo**.
- **Qué haces en el mapa:** Sigues el rastro de 4 hojas sueltas cruzando los puentes del pueblo hasta el **lago norte** (zona de exploración). Cada hoja muestra una anécdota graciosa o tierna del pueblo; la última la atrapa **Curly** o **Luna** junto a los arbustos.
- **Momento de cariño/risa:** Al devolverle el cuaderno intacto, Madeline te abraza como a un sobrino más y te pide escribir tu propia primera receta o nota en la última página en blanco.
- **Recompensa:** **Monedas + semillas** + **Estante de libros de cocina** para tu casa + tu nota queda legible cuando Madeline lee en la cafetería.

**Rutina:** De 8 a 13 compra en el mercado y pasea por la plaza oeste. De 13 a 19 alterna plaza norte y cafetería (especialmente tras M3 de Sofía). A las 19 vuelve a casa.

---

### 06 · Alfred — ¿Dónde ponemos la silla?

**Personalidad:** Dueño veterano del Vivero; paciente, sabio y nostálgico. Cuida sus flores en memoria de su esposa fallecida (aún mueve una silla dos centímetros junto a la siguiente flor por abrirse).

#### Misión 1 · La flor más valiente *(cultivo en tu granja)*
- **Gancho:** Alfred guarda una última semilla dormida que su esposa llamaba *«la flor más valiente»* porque brotaba hasta en tierra difícil. En el vivero nunca volvió a germinar y él teme haber perdido la mano.
- **Qué haces en el mapa:** Primero haces la apuesta amistosa de dónde colocar su silla entre dos botones florales (*«Hacía tiempo que nadie me discutía por la silla»*). Luego te confía esa semilla única para **plantarla y regarla en tu granja** (`Azada` + `Regadera`) hasta florecer y llevársela.
- **Diálogo interactivo de muestra:**
  > **Alfred:** ¿De verdad brotó en tu parcela? Déjame verla de cerca…  
  > **Opciones:** `[1] «Tu esposa tenía razón, es valiente»` · `[2] «¿Ahora sí ponemos dos sillas?»` · `[3] «Fue gracias a tus consejos»`
- **Momento de cariño/risa:** Alfred sonríe emocionado, coloca **dos sillas** juntas frente a la maceta y dice: *«Le habrías caído muy bien. Te habría llenado los bolsillos de semillas.»*
- **Recompensa:** **Desbloqueo de semillas raras/nuevas en el Vivero** + **Silla de jardín / maceta especial** para tu granja/casa + **Monedas**.

#### Misión 2 · El jardín del mirador *(Montaña Mirador del pueblo, con Amelia o Chen Bao)*
- **Gancho:** Alfred cuenta que hace décadas subía con su esposa a la **Montaña con vista panorámica del pueblo** para cuidar unas flores silvestres al atardecer, pero con la edad ya no puede subir solo.
- **Qué haces en el mapa:** Preparan un pequeño paquete (flores + té/pan de **Amelia** o **Chen Bao**) y suben despacio juntos hasta la **Montaña Mirador**, charlando sobre cómo era el pueblo antes y cómo conoció a su esposa.
- **Momento de cariño/risa:** Al llegar arriba descubren que las flores que plantaron hace años siguen brotando solas mirando el valle. Alfred bromea sobre sus rodillas y te agradece poder volver a verlo una vez más.
- **Recompensa:** **Semillas de regalo + descuento/bono en el Vivero** + **Monedas** + queda un rincón de descanso con flores en el mirador.

#### Misión 3 · El club del silencio *(con Víctor)*
- **Gancho:** Encuentras el vivero con un letrero de *«Vuelvo en 5 minutos»* (pero lleva una hora). Siguiendo pistas hallas a Alfred sentado en el suelo de la Tienda de Animales junto a **Víctor**, ambos súper serios intentando contar gallinas porque cada vez que una se mueve pierden la cuenta.
- **Qué haces en el mapa:** Te sientas con ellos en una escena interactiva cómica: una gallina intenta saquear el bolsillo de semillas de Alfred y decides cómo distraerla (semillas tuyas, ayudar a Víctor o seguirles la cuenta). Luego ayudas a Alfred a cargar un saco de semillas de regreso al vivero.
- **Momento de cariño/risa:** Sin hablar casi nada se nota cuánto se acompañan; Alfred confiesa que a veces le pesaba el silencio del vivero, pero entre Sofía, Víctor y tu granja, el pueblo volvió a florecer.
- **Recompensa:** **Bolsa surtida de semillas gratis** + **Macetero rústico** para tu granja + Alfred y Víctor se reúnen en tardes alternas.

**Rutina:** Atiende el Vivero todo el día, gira macetas hacia la luz y conserva la etiqueta/nombre de la exposición de Sofía y el fósil de Gabriel si se prestó al vivero.

---

## Teatro, sastrería y café

### 07 · Nicolás — La música del valle

**Personalidad:** Joven músico bohemio, tranquilo y alegre del `Teatro_1`. Encuentra ritmo en todo (la fuente, tu azada), saluda a una butaca vacía que siempre se levanta de golpe y visita a **Lucien** por sus trajes de función.

#### Misión 1 · La melodía de la granja *(visita a tu granja, con Sofía)*
- **Gancho:** Nicolás está componiendo una canción dedicada a tu granja, pero lleva semanas atascado con el final y quiere pasear contigo por 3 rincones para «escuchar cómo suena tu tierra».
- **Qué haces en el mapa:** Lo guías por tus cultivos mientras trabajas, junto a un puente/río y cerca del Bosque de Hongos o mirador. En cada parada eliges en diálogo qué sonido destacar (*el agua*, *la azada*, *el viento* o *una broma sobre Mia y Lucas*).
- **Diálogo interactivo de muestra:**
  > **Nicolás:** Escucha ese compás… si tu granja tuviera un coro, ¿de qué hablaría?  
  > **Opciones:** `[1] De empezar de cero sin miedo` · `[2] De manzanas y amigos ruidosos` · `[3] De la calma cuando cae la tarde`
- **Momento de cariño/risa:** Tus elecciones forman los versos reales de la canción; al volver al teatro la estrena para ti (con **Sofía** escuchando atenta) y la bautiza en honor a tu granja.
- **Recompensa:** **Caja de música / instrumento decorativo** para tu casa (reproduce melodía al tocarlo) + **Monedas** + la canción entra en su repertorio.

#### Misión 2 · Noche de estreno en apuros *(con Lucien, Curly y vecinos)*
- **Gancho:** Falta poco para una función especial y todo se complica: su traje sigue con **Lucien** por un botón en la manga, una partitura voló por la plaza y Nicolás está muertísimo de nervios ensayando con la butaca vacía.
- **Qué haces en el mapa:** Recoges/resuelves el traje en `Sastreria_1`, recuperas la partitura cerca de la fuente (donde **Curly** practica aplausos) e invitas a 3 vecinos. Durante el show se atasca la butaca y eliges desde el público cómo salvarlo (*bajar la butaca*, *hacerle señal a Curly* o *tararear el ritmo*).
- **Momento de cariño/risa:** La plaza estalla en aplausos y Nicolás te dedica la reverencia final; el gesto con el que lo ayudaste se repite en funciones futuras.
- **Recompensa:** **Monedas + póster del teatro / farol de escenario** para tu casa + activa **veladas musicales periódicas** en el teatro.

#### Misión 3 · El eco de la Roca de Pascua *(exploración de `RocaPascua_1` y `CuevaPueblo_1`)*
- **Gancho:** Nicolás oyó el rumor de que junto a `RocaPascua_1` y `CuevaPueblo_1` el viento produce «una nota imposible que canta sola» y quiere descubrirla.
- **Qué haces en el mapa:** Exploran juntos hasta la Roca de Pascua y la entrada de la cueva, probando acciones en diálogo (*silbar*, *golpear suavemente una piedra*, *escuchar la grieta*).
- **Momento de cariño/risa:** El «canto místico» resulta ser el viento mezclado con ranas y grillos… pero Nicolás se muere de risa e improvisa una canción pegajosa sobre la Roca de Pascua (pidiéndote no contarle a Lucien que enlodó las botas).
- **Recompensa:** **Monedas + mini estatua de Roca de Pascua** para decorar tu granja + nueva canción cómica en su repertorio.

**Rutina:** Desde las 9 ensaya en la plaza este y frente al teatro. A las 14 visita a Lucien en la sastrería y la plaza sur. A las 18 cambia al traje B para tocar en el teatro. A las 23 vuelve a casa.

---

### 08 · Lucien — El arte del estilo

**Personalidad:** Sastre joven, elegante, de cabello plateado, carismático y teatral (*«Hay tres clases de personas: las que combinan, las que no y las que me visitan»*), aunque en secreto cose mejor cuando alguien le hace compañía.

#### Misión 1 · Operación: Vestir a Lucas *(con Lucas y Mia)*
- **Gancho:** Lucien está indignado porque **Lucas** usa siempre la misma ropa manchada de trabajo y proclama que *«nadie se resiste a la elegancia de mi taller»*. Te contrata como cómplice para arrastrar a Lucas a probarse algo nuevo.
- **Qué haces en el mapa:** Buscas a **Lucas** (con apoyo bromista de **Mia**), lo convences en diálogo (*prometerle tela indestructible*, *sobornarlo con pan de Chen Bao* o *decirle que Mia quiere verlo elegante*) y en `Sastreria_1` eliges entre 3 estilos (uno absurdamente pomposo y dos buenos).
- **Diálogo interactivo de muestra:**
  > **Lucas:** Si esta cosa tiene volantes, salgo por la ventana.  
  > **Opciones:** `[1] «Pruébate el elegante solo un segundo, por favor»` · `[2] «Lucien, hazle algo resistente con bolsillos»` · `[3] «Mia ya viene con la cámara»`
- **Momento de cariño/risa:** Tras un intento cómico demasiado pomposo, Lucien deja de presumir y le diseña una chaqueta de trabajo comodísima con bolsillos reforzados para clavos. Lucas se sorprende (*«Oye… esto sí sirve»*) y Lucien trata de disimular su alegría.
- **Recompensa:** **Accesorio / prenda cosmética exclusiva** para tu avatar + **Monedas** + descuento/desbloqueo especial en la Sastrería.

#### Misión 2 · Tintes del valle *(cultivos de tu granja)*
- **Gancho:** Lucien quiere lanzar su colección *«Colores del Valle»* usando tintes 100 % naturales y necesita ingredientes frescos de tu granja.
- **Qué haces en el mapa:** Cosechas y entregas **Arándanos** (azul noche), **Fresas o Tomates** (rojo carmesí) y **Zanahoria o Calabaza** (dorado cálido). En el mostrador eliges la paleta y el nombre de la nueva pieza.
- **Momento de cariño/risa:** Mientras cose junto a la ventana contigo al lado, baja la pose teatral y te confiesa la vergüenza de su primera chaqueta con tres mangas (*«La llamé "vanguardia", pero ese día casi cierro el taller»*), admitiendo que cose mucho mejor acompañado.
- **Recompensa:** **Prenda/accesorio o alfombra/tapiz con los colores elegidos** para tu casa + la pieza queda exhibida en la vitrina de la Sastrería con tu nombre.

#### Misión 3 · El misterio de la tela burdeos *(con Claudia, Curly y Nicolás)*
- **Gancho:** A Lucien le desaparece un rollo de tela burdeos carísimo y entra en modo drama total, acusando en broma a **Claudia** por la vieja venganza de las peras.
- **Qué haces en el mapa:** Sigues un rastro de hilos de colores por la plaza: hablas con **Claudia** (indignada y chistosa), revisas la rueda de *Ramona* con **Curly** y llegas hasta el teatro o la tienda de **Víctor**, pudiendo calmar el drama de Lucien o echarle más leña en diálogo.
- **Momento de cariño/risa:** Descubren que fue un malentendido ridículo (**Nicolás** agarró la bolsa equivocada o una gallina jaló el hilo)… y queda al descubierto que Lucien estaba cosiendo en secreto un pañuelo burdeos de regalo para hacer las paces con Claudia.
- **Recompensa:** **Monedas + espejo/perchero de sastre** para tu casa + tregua cómica visible en los diálogos de Lucien y Claudia.

**Rutina:** Atiende en `Sastreria_1`, recibe a Nicolás a partir de las 14 y cose junto a la ventana por la tarde.

---

### 09 · Amelia — Sin prisa y con miel

**Personalidad:** Compañera de Luna en `Cafeteria_1`; tranquila, dulce, pausada (*«Si el café se enfría, lo llamamos "café tranquilo"»*) y amante absoluta de la miel.

#### Misión 1 · La carrera más lenta del valle *(con Sara y Chen Bao)*
- **Gancho:** **Sara** pidió un café urgente desde la Herrería… y Amelia lo está preparando *a cámara lenta* mientras cuenta nubes. Te pide con total calma llevarle el pedido junto a un panecillo de **Chen Bao**.
- **Qué haces en el mapa:** Recoges el pan recién hecho donde **Chen Bao**, vuelves a que Amelia le ponga miel (en diálogo puedes intentar apurarla y ella responde todavía más lento) y llevas la bandeja a **Sara** y a un par de clientes de la plaza.
- **Diálogo interactivo de muestra:**
  > **Amelia:** Ya casi está… solo falta mirar cómo cae la gotita de miel…  
  > **Opciones:** `[1] «¡Amelia, Sara va a derretir el yunque!»` · `[2] «Tienes razón, la gotita es relajante»` · `[3] «¿Me preparas uno a mí también?»`
- **Momento de cariño/risa:** Aunque el café llega tibio, Sara lo prueba con el pan con miel, frena por primera vez en el día y admite que está buenísimo. Al volver, Amelia te invita a sentarte junto a la ventana sin prisas.
- **Recompensa:** **Cafetera / set de tazas** para tu casa + **Café con miel** (bono temporal) + **Monedas**.

#### Misión 2 · La miel del valle *(frutos de tu granja y Colina de flores)*
- **Gancho:** Amelia quiere estrenar un menú con el sabor real del valle combinando miel silvestre y fruta de tu granja, pero caminar tanto le da sueño.
- **Qué haces en el mapa:** Cosechas frutas dulces (**Fresas**, **Arándanos** o **Manzanas**) y recoges un pequeño panal/flores silvestres cerca del bosque o la Colina de flores. En la cafetería eliges qué especialidad inaugurar (*Miel de Fresa*, *Miel de Manzana* o *Miel del Bosque*).
- **Momento de cariño/risa:** Amelia prueba la mezcla como crítica experta y confiesa que antes vivía corriendo en la ciudad hasta que llegó a este pueblo y prometió no volver a apresurarse nunca más.
- **Recompensa:** **Tu bebida/postre queda en el menú de la Cafetería** + **Tarro de miel decorativo** para tu casa + **Monedas** *(y bono futuro cuando se desbloqueen las colmenas en P3)*.

#### Misión 3 · Paquete de rescate para Luna *(con Luna y Chen Bao)*
- **Gancho:** **Luna** salió volando tras su turno (muerta de sueño por trasnochar viendo estrellas) y olvidó su taza favorita y una hoja de su cuaderno. Amelia la tapa con su platito de siempre, pero sabe que a Luna le dará pena volver por ella.
- **Qué haces en el mapa:** Armas con Amelia un paquete (taza tapada, pan dulce de **Chen Bao** y fruta tuya) y buscas a **Luna** al atardecer/noche en la plaza oeste o detrás de la granja.
- **Momento de cariño/risa:** Luna se sonroja leyendo la nota pegada en la taza (*«Tómate el café antes de perseguir polillas — A.»*). Al día siguiente Amelia coloca **un segundo platito y una mesa reservada para ti** junto a la ventana: *«Me gusta cuando vienes. No hace falta hablar todo el tiempo.»*
- **Recompensa:** **Monedas + mesa/cojín de café** para tu casa + bebida de cortesía en «tu mesa» de la cafetería.

**Rutina:** Atiende siempre en `Cafeteria_1`, tapa tazas con platito, conversa con Madeline y Luna y sirve tu receta elegida.

---

## Bosque, mina y costa

### 10 · Flora — La druida del Bosque de Hongos

**Requisito previo:** Haber completado el **Acto 3 de Mia (*El secreto del abuelo*)**, donde Flora se revela junto al estanque y explica el sacrificio del abuelo frente a la empresa.  
**Personalidad:** Protectora, mística y serena, pero con un humor seco encantador y una curiosidad genuina por el pueblo humano del que pasó años escondida.

#### Misión 1 · El último hongo rebelde *(Árbol Mágico y `MagicEssence`)*
- **Gancho:** Flora intenta recibirte con una ceremonia mística encendiendo los hongos del claro en fila… pero el más pequeño siempre se enciende tarde (*«Llevamos años ensayando esta parte»*). Una raíz del árbol necesita energía desde tu granja.
- **Qué haces en el mapa:** Recoges **Hongos Luminosos (`MagicEssence`)**, desbloqueas una mejora en el **Árbol Mágico** y sigues el rastro luminoso de una raíz hasta tus cultivos o un camino/puente reparado en tu parcela.
- **Diálogo interactivo de muestra:**
  > **Flora:** *(A punto de levantar la mano)* Espera… el pequeño quiere ir primero. ¿Qué hacemos?  
  > **Opciones:** `[1] Esperar al honguito pequeño` · `[2] Dar tú la señal ahora` · `[3] Aplaudirle al pequeño para animarlo`
- **Momento de cariño/risa:** Si lo esperas, el honguito inicia la secuencia y todo el claro le responde (*«¿Y si era yo la que iba tarde?»*). Flora suelta su pose solemne y se ríe contigo por primera vez.
- **Recompensa:** **Bono de `MagicEssence`** + **Hongo luminoso decorativo** para tu granja/casa + el honguito pequeño siempre abre el saludo de luces del claro.

#### Misión 2 · Tesoros del mundo humano *(con Chen Bao, Alfred, Amelia y opcionalmente Luna)*
- **Gancho:** Tras años escondida por miedo a la empresa, Flora nunca ha probado nada del pueblo actual, pero te oye hablar tanto de los vecinos que siente curiosidad por tres «tesoros humanos»: pan caliente, flores de vivero y café con miel.
- **Qué haces en el mapa:** Traes del pueblo un panecillo de **Chen Bao**, una flor/semilla de **Alfred** y una taza con miel de **Amelia** (opcionalmente **Luna** te acompaña de noche hasta la entrada del claro). Le explicas cada objeto con respuestas poéticas o graciosas.
- **Momento de cariño/risa:** Flora analiza el pan caliente como un artefacto místico ancestral (*«¿Cómo hicieron esto con simple trigo y fuego?»*) y queda fascinada con la miel. Confiesa que por primera vez en años siente que este valle ya no es un lugar del que tenga que esconderse.
- **Recompensa:** **`MagicEssence` + semillas/frutos especiales** + **Farol de esporas mágicas** para tu casa + desbloquea Misión 4.

#### Misión 3 · Las huellas del bosque *(con Mia y Luna)*
- **Gancho:** Tres marcas antiguas que Flora talló para guiar la magia del bosque por el valle (las que **Mia** de niña creía huellas de una gallina gigante) están tapadas por maleza y escombros.
- **Qué haces en el mapa:** Recorres 3 puntos de tu granja (sendero del bosque, **Isla Central** o cercanía del **Lago Superior**, y un puente reparado), limpias los obstáculos y dejas una manzana o flor en cada marca.
- **Momento de cariño/risa:** Al activar la última marca, una ola de luz y luciérnagas cruza el estanque del claro; Flora talla una diminuta huella de gallina junto a la marca vieja para hacer reír a Mia y afirma que el abuelo estaría orgulloso.
- **Recompensa:** **Bono de `MagicEssence`** + **Piedra rúnica / nenúfar luminoso** (decoración exterior) + el claro del Árbol Mágico brilla más intenso al anochecer.

#### Misión 4 · La prima del bosque *(Flora disfrazada en el pueblo con `NPC_Flora_B`)*
- **Gancho:** *(Tras Misión 2)* El pan y la miel despertaron por completo su curiosidad: Flora decide **bajar al pueblo disfrazada usando su atuendo casual B (`NPC_Flora_B`)**, haciéndose pasar por una prima/familiar lejana del protagonista para conocer el pueblo sin revelar que es la druida.
- **Qué haces en el mapa:** La acompañas en un paseo secreto por la Panadería de **Chen Bao**, la Cafetería de **Amelia** y el Vivero de **Alfred** (donde se cruzan con **Sofía** o **Lucien**). Cada vez que Flora está a punto de delatarse (ej. hablando con las plantas, maravillándose demasiado con un panecillo o cuando **Sofía** comenta que *«huele a musgo luminoso del bosque»*), tienes que cubrirla en **diálogo interactivo**.
- **Diálogo interactivo de muestra:**
  > **Flora (disfrazada):** Saludos, seres humanos… digo, ¡buenos días, vecinos! ¿Este pan lleva bendición de trigo?  
  > **Opciones:** `[1] «Jaja, es que mi prima vive muy lejos en las montañas»` · `[2] «Es poeta, habla así siempre»` · `[3] «¡Mira, Chen Bao, un panecillo nuevo!» (distraer)`
- **Momento de cariño/risa:** Logran terminar el recorrido sin que nadie descubra su identidad (aunque Sofía y Amelia te guiñan un ojo cómplices). De regreso al claro, Flora se quita el sombrero feliz y admite que el abuelo tenía razón: la gente de este pueblo vale la pena protegerla.
- **Recompensa:** **Bono de `MagicEssence` + Cuadro/sombrero recuerdo del paseo** para tu casa + en días especiales (y en el **Gran Aniversario del Pueblo**), Flora puede bajar brevemente al pueblo disfrazada con `NPC_Flora_B`.

**Rutina:** Sentada junto al Árbol Mágico en `BosqueHongos_1` (observa hojas por la mañana, examina la marca al atardecer y cuenta luces de noche). Tras M4, realiza visitas esporádicas al pueblo disfrazada.

---

### 11 · Gabriel — El minero del tren

**Llegada:** Tras restaurar y habilitar la mina (`Escalera_1`/`Escalera_2`, `EntradaMina_1`, `ViaTren_1`), el jugador contacta con Gabriel y él llega en tren trayendo minerales.

#### Misión 1 · Pasajero en primera clase *(con Alfred)*
- **Gancho:** Al bajar del tren emocionado, Gabriel sale corriendo de vuelta al vagón por su roca favorita (*«¡Cuidado! Esa venía en primera»*). Al abrir su caja, la piedra se partió con el viaje y faltan pedazos por el andén y la cantera.
- **Qué haces en el mapa:** Picas depósitos en `Cantera_1` y recoges 3 fragmentos cerca de `ViaTren_1`. Al unirlos descubren un **fósil de hoja antigua** dentro de la roca. En diálogo eliges exhibirlo en la mina o prestárselo a **Alfred** en el Vivero y ponerle nombre a la vitrina.
- **Momento de cariño/risa:** Gabriel, que al inicio solo calculaba el precio de venta, le arranca la etiqueta maravillado y te enseña su colección infantil: incluido un trozo de carbón etiquetado orgullosamente como *«Diamante»*.
- **Recompensa:** **Habilita el comercio de minerales** + **Vitrina de fósil/cristal** para tu casa + **Minerales y monedas**.

#### Misión 2 · La veta imposible *(con Sara en `Cantera_1` y `CuevaPueblo_1`)*
- **Gancho:** Gabriel jura haber detectado la vibración de un mineral rarísimo único del valle y reta a **Sara** a forjar algo con él; Sara le dice que se lo traiga si quiere dejar de ser llamado «coleccionista de piedritas».
- **Qué haces en el mapa:** Exploras con Gabriel la **Cantera NE (`Cantera_1`)** y la **Cueva del pueblo (`CuevaPueblo_1`)** picando vetas brillantes con el Pico. En diálogo eliges seguir su «instinto dramático de minero» o revisar las grietas con calma, y luego le llevan la pieza a **Sara**.
- **Momento de cariño/risa:** El mineral resulta real y precioso; Sara queda fascinada, reconoce a Gabriel como un experto y ambos celebran entre chispas.
- **Recompensa:** **Bono/descuento para mejorar el Pico** en la Herrería + **Lámpara de cristal mineral** para tu casa + **Monedas**.

#### Misión 3 · El tren no espera *(con Juan y Chen Bao)*
- **Gancho:** Gabriel tiene que despachar muestras en el próximo tren, pero de pura emoción volcó una vagoneta, le faltan cajas y ni ha desayunado.
- **Qué haces en el mapa:** Recoges las rocas dispersas junto a `EntradaMina_1`, aportas madera/refuerzos (o pasas con **Juan**) y le llevas un panecillo de **Chen Bao**, bromeando con su hiperactividad en diálogo.
- **Momento de cariño/risa:** Cargan todo justo antes del silbato; Gabriel se desploma en el andén comiendo el pan y confiesa que antes viajaba solo de mina en mina, pero ahora tu granja es su parada favorita porque aquí tiene amigos.
- **Recompensa:** **Cofre de minerales variados + Monedas** + **Casco / vagoneta mini decorativa** para tu granja/casa + ofertas sorpresa en futuros viajes del tren.

---

### 12–13 · Santiago y Manolín — Los pescadores inseparables

**Regla narrativa aprobada:** **Santiago** (mayor, humilde, perseverante) y **Manolín** (leal, tierno y servicial) aparecen y protagonizan **siempre juntos** todas sus historias como dúo inseparable.  
**Llegada:** Unos días después de desbloquear la costa (`Escalera_4`/`Puente_4`), aparecen tras un naufragio en `PlayaMuelle_1`.

#### Misión 1 · ¿Nos presta otra taza? *(Naufragio y reparación del barco, con Juan)*
- **Gancho:** Encuentras un remo en la arena, a **Santiago** achicando agua de su barca rota con una tacita (*«Buenas. ¿Nos presta otra taza?»*) y a **Manolín** sujetando la cuerda mientras le cede el único asiento seco al viejo.
- **Qué haces en el mapa:** Aportas madera de tu granja para la tabla partida de la proa, ayudas a Manolín a inclinar la barca para ver el desagüe, sigues un rastro de corchos en la playa (o pides un tapón a **Juan** en la Ferretería) y empujan juntos la barca al agua para probarla.
- **Diálogo interactivo de muestra:**
  > **Santiago:** La tormenta no fue para tanto. Solo nos faltó otra taza.  
  > **Opciones:** `[1] «Manolín dice que las olas medían diez metros»` · `[2] «¿Listos para echarla al agua?»` · `[3] «¿De dónde sacaste tres almuerzos?»`
- **Momento de cariño/risa:** La barca flota perfecta; Santiago saca **tres almuerzos** envueltos de debajo del asiento (*«Por si pasaba usted. Ya me equivoqué una vez»*, recordando cuando Manolín partió hasta una aceituna en dos) y ambos abren su comercio de pesca.
- **Recompensa:** **Habilita el comercio de pesca** + **Caña inicial y cebo** + **Monedas**.

#### Misión 2 · El nombre de la barca *(Protagonismo de Manolín junto a Santiago)*
- **Gancho:** Tras reparar la barca, **Manolín** levanta la caja de aparejos y encuentra la mitad de un viejo rótulo de madera que dice `«Santiago y…»`. Se empeña en buscar el resto por la playa.
- **Qué haces en el mapa:** Recorren la playa y la costa este buscando trozos de madera entre la arena y rocas hasta recuperar la segunda tabla… que está en blanco. Al regresar junto a la barca, **Santiago** le entrega un pincel a Manolín.
- **Momento de cariño/risa:** Santiago dice *«Esa parte te toca a ti»* y Manolín pregunta emocionado *«¿Con mi letra?»*. Juntos eligen si colgar el rótulo **`«Santiago y Manolín»`** en la embarcación o en el puesto del muelle.
- **Recompensa:** **Timón / bandera marinera decorativa** para tu casa o granja + **Monedas** + el rótulo permanente en el muelle/barca.

#### Misión 3 · El pez que siempre se escapa *(Pesca en `MuellePlaya_1` y `MuelleLago_1`, con Mei Wei)*
- **Gancho:** Santiago es humilde en todo menos con una leyenda: *«El Bigotón»*, un pez enorme que le robó el anzuelo hace años y que jura haber visto de nuevo. Manolín sonríe porque ya escuchó la historia cien veces.
- **Qué haces en el mapa:** Pescan los tres primero en `MuellePlaya_1` y luego suben al **Muelle del Lago Superior (`MuelleLago_1`)** usando un cebo especial (con fruta/cosecha de tu granja o consejo de **Mei Wei**), bromeando en diálogo sobre cómo el pez crece más cada vez que Santiago lo cuenta.
- **Momento de cariño/risa:** ¡El pez enorme **sí existe** y pica! Al sacarlo, Santiago y Manolín te dejan decidir: **soltarlo al agua** (para mantener viva la leyenda) o **llevarlo a Mei Wei** para armar un banquete en el muelle.
- **Recompensa:** **Caña o cebo especial** + **Cuadro/trofeo de pesca** para tu casa + **Monedas**.

#### Misión 4 · El farol de la costa *(Ambiente nocturno, con Lucas)*
- **Gancho:** De noche la costa queda muy oscura y temen que otro bote choque contra los islotes rocosos. Quieren levantar un farol guía al final de `MuellePlaya_1`, pero necesitan ayuda con los troncos y la estructura.
- **Qué haces en el mapa:** Reúnes madera, piedra y una lámpara con ayuda de **Lucas** (o **Juan**) y montan juntos el farol en el muelle al atardecer; tú eliges el color de la luz (dorado cálido, azul marino o verde esmeralda).
- **Momento de cariño/risa:** Al reflejarse la luz sobre el mar oscuro, Santiago mira a Manolín y confiesa que naufragar aquí fue su mayor golpe de suerte porque al fin tienen un puerto al que siempre volver.
- **Recompensa:** **Farol marinero permanente en el muelle** (y versión decorativa para tu granja/casa) + **Bono de pesca nocturna** + **Monedas**.

---

## Mercado y oficios

### 14 · Sra. Claudia — La jefa del Mercado

**Personalidad:** Directa, exigente, justa y trabajadora; dirige `Mercado_1` junto a Moe, Larry y Curly. Rara vez reparte elogios, pero cuida de su gente en silencio.

#### Misión 1 · La caja número tres *(Logística en `MesaCarga_1` y `CaminoPueblo`)*
- **Gancho:** Claudia ve que ya empiezas a cosechar en serio y te lanza un reto: *«Cualquiera vende tres manzanas del suelo. Si quieres sitio fijo en mi mercado, tráeme una carga de verdad.»*
- **Qué haces en el mapa:** Cultivas una variedad propia, llenas tu canasta/caja en `MesaCarga_1` y la llevas a pie por `CaminoPueblo` hasta el Mercado.
- **Diálogo interactivo de muestra:**
  > **Claudia:** Primero que cobre. Luego aplauden. ¿Qué variedad quieres que lleve el nombre de tu granja?  
  > **Opciones:** `[1] Elegir tu cultivo estrella` · `[2] «¿De verdad me guardas una caja?»` · `[3] «Moe ya quería dar un discurso»`
- **Momento de cariño/risa:** Saca una **tercera caja** de debajo del mostrador con el letrero de tu granja y revela que ella empezó con una mesa y dos cajas prestadas (*«A mí también me guardaron un sitio»*).
- **Recompensa:** **Caja #3 exhibida permanentemente en el Mercado** (con pequeño bono al cultivo destacado que elijas) + **Monedas** + caja rústica decorativa.

#### Misión 2 · La venta honesta *(con Chen Bao, Mei Wei y Madeline)*
- **Gancho:** Un lote de frutas llegó golpeado por una curva cerrada de **Curly** con *Ramona*. Claudia se niega a tirarlas o engañar (*«Se venden para tarta y se dice la verdad»*) y te pone a prueba como su vendedor invitado.
- **Qué haces en el mapa:** Negocias el lote con **Chen Bao** (tartas), **Mei Wei** (salsas/caldos) y **Madeline** (mermelada) eligiendo enfoque en diálogo (honestidad directa estilo Claudia, trueque por panecillos o discurso exagerado).
- **Momento de cariño/risa:** Al regresar con todo colocado y un buen trato de panecillos con Chen Bao, Claudia te da su máximo cumplido: *«Trabajas bien. No lo repito, así que recuérdalo.»*
- **Recompensa:** **Monedas extra + panecillos de Chen Bao** + **Pizarra de precios / letrero rústico** para tu granja.

#### Misión 3 · El día libre imposible *(con Moe, Larry, Curly y Amelia)*
- **Gancho:** Los tres empleados notan que Claudia lleva años sin tomarse una tarde libre y te piden ayudarla a ir a tomar café con **Amelia** mientras ustedes cuatro mantienen el Mercado a flote.
- **Qué haces en el mapa:** Convences a Claudia en diálogo con argumentos lógicos y luego apagas 3 mini-caos en el puesto: ordenar cajas con **Moe**, cuadrar una lista absurda con **Larry** y frenar a **Curly** antes de regalar verduras.
- **Momento de cariño/risa:** Al volver, Claudia nota al instante una caja torcida, pero sonríe un segundo al verlos agotados: *«No se cayó el puesto. Buen trabajo.»* Luego te susurra: *«Son buenos chicos. Si les dices que dije eso, te cobro el doble.»*
- **Recompensa:** **Monedas + bono temporal de ventas** + **Toldo/puesto decorativo** para tu granja + pausas ocasionales de Claudia en la cafetería.

---

### 15–17 · Moe, Larry y Curly — El trío del Mercado

**Regla narrativa aprobada:** **Moe** (jefe autoproclamado del pasillo), **Larry** (obsesivo de las listas y cuentas) y **Curly** (despistado simpático dueño de la carretilla *Ramona*) actúan **siempre como trío cómico inseparable**.

#### Misión 1 · El caso de la pera desaparecida
- **Gancho:** **Larry** entra en pánico porque falta **exactamente una pera** en su inventario, **Moe** acordonó el pasillo dando órdenes contradictorias y **Curly** está súper tenso sujetando inmóvil a *Ramona*.
- **Qué haces en el mapa:** Haces de detective interrogando a los tres (diálogos absurdos donde se delatan solos) hasta descubrir que Curly usó la pera como freno debajo de la rueda de *Ramona*. Consigues un taco de madera (tuyo o de **Juan**) para cambiarla.
- **Momento de cariño/risa:** Claudia aparta la pera golpeada para tarta; al día siguiente Curly le pinta una carita sonriente de pera al taco de madera y los tres te nombran oficialmente **«Inspector de Ruedas»**.
- **Recompensa:** **Monedas + madera/frutas** + **Mini carretilla / taco pintado decorativo** para tu granja + saludo cómico del trío al verte pasar con carga.

#### Misión 2 · ¡Ramona anda suelta! *(Persecución por la plaza y `CaminoPueblo`)*
- **Gancho:** **Curly** soltó a *Ramona* un segundo para mirar una mariposa… y la carretilla cargada salió rodando cuesta abajo hacia `CaminoPueblo`. **Moe** corre gritando *«¡A tu otra izquierda!»* y **Larry** corre atrás contando las frutas que caen.
- **Qué haces en el mapa:** Recorres la plaza y `CaminoPueblo` recogiendo las frutas y cajas antes de que Claudia regrese, con reacciones graciosas de vecinos esquivando a Ramona. Al atraparla cerca de tu granja eliges cómo cubrir a Curly y le enderezan la rueda.
- **Momento de cariño/risa:** Curly confiesa casi llorando cuánto cariño le tiene a su carretilla vieja, y Moe admite bajito que sin Curly el trabajo sería súper aburrido.
- **Recompensa:** **Monedas + frutas/aperitivo** + pequeño bono de ánimo al entregar cosechas en el Mercado.

#### Misión 3 · El festival de las ofertas locas *(Cultivos de tu granja)*
- **Gancho:** **Curly** inventa un «Día de Ofertas Locas» para sorprender a Claudia, **Moe** lo dirige como un espectáculo gigante y **Larry** casi se desmaya con los números. Te piden ser su socio secreto con cosecha fresca de tu granja.
- **Qué haces en el mapa:** Llevas un lote variado de tu granja y ayudas al trío a atender a **Lucien**, **Chen Bao** y **Víctor**, eligiendo en diálogo qué técnica usar (*el chiste de Curly*, *la voz de mando de Moe* o *los datos exactos de Larry*).
- **Momento de cariño/risa:** Todo sale al revés de lo planeado, pero la gente se ríe tanto que compran hasta la última fruta. Al cerrar, Moe te dice en serio: *«Me quejo todo el día de estos dos, pero no cambiaría este equipo por nada.»*
- **Recompensa:** **Pago extra (multiplicador)** por ese lote de cosecha + **Banderines de mercado** para tu granja + nuevos diálogos en equipo.

---

### 18 · Juan — Dos centímetros exactos

**Personalidad:** Dueño serio, preciso y de humor seco de `Ferreteria_1` (*«Mide dos veces. Corta una. Compra tres, que siempre falta»*, *«¿Si sonrío? Sí. Los domingos»*).

#### Misión 1 · Los dos tornillos perdidos *(con Lucas, Sara y Chen Bao)*
- **Gancho:** Juan está visiblemente «alterado» (una ceja fruncida): perdió su nota para comprar pan y **le faltan exactamente dos tornillos** para cuadrar su inventario (*«No cierro hasta que cuadre»*).
- **Qué haces en el mapa:** Hablas con **Lucas** (que intercambió sin querer su lista de clavos con la lista del pan de Juan), pasas por el pan favorito con **Chen Bao** y descubres en la Herrería que **Sara** le cambió un tornillo a propósito solo para ver cuánto tardaba en notarlo.
- **Diálogo interactivo de muestra:**
  > **Juan:** *(Mira los dos tornillos y el pan caliente; se le escapa media sonrisa)* Hoy no es domingo. No viste nada.  
  > **Opciones:** `[1] «No vi absolutamente nada, jefe»` · `[2] «Le voy a contar a Sara que sonreíste»` · `[3] «Buen provecho con el pan»`
- **Momento de cariño/risa:** Su sonrisa fugaz y la complicidad inmediata; desde ese día apunta una pieza extra de pan para ti cuando intercambia lista con Lucas.
- **Recompensa:** **Madera y Piedra de regalo** + **Estante/caja de herramientas ordenada** para tu casa.

#### Misión 2 · Los tablones derechos *(Tala/Pinos y visita de Juan a tu granja)*
- **Gancho:** Juan te reta: para acceder a su *«reserva secreta de tablones derechos»* debes demostrar que trabajas buena madera y construyes sin dejar nada chueco.
- **Qué haces en el mapa:** Talas madera en tu granja (o cosechas un Pino propio), superas una prueba rápida de encaje en el mostrador de la Ferretería y luego Juan va **en persona a tu granja** a inspeccionar un puente o estructura que reparaste/construiste.
- **Momento de cariño/risa:** Juan golpea la obra con el nudillo, asiente un milímetro y dice: *«Está recto. Bien. Te guardo los tablones derechos. No se lo digas a nadie.»* Agrega que el abuelo de Mia también construía así y que le alegra ver buenas manos en el valle otra vez.
- **Recompensa:** **Monedas + descuento en materiales o mejoras de transporte** + **Banco de carpintero / pila de madera prolija** para tu granja.

#### Misión 3 · El club de las listas *(con Larry, Lucas y Sara)*
- **Gancho:** Una cerca o paso del pueblo está flojo y hace ruido. **Juan** y **Larry** arman la lista más exagerada de la historia, pero se traban discutiendo por 2 centímetros y te eligen de árbitro.
- **Qué haces en el mapa:** Aportas un poco de madera/piedra, recoges una pieza prestada donde **Sara** y mediates en diálogo entre Juan, Larry y **Lucas** (*dar la razón a Juan*, *apoyar los números de Larry* o *aplicar la solución práctica de Lucas*).
- **Momento de cariño/risa:** Al terminar, los tres observan la reparación cinco segundos en silencio y dicen al unísono: *«Está nivelado.»*
- **Recompensa:** **Monedas + materiales** + **Cerca/farol rústico** de regalo + escena recurrente de Juan, Larry y Lucas revisando listas por la tarde.

---

### 19 · Sara — Un minuto libre

**Personalidad:** Herrera enérgica, proactiva e inventora imparable de `Herreria_1` (*«Cuando algo se rompe, aprendo cómo hacerlo mejor. Por eso rompo cosas»*, *«Si un día me ves sentada, avisa a alguien»*).

#### Misión 1 · La lupa gigante de Luna *(con Luna y Amelia)*
- **Gancho:** **Luna** le encargó una lupa con soporte para observar polillas sin espantarlas (*«¡La mejor idea del mes!»*), pero Sara ya rompió dos prototipos por añadirle demasiados extras.
- **Qué haces en el mapa:** Traes piedra y madera de tu granja, ayudas a Sara a calibrar el ángulo correcto (en el primer intento se ve su cara llena de hollín; en el segundo aparecen las escamas de un ala) y van a entregársela a **Luna** en la Cafetería con **Amelia**.
- **Momento de cariño/risa:** Luna le regala una tarjeta firmada con una polillita; Sara se queda quieta un segundo entero, se sonroja bajo las gafas y admite que este encargo valió totalmente la pena.
- **Recompensa:** **Monedas + descuento en mejora de herramienta** + **Lámpara de forja artesanal** para tu casa + la lupa queda visible en la Cafetería.

#### Misión 2 · Prueba de campo en tu granja *(con Lucas)*
- **Gancho:** Sara pasó la noche creando la *«Súper-Herramienta 3000»* y necesita un voluntario en campo real porque **Juan** le prohibió hacer pruebas dentro del pueblo.
- **Qué haces en el mapa:** Sara visita tu granja y pruebas su prototipo talando troncos, picando piedras o limpiando escombros mientras **Lucas** mira preocupado. En diálogo reportas qué tal va (*«¡Es rapidísima!»*, *«Vibra demasiado»*, *«Casi me quita el sombrero»*).
- **Momento de cariño/risa:** Al último golpe salta un tornillo con un *¡PLINK!* cómico y Sara grita feliz: *«¡SÍ! ¡Se rompió justo donde necesitaba ver! ¡Ahora sí queda perfecta!»*
- **Recompensa:** **Mejora gratuita o gran descuento para mejorar una herramienta** en la Herrería + **Perchero de herramientas / mini yunque** para tu granja + **Monedas**.

#### Misión 3 · Misión: Sentar a Sara *(con Amelia, Juan y Curly/Lucas)*
- **Gancho:** **Amelia** y **Juan** notan que Sara lleva dos días sin parar ni comer. Te piden despachar sus encargos pendientes para lograr lo imposible: sentarla una noche.
- **Qué haces en el mapa:** Entregas clavos idénticos a **Juan** y una pieza a **Curly** o **Lucas**, y regresas al anochecer con cena de **Mei Wei / Chen Bao** y café con miel de **Amelia**.
- **Momento de cariño/risa:** Sin tareas pendientes entra en cortocircuito divertido (*«¿Y ahora qué hago con las manos?»*), pero al sentarse contigo a ver las últimas chispas de la fragua (*«Es mi parte favorita»*), confiesa que trabaja sin parar porque le emociona ver al pueblo construir cosas nuevas con sus herramientas.
- **Recompensa:** **Monedas + comida/bebida con bono** + **Brasero / farol cálido** para tu granja + en visitas futuras te pide que le sostengas la taza antes de empezar otro invento.

---

### 20–21 · Mei Wei y Chen Bao — Hermanos de fogón y horno

**Personalidad:** Llegaron al pueblo juntos hace años con dos maletas y un rodillo escondido. **Mei Wei** (Restaurante) es serio y perfeccionista; **Chen Bao** (Panadería) es alegre, madrugador y fanático de la mantequilla. Tienen una rivalidad amistosa constante, pero en secreto adoran la cocina del otro.

#### Misión 1 · El gran duelo culinario *(Cultivos de tu granja)*
- **Gancho:** Discuten una vez más sobre qué conquista al pueblo: un plato gourmet o un horneado perfecto. Te nombran juez oficial… y ambos te reclutan en secreto para traerles ingredientes frescos de tu granja.
- **Qué haces en el mapa:** Cosechas **Tomates y Zanahorias** (para Mei Wei) y **Fresas y Arándanos/Manzanas** (para Chen Bao) y entregas los lotes. En diálogo pruebas ambos platos mientras te sobornan con halagos y das tu veredicto (*gana Mei Wei*, *gana Chen Bao* o *el secreto es mojar el pan de Chen Bao en el caldo de Mei Wei*).
- **Momento de cariño/risa:** Pillas a Mei Wei con migas del pan de su hermano en la chaqueta y a Chen Bao probando a escondidas la olla de caldo. Admiten a regañadientes que juntos son invencibles y estrenan el **«Menú de los Hermanos»**.
- **Recompensa:** **Recetas de cocina para tu casa** (caldo y pastel con bonos) + **Monedas** + el plato ganador queda exhibido en la ventana.

#### Misión 2 · El pastel de calabaza gigante *(Cultivo estrella `Calabaza`, con Sara y Claudia)*
- **Gancho:** Chen Bao decide cumplir su sueño absurdo: hornear un **pastel de calabaza del tamaño de una rueda de carro** para invitar a la plaza. Mei Wei dice que es una locura… pero se queda toda la tarde ayudándolo en secreto.
- **Qué haces en el mapa:** Cultivas y cosechas **Calabazas (`Pumpkin`)** en tu granja, consigues un molde gigante con **Sara** y mantequilla/fruta con **Claudia**, y ayudas a meter el pastel al horno en un diálogo cómico sin quemar la panadería.
- **Momento de cariño/risa:** Sale un poquito torcido por un lado (sello de Chen Bao), pero el aroma atrae a media plaza (**Sofía, Curly, Mia, Lucas, Amelia**). Mei Wei lo prueba muy serio y dice *«Está… aceptable»* — y Chen Bao casi llora de emoción (*«¡Dijo aceptable!!»*).
- **Recompensa:** **Porciones de Pastel de Calabaza Gigante** (gran bono temporal) + **Monedas extra** + **Exhibidor de pastelería** para tu cocina.

#### Misión 3 · La olla de bienvenida — Gran Aniversario del Pueblo *(Evento comunitario mayor)*
- **Condición lógica de desbloqueo:**
  1. Haber completado **Misión 1 y Misión 2 de Mei Wei y Chen Bao**.
  2. Haber completado **al menos la 2.ª misión de todos los NPC activos del pueblo y la granja** (Mia, Lucas, Luna, Sofía, Madeline, Alfred, Nicolás, Lucien, Amelia, Flora, Claudia, el trío Moe/Larry/Curly, Juan, Sara y Víctor).
  3. **Invitados dinámicos sin bloqueo:** si ya completaste la **Misión 4 de Flora**, ella asiste **disfrazada con su atuendo B (`NPC_Flora_B`)** haciéndose pasar por tu prima. Si ya desbloqueaste a **Gabriel** o a **Santiago y Manolín** (P2/V2), se suman también como invitados especiales con escena propia (no son requisito para no bloquear en V1).
- **Gancho:** Es el aniversario del día en que los hermanos llegaron al pueblo y repartieron su primera olla de sopa en tacitas de café. Sin saberlo, cada hermano planea sorprender al otro… pero **tú y todo el pueblo** arman en secreto una celebración gigante para homenajear a ambos en la plaza.
- **Qué haces en el mapa:** Coordinas los últimos preparativos recolectando cosechas frescas de tu granja y pasando por 4 estaciones del pueblo donde los vecinos aportan el fruto de tus misiones previas:
  - **Mia y Lucas** llevan manzanas y arman las mesas (con el banco de la granja); **Juan y Sara** nivelan el soporte de la olla gigante (*«Está nivelado. Y hoy sí sonrío»*).
  - **Amelia y Luna** llevan las tacitas originales y farolitos (Luna ya segura con su cuaderno); **Alfred, Sofía y Madeline** decoran con flores (incluida *la flor más valiente*) y recuerdan el famoso caldo.
  - **Claudia, Moe, Larry y Curly** llevan la fruta en *Ramona* decorada con flores y el taco con carita de pera; **Víctor** trae ingredientes frescos del corral.
  - **Nicolás** (con el traje de **Lucien**) toca la canción de tu granja en vivo; **Flora (si M4)** come panecillos maravillada disfrazada de tu prima mientras te guiña un ojo.
- **Momento de cariño/risa:** Mei Wei y Chen Bao abren sus puertas al mismo tiempo gritando *«¡Sorpresa!»*, ven a **todo el pueblo reunido** esperándolos con tacitas en alto y estallan entre risas y emoción. Te reservan el puesto de honor en la mesa central y brindan por el valle que volvió a la vida.
- **Recompensa:** **Taza conmemorativa de la olla de bienvenida** + **Cuadro grupal del Aniversario del Pueblo** (muebles únicos para tu casa) + **Monedas** + bono permanente en encargos del Restaurante y la Panadería.

---

### 22 · Víctor — A su ritmo

**Personalidad:** Vendedor de animales (`TiendaAnimales_1`), hombre de pocas palabras, tranquilo y amable (*«Primero agua. Luego comida. Luego cariño»*, *«No hablo mucho. Ellos tampoco. Nos entendemos»*). Todas sus misiones funcionan desde V1 usando animales de exposición en la tienda y se potencian al abrir la crianza en V2.

#### Misión 1 · La gran fuga de Pepa *(Persecución sin correr, con Curly y Moe)*
- **Gancho:** Víctor te recibe más preocupado que nunca (usa cuatro palabras seguidas): *«Se escapó. Pepa. Plaza.»* Su gallina más curiosa siguió a **Curly** hasta el centro y nadie la atrapa porque cuanto más corren tras ella, más corre.
- **Qué haces en el mapa:** Buscas a Pepa entre la plaza, el Mercado y el borde de `CaminoPueblo` siguiendo la regla de Víctor: **caminar despacio sin correr** (*«Siguen a quien no corre»*) y usar semillas/cultivos de tu granja para guiarla de vuelta ante las reacciones graciosas de Curly y Moe.
- **Momento de cariño/risa:** Al volver a la tienda, Pepa se acurruca entre los dos. Víctor asiente despacio y dice su mayor halago: *«Los animales te miran sin miedo. Eso no se finge.»*
- **Recompensa:** **Monedas + semillas** + **Nido / figura de gallina decorativa** para tu granja + descuento en tu primer animal de granja (V2).

#### Misión 2 · La receta del corral *(Cultivos de tu granja, con Mia)*
- **Gancho:** Víctor quiere preparar una mezcla fresca del valle para sus animales y enseñarte cómo cuidar los futuros corrales de tu granja.
- **Qué haces en el mapa:** Cosechas **Zanahorias**, **Nabos** y **Manzanas** en tu granja, preguntas a **Mia** qué les gustaba comer a los caballos de su abuelo y ayudas a Víctor a rellenar los comederos de la tienda. En diálogo eliges el nombre de un pollito/animalito de muestra.
- **Momento de cariño/risa:** Mientras el animalito come tranquilo de tu mano, Víctor le cuenta a Mia en pocas palabras que recuerda ver a los caballos de su abuelo correr por el valle, y promete guardarte la mejor cría cuando tu granja vuelva a tener establo.
- **Recompensa:** **Comedero / fardo de heno decorativo** para tu granja + **Monedas** + el animalito de la tienda conserva el nombre que elegiste.

#### Misión 3 · Noche de luna llena *(Nocturna, con Alfred o Nicolás)*
- **Gancho:** Después de las 20:00 ves una luz encendida en la Tienda de Animales. Víctor sigue despierto porque la luna llena inquieta a los animales (*«Baja la voz. Duermen… casi»*).
- **Qué haces en el mapa:** Rellenas agua y eliges traer un aroma suave del vivero de **Alfred** o pedirle a **Nicolás** que toque una melodía bajita desde la plaza, acompañando a Víctor con diálogos breves en susurros.
- **Momento de cariño/risa:** Al dormirse los animales, Víctor mira la luna contigo y comparte algo personal: siempre se sintió torpe hablando con personas, por eso eligió a los animales… pero contigo descubrió que también se puede estar en un silencio cómodo con un amigo humano.
- **Recompensa:** **Farol cálido de establo** para tu casa/granja + **Bono de confianza animal** (suben afecto más rápido en V2) + **Monedas**.

---

## Encuentros entre vecinos

Escenas ambientales que suceden al pasar por el mapa según el reloj del valle (24 minutos por día), sin bloquear tiendas ni caminos:

| Horario y lugar | Lo que se ve | Qué cambia tras las misiones |
|---|---|---|
| **8–13 · Vivero** | Sofía le entrega a Alfred un jabón envuelto como ramo; Alfred le pone etiqueta botánica. | La etiqueta dice *«Jabón común. Florece en los baños»*. |
| **13–19 · Cafetería** | Madeline lee la misma página con una galleta aplastada de separador; Amelia la cuida. | Tras M3 de Sofía, usa el separador de tela y ofrece la galleta a Amelia. |
| **14–17 · Ferretería** | Juan y Lucas intercambian sus listas de clavos y pan (a veces con Larry). | Tras M1 de Juan, la lista del pan incluye una tercera pieza para el jugador. |
| **14–18 · Sastrería** | Nicolás prueba saludos teatrales frente a Lucien. | Tras M2 de Nicolás, hacen una reverencia enorme sin botones sueltos. |
| **16–19 · Tienda de Animales** | Alfred y Víctor sentados en el piso contando gallinas en silencio. | Tras M3 de Alfred, te hacen un gesto para sentarte con ellos. |
| **18–20 · Plaza** | Curly frena en seco a *Ramona* para que Luna dibuje una polilla posada en la rueda. | Tras M1–M2 de Luna, te invita a sostener el cuaderno y Curly presenta a Ramona. |
| **Desde 20 · Mirador / Claro** | Luna y Mia miran el cielo a través de un cartón perforado. | Tras M2 de Luna, en el reverso aparece dibujada la polilla con el nombre que elegiste. |
| **Días especiales · Plaza** | *(Tras M4 de Flora)* Flora pasea disfrazada con `NPC_Flora_B` mirando el pan de Chen Bao. | Si te acercas, te guiña un ojo y dice alguna frase «humana» chistosa. |

---

## Producción y notas técnicas

### Diario de la misión piloto · *La luz que faltaba* (Luna)

| Qué ocurrió | Objetivo breve en el diario | Al regresar / reanudar |
|---|---|---|
| Encontraste la servilleta o las huellas | Busca a la chica de la red al anochecer. | Marca la zona de la pista que falta. |
| Viste las dos huidas | Revisa tu casa después de las 20:00. | Fuera de horario, la servilleta recuerda la cita. |
| Luna mostró el frasco y quieres pensarlo | Habla con Luna en la cafetería desde las 11:00. | Puedes aceptar durante cualquier turno. |
| Aceptaste y falta abrir el paso | Repara la Rampa del Lago (`Escalera_6`). | Usa el panel de reparación existente (`RepairConfig.luau`). |
| Paso abierto y paseo aceptado | Reúnete con Luna al pie de la rampa desde las 20:00. | Si amanece, se retoma la noche siguiente sin penalización. |
| Subida en curso | Acompaña a Luna hasta la orilla del Lago Superior. | Si ya subieron, reanuda en la orilla de noche. |
| Junto al agua | Acerca la mano o aparta la hoja. | Garantiza una sola liberación y una página en el cuaderno. |
| Luciérnaga libre | Visita a Luna en la cafetería. | Entrega la segunda red y habilita Misión 2 (*La polilla de las dos lunas*). |

### Reglas de implementación para `Bloque J`

1. **Diálogos ágiles e interactivos:** máximo 2–3 burbujas breves seguidas (legibles en móvil) intercaladas con **2 o 3 opciones de respuesta del jugador** que muestren actitud/humor y cambien la reacción inmediata del NPC.
2. **Compatibilidad con la casa modular (`ZonaCasa_1`):** toda escena junto a la casa (Mia, Lucas, Luna, Madeline) debe usar puntos de anclaje relativos al porche/entrada activa o al borde libre de `ZonaCasa_1` para no romperse si el jugador remodela o construye hasta 4 plantas.
3. **Reconocimiento de progreso previo:** si el jugador ya reparó `Escalera_6`, ya compró una mejora del Árbol Mágico o ya cosechó el cultivo requerido, el diálogo reconoce el avance sin cobrar ni exigir repetirlo de cero.
4. **Recompensas y persistencia (`SaveSchema.luau`):** registrar el avance por misión (`CompletedQuests`, elecciones de nombre/plato/color y muebles/cosméticos desbloqueados) en `DataStoreService`, manteniendo siempre el acceso normal a tiendas y encargos mientras una misión esté activa.
5. **Orden sugerido de implementación:**
   - **Tanda 1 (Piloto + Casa):** Luna (M1–M3), Mia (M1–M3), Lucas (M1–M4) y Flora (M1–M4).
   - **Tanda 2 (Pueblo V1):** Claudia, trío Moe/Larry/Curly, Alfred, Juan, Sofía y Madeline.
   - **Tanda 3 (Vida del pueblo + Clímax comunitario):** Nicolás, Lucien, Amelia, Sara, Víctor y Mei Wei/Chen Bao (cerrando con el **Gran Aniversario del Pueblo**).
   - **Tanda 4 (Expansión P2):** Gabriel (M1–M3) y dúo Santiago y Manolín (M1–M4) cuando mina, tren y pesca sean jugables.

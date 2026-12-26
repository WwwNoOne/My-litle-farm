--!strict
-- Misiones de Amelia. Guion: docs/NPC_STORIES.md, ficha 09. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local FRUIT = { "Strawberry", "BlueberryBush", "Apple", "AppleTree" }

local Amelia: { QuestMath.Quest } = {
	{
		Id = "Amelia_1",
		Title = "La carrera más lenta del valle",
		Giver = "Amelia",
		Summary = "Sara pidió un café urgente. Amelia lo está preparando, nube a nube.",
		Day = 16,
		Hours = { 8, 18 },
		Requires = { Cleared = 1 },
		Offer = {
			Pages = {
				"Sara pidió un café urgente. Lo dijo tres veces, muy rápido.",
				"Ya casi está. Solo me falta… mira, esa nube parece una tetera.",
				"¿Me traes un panecillo de Chen Bao mientras cae la miel?",
			},
			Replies = {
				{
					Label = "¡Voy corriendo!",
					Pages = { "No hace falta. Si corres, llegas antes y luego esperas más." },
				},
				{
					Label = "¿Cuándo lo pidió?",
					Pages = { "Ayer. Pero muy urgente. Ve, ve, que la gota y yo te esperamos." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Claro… El café tampoco puede todavía." },
				},
			},
		},
		Steps = {
			{
				Hint = "La Panadería está al oeste de la plaza, pasado el Restaurante.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide un panecillo a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¿Para Sara? ¡Esa mujer no desayuna, reposta!",
						"Toma, el más blandito. ¡Dile que mastique! ¡Que es gratis!",
					},
					Replies = {
						{
							Label = "Se lo diré. Masticar",
							Pages = { "¡Masticar! ¡Con los dientes! ¡Los suyos! ¡Gracias!" },
						},
						{
							Label = "¿Y uno para Amelia?",
							Pages = {
								"¡Ya va dentro! Siempre va dentro. Tarda tanto en comérselo que lo hago más grande.",
							},
						},
					},
				},
			},
			{
				Hint = "Amelia sigue en la Cafetería, mirando un tarro de miel.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Vuelve con Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Choice = "Gota",
					Pages = {
						"Ya casi está… solo falta mirar cómo cae la gotita de miel…",
						"…",
						"…Va por la mitad.",
					},
					Replies = {
						{
							Label = "¡Amelia, Sara va a derretir el yunque!",
							Pages = {
								"Entonces… voy… a… poner… otra. Para… compensar.",
								"Listo. Hay otra taza para Alfred. Esa no corre prisa. Ninguna corre.",
							},
						},
						{
							Label = "Tienes razón, la gotita relaja",
							Pages = {
								"¿Verdad? Casi nadie se queda hasta el final. El final es lo mejor.",
								"Listo. Hay otra taza para Alfred, que también sabe mirar.",
							},
						},
						{
							Label = "¿Me preparas uno a mí también?",
							Pages = {
								"Cuando vuelvas. Así tengo algo que esperar yo.",
								"Este para Sara. Y esta otra taza, para Alfred.",
							},
						},
					},
				},
			},
			{
				Hint = "La Herrería está al suroeste de la plaza. Se oye antes de verse.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva el café a Sara",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Pages = {
						"¡El café! ¡Por fin! ¡Déjalo ahí, no, aquí, no, dámelo!",
						"(Bebe. Muerde el pan. El martillo se queda en el aire.)",
						"…Está tibio. …Está buenísimo. ¿Por qué está buenísimo?",
					},
					Replies = {
						{
							Label = "Porque te has parado",
							Pages = {
								"¿Me he…? ¡Anda! ¡Es verdad! ¡No se lo digas a nadie! ¡Un minuto más!",
							},
						},
						{
							Label = "Es la miel. Cayó muy despacio",
							Pages = {
								"¡Eso es temple! ¡Enfriar lento! ¡Amelia entiende de metales y no lo sabe!",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred está en el Vivero, al lado de la Herrería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva la otra taza a Alfred",
						Amount = 1,
						NPC = "Alfred",
					},
				},
				Scene = {
					Pages = {
						"Un café de Amelia. Lo pedí el martes. Qué rapidez.",
						"Tibio, como me gusta. El caliente no deja conversar.",
					},
					Replies = {
						{
							Label = "Hoy es una carrera",
							Pages = {
								"Entonces dile que ha ganado. Y que no se levante a celebrarlo.",
							},
						},
						{
							Label = "¿Conversamos un poco?",
							Pages = {
								"Ya lo estamos haciendo. Anda, vuelve, que te estará guardando sitio.",
							},
						},
					},
				},
			},
			{
				Hint = "Amelia te espera en la Cafetería. Sin prisa, claro.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuéntaselo a Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Pages = {
						"¿Sara paró? ¿Un minuto entero? Lo apunto. Es la segunda vez este año.",
						"Tu taza está lista. La empecé cuando te fuiste.",
						"Desde aquí se ve toda la plaza. Quédate hasta que se acabe la nube.",
					},
					Replies = {
						{
							Label = "¿Cuál es la nube de hoy?",
							Pages = { "Esa. La que parece alguien que ha venido a sentarse." },
						},
						{
							Label = "Me quedo un rato",
							Pages = { "Bien. No hay que hacer nada más. Eso era todo." },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 50,
			Gems = 10,
			Keepsakes = { JuegoTazas = 1 },
			Text = "10 gemas · 50 monedas · Juego de tazas para tu casa",
		},
	},
	{
		Id = "Amelia_2",
		Title = "La miel del valle",
		Giver = "Amelia",
		Summary = "Amelia quiere un menú que sepa a este valle. Caminar tanto le da sueño, así que irás tú.",
		Day = 51,
		Hours = { 8, 18 },
		Requires = { Quests = { "Amelia_1", "Sofia_1" } },
		Offer = {
			Pages = {
				"Se me ha ocurrido un menú. Uno que sepa a aquí.",
				"Fruta de tu granja y miel de la Colina de flores.",
				"Iría yo. Pero a mitad de camino me entra sueño, y luego me encuentra alguien.",
			},
			Replies = {
				{
					Label = "Yo voy. Tú guarda la silla",
					Pages = {
						"La silla está en buenas manos. Hay un panal caído, arriba, entre las flores.",
					},
				},
				{
					Label = "¿Y las abejas?",
					Pages = {
						"Se mudaron de árbol. Dejaron el panal viejo, con miel. Son muy consideradas.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Está bien. La miel es lo único que espera mejor que yo." },
				},
			},
		},
		Steps = {
			{
				Hint = "Fresas, arándanos o manzanas. El panal está en la Colina de flores, al norte.",
				Goals = {
					{ Kind = "Own", Label = "Trae fruta dulce", Amount = 5, Items = FRUIT },
					{
						Kind = "Event",
						Event = "Panal",
						Label = "Recoge el panal de la Colina",
						Amount = 1,
						Place = "ColinaFlores",
					},
				},
			},
			{
				Hint = "Lleva la fruta y la miel a la Cafetería.",
				Chain = true,
				Goals = {
					{
						Kind = "Own",
						Label = "Lleva fruta dulce",
						Amount = 5,
						Items = FRUIT,
					},
					{
						Kind = "Talk",
						Label = "Prueba las mezclas con Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Take = { Items = FRUIT, Amount = 5 },
					Choice = "Menu",
					Pages = {
						"(Prueba una cucharada. Cierra los ojos. Pasa bastante rato.)",
						"No me he dormido. Estaba pensando con la boca.",
						"Hay tres que me gustan. ¿Cuál escribimos en la pizarra?",
					},
					Replies = {
						{
							Label = "Miel de Fresa",
							Pages = { "Dulce y un poco atrevida. Como llegar tarde a propósito." },
						},
						{
							Label = "Miel de Manzana",
							Pages = { "Sabe a tu granja en otoño. O a Mia subida a un árbol." },
						},
						{
							Label = "Miel del Bosque",
							Pages = {
								"Esa tiene un secreto dentro. No sé cuál. No pienso preguntar.",
							},
						},
					},
				},
			},
			{
				Hint = "Amelia tiene algo que contarte.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha a Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Pages = {
						"Yo antes corría. En la ciudad. Comía de pie. Dormía con un ojo.",
						"Un día perdí el tren y el siguiente paraba aquí. Había un banco. Me senté.",
						"Y me prometí no volver a llegar pronto a ningún sitio.",
					},
					Replies = {
						{
							Label = "Llegaste justo a tiempo",
							Pages = {
								"…Qué bonito. Eso también va a la pizarra. Con letra pequeña.",
							},
						},
						{
							Label = "¿Y el tren?",
							Pages = {
								"Seguirá buscándome. Que corra él. Toma, este tarro es de tu miel.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 70,
			Gems = 10,
			Keepsakes = { TarroMiel = 1 },
			Text = "10 gemas · 70 monedas · Tarro de miel para tu casa · Tu mezcla, en la pizarra del café",
		},
	},
	{
		Id = "Amelia_3",
		Title = "Paquete de rescate para Luna",
		Giver = "Amelia",
		Summary = "Luna se fue medio dormida y olvidó su taza y una hoja del cuaderno. Le dará pena volver.",
		Day = 69,
		Hours = { 17, 22 },
		Requires = { Quests = { "Amelia_2", "Luna_3" } },
		Offer = {
			Pages = {
				"Luna se ha dejado la taza. Le puse el platito encima, como siempre.",
				"Y una hoja de su cuaderno. Lleva tres noches sin dormir. Hoy saludó a una silla.",
				"Le va a dar pena volver por ellas. ¿Se las llevamos?",
			},
			Replies = {
				{
					Label = "Hagamos un paquete de rescate",
					Pages = {
						"Rescate. Me gusta. Hace falta pan dulce, y fruta tuya. Dos piezas bastan.",
					},
				},
				{
					Label = "¿La silla le contestó?",
					Pages = {
						"Dijo que sí. Por eso me preocupa. Trae pan dulce y un par de frutas tuyas.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "No pasa nada. El platito guarda el calor mucho rato." },
				},
			},
		},
		Steps = {
			{
				Hint = "Chen Bao guarda pan dulce hasta tarde. Está al oeste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide pan dulce a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¿Para la chica de las polillas? ¡Pasa de noche y le dice «hola» a mi masa!",
						"¡Toma dos! ¡El pan dulce quita el sueño! ¡Bueno, lo da! ¡Pero contento!",
					},
					Replies = {
						{
							Label = "¿Tu masa le contesta?",
							Pages = { "¡Sube! ¡Esa es su manera de contestar!" },
						},
						{
							Label = "Justo lo que necesita",
							Pages = { "¡Dormir y comer! ¡En el orden que quiera!" },
						},
					},
				},
			},
			{
				Hint = "Amelia prepara el paquete en la Cafetería. Lleva dos frutas dulces.",
				Goals = {
					{ Kind = "Own", Label = "Lleva fruta dulce", Amount = 2, Items = FRUIT },
					{
						Kind = "Talk",
						Label = "Prepara el paquete con Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Take = { Items = FRUIT, Amount = 2 },
					Pages = {
						"Taza, platito, pan, fruta. Y una nota pegada, para que no tenga que hablar.",
						"¿Hacemos algo con la hoja? Es una polilla. Se ha quedado sin nombre.",
					},
					Replies = {
						{
							Label = "Que se lo ponga ella",
							Pages = {
								"Sí. Las cosas se terminan mejor después de dormir. Ve despacito.",
							},
						},
						{
							Label = "Doblarla con cuidado",
							Pages = { "Por la mitad no, que le cortas el ala. Así. Ve despacito." },
						},
					},
				},
			},
			{
				Hint = "Al anochecer Luna está en el lado oeste de la plaza (18:00 a 23:00).",
				Hours = { 18, 23 },
				Stage = { NPC = "Luna", Kind = "Wait", Place = "PlazaOeste" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Entrega el paquete a Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "PlazaOeste",
					},
				},
				Scene = {
					Pages = {
						"¿Mi taza? ¡Mi hoja! Ay, no… ¿Amelia se ha dado cuenta de que…?",
						"(Lee la nota.) «Tómate el café antes de perseguir polillas. — A.»",
						"(Se tapa la cara con la hoja. La polilla sonríe por ella.)",
					},
					Replies = {
						{
							Label = "Se preocupa por ti",
							Pages = {
								"Ya lo sé. Por eso me da vergüenza. …Hoy me voy a dormir. Después de esta.",
							},
						},
						{
							Label = "Dice que saludaste a una silla",
							Pages = {
								"¡Era una silla muy educada! …Vale. Hoy duermo. De verdad de la buena.",
							},
						},
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "Luna prometió dormir. Mañana, a ver qué cuenta Amelia.",
				Hint = "Amelia ha puesto una mesa nueva junto a la Cafetería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pasa a ver a Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Pages = {
						"Luna durmió once horas. Llegó tarde y peinada. Estoy muy orgullosa.",
						"¿Ves esa mesa? He puesto un segundo platito. Es el tuyo.",
						"Me gusta cuando vienes. No hace falta hablar todo el tiempo.",
					},
					Replies = {
						{
							Label = "(Sentarte y no decir nada)",
							Pages = { "(Se sienta también. Pasan tres nubes.) …Perfecto." },
						},
						{
							Label = "¿Puedo traer a Luna?",
							Pages = {
								"Claro. Que traiga también a la silla. Aquí cabe todo el mundo.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 15,
			Keepsakes = { MesaCafe = 1 },
			Text = "15 gemas · 60 monedas · Mesa de café para tu casa · Tu mesa junto a la Cafetería",
		},
	},
}

return Amelia

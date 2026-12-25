--!strict
-- Misiones de Flora. Guion: docs/NPC_STORIES.md, ficha 10. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local FRUIT = { "Apple", "AppleTree", "WildBerry", "BlueberryBush", "Strawberry" }
local DAYTIME = { 8, 19 }
local DISGUISE = "NPC_Flora_B"

local UPGRADED: QuestMath.Goal = {
	Kind = "Upgrade",
	Label = "Despierta una rama del árbol",
	Amount = 1,
	Place = "ArbolMagico",
}

local Flora: { QuestMath.Quest } = {
	{
		Id = "Flora_1",
		Title = "El último hongo rebelde",
		Giver = "Flora",
		Summary = "Flora ensaya una ceremonia de luces para recibirte. El hongo más pequeño siempre llega tarde.",
		Day = 21,
		Requires = { Quests = { "Mia_3" } },
		Offer = {
			Pages = {
				"Bienvenida sea tu… No. Espera. Otra vez. Uno, dos… El pequeño no se ha encendido.",
				"Llevamos años ensayando esta parte.",
				"Hay una raíz que llega hasta tu granja y le falta energía. Creo que lo tiene nervioso.",
			},
			Replies = {
				{
					Label = "¿Qué necesita la raíz?",
					Pages = {
						"Esencia. Está en los hongos luminosos del claro. Con tres despierta una rama.",
					},
				},
				{
					Label = "El pequeño tiene su propio ritmo",
					Pages = {
						"Eso dice él. Desde hace once años. Trae tres de esencia y despertaremos una rama.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Así ensayamos un poco más. Falta nos hace." },
				},
			},
		},
		Steps = {
			{
				Hint = "Recoge la esencia de los hongos luminosos del claro.",
				SkipWhen = UPGRADED,
				Goals = {
					{
						Kind = "Own",
						Label = "Recoge Esencia Mágica",
						Amount = 3,
						Items = { "MagicEssence" },
						Place = "ClaroMagico",
					},
				},
			},
			{
				Hint = "Habla con Flora o toca el árbol. La primera rama cuesta 3 de esencia y 50 monedas.",
				Goals = { UPGRADED },
			},
			{
				Hint = "La raíz asoma en tres puntos: la cuesta del claro, el sendero y tu campo del sur.",
				Goals = {
					{
						Kind = "Event",
						Event = "Raiz1",
						Label = "Sigue la raíz por la cuesta",
						Amount = 1,
						Place = "ClaroMagico",
					},
					{
						Kind = "Event",
						Event = "Raiz2",
						Label = "Sigue la raíz por el sendero",
						Amount = 1,
						Place = "SenderoBosque",
					},
					{
						Kind = "Event",
						Event = "Raiz3",
						Label = "Busca dónde termina",
						Amount = 1,
						Place = "CampoSur",
					},
				},
			},
			{
				Hint = "Vuelve al claro. Flora va a repetir la ceremonia.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Vuelve con Flora",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				Scene = {
					Choice = "Hongo",
					Pages = {
						"La raíz ya canta. Ahora, solemnidad. Hombros atrás. Barbilla arriba.",
						"(Está a punto de levantar la mano.) Espera… el pequeño quiere ir primero. ¿Qué hacemos?",
					},
					Replies = {
						{
							Label = "Esperar al honguito",
							Pages = {
								"(Se enciende él. Y detrás, el claro entero.) …¿Y si era yo la que iba tarde?",
								"Ja. Jajaja. Once años ensayando al revés. No se lo cuentes al árbol.",
							},
						},
						{
							Label = "Dar tú la señal",
							Pages = {
								"(Levantas la mano. El pequeño se enciende antes de que la bajes.) ¡A ti te hace caso!",
								"Once años conmigo y nada. Ja. Creo que estoy celosa de una mano.",
							},
						},
						{
							Label = "Aplaudirle para animarlo",
							Pages = {
								"(Se pone rojo. Luego dorado. Luego se enciende todo.) Tenía vergüenza. Solo era eso.",
								"Jajaja. Once años dándole discursos y quería un aplauso.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { HongoLuminosoMesa = 1 },
			Items = { MagicEssence = 5 },
			Text = "10 gemas · 5 Esencia Mágica · Hongo luminoso para tu casa",
		},
	},
	{
		Id = "Flora_2",
		Title = "Tesoros del mundo humano",
		Giver = "Flora",
		Summary = "Flora lleva años escondida. Quiere probar tres tesoros del pueblo: pan, flores y café con miel.",
		Day = 42,
		Requires = { Quests = { "Flora_1" } },
		Offer = {
			Pages = {
				"Hablas de ese pueblo como yo hablo de las raíces. Con cariño y sin parar.",
				"No he probado nada de allí. Años viendo el humo del horno desde lejos.",
				"Tres tesoros humanos: pan caliente, una flor criada en maceta y eso del café. ¿Me los traerías?",
			},
			Replies = {
				{
					Label = "Hoy mismo, y calientes",
					Pages = {
						"¿Calientes? ¿El pan nace caliente? No me lo cuentes. Quiero descubrirlo.",
					},
				},
				{
					Label = "Los tesoros se llaman «desayuno»",
					Pages = { "Desayuno. Suena a conjuro. Trae el desayuno entero, entonces." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "He esperado años. Sé hacerlo muy bien." },
				},
			},
		},
		Steps = {
			{
				Hint = "La Panadería está al noroeste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide un pan a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¿Para alguien que nunca ha comido pan? ¿NUNCA? Me tiembla el rodillo.",
						"¿Quién es? ¿Vive en una cueva? ¿Está bien?",
					},
					Replies = {
						{
							Label = "Digamos que vive muy al aire libre",
							Pages = {
								"¡Entonces este, el de la corteza que canta! Corre, que se enfría. ¡Corre!",
							},
						},
						{
							Label = "Está bien, pero le urge la mantequilla",
							Pages = {
								"¡A todo el mundo le urge la mantequilla! Toma. Lleva doble. No, triple. ¡Corre!",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred atiende el Vivero, al suroeste de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Pide una flor a Alfred", Amount = 1, NPC = "Alfred" },
				},
				Scene = {
					Pages = {
						"¿Una flor para alguien que vive rodeado de flores? Entonces no busques la más bonita.",
						"Llévale esta. Tiene un pétalo torcido. A quien sabe de flores, eso le va a gustar.",
					},
					Replies = {
						{
							Label = "¿Cómo sabes que sabe de flores?",
							Pages = {
								"Traes musgo en el zapato. Del que solo crece a la sombra vieja. No pregunto más.",
							},
						},
						{
							Label = "Un pétalo con carácter",
							Pages = {
								"Mi esposa los llamaba así. Cuida la maceta, que la base se suelta.",
							},
						},
					},
				},
			},
			{
				Hint = "Amelia atiende la Cafetería, al norte de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Pide café a Amelia", Amount = 1, NPC = "Amelia" },
				},
				Scene = {
					Pages = {
						"Café para llevar… lejos. Entonces le pongo un platito encima. Y miel. Mucha.",
						"Si llega tibio, mejor. El primer café no se bebe con prisa.",
					},
					Replies = {
						{
							Label = "¿Y si no le gusta?",
							Pages = {
								"Entonces le gustará la miel. A todo el mundo le gusta algo. Ve despacio.",
							},
						},
						{
							Label = "Iré sin derramar una gota",
							Pages = {
								"Si derramas una, no pasa nada. La recoge una hormiga y le alegras el día.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva los tres tesoros a Flora.",
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva los tesoros a Flora",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				Scene = {
					Pages = {
						"Está caliente. Y cruje. ¿Cómo hicieron esto con simple trigo y fuego?",
						"¿Hay que decirle algo antes de morderlo?",
					},
					Replies = {
						{
							Label = "«Perdón», en voz baja",
							Pages = {
								"Perdón. (Muerde. Cierra los ojos.) …Retiro el perdón. Lo haría otra vez.",
							},
						},
						{
							Label = "Nada, pero está permitido gemir",
							Pages = {
								"(Muerde.) Mmmh. Ah. Ya entiendo. Era eso lo que se oía desde la plaza.",
							},
						},
					},
				},
			},
			{
				Hint = "A Flora le faltan la flor y el café.",
				Chain = true,
				Goals = {
					{ Kind = "Talk", Label = "Dale la flor de Alfred", Amount = 1, NPC = "Flora" },
				},
				Scene = {
					Pages = {
						"Una flor que vive en un cubo de barro. ¿Está castigada?",
						"No… Está cuidada. Alguien le habla todas las mañanas. Se le nota en el tallo.",
					},
					Replies = {
						{
							Label = "Alfred habla con todas",
							Pages = {
								"Entonces no soy la única. Qué alivio. Este pétalo torcido es un saludo, ¿lo sabías?",
							},
						},
						{
							Label = "Es una flor con casa propia",
							Pages = {
								"Con casa y con vecinos. Mira qué recta se pone. Es una presumida. Me gusta.",
							},
						},
					},
				},
			},
			{
				Hint = "Solo falta el café con miel.",
				Goals = {
					{ Kind = "Talk", Label = "Dale el café con miel", Amount = 1, NPC = "Flora" },
				},
				Scene = {
					Choice = "Cafe",
					Pages = {
						"(Bebe.) Amargo. (Vuelve a beber.) Dulce. (Mira la taza un buen rato.) Es como contar una historia.",
						"Años escondida de la gente. Y la gente estaba haciendo esto.",
						"Creo que este valle ya no es un sitio del que tenga que esconderme.",
					},
					Replies = {
						{
							Label = "Un día podrías venir tú",
							Pages = {
								"¿Yo? ¿Allí? ¿Con zapatos? …No digo que no. Fíjate. Hace un año habría dicho que no.",
							},
						},
						{
							Label = "Te traeré otro cuando quieras",
							Pages = {
								"Entonces quiero siempre. ¿Es de mala educación? No me importa. Quiero siempre.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { FarolEsporas = 1 },
			Items = { MagicEssence = 6 },
			Seeds = { BlueberryBush = 1, Strawberry = 6 },
			Text = "10 gemas · 6 Esencia Mágica · 7 semillas · Farol de esporas para tu casa",
		},
	},
	{
		Id = "Flora_3",
		Title = "Las huellas del bosque",
		Giver = "Flora",
		Summary = "Tres marcas antiguas guían la magia por el valle. Mia creía que eran de una gallina gigante.",
		Day = 54,
		Requires = { Quests = { "Flora_2", "Mia_2", "Luna_1" } },
		Offer = {
			Pages = {
				"Tallé tres marcas en el valle para que la magia supiera el camino. Están tapadas.",
				"Una en el sendero, otra en la isla del río y otra arriba, junto al lago.",
				"Límpialas y deja una fruta en cada una. Es de buena educación.",
			},
			Replies = {
				{
					Label = "¿Qué forma tienen?",
					Pages = {
						"Tres trazos y una raya. Elegantes. Pregúntale a Mia; de niña las vio.",
					},
				},
				{
					Label = "Fruta para las piedras, entendido",
					Pages = {
						"No es para la piedra. Es para quien pase detrás. Pregúntale a Mia por ellas.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Son de piedra. No tienen prisa." },
				},
			},
		},
		Steps = {
			{
				Hint = "Reúne tres frutas y pregunta a Mia por las marcas.",
				Goals = {
					{ Kind = "Own", Label = "Reúne fruta", Amount = 3, Items = FRUIT },
					{ Kind = "Talk", Label = "Pregunta a Mia", Amount = 1, NPC = "Mia" },
				},
				Scene = {
					Take = { Items = FRUIT, Amount = 3 },
					Pages = {
						"¿Tres trazos y una raya? ¡La gallina gigante! ¡Lo sabía! ¡La busqué todo un verano!",
						"Dormía con una sartén, por si venía a por mí. Espera, pongo la fruta en un paño.",
					},
					Replies = {
						{
							Label = "Era Flora",
							Pages = {
								"¿Flora tiene pies de gallina? …Ah, ¿las talló? No le digas lo de la sartén.",
							},
						},
						{
							Label = "Sigue suelta, ten cuidado",
							Pages = {
								"¡No tiene gracia! …Un poco sí. Toma, la fruta. Y si cacarea, corre.",
							},
						},
					},
				},
			},
			{
				Hint = "Sendero del bosque, isla del río y orilla del Lago Superior. En cualquier orden.",
				Goals = {
					{
						Kind = "Event",
						Event = "MarcaSendero",
						Label = "Limpia la marca del sendero",
						Amount = 1,
						Place = "SenderoBosque",
					},
					{
						Kind = "Event",
						Event = "MarcaIsla",
						Label = "Limpia la marca de la isla",
						Amount = 1,
						Place = "PuenteCentral",
					},
					{
						Kind = "Event",
						Event = "MarcaLago",
						Label = "Limpia la marca del lago",
						Amount = 1,
						Place = "OrillaLago",
					},
				},
			},
			{
				Hint = "Flora y Mia están en el claro. Dicen que al anochecer se ve mejor.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Vuelve con Flora",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "EstanqueLado", From = "ClaroMagico" },
				},
				Scene = {
					Choice = "Gallina",
					Pages = {
						"¿Lo notas? El valle respira otra vez por los tres sitios.",
						"@Mia Entonces… no había ninguna gallina gigante.",
						"(Flora talla algo en su roca. Es una huella de gallina, pequeñísima.) Ahora sí la hay.",
					},
					Replies = {
						{
							Label = "Ya puedes guardar la sartén, Mia",
							Pages = {
								"@Mia ¡Te dije que no se lo contaras!",
								"¿Qué sartén? …Tu abuelo estaría orgulloso, Mia. Y se estaría riendo una semana.",
							},
						},
						{
							Label = "Es la huella más bonita de las cuatro",
							Pages = {
								"@Mia Es perfecta. Es exactamente como la soñaba, pero en pequeño.",
								"Tu abuelo estaría orgulloso. De los dos.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { NenufarRunico = 1 },
			Items = { MagicEssence = 7 },
			Text = "10 gemas · 7 Esencia Mágica · Nenúfar rúnico para tu granja",
		},
	},
	{
		Id = "Flora_4",
		Title = "La prima del bosque",
		Giver = "Flora",
		Summary = "Flora quiere conocer el pueblo. Con zapatos, con sombrero y haciéndose pasar por tu prima.",
		Day = 66,
		Requires = { Quests = { "Flora_3" } },
		Offer = {
			Pages = {
				"He tomado una decisión y tengo un sombrero.",
				"Voy a bajar al pueblo. Seré tu prima. ¿Los humanos tienen muchas primas?",
				"Si digo algo raro, me cubres. He practicado: «Hola. Qué precio tan elevado».",
			},
			Replies = {
				{
					Label = "Pareces de la familia",
					Pages = {
						"¿Ya? Si aún no me he puesto los zapatos. Nos vemos en la entrada del pueblo, de 8:00 a 19:00.",
					},
				},
				{
					Label = "Regla uno: no hablar con las plantas",
					Pages = {
						"¿Y si me hablan ellas primero? …Vale. Nos vemos en la entrada del pueblo, de 8:00 a 19:00.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Así ablando los zapatos. Son muy cerrados de mente." },
				},
			},
		},
		Steps = {
			{
				Hint = "Flora espera en la entrada del pueblo, de 8:00 a 19:00.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con tu «prima»",
						Amount = 1,
						NPC = "Flora",
						Place = "PuebloEntrada",
					},
				},
				Stage = {
					NPC = "Flora",
					Kind = "Wait",
					Place = "PuebloEntrada",
					Template = DISGUISE,
					Hat = true,
				},
				Scene = {
					Choice = "Prima",
					Pages = {
						"Saludos, ser humano… Digo: ¡hola! ¿Qué tal el tráfico?",
						"Me aprietan los pies y me encanta todo. ¿De dónde vengo, si preguntan?",
					},
					Replies = {
						{
							Label = "De las montañas, muy lejos",
							Pages = { "Lejos. Bien. Eso explica casi cualquier cosa. ¡Al pan!" },
						},
						{
							Label = "Eres poeta. Los poetas son raros",
							Pages = {
								"Poeta. Perfecto. Entonces puedo decir la verdad y nadie me creerá. ¡Al pan!",
							},
						},
					},
				},
			},
			{
				Hint = "Ve con Flora hasta la Panadería. Si se hace tarde, seguirán otro día.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Event",
						Event = "PaseoPan",
						Label = "Acompaña a Flora a la Panadería",
						Amount = 1,
						NPC = "Flora",
					},
				},
				Stage = {
					NPC = "Flora",
					Kind = "Lead",
					Place = "PanaderiaFrente",
					From = "PuebloEntrada",
					Event = "PaseoPan",
					Template = DISGUISE,
					Hat = true,
					Say = "Huele a tesoro. ¡Es por ahí!",
					WaitSay = "Aquí espero. Las primas esperan, ¿no?",
				},
			},
			{
				Hint = "Que Chen Bao no sospeche.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Presenta a tu prima a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
						Place = "PanaderiaFrente",
					},
				},
				With = {
					{
						NPC = "Flora",
						Kind = "Wait",
						Place = "PanaderiaFrente",
						Template = DISGUISE,
						Hat = true,
					},
				},
				Scene = {
					Pages = {
						"¡Una clienta nueva! ¡Bienvenida, bienvenida!",
						"@Flora Buenos días, vecino. ¿Este pan lleva bendición de trigo?",
						"¿Bendición de…?",
					},
					Replies = {
						{
							Label = "Es que vive lejísimos, en las montañas",
							Pages = {
								"¡Ah, montaña! Entonces doble mantequilla, por el frío.",
								"@Flora Este hombre es un sabio.",
							},
						},
						{
							Label = "Es poeta, habla así siempre",
							Pages = {
								"«Bendición de trigo». ¡Lo pongo en el cartel! ¡Mei Wei se va a morir de envidia!",
							},
						},
						{
							Label = "¡Mira, un panecillo nuevo!",
							Pages = {
								"¿Dónde? ¡Ese lo inventé yo! ¡Prueben, prueben los dos!",
								"@Flora (Con la boca llena.) Mmf. Bendición.",
							},
						},
					},
				},
			},
			{
				Hint = "La Cafetería está muy cerca. Flora ya va hacia allí.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Event",
						Event = "PaseoCafe",
						Label = "Acompaña a Flora a la Cafetería",
						Amount = 1,
						NPC = "Flora",
					},
				},
				Stage = {
					NPC = "Flora",
					Kind = "Lead",
					Place = "CafeteriaFrente",
					From = "PanaderiaFrente",
					Event = "PaseoCafe",
					Template = DISGUISE,
					Hat = true,
					Say = "Reconozco esa miel desde aquí.",
					WaitSay = "Te espero. Estoy saludando a una maceta. Digo… no.",
				},
			},
			{
				Hint = "Amelia se fija en todo, aunque no lo parezca.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Presenta a tu prima a Amelia",
						Amount = 1,
						NPC = "Amelia",
						Place = "CafeteriaFrente",
					},
				},
				With = {
					{
						NPC = "Flora",
						Kind = "Wait",
						Place = "CafeteriaFrente",
						Template = DISGUISE,
						Hat = true,
					},
				},
				Scene = {
					Pages = {
						"Hola. Tú eres la del café que llegó tibio.",
						"@Flora ¡Amargo y luego dulce! …Digo. No sé de qué café habla, señora camarera.",
						"(Amelia te mira. Luego la mira a ella. Y sonríe, sin prisa ninguna.)",
					},
					Replies = {
						{
							Label = "Mi prima lee mucho sobre café",
							Pages = {
								"Claro. Pues hoy, a leer con la taza llena. Invita la casa. Y no pregunto nada.",
							},
						},
						{
							Label = "Guiñarle un ojo a Amelia",
							Pages = {
								"(Te devuelve el guiño. Tarda casi un minuto.) Miel extra para la prima.",
							},
						},
					},
				},
			},
			{
				Hint = "Queda el Vivero. Lo más peligroso: está lleno de plantas.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Event",
						Event = "PaseoVivero",
						Label = "Acompaña a Flora al Vivero",
						Amount = 1,
						NPC = "Flora",
					},
				},
				Stage = {
					NPC = "Flora",
					Kind = "Lead",
					Place = "ViveroFrente",
					From = "CafeteriaFrente",
					Event = "PaseoVivero",
					Template = DISGUISE,
					Hat = true,
					Say = "No hablaré con ninguna. Lo prometo. Con casi ninguna.",
					WaitSay = "No corras. Los helechos se ponen nerviosos.",
				},
			},
			{
				Hint = "Alfred está con Sofía. Sofía reconoce a la gente por el olor.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Presenta a tu prima a Alfred",
						Amount = 1,
						NPC = "Alfred",
						Place = "ViveroFrente",
					},
				},
				With = {
					{
						NPC = "Flora",
						Kind = "Wait",
						Place = "ViveroFrente",
						Template = DISGUISE,
						Hat = true,
					},
					{ NPC = "Sofia", Kind = "Wait", Place = "ViveroFlores", From = "PlazaOeste" },
				},
				Scene = {
					Choice = "Musgo",
					Pages = {
						"@Flora ¿Cómo que tienes sed? Si te regaron ayer. …¡Hola! Hablaba sola.",
						"Al helecho le pasa lo mismo que a mí. Se queja a primera hora.",
						"@Sofia Qué curioso… Aquí huele a musgo luminoso. Del bosque. De muy adentro.",
					},
					Replies = {
						{
							Label = "Es un perfume carísimo",
							Pages = {
								"@Sofia Ajá. Perfume. (Te guiña un ojo.) Dile a tu prima que le sienta de maravilla.",
								"@Flora ¡Qué precio tan elevado!",
							},
						},
						{
							Label = "Mi prima hace jabones",
							Pages = {
								"Jabones no, por favor. Ya tuve bastante con el ramo.",
								"@Sofia (Se ríe y te guiña un ojo.) Pues que no cambie nunca de receta.",
							},
						},
					},
				},
			},
			{
				Hint = "Flora ha vuelto al claro. Se fue descalza, con el sombrero en la mano.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Visita a Flora en el claro",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				Scene = {
					Pages = {
						"Nadie se ha dado cuenta. Soy una humana excelente.",
						"El abuelo de Mia decía que esta gente valía la pena. Tenía razón. Yo no le creía del todo.",
						"El sombrero es para ti. Los zapatos, para el estanque.",
					},
					Replies = {
						{
							Label = "Vuelve cuando quieras, prima",
							Pages = {
								"Prima. …Voy a volver. Con otros zapatos. Me quedó un pan por probar.",
							},
						},
						{
							Label = "Amelia y Sofía sospechan algo",
							Pages = {
								"¿Tú crees? Pues me sirvieron más miel. Que sospechen. Que sospechen mucho.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 15,
			Keepsakes = { SombreroFlora = 1 },
			Items = { MagicEssence = 8 },
			Text = "15 gemas · 8 Esencia Mágica · Sombrero de tu «prima» para tu casa",
		},
	},
}

return Flora

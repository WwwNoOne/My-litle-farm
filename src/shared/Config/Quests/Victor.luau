--!strict
-- Misiones de Víctor. Guion: docs/NPC_STORIES.md, ficha 22. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 7, 20 }
local NIGHT = { 20, 5 }
local APPLES = { "Apple", "AppleTree" }

local Victor: { QuestMath.Quest } = {
	{
		Id = "Victor_1",
		Title = "La gran fuga de Pepa",
		Giver = "Victor",
		Summary = "La gallina más curiosa del valle ha salido a conocer mundo. Cuanto más la persiguen, más corre.",
		Day = 40,
		Hours = { 8, 16 },
		Requires = { Quests = { "Trio_1" } },
		Offer = {
			Pages = {
				"Se escapó. Pepa. Plaza.",
				"(Son cuatro palabras seguidas. Está muy preocupado.)",
			},
			Replies = {
				{
					Label = "Voy a buscarla",
					Pages = { "Sin correr. Siguen a quien no corre. …Gracias." },
				},
				{
					Label = "¿Cómo es Pepa?",
					Pages = { "Blanca. Curiosa. Mira así. (Te mira con un ojo.) Ve despacio." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Mm. Le guardo la cena." },
				},
			},
		},
		Steps = {
			{
				Hint = "Se oyen gritos en el norte de la plaza (7:00 a 20:00).",
				Hours = DAYTIME,
				Stage = { NPC = "Curly", Kind = "Wait", Place = "PlazaNorte" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Curly por Pepa",
						Amount = 1,
						NPC = "Curly",
						Place = "PlazaNorte",
					},
				},
				Scene = {
					Pages = {
						"¡Me siguió ella! ¡Yo solo le dije «buenos días»!",
						"¡Yo corro y ella corre! ¡Me paro y se para! ¡Creo que vamos empatados!",
					},
					Replies = {
						{
							Label = "Prueba a no correr",
							Pages = {
								"¿Eso vale? ¡Nadie me lo había dicho! ¡Está detrás de aquel banco! ¡Creo!",
							},
						},
						{
							Label = "Creo que gana ella",
							Pages = {
								"¡Lo sabía! ¡Tiene mejores piernas! ¡Se fue hacia la fuente!",
							},
						},
					},
				},
			},
			{
				Hint = "Hay algo blanco cerca de la fuente. Acércate despacio.",
				Goals = {
					{
						Kind = "Event",
						Event = "Pepa1",
						Label = "Acércate a Pepa en la plaza",
						Amount = 1,
						Place = "FuenteCurly",
					},
				},
			},
			{
				Hint = "Moe vigila las cajas del Mercado con una red de cebollas (7:00 a 20:00).",
				Hours = DAYTIME,
				Stage = { NPC = "Moe", Kind = "Wait", Place = "MercadoCajas" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Moe",
						Amount = 1,
						NPC = "Moe",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Pages = {
						"¡Tres vendedores contra una gallina! ¡Y vamos perdiendo!",
						"¡Ha inspeccionado las lechugas! ¡Una por una! ¡Ha suspendido a dos!",
					},
					Replies = {
						{
							Label = "¿Hacia dónde fue?",
							Pages = {
								"¡Al puente! ¡Con una hoja en el pico! ¡Sin pagar! ¡Lleva algo rico para ella!",
							},
						},
						{
							Label = "Contrátala",
							Pages = {
								"Larry ya le ha hecho una ficha. ¡Fue hacia la entrada! ¡Lleva algo rico!",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva una verdura a la entrada del pueblo, al este. Y no corras.",
				Goals = {
					{
						Kind = "Own",
						Label = "Lleva una verdura de tu granja",
						Amount = 1,
						Items = { "Turnip", "Carrot", "Tomato", "Pumpkin" },
					},
					{
						Kind = "Event",
						Event = "Pepa2",
						Label = "Ofrece un bocado a Pepa",
						Amount = 1,
						Place = "PuebloEntrada",
					},
				},
			},
			{
				Hint = "Pepa te sigue. Vuelve a la Tienda de Animales.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Devuelve a Pepa a Víctor",
						Amount = 1,
						NPC = "Victor",
					},
				},
				Scene = {
					Pages = {
						"(Pepa pasa entre los dos. Se sienta en medio. Cierra un ojo.)",
						"Los animales te miran sin miedo. Eso no se finge.",
					},
					Replies = {
						{
							Label = "Solo quería ver el mundo",
							Pages = { "Mm. Ya lo vio. Volvió. …Es lo bueno de tener adónde." },
						},
						{
							Label = "(Sentarte con ellos, sin decir nada)",
							Pages = { "(Pasa un rato.) …Bien. Muy bien." },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 50,
			Gems = 10,
			Keepsakes = { NidoGallina = 1 },
			Seeds = { Turnip = 5, Carrot = 3 },
			Text = "10 gemas · 50 monedas · 8 semillas · Nido con gallina para tu granja",
		},
	},
	{
		Id = "Victor_2",
		Title = "La receta del corral",
		Giver = "Victor",
		Summary = "Víctor quiere una mezcla fresca para sus animales. Mia conoce una receta de su abuelo.",
		Day = 57,
		Hours = { 8, 17 },
		Requires = { Quests = { "Victor_1", "Mia_2" } },
		Offer = {
			Pages = {
				"Comen bien. Podrían comer mejor. Con cosas de tu tierra.",
				"El abuelo de Mia tenía una mezcla. Para los caballos. No la apunté.",
			},
			Replies = {
				{
					Label = "Le pregunto a Mia",
					Pages = { "Bien. Dile que… me acuerdo de ellos. De los caballos." },
				},
				{
					Label = "Hoy hablas mucho",
					Pages = { "Es comida. La comida es importante. …Pregunta a Mia." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Otro día. Siempre hay hambre." },
				},
			},
		},
		Steps = {
			{
				Hint = "Mia está por la granja, de 6:00 a 22:00.",
				Hours = { 6, 22 },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Mia por la receta",
						Amount = 1,
						NPC = "Mia",
					},
				},
				Scene = {
					Pages = {
						"¿La mezcla del abuelo? ¡Zanahoria, nabo y manzana! La manzana, al final.",
						"Decía que era el postre. Trueno se comía primero el postre. Siempre.",
						"¿Víctor se acuerda de ellos? …No lo sabía. Dile que voy.",
					},
					Replies = {
						{
							Label = "Trueno sabía vivir",
							Pages = { "¡Eso decía el abuelo! ¡Con las mismas palabras!" },
						},
						{
							Label = "¿Vienes a ayudarnos?",
							Pages = {
								"Voy a ponerme las botas. Las de corral. Tienen historia. Y olor.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva zanahorias y nabos a la Tienda de Animales.",
				Goals = {
					{ Kind = "Own", Label = "Trae zanahorias", Amount = 3, Items = { "Carrot" } },
					{ Kind = "Own", Label = "Trae nabos", Amount = 3, Items = { "Turnip" } },
					{
						Kind = "Talk",
						Label = "Prepara la mezcla con Víctor",
						Amount = 1,
						NPC = "Victor",
					},
				},
				Scene = {
					Take = { Items = { "Carrot" }, Amount = 3 },
					Pages = {
						"Se corta pequeño. Así. Que nadie se atragante por las prisas.",
						"Primero agua. Luego comida. Luego cariño. Lo del medio es tuyo.",
					},
					Replies = {
						{
							Label = "Yo relleno el comedero",
							Take = { Items = { "Turnip" }, Amount = 3 },
							Pages = { "Despacio. Te van a rodear. Es buena señal." },
						},
						{
							Label = "¿Y lo del cariño?",
							Take = { Items = { "Turnip" }, Amount = 3 },
							Pages = { "Eso sale solo. Ve. El comedero está ahí." },
						},
					},
				},
			},
			{
				Hint = "El comedero está junto a Víctor, delante de la tienda.",
				Goals = {
					{
						Kind = "Event",
						Event = "Comedero",
						Label = "Rellena el comedero",
						Amount = 1,
						Place = "TiendaAnimales",
					},
				},
			},
			{
				Hint = "Falta el postre: manzanas. Mia ya está con Víctor (8:00 a 20:00).",
				Hours = { 8, 20 },
				Stage = { NPC = "Victor", Kind = "Wait", Place = "TiendaAnimales" },
				With = { { NPC = "Mia", Kind = "Wait", Place = "AnimalesLado" } },
				Goals = {
					{ Kind = "Own", Label = "Trae manzanas", Amount = 2, Items = APPLES },
					{
						Kind = "Talk",
						Label = "Lleva el postre a Víctor",
						Amount = 1,
						NPC = "Victor",
						Place = "TiendaAnimales",
					},
				},
				Scene = {
					Take = { Items = APPLES, Amount = 2 },
					Choice = "Pollito",
					Pages = {
						"Los vi correr. De niño. Los caballos de tu abuelo. El valle entero temblaba.",
						"@Mia …Trueno iba delante, ¿verdad? (Víctor asiente. Mia sonríe con los ojos mojados.)",
						"(Un pollito come de tu mano.) No tiene nombre. Ponle tú.",
					},
					Replies = {
						{
							Label = "Trueno",
							Pages = {
								"@Mia ¡Es del tamaño de una nuez! …Es perfecto.",
								"Trueno. Cuando tengas establo, te guardo la mejor cría. Palabra.",
							},
						},
						{
							Label = "Botón",
							Pages = {
								"Botón. (El pollito pía.) Acepta. Cuando tengas establo, te guardo una cría.",
							},
						},
						{
							Label = "Migas",
							Pages = {
								"Migas. Mira cómo está el suelo. Sí. Cuando tengas establo, te guardo una cría.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 10,
			Keepsakes = { FardoHeno = 1 },
			Text = "10 gemas · 80 monedas · Fardo de heno para tu granja · El pollito conserva su nombre",
		},
	},
	{
		Id = "Victor_3",
		Title = "Noche de luna llena",
		Giver = "Victor",
		Summary = "Hay luz en la Tienda de Animales a deshora. La luna llena no deja dormir a nadie.",
		Day = 78,
		Hours = { 20, 24 },
		Requires = { Quests = { "Victor_2", "Alfred_1", "Nicolas_1" } },
		Offer = {
			Pages = {
				"Baja la voz. Duermen… casi.",
				"Es la luna. Los inquieta. Me quedo con ellos hasta que se les pasa.",
			},
			Replies = {
				{
					Label = "(En voz baja) Me quedo contigo",
					Pages = { "…Bien. Hay que cambiar el agua. Sin ruido." },
				},
				{
					Label = "(En voz baja) ¿Te ayudo?",
					Pages = { "Agua fresca. El bebedero. Despacio." },
				},
				{
					Label = "(En voz baja) Hoy no puedo",
					Decline = true,
					Pages = { "Descansa. Tú que puedes." },
				},
			},
		},
		Steps = {
			{
				Hint = "El bebedero está junto a la Tienda de Animales (20:00 a 5:00).",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Agua",
						Label = "Cambia el agua sin hacer ruido",
						Amount = 1,
						Place = "TiendaAnimales",
					},
				},
			},
			{
				Hint = "Víctor susurra junto a la tienda (20:00 a 5:00).",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla bajito con Víctor",
						Amount = 1,
						NPC = "Victor",
					},
				},
				Scene = {
					Choice = "Calma",
					Pages = {
						"Siguen despiertos. Pepa cuenta algo. Los demás escuchan.",
						"Haría falta algo suave. Un olor. O una música. ¿Qué dices tú?",
					},
					Replies = {
						{
							Label = "Lavanda, del vivero de Alfred",
							Pages = {
								"Bien pensado. Alfred deja un ramo fuera. Para quien no duerme.",
							},
						},
						{
							Label = "Una nana de Nicolás",
							Pages = { "Que toque flojo. Desde allí. El viento la trae." },
						},
					},
				},
			},
			{
				Hint = "La lavanda está en el Vivero; Nicolás, delante del Teatro (20:00 a 5:00).",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Calma",
						Label = "Consigue algo que los calme",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Vuelve con Víctor. Ya no se oye nada (20:00 a 5:00).",
				Hours = NIGHT,
				Goals = {
					{ Kind = "Talk", Label = "Siéntate con Víctor", Amount = 1, NPC = "Victor" },
				},
				Scene = {
					Recall = {
						Choice = "Calma",
						Pages = {
							{
								"Lavanda. (Respira hondo.) Mira. Pepa se ha dormido a mitad de la historia.",
							},
							{
								"¿La oyes? Llega justo. Pepa se ha dormido a mitad de la historia.",
							},
						},
					},
					Pages = {
						"Con la gente nunca sé qué decir. Con ellos no hace falta. Por eso los elegí.",
						"Pero contigo tampoco hace falta. No sabía que eso se podía. Con una persona.",
					},
					Replies = {
						{
							Label = "(Mirar la luna a su lado)",
							Pages = {
								"(Pasa una nube. Pasa otra.) …Buena noche. Toma. Un farol. Para la tuya.",
							},
						},
						{
							Label = "Yo también estoy a gusto",
							Pages = {
								"Mm. (Es un «mm» muy largo. El más largo que le has oído.) Toma. Un farol.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { FarolEstablo = 1 },
			Text = "15 gemas · 80 monedas · Farol de establo para tu granja",
		},
	},
}

return Victor

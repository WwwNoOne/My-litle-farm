--!strict
-- Misiones de Madeline. Guion: docs/NPC_STORIES.md, ficha 05. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }

local MIA: QuestMath.Stage = { NPC = "Mia", Kind = "Wait", Place = "CasaFrente" }
local LUCAS: QuestMath.Stage = { NPC = "Lucas", Kind = "Wait", Place = "MesaLucas" }

local Madeline: { QuestMath.Quest } = {
	{
		Id = "Madeline_1",
		Title = "El ingrediente secreto de Mei Wei",
		Giver = "Madeline",
		Summary = "Mei Wei le dio a Madeline su receta de caldo. Le falta algo, y él sabe que ella lo sabe.",
		Day = 31,
		Hours = { 8, 13 },
		Requires = { Quests = { "Sofia_1" } },
		Offer = {
			Pages = {
				"Tesoro, necesito un favor. Con discreción. ¿Has comido? Bien.",
				"Mei Wei me dio su receta de caldo. Le falta algo. Y él sabe que lo sé.",
				"A mí no me lo dirá. A ti, con esa cara de buena gente, quizá.",
			},
			Replies = {
				{
					Label = "Espionaje culinario. Me apunto",
					Pages = {
						"Con bufanda, que refresca. Claudia le aparta la verdura. Empieza por ahí.",
					},
				},
				{
					Label = "¿Y si se lo pedimos por favor?",
					Pages = {
						"Llevo dos años pidiéndolo por favor. Empieza por Claudia, le aparta la verdura.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "No pasa nada. El caldo lleva dos años soso. Aguanta." },
				},
			},
		},
		Steps = {
			{
				Hint = "Claudia está en el Mercado, al norte de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Sonsaca a Claudia", Amount = 1, NPC = "Claudia" },
				},
				Scene = {
					Pages = {
						"¿Qué le aparto a Mei Wei? Eso es secreto comercial.",
						"(Escribe sin levantar la vista: «tomate, zanahoria y una cosa más». Subraya «una cosa más».)",
					},
					Replies = {
						{
							Label = "Usted no me ha dicho nada",
							Pages = {
								"Nada. Llévale tomates y zanahorias de los tuyos. Con buena verdura habla más.",
							},
						},
						{
							Label = "¿Qué cosa más?",
							Pages = {
								"Hoy el papel es caro. Llévale tomates y zanahorias de los tuyos. Se ablanda.",
							},
						},
					},
				},
			},
			{
				Hint = "Cultiva tomates y zanahorias (semillas en el Vivero) y llévalos al Restaurante.",
				Goals = {
					{ Kind = "Own", Label = "Trae tomates", Amount = 2, Items = { "Tomato" } },
					{ Kind = "Own", Label = "Trae zanahorias", Amount = 2, Items = { "Carrot" } },
					{
						Kind = "Talk",
						Label = "Sácale la verdad a Mei Wei",
						Amount = 1,
						NPC = "MeiWei",
					},
				},
				Scene = {
					Take = { Items = { "Tomato" }, Amount = 2 },
					Pages = {
						"Buenos tomates. Los has regado con paciencia. (Los echa a la olla.)",
						"¿Un ingrediente secreto? Yo solo cocino con respeto.",
					},
					Replies = {
						{
							Label = "Es el mejor chef del mundo entero",
							Take = { Items = { "Carrot" }, Amount = 2 },
							Pages = {
								"Del mundo. Mm. Continúa. …¿Te manda Madeline? Se le nota hasta por carta.",
								"Una manzana. Entera. Al principio. Y no se tiene prisa. Ya está.",
							},
						},
						{
							Label = "Chen Bao dice que su pan sabe mejor",
							Take = { Items = { "Carrot" }, Amount = 2 },
							Pages = {
								"¿QUE SU PAN…? ¡Su pan no lleva una manzana entera cocida tres horas!",
								"…Qué rápido he caído. Dile a Madeline que gana ella.",
							},
						},
						{
							Label = "Es para Madeline. Le haría ilusión",
							Take = { Items = { "Carrot" }, Amount = 2 },
							Pages = {
								"…Así no hay quien guarde un secreto. Una manzana. Entera. Al principio.",
								"Le quité esa línea para que volviera a preguntar. Viene poca gente a hablar de caldo.",
							},
						},
					},
				},
			},
			{
				Hint = "Madeline pasea por el mercado y la plaza, de 8:00 a 19:00.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuéntaselo a Madeline",
						Amount = 1,
						NPC = "Madeline",
					},
				},
				Scene = {
					Pages = {
						"¡Una manzana! ¡Dos años echándole sal! ¡Qué hombre!",
						"Esta noche hago una olla grande. Que venga él también. Y su hermano. Y tú.",
					},
					Replies = {
						{
							Label = "Creo que solo quería conversación",
							Pages = {
								"…Ay. Pues habrá conversación hasta el postre. Toma, llévate la olla pequeña.",
							},
						},
						{
							Label = "¿Puedo repetir plato?",
							Pages = {
								"Es obligatorio. Toma, la olla pequeña es para ti. En esa casa no se cena tostada.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { OllaMadeline = 1 },
			Text = "10 gemas · 60 monedas · Olla de Madeline para tu casa",
		},
	},
	{
		Id = "Madeline_2",
		Title = "Inspección de tía",
		Giver = "Madeline",
		Summary = "Madeline ha oído que trabajas horas al sol. Viene a tu granja con una cesta y muchas preguntas.",
		Day = 45,
		Hours = { 8, 14 },
		Requires = { Quests = { "Madeline_1", "Lucas_1" } },
		Steps = {
			{
				Hint = "Madeline está delante de tu casa, con una cesta (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = {
					NPC = "Madeline",
					Kind = "Wait",
					Place = "PorcheCasa",
					From = "MesaCarga",
				},
				With = { MIA, LUCAS },
				Goals = {
					{
						Kind = "Talk",
						Label = "Recibe a Madeline en tu casa",
						Amount = 1,
						NPC = "Madeline",
						Place = "PorcheCasa",
					},
				},
				Scene = {
					Pages = {
						"He traído una cesta. Y preguntas. ¿Quién cocina aquí?",
						"@Mia Yo sé hacer tostadas.",
						"@Lucas Yo sé comerlas.",
					},
					Replies = {
						{
							Label = "Nos turnamos para quemarlas",
							Pages = {
								"Por eso huele así. Bien. Enséñame el campo. Con sombrero.",
							},
						},
						{
							Label = "Defina «cocinar»",
							Pages = {
								"Eso ya es una respuesta, tesoro. Enséñame el campo. Con sombrero.",
							},
						},
					},
				},
			},
			{
				Hint = "Enséñale los campos a Madeline (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = {
					NPC = "Madeline",
					Kind = "Lead",
					Place = "CampoCentro",
					From = "PorcheCasa",
					Event = "Campo",
					Say = "Yo voy delante y tú me explicas. ¿Llevas agua?",
					WaitSay = "¿Ya te cansas? ¿Ves como no comes?",
				},
				Goals = {
					{
						Kind = "Event",
						Event = "Campo",
						Label = "Acompaña a Madeline al campo",
						Amount = 1,
						NPC = "Madeline",
					},
				},
			},
			{
				Hint = "Madeline está pasando revista en el campo del centro (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = {
					NPC = "Madeline",
					Kind = "Wait",
					Place = "CampoCentro",
					From = "PorcheCasa",
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Supera la inspección",
						Amount = 1,
						NPC = "Madeline",
						Place = "CampoCentro",
					},
				},
				Scene = {
					Pages = {
						"A ver ese campo… Muy bonito. ¿Y ustedes? ¿Seguro que beben suficiente agua los tres?",
					},
					Replies = {
						{
							Label = "Regamos el campo y luego a nosotros",
							Pages = { "En ese orden, no. Pero me gusta la idea. Vamos a la casa." },
						},
						{
							Label = "Lucas solo toma café y clavos",
							Pages = {
								"Lo sospechaba. Le he traído sopa. Y a los clavos, nada. Vamos a la casa.",
							},
						},
						{
							Label = "Mia nos hace merendar a las cuatro",
							Pages = { "¿En punto? …Esa niña vale oro. Vamos a la casa." },
						},
					},
				},
			},
			{
				Hint = "Madeline ha vuelto a la puerta de tu casa. La cesta está abierta (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = {
					NPC = "Madeline",
					Kind = "Wait",
					Place = "PorcheCasa",
					From = "CasaFrente",
				},
				With = { MIA, LUCAS },
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha el veredicto",
						Amount = 1,
						NPC = "Madeline",
						Place = "PorcheCasa",
					},
				},
				Scene = {
					Pages = {
						"Mia te guarda la tostada menos quemada. Lucas revisa tu puerta por la noche. Lo he visto.",
						"Después de lo de Sofía, me daba miedo soltarle la mano.",
						"Vengo aquí y se me pasa. Aprobados. Los tres.",
					},
					Replies = {
						{
							Label = "Vuelva cuando quiera",
							Pages = { "Los jueves. Con cesta. Ya lo tenía pensado, tesoro." },
						},
						{
							Label = "Sofía también la cuida a usted",
							Pages = {
								"…Sí. Y lo hace mejor que yo. Come algo, anda, que me haces llorar en ayunas.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 40,
			Gems = 10,
			Keepsakes = { CestaMadeline = 1 },
			Items = { Apple = 6, WildBerry = 6 },
			Text = "10 gemas · 40 monedas · 6 manzanas · 6 bayas · Cesta de Madeline para tu casa",
		},
	},
	{
		Id = "Madeline_3",
		Title = "Las páginas voladas",
		Giver = "Madeline",
		Summary = "El viento arrancó cuatro hojas del cuaderno de Madeline. Son recetas. Y otras cosas que no lo son.",
		Day = 73,
		Hours = { 8, 17 },
		Requires = { Quests = { "Madeline_2" } },
		Offer = {
			Pages = {
				"¡El viento! ¡Mi cuaderno! Se han volado cuatro hojas hacia el río.",
				"Son recetas. Y algunas cosas que no son recetas.",
				"¿Me ayudas? Con cuidado en los puentes. Y abrígate, que hace aire.",
			},
			Replies = {
				{
					Label = "Las traigo todas",
					Pages = {
						"Gracias, tesoro. Dos cruzaron los puentes. Las otras iban hacia el lago.",
					},
				},
				{
					Label = "¿Puedo leerlas?",
					Pages = {
						"Si las encuentras, sí. Es lo justo. Dos cruzaron los puentes y dos iban al lago.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Ve, ve. Yo me siento encima de las que quedan." },
				},
			},
		},
		Steps = {
			{
				Hint = "Busca en los dos puentes del este y en la orilla, detrás de la Alcaldía.",
				Goals = {
					{
						Kind = "Event",
						Event = "Hoja1",
						Label = "Encuentra la hoja del puente sur",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Hoja2",
						Label = "Encuentra la hoja del puente norte",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Hoja3",
						Label = "Encuentra la hoja de la orilla",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Alguien grita de alegría junto al lago, al norte del pueblo (8:00 a 20:00).",
				Hours = { 8, 20 },
				Stage = { NPC = "Curly", Kind = "Wait", Place = "LagoPueblo" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Recupera la última hoja",
						Amount = 1,
						NPC = "Curly",
						Place = "LagoPueblo",
					},
				},
				Scene = {
					Pages = {
						"¡La cacé! ¡Con la cara! ¡Venía directa!",
						"No la he leído. Bueno, un poco. Es que pone mi nombre.",
					},
					Replies = {
						{
							Label = "¿Y qué dice de ti?",
							Pages = {
								"«Curly trae las cajas tarde y la risa puntual.»",
								"…Toma, toma. Llévatela antes de que la enmarque.",
							},
						},
						{
							Label = "Suéltala despacito",
							Pages = {
								"¡Despacito! Así. Un dedo. Otro. …Dile que la traté como a Ramona.",
							},
						},
					},
				},
			},
			{
				Hint = "Madeline pasea por el pueblo de 8:00 a 19:00. Lleva el cuaderno abrazado.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Devuelve las hojas a Madeline",
						Amount = 1,
						NPC = "Madeline",
					},
				},
				Scene = {
					Choice = "Nota",
					Pages = {
						"Están todas. Hasta la del merengue. (Te abraza sin avisar.)",
						"Queda una hoja en blanco, la última. Quiero que la escribas tú.",
						"No hace falta que sea una receta.",
					},
					Replies = {
						{
							Label = "«Tostada. Paso uno: no hablar con Mia»",
							Pages = {
								"Jajaja. Es la receta más útil de todo el libro. Se queda.",
							},
						},
						{
							Label = "«Gracias por preguntar si he comido»",
							Pages = {
								"…Ay. Ahora tengo que cerrar el cuaderno, que se moja. Ven aquí.",
							},
						},
						{
							Label = "«Hizo viento. Valió la pena»",
							Pages = { "Eso es. Eso es exactamente lo que es un cuaderno, tesoro." },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 15,
			Keepsakes = { EstanteRecetas = 1 },
			Seeds = { Carrot = 5, Tomato = 5 },
			Text = "15 gemas · 60 monedas · 10 semillas · Estante de recetas para tu casa",
		},
	},
}

return Madeline

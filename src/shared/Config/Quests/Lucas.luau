--!strict
-- Misiones de Lucas. Guion: docs/NPC_STORIES.md, ficha 02. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")
local RepairConfig = require("../RepairConfig")

local NIGHT = { 20, 5 }
local BRIDGES = { "Puente_1", "Puente_2" }
local MINE_STAIRS = RepairConfig.Structures.Escalera_1

local Lucas: { QuestMath.Quest } = {
	{
		Id = "Lucas_1",
		Title = "El último encargo",
		Giver = "Lucas",
		Summary = "Lucas quiere arreglar un puente contigo antes de seguir su camino. Nunca deshace la bolsa.",
		Day = 3,
		Hours = { 6, 14 },
		Requires = { Cleared = 1 },
		Offer = {
			Pages = {
				"Mira esta tabla. Juan me juró que estaba recta. ¿Tú la ves recta?",
				"Hay un puente roto en el río. Lo arreglo contigo y sigo mi camino. Mi último encargo aquí.",
				"Hacen falta madera y piedra. Y otra tabla.",
			},
			Replies = {
				{
					Label = "Yo la veo recta si inclino la cabeza",
					Pages = {
						"Eso dijo Juan. Venga: ocho de madera y cuatro de piedra. Yo pongo el martillo.",
					},
				},
				{
					Label = "¿Cómo que tu último encargo?",
					Pages = {
						"Siempre hay un último. Luego otro pueblo. Ocho de madera y cuatro de piedra, para empezar.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Bien. El puente ya está roto. No va a ir a peor." },
				},
			},
		},
		Steps = {
			{
				Hint = "La madera sale de árboles y troncos. La piedra, de las rocas, con el pico.",
				SkipWhen = {
					Kind = "Repair",
					Label = "Puente",
					Amount = 1,
					Structures = BRIDGES,
				},
				Goals = {
					{ Kind = "Own", Label = "Reúne madera", Amount = 8, Items = { "Wood" } },
					{ Kind = "Own", Label = "Reúne piedra", Amount = 4, Items = { "Stone" } },
				},
			},
			{
				Hint = "Juan tiene los refuerzos en la Ferretería, al oeste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide los refuerzos a Juan",
						Amount = 1,
						NPC = "Juan",
					},
				},
				Scene = {
					Choice = "Tabla",
					Pages = {
						"¿Lucas dice que mi tabla está torcida? Dos milímetros. Eso no es torcido. Es carácter.",
						"Los refuerzos, ahí. A uno le falta un agujero. Sara lo hace en un segundo. En medio, si se lo piden.",
					},
					Replies = {
						{
							Label = "Lucas dice que son cuatro milímetros",
							Pages = {
								"Dile que mida dos veces. …¿Cuatro? Que me traiga la tabla.",
							},
						},
						{
							Label = "A mí me gustan las tablas con carácter",
							Pages = {
								"Por fin alguien con criterio. No se lo digas a nadie. Subirían los precios.",
							},
						},
					},
				},
			},
			{
				Hint = "Sara trabaja en la Herrería, al sur de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Lleva el refuerzo a Sara", Amount = 1, NPC = "Sara" },
				},
				Scene = {
					Pages = {
						"¡Un agujero! ¡Me encantan! ¿Grande, pequeño, con rosca? ¡Listo! ¡Le hice tres por si acaso!",
						"Dile a Lucas que si se queda, le hago un gancho para la bolsa. ¡Siempre la lleva a cuestas!",
					},
					Replies = {
						{
							Label = "Hazlo. Creo que le va a hacer falta",
							Pages = {
								"¡JA! ¡Ya está hecho! Lo hice mientras lo decías. ¡Toma, toma!",
							},
						},
						{
							Label = "Dice que es su último encargo",
							Pages = {
								"¿Último? Pues este gancho dice que no. Los ganchos nunca se equivocan. ¡Toma!",
							},
						},
					},
				},
			},
			{
				Hint = "Sirve el Puente Norte o el Puente Central. Lucas va contigo.",
				Follow = "Lucas",
				Goals = {
					{
						Kind = "Repair",
						Structures = BRIDGES,
						Label = "Repara un puente del río",
						Amount = 1,
						Place = "PuenteNorte",
					},
				},
			},
			{
				Hint = "Lucas quiere hablar. Está delante de la casa.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "MesaLucas",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "MesaLucas",
					From = "CampoCentro",
				},
				Scene = {
					Choice = "Sitio",
					Pages = {
						"He saltado encima del puente. Tres veces. Aguanta.",
						"Bueno… ¿qué día tengo que dejar libre el cuarto?",
					},
					Replies = {
						{
							Label = "Darle una placa con su nombre",
							Pages = {
								"Pone «Lucas». …Está recta. ¿La has medido? Yo… mañana hablamos.",
							},
						},
						{
							Label = "Señalarle un rincón para su banco",
							Pages = {
								"¿Ahí? Le da el sol por la mañana. Cabe un banco. Y una estantería. …Mañana hablamos.",
							},
						},
						{
							Label = "¿De qué hablas? Te quedas aquí",
							Pages = {
								"¿Aquí? ¿Quedarme de… quedarme? …Tengo que mirar una cosa. Mañana hablamos.",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas está junto a la puerta de la casa, de 6:00 a 14:00.",
				RestHint = "Lucas se ha quedado muy callado. Más de lo normal. Mañana será otro día.",
				WaitDays = 1,
				Hours = { 6, 14 },
				Goals = {
					{
						Kind = "Talk",
						Label = "Busca a Lucas por la mañana",
						Amount = 1,
						NPC = "Lucas",
						Place = "PorcheCasa",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "PorcheCasa",
					From = "CampoCentro",
				},
				Scene = {
					Pages = {
						"(Su bolsa cuelga del gancho de Sara. Abierta. Vacía.)",
						"Pesaba. Eso es todo.",
						"Entonces mañana compro la caja grande de clavos.",
					},
					Replies = {
						{
							Label = "¿La grande, grande?",
							Pages = {
								"La de mil. No se compran mil clavos para irse, ¿no? Toma. Hice esto para la casa.",
							},
						},
						{
							Label = "Bienvenido a casa, Lucas",
							Pages = {
								"…Hay serrín en el aire. Pica en los ojos. Toma. Hice esto. Para la casa.",
							},
						},
						{
							Label = "Te ha quedado recta la bolsa",
							Pages = {
								"La nivelé. Dos veces. Toma, hice esto para la casa. También está nivelado.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { BancoTrabajo = 1 },
			Items = { Wood = 10, Stone = 6 },
			Text = "10 gemas · Banco de trabajo para tu casa · 10 madera · 6 piedra",
		},
	},
	{
		Id = "Lucas_2",
		Title = "El fantasma de la granja",
		Giver = "Lucas",
		Summary = "De noche se oyen golpes. Mia jura que es un fantasma. Lucas ha cogido el martillo, por si acaso.",
		Day = 17,
		Hours = { 20, 22 },
		Requires = { Quests = { "Lucas_1" } },
		Offer = {
			Pages = {
				"Toc. Toc, toc. ¿Lo oyes? Llevamos así toda la noche.",
				"@Mia Es un fantasma. Uno con ritmo.",
				"Los fantasmas no existen. Voy a mirar. Y tú vienes. No por nada. Por… la luz.",
			},
			Replies = {
				{
					Label = "¿Por qué llevas el martillo?",
					Pages = {
						"Por si es una tabla. Si es otra cosa, también. Empezamos por la entrada.",
					},
				},
				{
					Label = "Voy contigo, detective",
					Pages = {
						"Carpintero. Los detectives no arreglan nada. Empezamos por la entrada.",
					},
				},
				{
					Label = "Esta noche no",
					Decline = true,
					Pages = { "Bien. Mejor. Digo… lástima. Otra noche, entonces." },
				},
			},
		},
		Steps = {
			{
				Hint = "Los golpes suenan de noche, junto a la puerta de la casa. Desde las 20:00.",
				Hours = NIGHT,
				Follow = "Lucas",
				Goals = {
					{
						Kind = "Event",
						Event = "Golpes",
						Label = "Revisa la entrada de la casa",
						Amount = 1,
						Place = "PorcheCasa",
					},
				},
			},
			{
				Hint = "Hay un rastro hacia el río, al este de los campos. Solo se ve de noche.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Rastro",
						Label = "Busca el rastro junto al río",
						Amount = 1,
						Place = "OrillaRio",
					},
				},
			},
			{
				Hint = "Lucas está junto al río, muy quieto. Desde las 20:00.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Lucas junto al río",
						Amount = 1,
						NPC = "Lucas",
						Place = "OrillaRio",
					},
				},
				Stage = { NPC = "Lucas", Kind = "Wait", Place = "OrillaRio", From = "CampoCentro" },
				Scene = {
					Choice = "Susto",
					Pages = {
						"Huellas pequeñas. Y olor a manzana. Los fantasmas no comen manzanas.",
						"Quédate detrás de mí. No estoy nervioso. Es… postura de carpintero.",
					},
					Replies = {
						{
							Label = "¡BUU!",
							Pages = {
								"¡¡AAH!! …Eso ha sido un aviso. Para el fantasma. Suena detrás de la casa. Ve tú delante.",
							},
						},
						{
							Label = "Seguir en modo detectives serios",
							Pages = {
								"Eso. Serios. …¿Has oído eso? Detrás de la casa. Tú primero, que ves mejor.",
							},
						},
						{
							Label = "¿Mia no trajo una linterna?",
							Pages = {
								"Dijo que la luz los enfada. Fantástico. Suena detrás de la casa. Ve tú. Yo te cubro.",
							},
						},
					},
				},
			},
			{
				Hint = "El ruido viene de los árboles de detrás de la casa. Solo de noche.",
				Hours = NIGHT,
				Follow = "Lucas",
				Goals = {
					{
						Kind = "Event",
						Event = "Fantasma",
						Label = "Descubre al fantasma",
						Amount = 1,
						Place = "CasaAtras",
					},
				},
			},
			{
				Hint = "Lucas y Mia están detrás de la casa. Desde las 20:00.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuéntaselo a Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "CasaAtras",
					},
				},
				Stage = { NPC = "Lucas", Kind = "Wait", Place = "CasaAtras", From = "HuidaGranja" },
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "HuidaGranja", From = "MiradorLuna" },
				},
				Scene = {
					Choice = "Secreto",
					Pages = {
						"Un erizo. Un erizo con mi tabla floja y tres manzanas robadas.",
						"@Mia ¡El fantasma tiene patitas! ¡Lucas, has apuntado con un martillo a un erizo!",
						"La oscuridad no me gusta. Ya está. En los otros trabajos no lo sabía nadie. No había a quién decírselo.",
					},
					Replies = {
						{
							Label = "Aquí te guardamos el secreto",
							Pages = {
								"@Mia Yo dejaré una luz encendida. Por el erizo, claro.",
								"Por el erizo. …Gracias. Nunca había tenido gente con la que quedarme.",
							},
						},
						{
							Label = "¿Le ponemos nombre al fantasma?",
							Pages = {
								"@Mia ¡Clavo! Porque pincha.",
								"…Es un buen nombre. Nunca había tenido gente con la que poner nombres. Se está bien.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 10,
			Keepsakes = { CampanillaPuerta = 1 },
			Text = "10 gemas · 80 monedas · Campanilla de puerta para tu casa",
		},
	},
	{
		Id = "Lucas_3",
		Title = "Las vigas de la mina",
		Giver = "Lucas",
		Summary = "La vieja mina cruje. Lucas no deja que nadie pique ahí hasta que aguante un terremoto.",
		Day = 27,
		Hours = { 6, 14 },
		Requires = { Quests = { "Lucas_2" } },
		Offer = {
			Pages = {
				"He estado escuchando la mina. Las minas no deberían contestar. Esta cruje.",
				"No te dejo picar ahí hasta que aguante un terremoto.",
				"Diez de madera, ocho de piedra y los pernos de Juan. ¿Vienes?",
			},
			Replies = {
				{
					Label = "¿Y si dentro está oscuro?",
					Pages = { "Nos quedamos en la entrada. Por prudencia. Solo por prudencia." },
				},
				{
					Label = "Vamos a dejarla a prueba de terremotos",
					Pages = { "Y de erizos. Reúne el material. Yo preparo las cuñas." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Bien. Pero no entres hasta entonces. Lo digo en serio." },
				},
			},
		},
		Steps = {
			{
				Hint = "La madera sale de los árboles y la piedra, de las rocas, con el pico.",
				Goals = {
					{ Kind = "Own", Label = "Reúne madera", Amount = 10, Items = { "Wood" } },
					{ Kind = "Own", Label = "Reúne piedra", Amount = 8, Items = { "Stone" } },
				},
			},
			{
				Hint = "Juan tiene los pernos en la Ferretería.",
				Goals = {
					{ Kind = "Talk", Label = "Pide los pernos a Juan", Amount = 1, NPC = "Juan" },
				},
				Scene = {
					Pages = {
						"¿Para la mina? Pernos del doce. Cuatro. No, seis. Llévate ocho.",
						"El abuelo de Mia puso esas vigas. Rectas. Si crujen es por la edad. Como yo.",
					},
					Replies = {
						{
							Label = "Tú no crujes, Juan",
							Pages = {
								"Los lunes, sí. Toma. Devuélveme los que sobren. Los tengo contados.",
							},
						},
						{
							Label = "Las dejaremos igual de rectas",
							Pages = { "Más vale. Iré a mirar. No diré cuándo." },
						},
					},
				},
			},
			{
				Hint = `La Escalera Norte pide {MINE_STAIRS.CostWood} de madera, {MINE_STAIRS.CostStone} de piedra y {MINE_STAIRS.CostCoins} monedas.`,
				Goals = {
					{
						Kind = "Repair",
						Structures = { "Escalera_1", "Escalera_2" },
						Label = "Repara la subida a la mina",
						Amount = 1,
						Place = "EscaleraMina",
					},
				},
			},
			{
				Hint = "Lucas espera en la entrada de la mina, subiendo la escalera del norte.",
				Goals = {
					{ Kind = "Own", Label = "Lleva madera", Amount = 10, Items = { "Wood" } },
					{ Kind = "Own", Label = "Lleva piedra", Amount = 8, Items = { "Stone" } },
					{
						Kind = "Talk",
						Label = "Refuerza la mina con Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "MinaEntrada",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "MinaEntrada",
					From = "EscaleraMina",
				},
				Scene = {
					Choice = "Mina",
					Pages = {
						"Sujeta aquí. Más arriba. Ahí. (Toc, toc, toc.) Ahora calla y escucha.",
						"Nada. Ya no cruje. ¿Viste que no me asustan los túneles?",
					},
					Replies = {
						{
							Label = "Claro. Igual que el fantasma",
							Pages = {
								"Era un erizo grande. …¿Qué es eso de detrás de la vagoneta? Míralo tú.",
							},
						},
						{
							Label = "Quedó impecable, maestro",
							Pages = {
								"Maestro. Bah. …Repítelo cuando esté Juan. ¿Y eso de detrás de la vagoneta?",
							},
						},
						{
							Label = "¿Qué hay detrás de la vagoneta?",
							Pages = {
								"¿Dónde? Una caja. Lleva ahí años. Ve tú, que yo sujeto la viga. Que no se cae.",
							},
						},
					},
				},
			},
			{
				Hint = "Hay algo cubierto de polvo detrás de la vagoneta, sobre la vía.",
				Goals = {
					{
						Kind = "Event",
						Event = "CajaAbuelo",
						Label = "Mira detrás de la vagoneta",
						Amount = 1,
						Place = "VagonetaMina",
					},
				},
			},
			{
				Hint = "Enséñale la caja a Lucas, en la entrada de la mina.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Enséñale la caja a Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "MinaEntrada",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "MinaEntrada",
					From = "EscaleraMina",
				},
				Scene = {
					Pages = {
						"Estas iniciales… Es la caja del abuelo de Mia. Mira los mangos: gastados justo donde deben.",
						"Trabajaba la madera y la piedra de verdad. Ya entiendo por qué todo el valle lo quería.",
					},
					Replies = {
						{
							Label = "Deberías usarla tú",
							Pages = {
								"No. Se queda en casa, donde Mia la vea. …Pero el cepillo, si algún día me lo prestan…",
							},
						},
						{
							Label = "Se la llevamos a Mia",
							Pages = {
								"Límpiala primero. No, déjame a mí. Con cuidado. Así. Ahora sí.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 90,
			Gems = 10,
			Keepsakes = { CajaHerramientas = 1 },
			Items = { Wood = 12, Stone = 12 },
			Text = "10 gemas · 90 monedas · 12 madera · 12 piedra · Caja de herramientas del abuelo",
		},
	},
	{
		Id = "Lucas_4",
		Title = "El escéptico y la druida",
		Giver = "Lucas",
		Summary = "Mia y tú desaparecen hacia el bosque hablando de un árbol que brilla. Lucas ya ha tenido bastante.",
		Day = 33,
		Hours = { 6, 14 },
		Requires = { Quests = { "Lucas_3", "Mia_3" } },
		Offer = {
			Pages = {
				"Un árbol que brilla. Eso le oí a Mia. Y vuelves con purpurina en los zapatos.",
				"Son faroles escondidos. Sé reconocer un farol. Llévame y te digo dónde está el cable.",
			},
			Replies = {
				{
					Label = "Trae el martillo, por si acaso",
					Pages = { "Siempre lo llevo. Tú delante. Yo voy buscando el cable." },
				},
				{
					Label = "Vas a tener que sentarte",
					Pages = { "Me siento cuando termino. Venga. A ver ese truco." },
				},
				{
					Label = "Mejor otro día",
					Decline = true,
					Pages = { "Ajá. Hay que esconder el cable, ¿no? Aquí espero." },
				},
			},
		},
		Steps = {
			{
				Hint = "Lleva a Lucas por el sendero del bosque hasta el claro.",
				Follow = "Lucas",
				Goals = {
					{
						Kind = "Visit",
						Event = "ClaroLucas",
						Label = "Guía a Lucas hasta el claro",
						Amount = 1,
						Place = "ClaroMagico",
					},
				},
			},
			{
				Hint = "Lucas se ha quedado de piedra junto al estanque.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Comprueba si Lucas respira",
						Amount = 1,
						NPC = "Lucas",
						Place = "EstanqueClaro",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "EstanqueClaro",
					From = "ClaroMagico",
				},
				Scene = {
					Choice = "Pilas",
					Pages = {
						"(En voz bajísima.) Dime que esos hongos tienen pilas. Por favor.",
						"@Flora No llevan pilas. Pero gracias por preguntar en voz baja. Son tímidos.",
					},
					Replies = {
						{
							Label = "Preséntate bien. Es Flora",
							Pages = {
								"Lucas. Carpintero. Eso… no tiene cable. Lo he mirado. Dos veces.",
								"@Flora Encantada, Lucas Carpintero-Sin-Cable.",
							},
						},
						{
							Label = "Cierra la boca, que entran luciérnagas",
							Pages = { "(La cierra.) …Necesito arreglar algo. Lo que sea. Ahora." },
						},
						{
							Label = "¿Quieres arreglar algo para calmarte?",
							Pages = {
								"Sí. Eso. Hay un tronco que resbala junto al agua. Peligrosísimo. Voy a arreglarlo.",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas quiere hacer un banco junto al agua. Lleva madera.",
				Goals = {
					{ Kind = "Own", Label = "Consigue madera", Amount = 8, Items = { "Wood" } },
					{
						Kind = "Talk",
						Label = "Dale la madera a Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "EstanqueClaro",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "EstanqueClaro",
					From = "ClaroMagico",
				},
				Scene = {
					Take = { Items = { "Wood" }, Amount = 8 },
					Pages = {
						"Madera. Clavos. Nivel. Esto sí lo entiendo.",
						"Listo. Un banco. Recto. Seco. Normal. Lo más normal de este sitio.",
					},
					Replies = {
						{
							Label = "Enséñaselo a Flora",
							Pages = {
								"¿Yo? Ve tú. Yo… vigilo el banco. Que siga siendo normal.",
							},
						},
						{
							Label = "Es el banco más normal que he visto",
							Pages = {
								"Gracias. Lo necesitaba. Dile a Flora que ya puede sentarse. En algo normal.",
							},
						},
					},
				},
			},
			{
				Hint = "Avisa a Flora de que ya tiene banco.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Avisa a Flora",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				With = {
					{ NPC = "Lucas", Kind = "Wait", Place = "EstanqueClaro", From = "ClaroMagico" },
				},
				Scene = {
					Pages = {
						"Nadie le había puesto un banco a este estanque en cuarenta años. Gracias, manos de madera.",
						"(Toca el tablón. De la madera seca brota una florecita de luz.)",
						"@Lucas La madera seca no florece. Eso va contra las reglas de Juan.",
					},
					Replies = {
						{
							Label = "Habrá que contárselo a Juan",
							Pages = {
								"@Lucas No. Ni una palabra. Cerraría la tienda.",
								"El abuelo de Mia puso esa misma cara. Exactamente esa.",
							},
						},
						{
							Label = "Respira, Lucas",
							Pages = {
								"@Lucas Estoy respirando. Creo.",
								"El abuelo de Mia puso esa misma cara. Luego me hizo una estantería.",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas sigue mirando la flor del banco.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "EstanqueClaro",
					},
				},
				Stage = {
					NPC = "Lucas",
					Kind = "Wait",
					Place = "EstanqueClaro",
					From = "ClaroMagico",
				},
				Scene = {
					Pages = {
						"No hay cable. No hay pilas. Hay una señora que hace flores con la mano.",
						"De esto no hablo con nadie. Si alguien pregunta, aquí hay setas. Setas aburridísimas.",
					},
					Replies = {
						{
							Label = "Sabía que podíamos confiar en ti",
							Pages = {
								"Protejo casas. Esto también es una casa. Toma: hice otro banco. Le ha salido lo mismo.",
							},
						},
						{
							Label = "¿Y los faroles escondidos?",
							Pages = {
								"No sé de qué faroles me hablas. Toma. Hice otro banco y… sí. También ha florecido.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 15,
			Keepsakes = { BancoFlorido = 1 },
			Items = { MagicEssence = 4, Wood = 10 },
			Text = "15 gemas · 4 Esencia Mágica · 10 madera · Banquito florido para tu granja",
		},
	},
}

return Lucas

--!strict
-- Misiones de Sara. Guion: docs/NPC_STORIES.md, ficha 19. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local EVENING = { 19, 24 }

local TESTER: QuestMath.Stage = { NPC = "Sara", Kind = "Wait", Place = "PruebaSara" }
local WORRIED: QuestMath.Stage = { NPC = "Lucas", Kind = "Wait", Place = "PruebaLucas" }

local Sara: { QuestMath.Quest } = {
	{
		Id = "Sara_1",
		Title = "La lupa gigante de Luna",
		Giver = "Sara",
		Summary = "Luna quiere mirar polillas sin asustarlas. Sara ya ha roto dos lupas añadiéndoles cosas.",
		Day = 36,
		Hours = { 8, 17 },
		Requires = { Quests = { "Luna_2" } },
		Offer = {
			Pages = {
				"¡Llegas justo a tiempo! ¡O tarde! ¡Da igual! ¡Mira esto!",
				"¡Una lupa con soporte, para Luna! ¡La mejor idea del mes! ¡Ya he roto dos!",
				"¡A la primera le puse campana! ¡A la segunda, ruedas! ¿Me traes piedra y madera?",
			},
			Replies = {
				{
					Label = "¿Y si esta va sin extras?",
					Pages = {
						"¿Sin…? ¿Nada? ¿Ni una palanquita? …Qué idea tan rara. ¡Probemos!",
					},
				},
				{
					Label = "¿Para qué era la campana?",
					Pages = {
						"¡Para avisar a la polilla de que la miran! ¡Por educación! ¡Se fueron todas!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "¡Pues rompo otra mientras! ¡Es broma! ¡Quizá!" },
				},
			},
		},
		Steps = {
			{
				Hint = "Consigue piedra y madera en tu granja y llévalas a la Herrería.",
				Goals = {
					{ Kind = "Own", Label = "Trae piedra", Amount = 6, Items = { "Stone" } },
					{ Kind = "Own", Label = "Trae madera", Amount = 6, Items = { "Wood" } },
					{
						Kind = "Talk",
						Label = "Dale los materiales a Sara",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Take = { Items = { "Stone" }, Amount = 6 },
					Pages = {
						"¡Buena piedra! ¡Pesa como tiene que pesar! ¡Dame cinco minutos! ¡Dame dos!",
						"(¡CLANG! ¡Clang! Chispas. Un «¡ay!». Un «¡ja!».) ¡Listo! ¡Mira por ahí!",
					},
					Replies = {
						{
							Label = "¿Ese «¡ay!» era importante?",
							Take = { Items = { "Wood" }, Amount = 6 },
							Pages = { "¡Era de aprender! ¡Mira, mira por el cristal!" },
						},
						{
							Label = "Voy a mirar",
							Take = { Items = { "Wood" }, Amount = 6 },
							Pages = { "¡Con un ojo! ¡El otro lo cierras! ¡O no! ¡Experimenta!" },
						},
					},
				},
			},
			{
				Hint = "La lupa está al lado de Sara, delante de la Herrería.",
				Goals = {
					{
						Kind = "Event",
						Event = "Lupa1",
						Label = "Mira por la lupa",
						Amount = 1,
						Place = "Herreria",
					},
				},
			},
			{
				Hint = "Sara espera noticias, dando saltitos.",
				Goals = {
					{ Kind = "Talk", Label = "Ajusta la lupa con Sara", Amount = 1, NPC = "Sara" },
				},
				Scene = {
					Pages = {
						"¿Qué se veía? ¿Era bonito? ¿Era yo?",
						"¡Está apuntando para arriba! ¡Hay que bajarla! ¿Cuánto?",
					},
					Replies = {
						{
							Label = "Un pelo. Uno fino",
							Pages = {
								"¡Un pelo! ¡Medida oficial! ¡No se lo digas a Juan! ¡Mira ahora!",
							},
						},
						{
							Label = "Hasta que no salga tu nariz",
							Pages = {
								"¡Mi nariz tiene hollín, pero es buena nariz! ¡Ya! ¡Mira ahora!",
							},
						},
						{
							Label = "Hasta que se vea una hoja",
							Pages = { "¡Buena referencia! ¡Quieta, hoja! ¡Mira ahora!" },
						},
					},
				},
			},
			{
				Hint = "Prueba otra vez la lupa, delante de la Herrería.",
				Goals = {
					{
						Kind = "Event",
						Event = "Lupa2",
						Label = "Mira por la lupa otra vez",
						Amount = 1,
						Place = "Herreria",
					},
				},
			},
			{
				Hint = "Luna está en la mesa de la Cafetería, con Sara al lado (11:00 a 18:00).",
				Hours = { 11, 18 },
				Stage = { NPC = "Luna", Kind = "Wait", Place = "CafeteriaMesa" },
				With = {
					{ NPC = "Sara", Kind = "Wait", Place = "CafeteriaLado", From = "PlazaOeste" },
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Entrega la lupa a Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "CafeteriaMesa",
					},
				},
				Scene = {
					Pages = {
						"¿Es… es para mí? ¿Ya? ¿Y sin ruedas?",
						"(Mira una polilla dormida bajo el toldo. Se le olvida que hay gente delante.)",
						"Tiene escamas. Como tejas. Un tejado pequeñito que vuela.",
					},
					Replies = {
						{
							Label = "La hizo Sara. Tres veces",
							Pages = {
								"(Dibuja algo deprisa en una tarjeta. Se la da a Sara sin mirarla.) Gracias.",
							},
						},
						{
							Label = "¿La polilla se ha dado cuenta?",
							Pages = {
								"Ni se ha movido. Es perfecta. (Le da a Sara una tarjeta, muy colorada.) Gracias.",
							},
						},
					},
				},
			},
			{
				Hint = "Sara lleva un rato mirando una tarjeta, junto a la Cafetería (11:00 a 19:00).",
				Hours = { 11, 19 },
				Stage = {
					NPC = "Sara",
					Kind = "Wait",
					Place = "CafeteriaLado",
					From = "PlazaOeste",
				},
				With = { { NPC = "Luna", Kind = "Wait", Place = "CafeteriaMesa" } },
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Sara",
						Amount = 1,
						NPC = "Sara",
						Place = "CafeteriaLado",
					},
				},
				Scene = {
					Pages = {
						"(Un segundo entero. Quieta. Hay una polillita dibujada, y pone «para la mejor».)",
						"…Yo hago clavos. Los clavos no te dan las gracias.",
						"¡No estoy llorando! ¡Se me han empañado las gafas! ¡Por dentro!",
					},
					Replies = {
						{
							Label = "Valió la pena romper dos",
							Pages = {
								"¡Valía hasta romper cinco! ¡Toma, esta lámpara es para ti! ¡A la fragua!",
							},
						},
						{
							Label = "Llevas un segundo sin moverte",
							Pages = {
								"¿¡Uno!? ¡Récord! ¡Que nadie avise a nadie! ¡Toma, una lámpara! ¡Adiós!",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 10,
			Keepsakes = { LamparaForja = 1 },
			Text = "10 gemas · 80 monedas · Lámpara de forja para tu casa",
		},
	},
	{
		Id = "Sara_2",
		Title = "Prueba de campo en tu granja",
		Giver = "Sara",
		Summary = "La Súper-Herramienta 3000 está lista. Juan le ha prohibido probarla en el pueblo.",
		Day = 60,
		Hours = { 8, 16 },
		Requires = { Quests = { "Sara_1", "Lucas_1" } },
		Offer = {
			Pages = {
				"¡No he dormido! ¡Pero mira! ¡La Súper-Herramienta TRES MIL!",
				"¡Corta, pica, barre y hace un ruidito! ¡El ruidito no sé de dónde sale!",
				"Juan dice que en el pueblo no la pruebo. Hay una lista. Estoy en ella. ¿Tu granja?",
			},
			Replies = {
				{
					Label = "¿Qué pasó con las dos mil anteriores?",
					Pages = {
						"¡Ninguna! ¡El número impone respeto! ¡Nos vemos junto a tu casa!",
					},
				},
				{
					Label = "Trae casco",
					Pages = { "¡Traigo dos! ¡Uno es una olla! ¡Nos vemos junto a tu casa!" },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "¡Le añado algo mientras tanto! ¡Una luz! ¡O dos!" },
				},
			},
		},
		Steps = {
			{
				Hint = "Sara espera al este de tu casa. Lucas ha venido a mirar (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = TESTER,
				With = { WORRIED },
				Goals = {
					{
						Kind = "Talk",
						Label = "Recoge la 3000",
						Amount = 1,
						NPC = "Sara",
						Place = "PruebaSara",
					},
				},
				Scene = {
					Pages = {
						"¡Tienes un tronco, una piedra y chatarra! ¡Dale a todo! ¡En cualquier orden!",
						"@Lucas ¿Esa cosa vibra? ¿Apagada?",
						"¡Está contenta!",
					},
					Replies = {
						{
							Label = "Lucas, da tres pasos atrás",
							Pages = {
								"@Lucas Ya he dado seis. Los tres de más son por experiencia.",
							},
						},
						{
							Label = "¡Allá voy!",
							Pages = {
								"¡Esa es la actitud! ¡Si ves humo azul, bien! ¡Si es verde, corre!",
							},
						},
					},
				},
			},
			{
				Hint = "Prueba la 3000 en el tronco, la piedra y la chatarra (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = TESTER,
				With = { WORRIED },
				Goals = {
					{
						Kind = "Event",
						Event = "Tronco",
						Label = "Prueba con el tronco",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Piedra",
						Label = "Prueba con la piedra",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Chatarra",
						Label = "Prueba con la chatarra",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Cuéntale a Sara cómo ha ido (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = TESTER,
				With = { WORRIED },
				Goals = {
					{
						Kind = "Talk",
						Label = "Da tu informe a Sara",
						Amount = 1,
						NPC = "Sara",
						Place = "PruebaSara",
					},
				},
				Scene = {
					Choice = "Informe",
					Pages = {
						"¡Informe! ¡Rápido! ¡Con detalles! ¡No, primero lo bueno! ¡No, lo malo!",
					},
					Replies = {
						{
							Label = "¡Es rapidísima!",
							Pages = {
								"¡LO SABÍA! ¡Demasiado, quizá! ¡Un golpe más, el fuerte! ¡Al tronco!",
							},
						},
						{
							Label = "Vibra demasiado",
							Pages = {
								"¡Es el eje! ¡O el muelle! ¡O la alegría! ¡Un golpe más, al tronco!",
							},
						},
						{
							Label = "Casi me quita el sombrero",
							Pages = {
								"@Lucas Lo ha quitado. Está en el tejado.",
								"¡Potencia! ¡Un golpe más! ¡El último! ¡Al tronco!",
							},
						},
					},
				},
			},
			{
				Hint = "Un último golpe al tronco (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = TESTER,
				With = { WORRIED },
				Goals = {
					{ Kind = "Event", Event = "Plink", Label = "Da el último golpe", Amount = 1 },
				},
			},
			{
				Hint = "Sara grita de alegría. Lucas busca el tornillo (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = TESTER,
				With = { WORRIED },
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Sara",
						Amount = 1,
						NPC = "Sara",
						Place = "PruebaSara",
					},
				},
				Scene = {
					Pages = {
						"¡SÍ! ¡Se rompió justo donde necesitaba ver! ¡Ahora sí queda perfecta!",
						"@Lucas Es la primera vez que veo a alguien celebrar un tornillo volador.",
						"¡Si no se rompe, no aprendo nada! ¡Romper es preguntar muy fuerte!",
					},
					Replies = {
						{
							Label = "¿Y ya tienes la respuesta?",
							Pages = {
								"¡Media! ¡La otra media es la 3001! ¡Quédate el yunque pequeño, te lo has ganado!",
							},
						},
						{
							Label = "Avisa antes de la 3001",
							Pages = {
								"¡Avisaré con el ruidito! ¡Toma, el yunque pequeño! ¡Gracias, gracias!",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { MiniYunque = 1 },
			Items = { Wood = 20, Stone = 20 },
			Text = "10 gemas · 60 monedas · 20 madera · 20 piedra · Yunque pequeño para tu granja",
		},
	},
	{
		Id = "Sara_3",
		Title = "Misión: sentar a Sara",
		Giver = "Amelia",
		Summary = "Sara lleva dos días sin parar. Amelia y Juan tienen un plan: dejarla sin nada que hacer.",
		Day = 76,
		Hours = { 8, 16 },
		Requires = { Quests = { "Sara_2", "Amelia_2", "Juan_1" } },
		Offer = {
			Pages = {
				"Sara lleva dos días sin sentarse. Juan los ha contado. Con minutos.",
				"Le dije que descansara. Me dijo «luego». Eso fue ayer. El «luego» no ha llegado.",
				"Si alguien le hiciera los recados… se quedaría sin excusas. ¿Vas tú?",
			},
			Replies = {
				{
					Label = "Operación silla",
					Pages = {
						"Silla… Qué palabra tan bonita. Pídele las entregas. Yo mando café a la cena.",
					},
				},
				{
					Label = "¿Y si la atamos?",
					Pages = {
						"Juan lo propuso. Tiene la cuerda medida. Mejor, los recados. Yo pongo el café.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Vale. Le llevaré una silla, por si se tropieza con ella." },
				},
			},
		},
		Steps = {
			{
				Hint = "Sara está en la Herrería, haciendo cuatro cosas a la vez.",
				Goals = {
					{ Kind = "Talk", Label = "Pide los recados a Sara", Amount = 1, NPC = "Sara" },
				},
				Scene = {
					Pages = {
						"¿Me haces las entregas? ¿Tú? ¿Todas? ¡Toma! ¡Toma! ¡Y toma!",
						"¡Clavos para Juan! ¡Un eje para Curly! ¡Así yo adelanto el doble!",
					},
					Replies = {
						{
							Label = "Claro. El doble",
							Pages = {
								"¡Qué bien! …¿Por qué has sonreído así? ¡No importa! ¡Corre!",
							},
						},
						{
							Label = "¿Cuándo comiste?",
							Pages = {
								"¡Ayer! ¡O el pan de ayer! ¡Hoy! ¡Ese pan sigue ahí! ¡Corre, corre!",
							},
						},
					},
				},
			},
			{
				Hint = "Juan está en la Ferretería, al oeste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Entrega los clavos a Juan",
						Amount = 1,
						NPC = "Juan",
					},
				},
				Scene = {
					Pages = {
						"Cuarenta clavos. (Los pone en fila.) Idénticos. Cuarenta de cuarenta.",
						"Cuando está cansada, le salen aún mejor. Eso es lo que me preocupa.",
					},
					Replies = {
						{
							Label = "Esta noche se sienta",
							Pages = {
								"He nivelado un banco. Está en su puerta. Cincuenta centímetros. Cómodo.",
							},
						},
						{
							Label = "La quieres mucho, ¿eh?",
							Pages = {
								"Es una proveedora fiable. …Le he hecho un banco. Está nivelado. Eso es todo.",
							},
						},
					},
				},
			},
			{
				Hint = "Curly anda por el Mercado y la plaza (7:00 a 20:00).",
				Hours = { 7, 20 },
				Goals = {
					{ Kind = "Talk", Label = "Entrega el eje a Curly", Amount = 1, NPC = "Curly" },
				},
				Scene = {
					Pages = {
						"¡El eje nuevo! ¡Ramona, mira! ¡Es de tu color!",
						"¿Sara no viene? ¡Siempre viene! ¡Le mira la rueda y le dice «hola, guapa»!",
					},
					Replies = {
						{
							Label = "Hoy le toca descansar",
							Pages = {
								"¿Sara? ¿DESCANSAR? ¿Eso se puede? ¡Dile que Ramona también para los domingos!",
							},
						},
						{
							Label = "Le daré recuerdos de Ramona",
							Pages = {
								"¡Chirría dos veces! ¡Eso es «gracias»! ¡Tres es «cuesta abajo»!",
							},
						},
					},
				},
			},
			{
				Hint = "Falta la cena. Mei Wei cocina en el Restaurante.",
				Goals = {
					{ Kind = "Talk", Label = "Pide cena a Mei Wei", Amount = 1, NPC = "MeiWei" },
				},
				Scene = {
					Pages = {
						"¿Para Sara? Come de pie. Eso no es comer. Es echar carbón.",
						"Caldo espeso. No se puede beber andando. Es deliberado.",
						"Amelia ya dejó el café. Con una nota: «Despacio». Subrayado.",
					},
					Replies = {
						{
							Label = "Caldo estratégico. Brillante",
							Pages = {
								"La cocina es paciencia y táctica. Llévalo cuando anochezca.",
							},
						},
						{
							Label = "¿Y el pan de tu hermano?",
							Pages = {
								"Dentro. Lo metí yo. Él cree que lo metió él. Llévalo al anochecer.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva la cena a la Herrería al anochecer (19:00 a 24:00).",
				Hours = EVENING,
				Chain = true,
				Goals = {
					{ Kind = "Talk", Label = "Lleva la cena a Sara", Amount = 1, NPC = "Sara" },
				},
				Scene = {
					Pages = {
						"¡He terminado! ¡Todo! ¡No queda nada! …No queda nada.",
						"(Mira a un lado. Mira al otro.) ¿Y ahora qué hago con las manos?",
					},
					Replies = {
						{
							Label = "Sujeta esta taza",
							Pages = {
								"¿Así? ¿Quieta? Está caliente. Es… agradable. ¿Cuánto rato se hace esto?",
							},
						},
						{
							Label = "Siéntate. Es un banco nivelado",
							Pages = {
								"¿Juan ha…? ¡Está perfecto! ¡No cojea! (Se sienta para comprobarlo. Se queda.)",
							},
						},
					},
				},
			},
			{
				Hint = "Quedan unas chispas en la fragua (19:00 a 24:00).",
				Hours = EVENING,
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira las chispas con Sara",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Pages = {
						"Mira. Esas son las últimas. Es mi parte favorita. Casi nunca la veo.",
						"No paro porque… voy por el pueblo y veo mis bisagras. Mis clavos. En las casas de todos.",
						"Y pienso: ¿y si hago una más? Y luego otra. Y se me olvida que hay un «luego».",
					},
					Replies = {
						{
							Label = "Tus clavos aguantan. Tú también debes",
							Pages = {
								"…Eso ha sonado a Juan. Pero en bonito. (Apoya la cabeza en la pared. Ronca.)",
							},
						},
						{
							Label = "Este es el «luego»",
							Pages = {
								"Ah. Era esto. …No está mal. ¿Me sujetas la taza mañana también?",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { BraseroForja = 1 },
			Text = "15 gemas · 80 monedas · Brasero de forja para tu granja",
		},
	},
}

return Sara

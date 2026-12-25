--!strict
-- Misiones de Juan. Guion: docs/NPC_STORIES.md, ficha 18. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local AFTERNOON = { 13, 20 }

local FENCE_JUAN: QuestMath.Stage = { NPC = "Juan", Kind = "Wait", Place = "CercaJuan" }
local FENCE_LARRY: QuestMath.Stage =
	{ NPC = "Larry", Kind = "Wait", Place = "CercaLarry", From = "PlazaOeste" }
local FENCE_LUCAS: QuestMath.Stage =
	{ NPC = "Lucas", Kind = "Wait", Place = "CercaLucas", From = "PlazaOeste" }

local Juan: { QuestMath.Quest } = {
	{
		Id = "Juan_1",
		Title = "Los dos tornillos perdidos",
		Giver = "Juan",
		Summary = "A Juan le faltan dos tornillos y la nota del pan. Todo el mismo día. Tiene una ceja fruncida.",
		Day = 28,
		Requires = { Quests = { "Lucas_1" } },
		Offer = {
			Pages = {
				"Faltan dos tornillos. No cierro hasta que cuadre.",
				"Y he perdido la nota del pan. Todo el mismo día.",
			},
			Replies = {
				{
					Label = "Se te nota en la ceja",
					Pages = {
						"Es mi ceja normal. …Lucas estuvo aquí ayer. Pregúntale por mi nota.",
					},
				},
				{
					Label = "Solo son dos tornillos",
					Pages = { "(Silencio largo.) Lucas estuvo aquí ayer. Empieza por él." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Bien. Los contaré otra vez." },
				},
			},
		},
		Steps = {
			{
				Hint = "Lucas trabaja en tu granja y por la tarde baja al pueblo (6:00 a 22:00).",
				Hours = { 6, 22 },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Lucas por la nota",
						Amount = 1,
						NPC = "Lucas",
					},
				},
				Scene = {
					Pages = {
						"¿Mi lista de clavos? Aquí está. «Dos barras. Una de centeno. Bien cocida.»",
						"…Llevo dos días buscando clavos de centeno.",
					},
					Replies = {
						{
							Label = "Esa es la nota del pan de Juan",
							Pages = {
								"Entonces él tiene mis clavos. Y yo su desayuno. Llévala tú, que a mí me da la risa.",
							},
						},
						{
							Label = "¿Encontraste alguno?",
							Pages = {
								"Uno. Estaba blando. …Era un panecillo. Toma la nota, anda.",
							},
						},
					},
				},
			},
			{
				Hint = "La Panadería está al oeste de la plaza, pasado el Restaurante.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva la nota a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¡La nota de Juan! ¡La misma desde hace nueve años! ¡Con su medida del corte!",
						"Dile que hoy la de centeno mide treinta. ¡Exactos! ¡Bueno, treinta y uno!",
					},
					Replies = {
						{
							Label = "Mejor le digo treinta",
							Pages = {
								"¡Lo va a medir! ¡Siempre lo mide! ¡Corre antes de que se enfríe!",
							},
						},
						{
							Label = "¿Alguna vez ha sonreído?",
							Pages = {
								"¡Una! ¡Con una hogaza perfecta! ¡Era domingo! ¡Todavía lo cuento!",
							},
						},
					},
				},
			},
			{
				Hint = "Los tornillos los hace Sara, en la Herrería, junto al Vivero.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Sara por los tornillos",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Pages = {
						"¿Dos tornillos? ¿Ya se dio cuenta? ¡Un día y medio! ¡Es su récord!",
						"Se los escondí yo. ¡Quería ver cuánto tardaba! ¡Es ciencia!",
					},
					Replies = {
						{
							Label = "Tiene la ceja fruncida",
							Pages = {
								"¿LA CEJA? Uf. Toma, toma, devuélveselos. ¡Y cuéntame qué cara pone!",
							},
						},
						{
							Label = "La próxima, esconde solo uno",
							Pages = {
								"¡Una variable cada vez! ¡Tienes mente de herrería! ¡Toma, llévaselos!",
							},
						},
					},
				},
			},
			{
				Hint = "Vuelve a la Ferretería con los tornillos y el pan caliente.",
				Goals = {
					{ Kind = "Talk", Label = "Devuélvele todo a Juan", Amount = 1, NPC = "Juan" },
				},
				Scene = {
					Pages = {
						"(Mira los dos tornillos. Mide el pan caliente. Se le escapa media sonrisa.)",
						"Hoy no es domingo. No viste nada.",
					},
					Replies = {
						{
							Label = "No vi absolutamente nada, jefe",
							Pages = {
								"Bien. (Corta el pan en dos partes iguales. Una es para ti.)",
							},
						},
						{
							Label = "Le voy a contar a Sara que sonreíste",
							Pages = { "No te creerá. …Toma. Llévate esto y no se lo cuentes." },
						},
						{
							Label = "Buen provecho con el pan",
							Pages = {
								"Treinta y uno. (Lo mira con cariño.) Mañana apunto una pieza más. Para ti.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { EstanteHerramientas = 1 },
			Items = { Wood = 10, Stone = 10 },
			Text = "10 gemas · 10 madera · 10 piedra · Estante de herramientas para tu casa",
		},
	},
	{
		Id = "Juan_2",
		Title = "Los tablones derechos",
		Giver = "Juan",
		Summary = "Juan guarda una reserva de tablones derechos. Antes de enseñarla, quiere ver cómo cortas y cómo construyes.",
		Day = 49,
		Requires = { Quests = { "Juan_1", "Mia_2" } },
		Offer = {
			Pages = {
				"Tengo tablones derechos. Detrás. No los ve cualquiera.",
				"Tráeme madera cortada por ti. Luego iré a ver qué construyes.",
			},
			Replies = {
				{
					Label = "¿Derechos de verdad?",
					Pages = {
						"Mm. Pasas el dedo y se te olvida que hay madera. Ocho piezas. Tuyas.",
					},
				},
				{
					Label = "¿Vas a venir a mi granja?",
					Pages = { "Con el nivel. Primero, ocho piezas de madera. Tuyas." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "No se van a torcer por esperar." },
				},
			},
		},
		Steps = {
			{
				Hint = "La madera sale de los árboles, los troncos y los pinos que plantes.",
				Goals = {
					{ Kind = "Own", Label = "Reúne madera", Amount = 8, Items = { "Wood" } },
					{ Kind = "Talk", Label = "Haz la prueba de Juan", Amount = 1, NPC = "Juan" },
				},
				Scene = {
					Take = { Items = { "Wood" }, Amount = 8 },
					Pages = {
						"Buena veta. Corte limpio. Ahora, la prueba.",
						"Un hueco de veinte centímetros. ¿Cómo cortas el tablón?",
					},
					Replies = {
						{
							Label = "Veinte justos",
							Pages = {
								"Entra con martillo. Y con palabrotas. Vale. Mañana voy a tu granja.",
							},
						},
						{
							Label = "Mido dos veces y corto una",
							Pages = { "…Eso lo digo yo. Bien. Mañana voy a tu granja." },
						},
						{
							Label = "Veinte y un pelo, y luego lijo",
							Pages = {
								"¿Un pelo de quién? …Es correcto. Mañana voy a tu granja.",
							},
						},
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "Juan irá mañana a ver el puente de la isla, el que arreglaste con Mia. Con su nivel.",
				Hint = "Juan está junto al puente de la isla, al este de tu granja (8:00 a 19:00).",
				Hours = DAYTIME,
				Chain = true,
				Stage = { NPC = "Juan", Kind = "Wait", Place = "IslaPaso" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Acompaña a Juan en su inspección",
						Amount = 1,
						NPC = "Juan",
						Place = "IslaPaso",
					},
				},
				Scene = {
					Pages = {
						"(Golpea una tabla con el nudillo. Escucha. Golpea otra.)",
						"¿Quién sujetó esta?",
					},
					Replies = {
						{
							Label = "Yo, con Mia mirando",
							Pages = { "Se nota. Los clavos van contentos." },
						},
						{
							Label = "¿Está mal?",
							Pages = { "(No contesta. Saca el nivel. Mira la burbuja mucho rato.)" },
						},
					},
				},
			},
			{
				Hint = "Juan sigue junto al puente de la isla, con el nivel (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = { NPC = "Juan", Kind = "Wait", Place = "IslaPaso" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha el veredicto de Juan",
						Amount = 1,
						NPC = "Juan",
						Place = "IslaPaso",
					},
				},
				Scene = {
					Pages = {
						"Está recto. Bien. Te guardo los tablones derechos. No se lo digas a nadie.",
						"El abuelo de Mia construía así. Medía, callaba y volvía a medir.",
					},
					Replies = {
						{
							Label = "¿Lo conociste?",
							Pages = {
								"Me vendió mi primer nivel. Este. …Da gusto ver buenas manos aquí otra vez.",
							},
						},
						{
							Label = "¿Eso ha sido un cumplido?",
							Pages = {
								"Ha sido una medida. …Da gusto ver buenas manos aquí otra vez.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { PilaMadera = 1 },
			Items = { Wood = 24, Stone = 6 },
			Text = "10 gemas · 60 monedas · 24 madera · 6 piedra · Pila de tablones derechos para tu granja",
		},
	},
	{
		Id = "Juan_3",
		Title = "El club de las listas",
		Giver = "Juan",
		Summary = "La cerca de la plaza hace ñic. Juan y Larry tienen un plan de cuarenta y un puntos. No pasan del doce.",
		Day = 70,
		Hours = { 13, 18 },
		Requires = { Quests = { "Juan_2", "Trio_1" } },
		Offer = {
			Pages = {
				"¿Oyes eso? Ñic. Ñic. La cerca, junto a la plaza.",
				"Larry y yo hicimos una lista. Cuarenta y un puntos. No estamos de acuerdo en el doce.",
				"Hace falta alguien que decida.",
			},
			Replies = {
				{
					Label = "¿Qué dice el punto doce?",
					Pages = { "Eso es lo que discutimos. Ven a la cerca." },
				},
				{
					Label = "¿Y los otros cuarenta?",
					Pages = { "Dependen del doce. Ven a la cerca." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Ñic. (Ha sido la cerca. O Juan.)" },
				},
			},
		},
		Steps = {
			{
				Hint = "La cerca está entre la Ferretería y la plaza (13:00 a 20:00).",
				Hours = AFTERNOON,
				Stage = FENCE_LARRY,
				With = { FENCE_JUAN },
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha a Larry junto a la cerca",
						Amount = 1,
						NPC = "Larry",
						Place = "CercaLarry",
					},
				},
				Scene = {
					Pages = {
						"Punto doce: altura del poste. Un metro y diez. Lo medí cuatro veces.",
						"@Juan Un metro y doce. Lo medí dos. Bien.",
						"Llevamos tres horas. Han sido muy bonitas.",
					},
					Replies = {
						{
							Label = "¿Y si miden los dos a la vez?",
							Pages = {
								"Eso es el punto veintinueve. Sin prisa. ¿Traes la abrazadera de Sara? Punto trece.",
							},
						},
						{
							Label = "Son dos centímetros",
							Pages = {
								"@Juan Exacto. DOS. …Trae la abrazadera de Sara. Punto trece.",
							},
						},
					},
				},
			},
			{
				Hint = "Sara está en la Herrería, junto al Vivero. Lleva también madera para el poste.",
				Goals = {
					{ Kind = "Own", Label = "Consigue madera", Amount = 6, Items = { "Wood" } },
					{
						Kind = "Talk",
						Label = "Pide la abrazadera a Sara",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Pages = {
						"¡Una abrazadera! ¡La hice ayer! ¡Por si acaso! ¡Siempre hay un por si acaso!",
						"¿Siguen con el punto doce? ¡Yo ya habría fundido la cerca y hecho otra!",
					},
					Replies = {
						{
							Label = "No les des ideas",
							Pages = {
								"¡Demasiado tarde! ¡Se la mandé por escrito! ¡Es el punto cuarenta y dos!",
							},
						},
						{
							Label = "¿Uno diez o uno doce?",
							Pages = { "¡Uno once! ¡Ja! ¡Diles eso y corre!" },
						},
					},
				},
			},
			{
				Hint = "Lucas oyó la discusión y ha venido a la cerca (13:00 a 20:00).",
				Hours = AFTERNOON,
				Stage = FENCE_LUCAS,
				With = { FENCE_JUAN, FENCE_LARRY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Decide quién tiene razón",
						Amount = 1,
						NPC = "Lucas",
						Place = "CercaLucas",
					},
				},
				Scene = {
					Take = { Items = { "Wood" }, Amount = 6 },
					Pages = {
						"Se los oye desde la granja. Es una cerca. Se pone y se mira si se mueve.",
						"@Larry ¿Sin lista? ¿A lo loco?",
						"Decide tú. Yo sujeto.",
					},
					Replies = {
						{
							Label = "Juan tiene razón: uno doce",
							Pages = {
								"@Juan Mm. (Parece dos centímetros más alto.) Clava tú. Lucas sujeta.",
							},
						},
						{
							Label = "Los números de Larry: uno diez",
							Pages = {
								"@Larry Apuntado. Con dos rayas. (Se sienta un momento.) Clava tú. Lucas sujeta.",
							},
						},
						{
							Label = "Lo de Lucas: poner y mirar",
							Pages = {
								"Gracias. Llevo años diciéndolo. Clava tú, que yo sujeto.",
							},
						},
					},
				},
			},
			{
				Hint = "La cerca está lista para el último clavo (13:00 a 20:00).",
				Hours = AFTERNOON,
				Stage = FENCE_LUCAS,
				With = { FENCE_JUAN, FENCE_LARRY },
				Goals = {
					{
						Kind = "Event",
						Event = "Clavo",
						Label = "Clava el último clavo",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Los tres miran la cerca sin decir nada (13:00 a 20:00).",
				Hours = AFTERNOON,
				Stage = FENCE_JUAN,
				With = { FENCE_LARRY, FENCE_LUCAS },
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira la cerca con ellos",
						Amount = 1,
						NPC = "Juan",
						Place = "CercaJuan",
					},
				},
				Scene = {
					Pages = {
						"(Los tres miran la cerca. Pasan cinco segundos enteros.)",
						"@Larry Está nivelado.",
						"Está nivelado.",
					},
					Replies = {
						{
							Label = "Está nivelado",
							Pages = {
								"@Lucas Ya hablas como ellos. Esto se pega. …Está nivelado.",
							},
						},
						{
							Label = "¿Y los otros puntos de la lista?",
							Pages = {
								"Mañana. A las cuatro. Larry trae la libreta. Tú, si quieres, opinión.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { FarolRustico = 1 },
			Items = { Wood = 12, Stone = 12 },
			Text = "15 gemas · 80 monedas · 12 madera · 12 piedra · Farol rústico para tu granja",
		},
	},
}

return Juan

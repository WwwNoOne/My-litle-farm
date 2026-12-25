--!strict
-- Misiones de Alfred. Guion: docs/NPC_STORIES.md, ficha 06. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DUSK = { 15, 20 }
local AFTERNOON = { 13, 19 }

local Alfred: { QuestMath.Quest } = {
	{
		Id = "Alfred_1",
		Title = "La flor más valiente",
		Giver = "Alfred",
		Summary = "A Alfred le queda una semilla de su esposa. En el vivero no quiere brotar. Quizá en tu granja sí.",
		Day = 9,
		Hours = { 6, 12 },
		Requires = { Cleared = 1 },
		Offer = {
			Pages = {
				"Buenos días. Busco a alguien que me lleve la contraria. Es por una silla.",
				"Parece poca cosa. No lo es.",
			},
			Replies = {
				{
					Label = "Eso se me da bien. Digo, no",
					Pages = { "Ja. Ya has empezado. Ven, acércate a los botones." },
				},
				{
					Label = "¿Qué le pasa a la silla?",
					Pages = {
						"Que no sabe dónde ponerse. A mi edad pasa. Ven, acércate a los botones.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Sin prisa. La silla y yo nos sentamos a esperar." },
				},
			},
		},
		Steps = {
			{
				Hint = "Alfred está en el Vivero, al oeste de la plaza.",
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Decide el sitio de la silla",
						Amount = 1,
						NPC = "Alfred",
					},
				},
				Scene = {
					Choice = "Silla",
					Pages = {
						"Dos botones. Uno se abre hoy. La silla va delante del que gane.",
						"Mi esposa y yo apostábamos cada mañana. ¿Cuál dices tú?",
					},
					Replies = {
						{
							Label = "El de la izquierda",
							Pages = {
								"Vaya. Yo digo el otro. Hacía tiempo que nadie me discutía por la silla.",
							},
						},
						{
							Label = "El de la derecha",
							Pages = {
								"Mm. Yo digo el otro. Hacía tiempo que nadie me discutía por la silla.",
							},
						},
						{
							Label = "En medio, y ganamos los dos",
							Pages = {
								"Eso decía ella cuando iba perdiendo. …Casi nunca iba perdiendo.",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred quiere confiarte algo muy pequeño.",
				Goals = {
					{ Kind = "Talk", Label = "Escucha a Alfred", Amount = 1, NPC = "Alfred" },
				},
				Scene = {
					Pages = {
						"Me queda una semilla suya. La llamaba «la flor más valiente».",
						"¿La plantarías tú, junto a tu puerta?",
					},
					Replies = {
						{
							Label = "La cuidaré mucho",
							Pages = { "Lo sé. Por eso te la doy. Poca agua, buena compañía." },
						},
						{
							Label = "¿Y si no brota?",
							Pages = {
								"Aquí no ha querido. Quizá perdí la mano. Si no brota, habrá tenido una puerta. No es poco.",
							},
						},
					},
				},
			},
			{
				Hint = "Hay un hueco de tierra buena junto a la puerta de tu casa.",
				Goals = {
					{
						Kind = "Event",
						Event = "Plantar",
						Label = "Planta la semilla en tu puerta",
						Amount = 1,
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "La semilla duerme junto a tu puerta. Mañana, quizá.",
				Hint = "¡Ha salido algo junto a tu puerta!",
				Goals = {
					{ Kind = "Event", Event = "Regar", Label = "Riega el brote", Amount = 1 },
				},
			},
			{
				WaitDays = 1,
				RestHint = "El brote se estira. Está torcido, pero mira al sol.",
				Hint = "La flor se ha abierto junto a tu puerta.",
				Goals = {
					{
						Kind = "Event",
						Event = "Florecer",
						Label = "Pon la flor en una maceta",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Lleva la maceta al Vivero, al oeste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Enseña la flor a Alfred",
						Amount = 1,
						NPC = "Alfred",
					},
				},
				Scene = {
					Pages = {
						"¿De verdad brotó en tu parcela? Déjame verla de cerca…",
						"Blanca. Con un pétalo torcido. …Es ella.",
					},
					Replies = {
						{
							Label = "Tu esposa tenía razón: es valiente",
							Pages = {
								"Siempre la tenía. Y no se callaba. Cómo lo echo de menos.",
							},
						},
						{
							Label = "¿Ahora sí ponemos dos sillas?",
							Pages = {
								"(Coloca dos sillas, una junto a la otra.) Dos. Claro que sí. Siéntate un rato.",
							},
						},
						{
							Label = "Fue gracias a tus consejos",
							Pages = {
								"Yo solo te di una semilla. Lo de quedarse a mirarla ha sido cosa tuya.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 40,
			Gems = 10,
			Keepsakes = { SillaJardin = 1 },
			Seeds = { Strawberry = 3, BlueberryBush = 2 },
			Text = "10 gemas · 40 monedas · Silla de jardín para tu granja · 5 semillas",
		},
	},
	{
		Id = "Alfred_2",
		Title = "El jardín del mirador",
		Giver = "Alfred",
		Summary = "Hace muchos años, Alfred y su esposa plantaron flores en la Montaña Mirador. Él ya no puede subir a solas.",
		Day = 48,
		Hours = { 6, 18 },
		Requires = { Quests = { "Alfred_1" } },
		Offer = {
			Pages = {
				"A las cuatro subíamos al mirador, ella y yo. Plantamos allí unas flores.",
				"No sé si queda alguna. Mis rodillas no quieren ir solas a mirar.",
			},
			Replies = {
				{
					Label = "Vamos juntos, a tu paso",
					Pages = {
						"Mi paso es lento, te aviso. Haría falta algo de merienda. Pregunta a Chen Bao y a Amelia.",
					},
				},
				{
					Label = "¿Y qué dicen tus rodillas?",
					Pages = {
						"Que hable contigo. Y que haya merienda. Pregunta a Chen Bao y a Amelia.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Llevan años esperando. Saben hacerlo." },
				},
			},
		},
		Steps = {
			{
				Hint = "La Panadería está al oeste de la plaza, pasado el Restaurante.",
				Goals = {
					{ Kind = "Talk", Label = "Pide pan a Chen Bao", Amount = 1, NPC = "ChenBao" },
				},
				Scene = {
					Pages = {
						"¿Alfred sube al mirador? ¿Alfred? ¡¿AL MIRADOR?!",
						"¡Entonces pan blando! ¡Que las fuerzas las gaste en la cuesta!",
					},
					Replies = {
						{
							Label = "¿Cuánto te debo?",
							Pages = {
								"¡Nada! Él me regaló la albahaca del primer año. ¡Fuera, que se enfría!",
							},
						},
						{
							Label = "¿Cómo de blando?",
							Pages = { "¡Se mastica con mirarlo! ¡No lo mires mucho!" },
						},
					},
				},
			},
			{
				Hint = "La Cafetería de Amelia está al norte de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Pide té a Amelia", Amount = 1, NPC = "Amelia" },
				},
				Scene = {
					Pages = {
						"Para subir despacio, manzanilla. Para bajar despacio, también.",
						"He puesto tres tazas. No sé por qué. Me pareció bien.",
					},
					Replies = {
						{
							Label = "La tercera es para ella",
							Pages = { "…Sí. Entonces esa lleva miel." },
						},
						{
							Label = "Gracias, Amelia",
							Pages = {
								"Cuando lleguen arriba, no hablen enseguida. El mirador saluda primero.",
							},
						},
					},
				},
			},
			{
				Hint = "La cuesta empieza al norte del pueblo, junto al lago. Alfred espera de 15:00 a 20:00.",
				Hours = DUSK,
				Stage = { NPC = "Alfred", Kind = "Wait", Place = "MiradorPie" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con Alfred en la cuesta",
						Amount = 1,
						NPC = "Alfred",
						Place = "MiradorPie",
					},
				},
				Scene = {
					Pages = {
						"He traído el sombrero bueno y dos excusas, por si me canso.",
						"Antes esto no era rampa. Eran piedras. Y ella iba delante.",
					},
					Replies = {
						{
							Label = "Hoy vas delante tú",
							Pages = { "Entonces nadie verá la cara que pongo. Buen plan." },
						},
						{
							Label = "Guarda las excusas para la bajada",
							Pages = { "Ja. Las doblo y las guardo. Vamos." },
						},
					},
				},
			},
			{
				Hint = "Sube con Alfred a la Montaña Mirador. Si se hace de noche, seguirán otra tarde.",
				Hours = DUSK,
				Stage = {
					NPC = "Alfred",
					Kind = "Lead",
					Place = "MiradorPueblo",
					From = "MiradorPie",
					Event = "Cuesta",
					Say = "Despacio. La montaña no cierra.",
					WaitSay = "Esperarte me viene de maravilla. No se lo digas a nadie.",
				},
				Goals = {
					{
						Kind = "Event",
						Event = "Cuesta",
						Label = "Sube con Alfred al mirador",
						Amount = 1,
						NPC = "Alfred",
					},
				},
			},
			{
				Hint = "Alfred no se atreve a mirar. Busca junto al borde del mirador, de 15:00 a 20:00.",
				Hours = DUSK,
				Stage = {
					NPC = "Alfred",
					Kind = "Wait",
					Place = "MiradorPueblo",
					From = "MiradorSubida",
				},
				Goals = {
					{ Kind = "Event", Event = "Flores", Label = "Busca las flores", Amount = 1 },
				},
			},
			{
				Hint = "Alfred espera en el mirador, de 15:00 a 20:00.",
				Hours = DUSK,
				Stage = {
					NPC = "Alfred",
					Kind = "Wait",
					Place = "MiradorPueblo",
					From = "MiradorSubida",
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuéntaselo a Alfred",
						Amount = 1,
						NPC = "Alfred",
						Place = "MiradorPueblo",
					},
				},
				Scene = {
					Pages = {
						"Siguen aquí. Sin nadie. Y son más que antes.",
						"La conocí en esta cuesta. Me dijo que le estaba pisando las flores. Tenía razón.",
						"¿Cómo han aguantado tantos años?",
					},
					Replies = {
						{
							Label = "Porque eran las valientes",
							Pages = {
								"…Ellas y ella. Yo solo llevaba la regadera. Gracias por traerme una vez más.",
							},
						},
						{
							Label = "¿Qué tal las rodillas?",
							Pages = {
								"Me han presentado una queja por escrito. La leeré abajo.",
								"Gracias por traerme una vez más.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = {},
			Seeds = { Strawberry = 4, Tomato = 4, BlueberryBush = 2 },
			Text = "10 gemas · 60 monedas · 10 semillas surtidas · Un banco entre flores en el mirador",
		},
	},
	{
		Id = "Alfred_3",
		Title = "El club del silencio",
		Giver = "Alfred",
		Summary = "El Vivero tiene un letrero de «Vuelvo en 5 minutos». Lleva puesto bastante más.",
		Day = 67,
		Hours = { 13, 17 },
		Requires = { Quests = { "Alfred_2" } },
		Steps = {
			{
				Hint = "El Vivero está vacío a media tarde. Hay un letrero junto al puesto (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = { NPC = "Alfred", Kind = "Wait", Place = "AnimalesSuelo" },
				Goals = {
					{
						Kind = "Event",
						Event = "Letrero",
						Label = "Lee el letrero del Vivero",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Las semillas cruzan la plaza y el puente, hasta la Tienda de Animales (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = { NPC = "Victor", Kind = "Wait", Place = "AnimalesLado" },
				With = { { NPC = "Alfred", Kind = "Wait", Place = "AnimalesSuelo" } },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Víctor por Alfred",
						Amount = 1,
						NPC = "Victor",
						Place = "AnimalesLado",
					},
				},
				Scene = {
					Pages = {
						"Chist. Siete. …No. Esa ya estaba.",
						"@Alfred Se mueven. Llevamos una hora. Contamos gallinas.",
						"Son tres. Creo.",
					},
					Replies = {
						{
							Label = "Ponerse a contar con ellos",
							Pages = { "Bien. Tú, las de la izquierda. Sin parpadear." },
						},
						{
							Label = "¿Y el Vivero?",
							Pages = {
								"@Alfred ¿Qué vivero? …Ay. Cinco minutos más. Vamos muy bien.",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred está muy quieto. Demasiado. Algo picotea su bolsillo (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = { NPC = "Alfred", Kind = "Wait", Place = "AnimalesSuelo" },
				With = { { NPC = "Victor", Kind = "Wait", Place = "AnimalesLado" } },
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Alfred sin asustarla",
						Amount = 1,
						NPC = "Alfred",
						Place = "AnimalesSuelo",
					},
				},
				Scene = {
					Pages = {
						"No te muevas. Hay una gallina en mi bolsillo, ¿verdad?",
						"@Victor Busca semillas. Tiene buen gusto.",
					},
					Replies = {
						{
							Label = "Ofrecerle semillas en la mano",
							Pages = {
								"(La gallina se lo piensa. Te elige a ti.) Traición. Pero una traición muy suave.",
							},
						},
						{
							Label = "Seguir contando: ocho, nueve…",
							Pages = { "@Victor Diez. …Son tres. Me gusta más tu cuenta." },
						},
						{
							Label = "Dejar que Víctor la llame",
							Pages = {
								"@Victor (Chasquea la lengua, bajito. La gallina va con él.) Hablamos el mismo idioma.",
							},
						},
					},
				},
			},
			{
				Hint = "Vuelve con Alfred al Vivero, con el saco de semillas (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = {
					NPC = "Alfred",
					Kind = "Lead",
					Place = "ViveroFrente",
					From = "AnimalesSuelo",
					Event = "Saco",
					Say = "Hora de abrir. Coge tú la parte del saco que pesa.",
					WaitSay = "Tranquilidad. El saco también descansa.",
				},
				Goals = {
					{
						Kind = "Event",
						Event = "Saco",
						Label = "Lleva el saco con Alfred",
						Amount = 1,
						NPC = "Alfred",
					},
				},
			},
			{
				Hint = "Alfred ha llegado al Vivero (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = {
					NPC = "Alfred",
					Kind = "Wait",
					Place = "ViveroFrente",
					From = "PlazaOeste",
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Descansa con Alfred",
						Amount = 1,
						NPC = "Alfred",
						Place = "ViveroFrente",
					},
				},
				Scene = {
					Pages = {
						"Por las tardes, el vivero se quedaba muy callado. Me pesaba.",
						"Pero hay silencios y silencios. El de Víctor acompaña.",
						"Y luego están Sofía, y tú, y tu granja. Esto ha vuelto a florecer.",
					},
					Replies = {
						{
							Label = "¿Hay sitio en el club?",
							Pages = {
								"Siempre. Solo hay una norma, y ya la estás cum… (Se calla. Sonríe.)",
							},
						},
						{
							Label = "¿Cuántas gallinas eran al final?",
							Pages = {
								"Tres. O diez. Mañana habrá que volver a contarlas. Qué lástima, ¿verdad?",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 15,
			Keepsakes = { MaceteroRustico = 1 },
			Seeds = { Carrot = 6, Strawberry = 4, Pumpkin = 2 },
			Text = "15 gemas · 60 monedas · Macetero rústico para tu granja · 12 semillas surtidas",
		},
	},
}

return Alfred

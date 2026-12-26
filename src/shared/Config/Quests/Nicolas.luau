--!strict
-- Misiones de Nicolás. Guion: docs/NPC_STORIES.md, ficha 07. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local SHOW = { 18, 23 }
local STAGE_SUIT = "NPC_Nicolas_B"

local function wait(npc: string, place: string): QuestMath.Stage
	return { NPC = npc, Kind = "Wait", Place = place }
end

local AUDIENCE = {
	wait("Curly", "TeatroPublicoA"),
	wait("Sofia", "TeatroPublicoB"),
	wait("Lucien", "TeatroPublicoC"),
	wait("Juan", "TeatroPublicoD"),
	wait("Victor", "TeatroPublicoE"),
}

local Nicolas: { QuestMath.Quest } = {
	{
		Id = "Nicolas_1",
		Title = "La melodía de la granja",
		Giver = "Nicolas",
		Summary = "Nicolás tiene una canción para tu granja, pero le falta el final. Quiere ir a escucharla.",
		Day = 37,
		Hours = { 9, 14 },
		Requires = { Quests = { "Lucas_1" } },
		Offer = {
			Pages = {
				"Tengo una canción para tu granja. Le falta el final desde hace tres semanas.",
				"Creo que ya sé por qué: nunca la he oído. A la granja, digo. Contada no suena igual.",
				"¿Me enseñas tres rincones? Yo escucho. Tú haz lo de siempre.",
			},
			Replies = {
				{
					Label = "Ven cuando quieras",
					Pages = {
						"¡Voy! Empezamos por el campo del centro. Camino a compás, así que tardo.",
					},
				},
				{
					Label = "Suena a Lucas roncando",
					Pages = {
						"¡Un bajo! ¡Justo lo que le faltaba! Nos vemos en el campo del centro.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Un silencio también es música. ♪ Hasta luego ♪" },
				},
			},
		},
		Steps = {
			{
				Hint = "Nicolás escucha en el campo del centro de tu granja (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "CampoCentro"),
				Goals = {
					{
						Kind = "Talk",
						Label = "Enséñale el campo a Nicolás",
						Amount = 1,
						NPC = "Nicolas",
						Place = "CampoCentro",
					},
				},
				Scene = {
					Choice = "Verso1",
					Pages = {
						"Chist. Ya ha empezado. Hay por lo menos cuatro instrumentos.",
						"¿Cuál va delante? Tú vives aquí. Tú sabes quién lleva la voz.",
					},
					Replies = {
						{
							Label = "La azada: un, dos, un, dos",
							Pages = {
								"¡El compás! Claro. Todo lo demás se apoya en eso. Apuntado.",
							},
						},
						{
							Label = "El agua al caer en la tierra",
							Pages = {
								"Tss… tss… Es una escobilla sobre un tambor. Qué fina es tu granja.",
							},
						},
						{
							Label = "Mia y Lucas y la tostada quemada",
							Pages = {
								"¡Un dueto! Ella es aguda, él es grave y la tostada es el gong.",
							},
						},
					},
				},
			},
			{
				Hint = "Acompaña a Nicolás a la orilla del río (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = {
					NPC = "Nicolas",
					Kind = "Lead",
					Place = "OrillaRio",
					From = "CampoCentro",
					Event = "PaseoRio",
					Say = "Por allí hay algo en re menor. ¡Vamos!",
					WaitSay = "Te espero en el estribillo.",
				},
				Goals = {
					{
						Kind = "Event",
						Event = "PaseoRio",
						Label = "Acompaña a Nicolás al río",
						Amount = 1,
						NPC = "Nicolas",
					},
				},
			},
			{
				Hint = "Nicolás tiene el oído pegado al río (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "OrillaRio"),
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha el río con Nicolás",
						Amount = 1,
						NPC = "Nicolas",
						Place = "OrillaRio",
					},
				},
				Scene = {
					Choice = "Verso2",
					Pages = {
						"Escucha ese compás… Si tu granja tuviera un coro, ¿de qué hablaría?",
					},
					Replies = {
						{
							Label = "De empezar de cero sin miedo",
							Pages = {
								"…Esa no la cambio ni una nota. Falta un rincón. El que tú quieras.",
							},
						},
						{
							Label = "De manzanas y amigos ruidosos",
							Pages = {
								"¡El estribillo! ¡Se baila solo! Falta un rincón. Uno más callado.",
							},
						},
						{
							Label = "De la calma cuando cae la tarde",
							Pages = {
								"Eso se toca flojito. Casi sin tocar. Falta un rincón. Vamos.",
							},
						},
					},
				},
			},
			{
				Hint = "Nicolás va hacia el sendero del bosque, al sur de tu casa (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "SenderoBosque"),
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con él en el sendero",
						Amount = 1,
						NPC = "Nicolas",
						Place = "SenderoBosque",
					},
				},
				Scene = {
					Pages = {
						"Aquí no suena nada. Y a la vez… ¿no te parece que el bosque tararea?",
						"Es una sola nota. Muy larga. Como si alguien llevara siglos con ella.",
					},
					Replies = {
						{
							Label = "Será el viento",
							Pages = {
								"Será. Tiene buena voz, el viento. ¡Ya tengo el final! Mañana, a las seis, en el teatro.",
							},
						},
						{
							Label = "Guárdale el secreto",
							Pages = {
								"Los músicos guardamos muchos. ¡Ya tengo el final! Mañana, a las seis, en el teatro.",
							},
						},
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "Nicolás está escribiendo el final. No quiere que lo mire nadie, ni la fuente.",
				Hint = "Nicolás estrena tu canción delante del Teatro (18:00 a 23:00).",
				Hours = SHOW,
				Stage = wait("Nicolas", "TeatroFrente"),
				With = { wait("Sofia", "TeatroPublicoB") },
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha tu canción",
						Amount = 1,
						NPC = "Nicolas",
						Place = "TeatroFrente",
					},
				},
				Scene = {
					Choice = "Cancion",
					Recall = {
						Choice = "Verso2",
						Pages = {
							{ "♪ …y nadie empieza de cero, si empieza sin miedo… ♪" },
							{ "♪ …manzanas en la mesa, y amigos haciendo ruido… ♪" },
							{ "♪ …y cuando cae la tarde, la tierra respira… ♪" },
						},
					},
					Pages = {
						"@Sofia (No aplaude enseguida. Deja que termine la última nota.) Otra vez, por favor.",
						"Es tuya. Le falta un nombre. ¿Cómo se llama tu canción?",
					},
					Replies = {
						{
							Label = "«La granja que volvió a cantar»",
							Pages = {
								"Porque ya cantaba antes. Claro. Hacía falta alguien que la escuchara.",
							},
						},
						{
							Label = "«Un, dos, tostada»",
							Pages = {
								"¡JA! Va a ser la más pedida del año. Mia querrá cobrar derechos.",
							},
						},
						{
							Label = "«Donde acaba el camino»",
							Pages = {
								"…Y donde empieza. Es la misma nota, ¿lo oyes? La primera y la última.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { CajaMusica = 1 },
			Text = "10 gemas · 60 monedas · Caja de música para tu casa · Tu canción, en su repertorio",
		},
	},
	{
		Id = "Nicolas_2",
		Title = "Noche de estreno en apuros",
		Giver = "Nicolas",
		Summary = "Hoy hay función. El traje no está, la partitura voló y Nicolás ensaya con una butaca vacía.",
		Day = 55,
		Hours = { 9, 17 },
		Requires = { Quests = { "Nicolas_1", "Lucien_1", "Sofia_2" } },
		Offer = {
			Pages = {
				"Hoy hay función. Estoy tranquilo. Muy tranquilo. ¿Se me nota tranquilo?",
				"El traje lo tiene Lucien. La partitura la tiene el viento. Y el público… ¿qué público?",
				"Le he cantado todo a esa butaca. Se ha levantado a mitad.",
			},
			Replies = {
				{
					Label = "Respira. Yo me ocupo",
					Pages = {
						"Un, dos… un, dos… Gracias. Primero el traje. Sin traje soy un señor que grita.",
					},
				},
				{
					Label = "Era un aplauso en pie",
					Pages = {
						"¡Es verdad! ¡Se puso en pie! …Primero el traje, por favor. Lo tiene Lucien.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Lo aplazo. A la butaca le vendrá bien descansar." },
				},
			},
		},
		Steps = {
			{
				Hint = "La Sastrería de Lucien está al sureste de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide el traje a Lucien",
						Amount = 1,
						NPC = "Lucien",
					},
				},
				Scene = {
					Pages = {
						"¿El traje? Está terminado. Menos un botón. Dos milímetros a la izquierda.",
						"No lo entrego así. Saldría a escena un crimen con mangas.",
					},
					Replies = {
						{
							Label = "Desde el público no se verá",
							Pages = {
								"Yo estaré en el público. YO lo veré. …Ya está. Cosido. Corre. No, camina.",
							},
						},
						{
							Label = "Juan diría que son tres milímetros",
							Pages = {
								"¿Tres? (Mide.) …Ese hombre es peligroso. Listo. Llévalo como a un recién nacido.",
							},
						},
					},
				},
			},
			{
				Hint = "La partitura voló hacia la fuente. Allí se oyen aplausos (8:00 a 20:00).",
				Hours = { 8, 20 },
				Stage = wait("Curly", "FuenteCurly"),
				Goals = {
					{
						Kind = "Event",
						Event = "Partitura",
						Label = "Recupera la partitura",
						Amount = 1,
						Place = "FuenteCurly",
					},
					{
						Kind = "Talk",
						Label = "Pregunta a Curly qué hace",
						Amount = 1,
						NPC = "Curly",
						Place = "FuenteCurly",
					},
				},
				Scene = {
					Pages = {
						"¡Practico aplausos! ¡Este es para el principio! (Clap.) ¡Y este, para llorar! (Clap.)",
						"¡Suenan igual, pero por dentro no!",
					},
					Replies = {
						{
							Label = "Ven a la función. Es a las seis",
							Pages = {
								"¿Yo? ¿De público? ¡¿OFICIAL?! ¡Voy a por mis manos buenas!",
							},
						},
						{
							Label = "¿Tienes uno para emergencias?",
							Pages = {
								"¡El doble con pirueta! ¡Hazme una señal y lo suelto! ¡Allí estaré!",
							},
						},
					},
				},
			},
			{
				Hint = "Falta público. Víctor está en la Tienda de Animales, al este.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Invita a Víctor",
						Amount = 1,
						NPC = "Victor",
					},
				},
				Scene = {
					Pages = { "Función. Gente. …¿Hay que hablar?" },
					Replies = {
						{
							Label = "Solo escuchar",
							Pages = { "Eso sé hacerlo. Voy." },
						},
						{
							Label = "Puedes traer una gallina",
							Pages = { "No. Critican. …Voy yo." },
						},
					},
				},
			},
			{
				Hint = "Uno más. Juan está en la Ferretería, al oeste de la plaza.",
				Goals = {
					{ Kind = "Talk", Label = "Invita a Juan", Amount = 1, NPC = "Juan" },
				},
				Scene = {
					Pages = {
						"¿A las seis? ¿En punto? ¿Qué fila? ¿Qué asiento?",
						"¿Alguien ha revisado las butacas? Una se levanta. Lo tengo en la lista.",
					},
					Replies = {
						{
							Label = "Fila uno, asiento centrado",
							Pages = {
								"Centrado. …Voy. Llevaré un destornillador. Por si acaso.",
							},
						},
						{
							Label = "Hoy vienes sin lista",
							Pages = {
								"¿Sin…? (Se la guarda en el bolsillo.) Está cerca. Pero no la miro.",
							},
						},
					},
				},
			},
			{
				Hint = "El público ya está delante del Teatro (18:00 a 23:00).",
				Hours = SHOW,
				Stage = {
					NPC = "Nicolas",
					Kind = "Wait",
					Place = "TeatroFrente",
					Template = STAGE_SUIT,
				},
				With = AUDIENCE,
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Anima a Nicolás antes de salir",
						Amount = 1,
						NPC = "Nicolas",
						Place = "TeatroFrente",
					},
				},
				Scene = {
					Pages = {
						"Han venido cinco. CINCO. Yo contaba con la butaca.",
						"@Juan Son las dieciocho y un minuto.",
						"Vale. Vale. ¿Y si se me olvida la letra?",
					},
					Replies = {
						{
							Label = "Silba. La última vez pidieron otra",
							Pages = {
								"Es verdad. Lo peor que puede pasar es que les guste. ¡Allá voy!",
							},
						},
						{
							Label = "Mírame a mí y ya está",
							Pages = { "A ti. Bien. Un asiento para los amigos. ¡Allá voy!" },
						},
					},
				},
			},
			{
				Hint = "¡La función ha empezado! Y algo cruje (18:00 a 23:00).",
				Hours = SHOW,
				Stage = {
					NPC = "Nicolas",
					Kind = "Wait",
					Place = "TeatroFrente",
					Template = STAGE_SUIT,
				},
				With = AUDIENCE,
				Goals = {
					{
						Kind = "Talk",
						Label = "Salva la función",
						Amount = 1,
						NPC = "Nicolas",
						Place = "TeatroFrente",
					},
				},
				Scene = {
					Choice = "Rescate",
					Pages = {
						"♪ …y la noche se queda, se queda, se q… ♪ (ÑIIIEC. ¡CLAC!)",
						"(La butaca vacía se ha puesto en pie. Nadie respira. Nicolás te mira a ti.)",
					},
					Replies = {
						{
							Label = "Sentarte en la butaca con dignidad",
							Pages = {
								"(Baja. Suspira. La canción sigue, y la plaza se pone en pie. La butaca, por fin, no.)",
								"Esa reverencia era para ti. La butaca también. Es tuya desde hoy.",
							},
						},
						{
							Label = "Hacer la señal a Curly",
							Pages = {
								"@Curly ¡DOBLE CON PIRUETA! (Clap, clap, vuelta, ¡clap!) (La plaza entera lo sigue.)",
								"Creían que era parte del número. Ahora lo es. Y esa butaca lleva tu nombre.",
							},
						},
						{
							Label = "Tararear el ritmo desde tu sitio",
							Pages = {
								"@Victor Mm, mm… mm. (Víctor te sigue. Luego Sofía. Luego todos.)",
								"Un coro. Me han regalado un coro. Esa butaca es tuya, y no se discute.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 100,
			Gems = 10,
			Keepsakes = { PosterTeatro = 1 },
			Text = "10 gemas · 100 monedas · Póster del Teatro para tu casa · Tu butaca reservada",
		},
	},
	{
		Id = "Nicolas_3",
		Title = "El eco de la Roca de Pascua",
		Giver = "Nicolas",
		Summary = "Dicen que junto a la cueva del este hay una nota imposible que canta sola. Nicolás no duerme.",
		Day = 72,
		Hours = { 9, 16 },
		Requires = { Quests = { "Nicolas_2" } },
		Offer = {
			Pages = {
				"¿Tú crees en las notas imposibles? Yo desde anoche.",
				"Dicen que al este, por la cueva y la Roca de Pascua, algo canta solo. Sin nadie.",
				"Lucien me ha prohibido ensuciar las botas. No tiene por qué enterarse.",
			},
			Replies = {
				{
					Label = "Vamos a oírla",
					Pages = {
						"¡Expedición! Nos vemos delante de la cueva. Yo llevo el oído. Tú, el valor.",
					},
				},
				{
					Label = "¿Y si es Curly?",
					Pages = {
						"Curly canta, pero siempre se despide. Nos vemos delante de la cueva.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Lleva siglos cantando. Aguantará otra tarde." },
				},
			},
		},
		Steps = {
			{
				Hint = "La cueva está al noreste del pueblo, pasado el río (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "CuevaFrente"),
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con Nicolás en la cueva",
						Amount = 1,
						NPC = "Nicolas",
						Place = "CuevaFrente",
					},
				},
				Scene = {
					Choice = "Llamada",
					Pages = {
						"¡Ahí! ¿La has oído? Uuuuu. Es un si. ¡O un sí!",
						"Hay que contestarle con educación. ¿Cómo se saluda a una nota?",
					},
					Replies = {
						{
							Label = "Silbando",
							Pages = {
								"(Silban los dos. Uuuuu, responde. Y luego algo más: croac.) …¿Croac?",
							},
						},
						{
							Label = "Dando golpecitos en una piedra",
							Pages = {
								"(Toc, toc. Uuuuu. Toc. Croac.) …Ese croac no estaba en la partitura.",
							},
						},
						{
							Label = "Callando",
							Pages = {
								"(Escuchan. Uuuuu. Un rato largo. Croac.) …Eso ha sido tu estómago, ¿no?",
							},
						},
					},
				},
			},
			{
				Hint = "Hay una grieta a un lado de la entrada de la cueva (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "CuevaFrente"),
				Goals = {
					{
						Kind = "Event",
						Event = "Grieta",
						Label = "Escucha la grieta de la cueva",
						Amount = 1,
						Place = "CuevaFrente",
					},
				},
			},
			{
				Hint = "La nota viene de arriba. Se sube por la Colina de flores, hacia el este (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "RocaFrente"),
				Goals = {
					{
						Kind = "Event",
						Event = "Ranas",
						Label = "Busca detrás de la Roca de Pascua",
						Amount = 1,
						Place = "RocaFrente",
					},
				},
			},
			{
				Hint = "Nicolás espera junto a la Roca de Pascua (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("Nicolas", "RocaFrente"),
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuéntaselo a Nicolás",
						Amount = 1,
						NPC = "Nicolas",
						Place = "RocaFrente",
					},
				},
				Scene = {
					Pages = {
						"¿Ranas? ¿La nota imposible son el viento, dos grillos y una familia de RANAS?",
						"(Se dobla de risa. Se sienta en un charco. Se ríe más.)",
						"♪ Roca de Pascua, cara de seria, / tienes un coro en la oreja izquierda ♪",
					},
					Replies = {
						{
							Label = "♪ Croac, croac ♪",
							Pages = {
								"¡El estribillo! ¡Ya no me la saco de la cabeza! …Mis botas. Oh, no. Mis botas.",
								"A Lucien, ni una palabra. Diremos que llovió. Solo aquí. Solo en mí.",
							},
						},
						{
							Label = "¿Te da pena que no fuera magia?",
							Pages = {
								"¿Pena? Cinco músicos tocando para nadie, todas las noches. Eso ES magia.",
								"Y de las botas, a Lucien, ni una palabra.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { MiniRoca = 1 },
			Text = "15 gemas · 80 monedas · Mini Roca de Pascua para tu granja",
		},
	},
}

return Nicolas

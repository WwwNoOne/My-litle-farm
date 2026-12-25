--!strict
-- Misiones de Sofía. Guion: docs/NPC_STORIES.md, ficha 04. Fechas: docs/NPC_TIMELINE.md.
-- El origen de su pérdida de visión está reservado para el autor: aquí no se explica.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local AFTERNOON = { 13, 19 }
local SUNSET = { 17, 20 }

local ON_HILL: QuestMath.Stage =
	{ NPC = "Sofia", Kind = "Wait", Place = "ColinaFlores", From = "RampaColina" }
local HOST: QuestMath.Stage = { NPC = "Sofia", Kind = "Wait", Place = "PlazaNorte" }
local NICOLAS: QuestMath.Stage =
	{ NPC = "Nicolas", Kind = "Wait", Place = "RetoIzquierda", From = "PlazaEste" }
local CURLY: QuestMath.Stage =
	{ NPC = "Curly", Kind = "Wait", Place = "RetoDerecha", From = "MercadoCalle" }

local Sofia: { QuestMath.Quest } = {
	{
		Id = "Sofia_1",
		Title = "La flor de la Colina",
		Giver = "Sofia",
		Summary = "Una flor de la Colina se abre al atardecer. Sofía recuerda su olor, pero su tía no quiere que suba sola.",
		Day = 22,
		Hours = { 13, 18 },
		Requires = { Quests = { "Alfred_1" } },
		Offer = {
			Pages = {
				"¡Eres tú! Pisas distinto cuando tienes prisa.",
				"Dice Alfred que en la Colina se abre una flor al atardecer. Yo la olí de niña.",
				"Mi tía no quiere que suba sola. Pero «sola» no es «contigo», ¿verdad?",
			},
			Replies = {
				{
					Label = "Yo te sigo a ti",
					Pages = {
						"¡Así me gusta! Pero antes habla con mi tía. A ti te dirá que sí.",
					},
				},
				{
					Label = "¿A qué olía?",
					Pages = {
						"Si te lo digo, no la buscamos. Habla con mi tía. A ti te dirá que sí.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Bueno. Atardece todos los días. Es muy cómodo." },
				},
			},
		},
		Steps = {
			{
				Hint = "Madeline pasea por el mercado y la plaza, de 8:00 a 19:00.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con su tía Madeline",
						Amount = 1,
						NPC = "Madeline",
					},
				},
				Scene = {
					Pages = {
						"¿A la Colina? ¿Con esa cuesta? ¿Al atardecer? …¿Llevan chaqueta?",
						"Ya sé que conoce este pueblo mejor que yo. La que tiene que aprender soy yo.",
					},
					Replies = {
						{
							Label = "Ella me guía a mí",
							Pages = {
								"Entonces me quedo tranquila. Por ti, digo. A las cinco, al pie de la cuesta.",
							},
						},
						{
							Label = "Estaremos de vuelta para la cena",
							Pages = {
								"Haré de más. Tú también cenas. A las cinco, al pie de la cuesta.",
							},
						},
					},
				},
			},
			{
				Hint = "Sofía espera al pie de la Colina de flores, al noreste del pueblo (17:00 a 20:00).",
				Hours = SUNSET,
				Stage = { NPC = "Sofia", Kind = "Wait", Place = "RampaColina" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con Sofía (desde las 17:00)",
						Amount = 1,
						NPC = "Sofia",
						Place = "RampaColina",
					},
				},
				Scene = {
					Choice = "Cielo",
					Pages = {
						"Oye… ¿de qué color está el cielo hoy?",
						"Descríbemelo como si fuera un sabor o un sonido.",
					},
					Replies = {
						{
							Label = "Como fresas con miel",
							Pages = {
								"Mmm. Entonces está para mojar pan. Vamos, antes de que se lo coman.",
							},
						},
						{
							Label = "Como una canción suave de Nicolás",
							Pages = {
								"¿De las que toca cuando cree que nadie escucha? Esas son las buenas. Vamos.",
							},
						},
						{
							Label = "Como pan recién hecho",
							Pages = {
								"Naranja por fuera y tibio por dentro. ¡Lo veo perfectamente! Vamos.",
							},
						},
					},
				},
			},
			{
				Hint = "Sube con Sofía. Si anochece, lo intentarán otra tarde (17:00 a 20:00).",
				Hours = SUNSET,
				Stage = {
					NPC = "Sofia",
					Kind = "Lead",
					Place = "ColinaFlores",
					From = "RampaColina",
					Event = "Colina",
					Say = "Once pasos y empieza la cuesta. Te aviso yo.",
					WaitSay = "¿Te paraste a mirar algo? Cuéntamelo arriba.",
				},
				Goals = {
					{
						Kind = "Event",
						Event = "Colina",
						Label = "Sigue a Sofía a la Colina",
						Amount = 1,
						NPC = "Sofia",
					},
				},
			},
			{
				Hint = "Hay tres matas en la Colina. Sofía las reconocerá por el olor y la hoja (17:00 a 20:00).",
				Hours = SUNSET,
				Stage = ON_HILL,
				Goals = {
					{
						Kind = "Event",
						Event = "Mata1",
						Label = "Prueba la mata de hoja áspera",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Mata2",
						Label = "Prueba la mata de hoja lisa",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Mata3",
						Label = "Prueba la mata más pequeña",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Sofía se ha quedado muy callada, con la flor en la mano (17:00 a 20:00).",
				Hours = SUNSET,
				Stage = ON_HILL,
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Sofía",
						Amount = 1,
						NPC = "Sofia",
						Place = "ColinaFlores",
					},
				},
				Scene = {
					Recall = {
						Choice = "Cielo",
						Pages = {
							[1] = {
								"Fresas con miel. Tenías razón. Ahora el cielo también huele así.",
							},
							[2] = {
								"Escucha. No suena nada. Es la parte de la canción que más le gusta a Nicolás.",
							},
							[3] = { "Pan recién hecho y esta flor. Hoy el cielo está completo." },
						},
					},
					Pages = {
						"Es ella. Cabe entera en la nariz.",
						"Toma, esta es para ti. Y tengo una idea malísima para Alfred. ¿Tienes un jabón?",
					},
					Replies = {
						{
							Label = "¿Qué recuerdas?",
							Pages = {
								"Botas nuevas, las rodillas llenas de tierra y mi tía riéndose. Ahora también te recordaré a ti.",
							},
						},
						{
							Label = "¿Cómo de mala es la idea?",
							Pages = {
								"Jabón. Papel de ramo. Un lazo. Él lo olerá con toda su confianza. ¡Mañana en el Vivero!",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva el «ramo» a Alfred, al Vivero. Sofía se esconde fatal (8:00 a 19:00).",
				Hours = DAYTIME,
				With = {
					{ NPC = "Sofia", Kind = "Wait", Place = "ViveroFlores", From = "PlazaOeste" },
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Entrega el «ramo» a Alfred",
						Amount = 1,
						NPC = "Alfred",
					},
				},
				Scene = {
					Pages = {
						"¿Un ramo? ¿Para mí? Qué detalle. A ver ese aroma…",
						"…Hasta el romero huele a baño.",
						"@Sofia ¡Es jabón, Alfred! ¡Es jabón! (Se tiene que apoyar en una maceta.)",
					},
					Replies = {
						{
							Label = "Es una especie rarísima",
							Pages = {
								"Rarísima. Florece en los baños. Le haré una etiqueta. Con su nombre en latín.",
							},
						},
						{
							Label = "A mí me obligaron",
							Pages = {
								"@Sofia ¡Mentira! ¡Puso el lazo! …Toma, el jarrón es para ti. Huele a hoy.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { JarronAromatico = 1 },
			Seeds = { Strawberry = 6, BlueberryBush = 2 },
			Text = "10 gemas · 8 semillas · Jarrón aromático para tu casa",
		},
	},
	{
		Id = "Sofia_2",
		Title = "El reto de los ojos cerrados",
		Giver = "Sofia",
		Summary = "Un juego en la plaza: ojos cerrados, nariz abierta y nombres ridículos para todo.",
		Day = 46,
		Hours = { 13, 18 },
		Requires = { Quests = { "Sofia_1" } },
		Offer = {
			Pages = {
				"He inventado un juego. Ojos cerrados, nariz abierta. ¡Y nombres ridículos!",
				"Nicolás ya dijo que sí. Curly dijo que sí antes de que se lo preguntara.",
				"Necesito una fresa, un tomate y una manzana. De tu granja, que huelen a verdad.",
			},
			Replies = {
				{
					Label = "¿Quién va a ganar?",
					Pages = { "Yo. Pero quiero ver quién pierde mejor. ¡Te espero en la plaza!" },
				},
				{
					Label = "Traigo la mejor fruta",
					Pages = { "¡Ya la huelo! …No, es Chen Bao. ¡Te espero en la plaza!" },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Sigo entrenando a los rivales. Lo necesitan." },
				},
			},
		},
		Steps = {
			{
				Hint = "Lleva las tres frutas a Sofía, al norte de la plaza (13:00 a 19:00). Solo las olerán.",
				Hours = AFTERNOON,
				Stage = HOST,
				With = { NICOLAS, CURLY },
				Goals = {
					{
						Kind = "Own",
						Label = "Trae una fresa",
						Amount = 1,
						Items = { "Strawberry" },
					},
					{ Kind = "Own", Label = "Trae un tomate", Amount = 1, Items = { "Tomato" } },
					{
						Kind = "Own",
						Label = "Trae una manzana",
						Amount = 1,
						Items = { "AppleTree", "Apple" },
					},
					{
						Kind = "Talk",
						Label = "Prepara el reto con Sofía",
						Amount = 1,
						NPC = "Sofia",
						Place = "PlazaNorte",
					},
				},
				Scene = {
					Choice = "Nombre",
					Pages = {
						"La fresa. Mmm. No puede llamarse «fresa». Sería una pista.",
						"Ponle nombre tú. Uno que dé vergüenza decir en voz alta.",
					},
					Replies = {
						{
							Label = "Sopa de gala",
							Pages = {
								"¡Con pajarita! ¡Me encanta! ¡A la tarjeta! Empieza Nicolás.",
							},
						},
						{
							Label = "Domingo de sábanas",
							Pages = {
								"…Es justo eso. ¿Cómo lo has hecho? ¡A la tarjeta! Empieza Nicolás.",
							},
						},
						{
							Label = "Limón con cosquillas",
							Pages = {
								"¡Pero si no es un limón! ¡Es perfecto! ¡A la tarjeta! Empieza Nicolás.",
							},
						},
					},
				},
			},
			{
				Hint = "Nicolás tiene los ojos cerrados y mucha confianza (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = NICOLAS,
				With = { HOST, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Dale el tomate a Nicolás",
						Amount = 1,
						NPC = "Nicolas",
						Place = "RetoIzquierda",
					},
				},
				Scene = {
					Pages = {
						"Silencio, por favor. (Huele.) Redondo. Rojo. En si bemol.",
						"Es… ¡una trompeta!",
					},
					Replies = {
						{
							Label = "Frío, frío",
							Pages = {
								"¿Un tomate? ¿Un tomate en si bemol? El mundo está lleno de sorpresas.",
							},
						},
						{
							Label = "Casi. Se come",
							Pages = {
								"¡Una trompeta que se come! ¡Lo sabía!",
								"@Sofia ¡Es un tomate, Nicolás!",
							},
						},
					},
				},
			},
			{
				Hint = "Curly espera su turno, tapándose un solo ojo (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = CURLY,
				With = { HOST, NICOLAS },
				Goals = {
					{
						Kind = "Talk",
						Label = "Dale la manzana a Curly",
						Amount = 1,
						NPC = "Curly",
						Place = "RetoDerecha",
					},
				},
				Scene = {
					Pages = {
						"¡Lo tengo! ¡Lo tengo! ¡No me lo digas! …¡Mi calcetín!",
						"¡El bueno! ¡El de los domingos!",
					},
					Replies = {
						{
							Label = "¿Tu calcetín huele a manzana?",
							Pages = {
								"¡Lo guardo en la caja de las manzanas! ¡Claudia no debe saberlo NUNCA!",
							},
						},
						{
							Label = "Deja de mirar con el otro ojo",
							Pages = {
								"¡Es el ojo de Ramona! ¡Me lo presta! …Vale. Es una manzana.",
							},
						},
					},
				},
			},
			{
				Hint = "Ahora te toca a ti. Sofía se frota las manos (13:00 a 19:00).",
				Hours = AFTERNOON,
				Chain = true,
				Stage = HOST,
				With = { NICOLAS, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Cierra los ojos",
						Amount = 1,
						NPC = "Sofia",
						Place = "PlazaNorte",
					},
				},
				Scene = {
					Pages = {
						"Ahora te toca a ti cerrar los ojos. Esta vez yo tengo la respuesta.",
						"(Algo fresco te roza la nariz. Huele verde y un poco dulce.)",
					},
					Replies = {
						{
							Label = "¿Lluvia sobre tierra buena?",
							Pages = { "¡Casi! ¡Muy casi! Se nota que escuchas con la nariz." },
						},
						{
							Label = "El jabón de Alfred",
							Pages = {
								"¡Jajaja! ¡Ese ya tiene etiqueta! No, no. Prueba otra vez.",
							},
						},
						{
							Label = "¿Me das una pista de textura?",
							Pages = { "Suave por arriba y con carácter por abajo. Como mi tía." },
						},
					},
				},
			},
			{
				Hint = "Sofía guarda la última flor para ti (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = HOST,
				With = { NICOLAS, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Descubre la flor de Sofía",
						Amount = 1,
						NPC = "Sofia",
						Place = "PlazaNorte",
					},
				},
				Scene = {
					Pages = {
						"Es una flor sin nombre. La elegí para ti.",
						"Huele a alguien que encontró una granja rota y se quedó. Le puse el tuyo.",
					},
					Replies = {
						{
							Label = "No sé qué decir",
							Pages = {
								"Se te oye la sonrisa. Con eso me vale. ¡Y tu fresa irá al cartel de Amelia!",
							},
						},
						{
							Label = "¿Y quién ha ganado?",
							Pages = {
								"Yo, claro. Pero tú has perdido precioso. ¡Tu fresa irá al cartel de Amelia!",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 10,
			Keepsakes = {},
			Seeds = { Strawberry = 4, Tomato = 4 },
			Text = "10 gemas · 80 monedas · 8 semillas · El nombre que elegiste, en el cartel de Amelia",
		},
	},
	{
		Id = "Sofia_3",
		Title = "Misión secreta para la tía Madeline",
		Giver = "Sofia",
		Summary = "Madeline cuida de todo el mundo y nunca se sienta. Sofía quiere regalarle una tarde entera.",
		Day = 63,
		Hours = { 13, 18 },
		Requires = { Quests = { "Sofia_2" } },
		Offer = {
			Pages = {
				"Baja la voz. Mi tía está a veinte pasos. No, a veintidós.",
				"Vive pendiente de mí. Nunca se sienta. Usa una galleta de separador porque no compra uno.",
				"Quiero regalarle una tarde. Pan dulce, una mesa y flores. ¿Eres cómplice?",
			},
			Replies = {
				{
					Label = "Cómplice hasta el final",
					Pages = {
						"¡Bien! El pan, donde Chen Bao. Si mi tía te ve, disimula. Se te da fatal, lo sé.",
					},
				},
				{
					Label = "¿Una galleta?",
					Pages = {
						"Aplastada. En la página doce. Desde marzo. ¡Empieza por el pan de Chen Bao!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Vale. Disimula al irte. …Eso no es disimular." },
				},
			},
		},
		Steps = {
			{
				Hint = "La Panadería está al oeste de la plaza, pasado el Restaurante.",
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
						"¡¿Una sorpresa para Madeline?! ¡SÉ GUARDAR SECRETOS!",
						"(Se tapa la boca. Media plaza se ha girado.)",
					},
					Replies = {
						{
							Label = "Más bajito, Chen Bao",
							Pages = {
								"(Susurrando, casi igual de alto.) ¡Pan dulce! ¡Con forma de corazón! ¡O de patata!",
							},
						},
						{
							Label = "Es… ¡para una gallina!",
							Pages = {
								"¡Ah! ¡Buen disfraz! ¡PAN PARA UNA GALLINA, SEÑORES! (Te guiña los dos ojos.)",
							},
						},
					},
				},
			},
			{
				Hint = "La Cafetería de Amelia está al norte de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Reserva la mesa a Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Pages = {
						"La mesa de la ventana. La guardo desde hace tiempo. Sabía que algún día haría falta.",
						"Le pondré la taza grande. Las tardes largas no caben en una pequeña.",
					},
					Replies = {
						{
							Label = "Eres la mejor cómplice",
							Pages = {
								"No hago nada. Solo tardo. Hoy va a ser útil. Faltan las flores, ¿no?",
							},
						},
						{
							Label = "¿Sabrás disimular?",
							Pages = {
								"Siempre parezco pensar en otra cosa. Faltan las flores, ¿no?",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred dejó un ramo preparado junto al Vivero. Esta vez, de flores.",
				Goals = {
					{
						Kind = "Event",
						Event = "Ramo",
						Label = "Recoge el ramo del Vivero",
						Amount = 1,
					},
				},
			},
			{
				Hint = "¡Madeline está en la plaza y te ha visto! (13:00 a 19:00)",
				Hours = AFTERNOON,
				Stage = { NPC = "Madeline", Kind = "Wait", Place = "PlazaOeste" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Disimula ante Madeline",
						Amount = 1,
						NPC = "Madeline",
						Place = "PlazaOeste",
					},
				},
				Scene = {
					Pages = {
						"¿Adónde vas con tanta prisa? ¿Y ese ramo? ¿Y ese pan? ¿Has comido?",
					},
					Replies = {
						{
							Label = "¿Qué ramo?",
							Pages = {
								"El que llevas en la… Bueno. Amelia me ha pedido que pase. Qué tarde más rara.",
							},
						},
						{
							Label = "Saco a pasear las flores",
							Pages = {
								"Claro. Que les dé el aire. Amelia me ha pedido que pase. Hoy están todos rarísimos.",
							},
						},
						{
							Label = "Es para una gallina",
							Pages = {
								"Eso mismo gritaba Chen Bao. Qué gallina con suerte. En fin, me espera Amelia.",
							},
						},
					},
				},
			},
			{
				Hint = "Madeline está en la mesa de la ventana de la Cafetería, con Sofía (13:00 a 19:00).",
				Hours = AFTERNOON,
				Stage = {
					NPC = "Madeline",
					Kind = "Wait",
					Place = "CafeteriaVentana",
					From = "PlazaOeste",
				},
				With = {
					{ NPC = "Sofia", Kind = "Wait", Place = "CafeteriaFondo", From = "PlazaOeste" },
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Dale la sorpresa a Madeline",
						Amount = 1,
						NPC = "Madeline",
						Place = "CafeteriaVentana",
					},
				},
				Scene = {
					Pages = {
						"@Sofia ¡Sorpresa! Siéntate, tía. Es una orden. Hoy no cuidas a nadie.",
						"@Sofia Te cosí un separador. La galleta ya puede jubilarse.",
						"(Pasa el dedo por cada puntada, muy despacio.) …Lo has hecho tú.",
					},
					Replies = {
						{
							Label = "Hoy vigilamos nosotros",
							Pages = {
								"Qué par. Vengan aquí. Los dos. Tú también eres de esta casa, tesoro.",
							},
						},
						{
							Label = "¿Y qué hacemos con la galleta?",
							Pages = {
								"Se la ofreceré a Amelia. Con honores.",
								"Vengan aquí. Los dos. Tú también eres de esta casa, tesoro.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 15,
			Keepsakes = { TarroGalletas = 1 },
			Text = "15 gemas · 60 monedas · Tarro de galletas para tu casa",
		},
	},
}

return Sofia

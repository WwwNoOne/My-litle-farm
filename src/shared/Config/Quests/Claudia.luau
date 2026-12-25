--!strict
-- Misiones de la Sra. Claudia. Guion: docs/NPC_STORIES.md, ficha 14. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local AFTERNOON = { 13, 20 }

-- El trío en sus puestos mientras Claudia descansa
local MOE: QuestMath.Stage = { NPC = "Moe", Kind = "Wait", Place = "MercadoCajas" }
local LARRY: QuestMath.Stage = { NPC = "Larry", Kind = "Wait", Place = "MercadoPuesto" }
local CURLY: QuestMath.Stage = { NPC = "Curly", Kind = "Wait", Place = "MercadoCalle" }
local RESTING: QuestMath.Stage = { NPC = "Claudia", Kind = "Wait", Place = "CafeteriaFondo" }

local Claudia: { QuestMath.Quest } = {
	{
		Id = "Claudia_1",
		Title = "La caja número tres",
		Giver = "Claudia",
		Summary = "Claudia reta a tu granja a llenar una caja de verdad. Si cumples, la número tres deja de estar a prueba.",
		Day = 6,
		Requires = { Quests = { "Mia_1" } },
		Offer = {
			Pages = {
				"Cualquiera vende tres manzanas del suelo. Una granja llena una caja.",
				"La número tres sigue a prueba. Tráeme una carga de verdad y hablamos.",
			},
			Replies = {
				{
					Label = "¿Cuánto es una carga de verdad?",
					Pages = { "Diez productos en una sola canasta. Los contaré. Dos veces." },
				},
				{
					Label = "Vaya preparando el cartel",
					Pages = {
						"El cartel se gana. Diez productos, una canasta. Luego hablamos de letras.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "La caja no come. Puede esperar." },
				},
			},
		},
		Steps = {
			{
				Hint = "Coloca la cosecha en la canasta de la mesa de carga, junto al campo norte.",
				Goals = {
					{
						Kind = "Cargo",
						Label = "Llena la canasta",
						Amount = 10,
						Place = "MesaCarga",
					},
				},
			},
			{
				Hint = "Lleva la canasta por el camino del pueblo y véndela en el Mercado.",
				Goals = {
					{
						Kind = "Sell",
						Label = "Vende la carga a Claudia",
						Amount = 10,
						NPC = "Claudia",
						Place = "Mercado",
					},
				},
			},
			{
				Hint = "Claudia ya ha contado la carga. Dos veces.",
				Goals = {
					{ Kind = "Talk", Label = "Escucha el veredicto", Amount = 1, NPC = "Claudia" },
				},
				Scene = {
					Choice = "Estrella",
					Pages = {
						"Diez. Y otra vez diez. La caja ya no está a prueba.",
						"Moe quería dar un discurso. Le he dicho que no.",
						"¿Qué pongo en el cartel de tu granja?",
					},
					Replies = {
						{
							Label = "Nabos: lo primero que salió",
							Pages = {
								"Sensato. El nabo no presume. Ya está pintado. Mira la caja.",
							},
						},
						{
							Label = "Fresas: que huela la plaza",
							Pages = {
								"Las fresas se venden solas. Espero que tú no. Ya está pintado. Mira la caja.",
							},
						},
						{
							Label = "Manzanas: como siempre en el valle",
							Pages = {
								"…Como siempre. Sí. Buena elección. Ya está pintado. Mira la caja.",
							},
						},
					},
				},
			},
			{
				Hint = "La caja número tres está a la izquierda del mostrador.",
				Goals = {
					{
						Kind = "Event",
						Event = "MesaVieja",
						Label = "Mira tu caja en el Mercado",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Claudia te ha visto mirar debajo del mostrador.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Claudia por la mesa",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Pages = {
						"Es mi primera mesa. Y dos cajas prestadas. Con eso empecé.",
						"A mí también me guardaron un sitio. Por eso guardo una caja. Siempre.",
					},
					Replies = {
						{
							Label = "Gracias por guardármela",
							Pages = { "No me des las gracias. Llénala. …De nada." },
						},
						{
							Label = "Así que tiene corazón",
							Pages = {
								"Tengo horario. Es distinto. (Coloca bien tu cartel, aunque ya estaba recto.)",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { CajaRustica = 1 },
			Text = "10 gemas · 60 monedas · Caja rústica para tu granja · Tu cartel en el Mercado",
		},
	},
	{
		Id = "Claudia_2",
		Title = "La venta honesta",
		Giver = "Claudia",
		Summary = "Una caja de fruta llegó golpeada. Claudia no la tira ni engaña a nadie: hay que venderla con la verdad.",
		Day = 43,
		Requires = { Quests = { "Claudia_1" } },
		Offer = {
			Pages = {
				"Curly tomó una curva demasiado rápido. Una caja entera, golpeada.",
				"No se tira. Y no se engaña a nadie. Se vende para tarta y se dice la verdad.",
				"Véndela tú. Quiero ver cómo lo haces.",
			},
			Replies = {
				{
					Label = "Con la verdad por delante",
					Pages = { "Y la caja detrás. Está ahí. Pesa." },
				},
				{
					Label = "¿Y si exagero un poquito?",
					Pages = { "Me entero. Siempre me entero. La caja está ahí." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Bien. Pero la fruta no espera tanto como yo." },
				},
			},
		},
		Steps = {
			{
				Hint = "La caja golpeada está delante del Mercado.",
				Goals = {
					{
						Kind = "Event",
						Event = "FrutaGolpeada",
						Label = "Recoge la caja golpeada",
						Amount = 1,
					},
				},
			},
			{
				Hint = "La Panadería está al oeste de la plaza, pasado el Restaurante.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Ofrece fruta a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¡Fruta! ¡Para mí! …Oye, esta manzana tiene un ojo morado.",
					},
					Replies = {
						{
							Label = "Fea por fuera, dulce por dentro",
							Pages = {
								"¡Como mis panes! ¡Me llevo la mitad! ¡Tarta de los valientes!",
							},
						},
						{
							Label = "Te la cambio por panecillos",
							Pages = {
								"¡Trato hecho! ¡Hecho antes de que termines la fra…! ¡Hecho!",
							},
						},
						{
							Label = "Es fruta heroica, de una curva mortal",
							Pages = {
								"¡¿Sobrevivió a Curly?! ¡Se merece una tarta con su nombre! ¿Cómo se llama la fruta?",
							},
						},
					},
				},
			},
			{
				Hint = "El Restaurante de Mei Wei está al lado de la Panadería.",
				Goals = {
					{ Kind = "Talk", Label = "Ofrece fruta a Mei Wei", Amount = 1, NPC = "MeiWei" },
				},
				Scene = {
					Pages = {
						"(Le da vueltas a una pera con dos dedos.)",
						"Un golpe siempre cuenta algo. ¿Qué cuenta este?",
					},
					Replies = {
						{
							Label = "Una curva y Curly",
							Pages = { "Entonces la pera es inocente. A la salsa. Me quedo seis." },
						},
						{
							Label = "¿Qué golpe? Está perfecta",
							Pages = {
								"(Te mira. Espera. Sigue esperando.)",
								"…Eso. La verdad se te nota en la cara. Me quedo seis.",
							},
						},
					},
				},
			},
			{
				Hint = "Madeline pasea por el pueblo de 8:00 a 19:00.",
				Hours = DAYTIME,
				Goals = {
					{
						Kind = "Talk",
						Label = "Ofrece fruta a Madeline",
						Amount = 1,
						NPC = "Madeline",
					},
				},
				Scene = {
					Pages = {
						"¿Golpeadas? Tesoro, la mermelada no mira la piel de nadie.",
						"Me llevo el resto. ¿Y tú? ¿Has comido alguna? No vale chuparse el dedo.",
					},
					Replies = {
						{
							Label = "Una. Para comprobar la calidad",
							Pages = {
								"Muy profesional. Toma, el primer tarro será para ti. Con cuchara.",
							},
						},
						{
							Label = "Claudia las cuenta dos veces",
							Pages = { "Claudia cuenta mucho y regaña poco. Fíjate y verás." },
						},
					},
				},
			},
			{
				Hint = "La caja está vacía. Claudia ya lo sabe.",
				Goals = {
					{ Kind = "Talk", Label = "Vuelve con Claudia", Amount = 1, NPC = "Claudia" },
				},
				Scene = {
					Pages = {
						"Todo vendido. Y nadie ha venido a quejarse.",
						"Trabajas bien. No lo repito, así que recuérdalo.",
					},
					Replies = {
						{ Label = "¿Puede repetirlo?", Pages = { "No." } },
						{
							Label = "Chen Bao le manda panecillos",
							Pages = { "Déjalos ahí. Dos son tuyos. …Tres. No discutas." },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 120,
			Gems = 10,
			Keepsakes = { PizarraPrecios = 1 },
			Text = "10 gemas · 120 monedas · Pizarra de precios para tu granja",
		},
	},
	{
		Id = "Claudia_3",
		Title = "El día libre imposible",
		Giver = "Moe",
		Summary = "Claudia lleva años sin una tarde libre. Moe, Larry y Curly quieren dársela. El puesto queda en sus manos.",
		Day = 64,
		Hours = { 13, 18 },
		Requires = { Quests = { "Claudia_2", "Trio_1" } },
		Offer = {
			Pages = {
				"¡Chist! La señora Claudia no se toma una tarde libre desde hace mil cuatrocientos días.",
				"Lo tiene apuntado Larry. Queremos que vaya a tomar un café. ¡Sentada!",
				"Tú la convences. Nosotros sujetamos el puesto. Casi seguro.",
			},
			Replies = {
				{
					Label = "¿Cuánto es «casi»?",
					Pages = { "No preguntes. Larry lo calculó y se tuvo que sentar." },
				},
				{
					Label = "Se merece ese café",
					Pages = { "¡Eso digo yo! Bajito. Muy bajito. ¡Ve, ve!" },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Mil cuatrocientos uno, entonces. ¡Larry, apunta!" },
				},
			},
		},
		Steps = {
			{
				Hint = "Claudia está en su mostrador, de 13:00 a 20:00. Como siempre.",
				Hours = AFTERNOON,
				Goals = {
					{ Kind = "Talk", Label = "Convence a Claudia", Amount = 1, NPC = "Claudia" },
				},
				Scene = {
					Pages = {
						"Una tarde libre. Ya. ¿Y quién se queda al mando? ¿Ellos?",
						"(Al fondo se cae una caja. Alguien dice «no ha sido nada».)",
					},
					Replies = {
						{
							Label = "Una hora. Yo me quedo con ellos",
							Pages = { "Una hora. Sesenta minutos. Los contaré desde la silla." },
						},
						{
							Label = "Amelia ya le ha servido el café",
							Pages = {
								"¿Ya? …Tirar un café es tirar dinero. Una hora. Ni un minuto más.",
							},
						},
						{
							Label = "Madeline descansó y el pueblo sigue en pie",
							Pages = { "Madeline no tiene a Curly. …Está bien. Una hora." },
						},
					},
				},
			},
			{
				Hint = "Moe está con las cajas, a la derecha del Mercado.",
				Hours = AFTERNOON,
				Stage = RESTING,
				With = { MOE, LARRY, CURLY },
				Goals = {
					{ Kind = "Talk", Label = "Ayuda a Moe con las cajas", Amount = 1, NPC = "Moe" },
				},
				Scene = {
					Pages = {
						"¡Las pesadas arriba! ¡No, abajo! ¡Con la jefa mirando me sale solo!",
						"(La torre de cajas se inclina un poco para escuchar.)",
					},
					Replies = {
						{
							Label = "Abajo. Lo aprendieron por las malas",
							Pages = {
								"¡Abajo! ¡Eso! ¡Ya lo decía yo! Ve con Larry, que habla solo.",
							},
						},
						{
							Label = "Respira. Una caja cada vez",
							Pages = {
								"Una. …Dos. Oye, funciona. No se lo digas a nadie. Larry te necesita más.",
							},
						},
					},
				},
			},
			{
				Hint = "Larry está a la izquierda del Mercado, con su lista.",
				Hours = AFTERNOON,
				Stage = RESTING,
				With = { MOE, LARRY, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Cuadra la lista de Larry",
						Amount = 1,
						NPC = "Larry",
					},
				},
				Scene = {
					Pages = {
						"Tomates: cuarenta y dos. Clientes: seis. Nubes: tres. Total: cincuenta y uno.",
						"No cuadra con nada. Ni siquiera conmigo.",
					},
					Replies = {
						{
							Label = "Las nubes no se venden",
							Pages = {
								"…Cuarenta y ocho. Cuadra. Me has quitado un cielo de encima.",
							},
						},
						{
							Label = "Cuenta conmigo: uno, dos…",
							Pages = {
								"Tres, cuatro… Contar en compañía es otra cosa. Ve con Curly. Está siendo generoso.",
							},
						},
					},
				},
			},
			{
				Hint = "Curly está en la calle, delante del Mercado. Se le oye.",
				Hours = AFTERNOON,
				Stage = RESTING,
				With = { MOE, LARRY, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Frena las ofertas de Curly",
						Amount = 1,
						NPC = "Curly",
					},
				},
				Scene = {
					Pages = {
						"¡Dos lechugas por una sonrisa! ¡Y si no tienes sonrisa, te presto la mía!",
						"¡Llevo vendidas catorce! ¡Y ganadas cero monedas! ¡Un éxito!",
					},
					Replies = {
						{
							Label = "Curly, eso es regalar",
							Pages = {
								"¿Seguro? Con razón venían todos tan contentos. Voy a por las lechugas.",
							},
						},
						{
							Label = "Cámbialo: compra una y llévate un chiste",
							Pages = {
								"¡Un chiste con cada lechuga! ¡Eso no se acaba nunca! ¡Eres un genio!",
							},
						},
					},
				},
			},
			{
				Hint = "La hora ha terminado. Claudia vuelve a su mostrador.",
				Hours = AFTERNOON,
				Stage = { NPC = "Claudia", Kind = "Wait", Place = "Mercado" },
				With = { MOE, LARRY, CURLY },
				Goals = {
					{
						Kind = "Talk",
						Label = "Recibe a Claudia",
						Amount = 1,
						NPC = "Claudia",
						Place = "Mercado",
					},
				},
				Scene = {
					Pages = {
						"Esa caja está torcida. Un dedo.",
						"(Los tres dejan de respirar.)",
						"No se cayó el puesto. Buen trabajo.",
					},
					Replies = {
						{
							Label = "Lo hicieron ellos",
							Pages = {
								"Ya lo sé. Son buenos chicos. Si les dices que dije eso, te cobro el doble.",
							},
						},
						{
							Label = "¿Qué tal el café?",
							Pages = {
								"Caliente. Me lo bebí sentada. …Puede que vuelva.",
								"Son buenos chicos. Si les dices que dije eso, te cobro el doble.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { ToldoMercado = 1 },
			Text = "15 gemas · 80 monedas · Toldo de mercado para tu granja",
		},
	},
}

return Claudia

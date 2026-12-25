--!strict
-- Misiones de Moe, Larry y Curly. Guion: docs/NPC_STORIES.md, fichas 15 a 17.
-- Fechas: docs/NPC_TIMELINE.md. Los tres actúan siempre juntos.

local QuestMath = require("../../Core/QuestMath")

local OPEN = { 8, 20 }
local ROOTS = { "Turnip", "Carrot", "Pumpkin" }
local FRUITS = { "Strawberry", "Tomato", "BlueberryBush", "AppleTree", "Apple" }

local MOE: QuestMath.Stage = { NPC = "Moe", Kind = "Wait", Place = "MercadoCajas" }
local LARRY: QuestMath.Stage = { NPC = "Larry", Kind = "Wait", Place = "MercadoPuesto" }
local CURLY: QuestMath.Stage = { NPC = "Curly", Kind = "Wait", Place = "MercadoCalle" }
local TRIO = { MOE, LARRY, CURLY }

local Trio: { QuestMath.Quest } = {
	{
		Id = "Trio_1",
		Title = "El caso de la pera desaparecida",
		Giver = "Larry",
		Summary = "Falta exactamente una pera. Moe ha cerrado el pasillo, Larry tiembla y Curly no suelta su carretilla.",
		Day = 25,
		Hours = { 8, 18 },
		Requires = { Quests = { "Claudia_1" } },
		Offer = {
			Pages = {
				"Cuarenta y una. Tenían que ser cuarenta y dos. Falta una pera.",
				"Moe ha cerrado el pasillo con una cuerda. Nosotros nos hemos quedado dentro.",
				"Necesito a alguien de fuera. Que sepa hacer preguntas.",
			},
			Replies = {
				{
					Label = "¿Seguro que falta una?",
					Pages = {
						"Conté siete veces. A la octava me asusté. Empieza por Moe, por favor.",
					},
				},
				{
					Label = "Que nadie salga del Mercado",
					Pages = { "Eso dijo Moe. Luego salió a por pan. Empieza por él." },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Apuntado: «ahora no». La pera seguirá sin estar." },
				},
			},
		},
		Steps = {
			{
				Hint = "Moe vigila las cajas del Mercado, de 8:00 a 20:00.",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Interroga a Moe",
						Amount = 1,
						NPC = "Moe",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Pages = {
						"¡Que nadie se mueva! ¡Circulen! ¡Las dos cosas!",
						"Yo no fui. Estaba gritándole a una lechuga. Tengo un testigo: la lechuga.",
					},
					Replies = {
						{
							Label = "¿Y dónde estaba Curly?",
							Pages = {
								"Con su carretilla. Lleva una hora quieto. ¡Una hora! ¡Curly! …Oh.",
							},
						},
						{
							Label = "¿Me muevo o circulo?",
							Pages = { "¡Sí! …Ve a ver a Curly. Está raro. Está quieto." },
						},
					},
				},
			},
			{
				Hint = "Curly está en la calle del Mercado, abrazado a una carretilla (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Interroga a Curly",
						Amount = 1,
						NPC = "Curly",
						Place = "MercadoCalle",
					},
				},
				Scene = {
					Pages = {
						"¿Pera? ¿Qué pera? Yo no sujeto nada. Es un abrazo.",
						"Ramona está muy sensible hoy. No mires la rueda.",
					},
					Replies = {
						{
							Label = "¿Qué le pasa a la rueda?",
							Pages = {
								"¡Nada! ¡Nada de nada! ¿Quién ha dicho rueda? ¡No la mires!",
							},
						},
						{
							Label = "Suelta a Ramona un momento",
							Pages = {
								"¡No! Digo… Si la suelto, se va. Siempre se va a la izquierda.",
							},
						},
					},
				},
			},
			{
				Hint = "Ramona está junto a Curly. Mira la rueda (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Event",
						Event = "Pera",
						Label = "Mira la rueda de Ramona",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Lleva algo de madera a Juan, en la Ferretería. La madera sale de los árboles.",
				Goals = {
					{ Kind = "Own", Label = "Consigue madera", Amount = 2, Items = { "Wood" } },
					{
						Kind = "Talk",
						Label = "Pide a Juan un taco de madera",
						Amount = 1,
						NPC = "Juan",
					},
				},
				Scene = {
					Take = { Items = { "Wood" }, Amount = 2 },
					Pages = {
						"Un taco para una rueda. ¿Qué la sujeta ahora?",
					},
					Replies = {
						{
							Label = "Una pera",
							Pages = {
								"(Se queda mirándote cuatro segundos.) …Toma. Date prisa.",
							},
						},
						{
							Label = "Prefiero no decirlo",
							Pages = { "Es Curly, entonces. Toma. Dos centímetros exactos." },
						},
					},
				},
			},
			{
				Hint = "Cambia la pera por el taco. Curly está en la calle del Mercado (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva el taco a Curly",
						Amount = 1,
						NPC = "Curly",
						Place = "MercadoCalle",
					},
				},
				Scene = {
					Pages = {
						"¡Encaja! Perdón, pera. Has sido muy valiente.",
						"@Larry Cuarenta y dos. (Se sienta en el suelo.)",
						"@Moe ¡Lo sabía! ¡Lo sabía desde el principio! ¿Quién ha sido?",
					},
					Replies = {
						{
							Label = "La pera confesó",
							Pages = {
								"@Moe ¡Siempre confiesan! Claudia la quiere para tarta. ¡Pasillo abierto!",
							},
						},
						{
							Label = "Curly solo cuidaba de Ramona",
							Pages = {
								"…Gracias. Nadie lo dice así de bien. Mañana ven. Tengo una idea.",
							},
						},
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "Curly dice que mañana habrá una sorpresa en el Mercado.",
				Hint = "Curly te espera en la calle del Mercado, con las manos detrás (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Descubre la sorpresa",
						Amount = 1,
						NPC = "Curly",
						Place = "MercadoCalle",
					},
				},
				Scene = {
					Pages = {
						"¡Mira! Le pinté una cara al taco. Es la pera. Sonríe.",
						"@Larry Hice otro igual, para ti. Está apuntado como «insignia».",
						"@Moe ¡Por la autoridad que me he dado yo: Inspección de Ruedas! ¡El cargo es tuyo!",
					},
					Replies = {
						{
							Label = "Lo llevaré con honor",
							Pages = { "¡Un aplauso! Moe, aplaude. Larry, apunta el aplauso." },
						},
						{
							Label = "¿Tiene sueldo?",
							Pages = {
								"@Moe Tiene fruta. ¡Y madera! Es más de lo que tiene Curly.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 50,
			Gems = 10,
			Keepsakes = { TacoPera = 1 },
			Items = { Wood = 6, Apple = 4 },
			Text = "10 gemas · 50 monedas · 6 madera · 4 manzanas · Taco con cara de pera para tu casa",
		},
	},
	{
		Id = "Trio_2",
		Title = "¡Ramona anda suelta!",
		Giver = "Curly",
		Summary = "Curly soltó a Ramona un segundo para mirar una mariposa. Va cargada de fruta, camino de tu granja.",
		Day = 52,
		Hours = { 8, 17 },
		Requires = { Quests = { "Trio_1" } },
		Offer = {
			Pages = {
				"¡Se ha ido! ¡Ramona! ¡La solté un segundo para mirar una mariposa!",
				"¡Iba cargada de fruta! ¡Cruzó la plaza hacia tu granja!",
				"Claudia vuelve pronto. ¿Me ayudas? ¿Por favor? ¿Por Ramona?",
			},
			Replies = {
				{
					Label = "¿Era bonita la mariposa?",
					Pages = { "¡Preciosa! ¡Azul! …¡Ese no es el tema! ¡Sigue la fruta!" },
				},
				{
					Label = "¡Por Ramona!",
					Pages = {
						"¡Por Ramona! ¡Sigue la fruta! ¡Yo voy por la izquierda, como ella!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Vale. Yo grito su nombre un rato más." },
				},
			},
		},
		Steps = {
			{
				Hint = "La fruta cayó por la plaza, el puente del este y la entrada del pueblo.",
				Goals = {
					{
						Kind = "Event",
						Event = "Rastro1",
						Label = "Recoge la fruta de la plaza",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Rastro2",
						Label = "Recoge la fruta del puente",
						Amount = 1,
					},
					{
						Kind = "Event",
						Event = "Rastro3",
						Label = "Recoge la fruta de la entrada",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Las marcas de la rueda siguen por el camino hacia tu granja. Tiran a la izquierda.",
				Goals = {
					{
						Kind = "Event",
						Event = "Atrapada",
						Label = "Atrapa a Ramona en el camino",
						Amount = 1,
					},
				},
			},
			{
				Hint = "Curly llega corriendo por el camino, sin aire (8:00 a 20:00).",
				Hours = OPEN,
				Stage = {
					NPC = "Curly",
					Kind = "Wait",
					Place = "CaminoMedio",
					From = "CaminoPueblo",
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Devuelve a Ramona a Curly",
						Amount = 1,
						NPC = "Curly",
						Place = "CaminoMedio",
					},
				},
				Scene = {
					Choice = "Excusa",
					Pages = {
						"¡Ramona! No me mires así. …No, sí. Mírame así. Me lo merezco.",
						"Cuando me la dieron ya era vieja. Nadie la quería. Yo entonces era nuevo aquí. Nos entendimos.",
						"¿Qué le decimos a Claudia?",
					},
					Replies = {
						{
							Label = "Que Ramona necesitaba ejercicio",
							Pages = { "¡Eso! ¡Vida sana! Voy delante a ensayarlo." },
						},
						{
							Label = "La verdad, pero despacio",
							Pages = { "¿Cómo de despacio? …Muy despacio. Vale. Voy empezando." },
						},
						{
							Label = "Que la probábamos cuesta abajo",
							Pages = {
								"¡Una prueba técnica! ¡Qué bien suena! ¿Qué es técnica?",
							},
						},
					},
				},
			},
			{
				Hint = "Moe está con las cajas del Mercado, sin voz (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Tranquiliza a Moe",
						Amount = 1,
						NPC = "Moe",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Pages = {
						"¡«A tu otra izquierda», le grité! ¡Tres veces! ¡Solo tiene dos!",
						"…Oye. Bajito. Si Curly no estuviera, esto sería un trabajo normal. Qué horror.",
					},
					Replies = {
						{
							Label = "Díselo a él",
							Pages = {
								"¿Yo? ¡Jamás! …Le guardaré la manzana grande. Que lo entienda solo.",
							},
						},
						{
							Label = "Tu secreto está a salvo",
							Pages = { "¿Qué secreto? ¡Yo no he dicho nada! ¡Circulen!" },
						},
					},
				},
			},
			{
				Hint = "Claudia ha vuelto al mostrador. Ha contado la fruta con la mirada.",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Da la cara ante Claudia",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Recall = {
						Choice = "Excusa",
						Pages = {
							[1] = {
								"Curly dice que la carretilla necesitaba ejercicio. Lo ha dicho muy serio.",
							},
							[2] = { "Curly me lo está contando muy despacio. Va por la mariposa." },
							[3] = { "Una prueba técnica cuesta abajo. El pueblo es llano." },
						},
					},
					Pages = {
						"Faltan tres manzanas y sobra una mariposa.",
						"Le pedí a Sara que mirara esa rueda. Dice que nació torcida. Se queda así.",
					},
					Replies = {
						{
							Label = "Curly la quiere mucho",
							Pages = {
								"Ya. ¿Por qué crees que nunca le compré otra? …No lo repitas.",
							},
						},
						{
							Label = "¿Va a descontar las manzanas?",
							Pages = {
								"A la mariposa. Toma, por la carrera. Y por no mentir demasiado.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 70,
			Gems = 10,
			Keepsakes = {},
			Items = { Apple = 8, WildBerry = 4 },
			Text = "10 gemas · 70 monedas · 8 manzanas · 4 bayas · Ramona, de vuelta en el Mercado",
		},
	},
	{
		Id = "Trio_3",
		Title = "El festival de las ofertas locas",
		Giver = "Moe",
		Summary = "Idea de Curly, dirección de Moe y miedo de Larry: un día de ofertas para sorprender a Claudia.",
		Day = 79,
		Hours = { 8, 16 },
		Requires = { Quests = { "Trio_2" } },
		Offer = {
			Pages = {
				"¡Atención! ¡Día de Ofertas Locas! Idea: Curly. Dirección: yo. Miedo: Larry.",
				"Claudia no sabe nada. Es una sorpresa. O un desastre. Depende de la fruta.",
				"Necesitamos cosecha de tu granja. ¡De la buena!",
			},
			Replies = {
				{
					Label = "¿Cómo de locas son las ofertas?",
					Pages = {
						"Larry leyó la lista y tuvo que contar ovejas. ¡Raíces y frutas! ¡Corre!",
					},
				},
				{
					Label = "Cuenten con mi granja",
					Pages = { "¡Contamos! ¡Larry, cuenta! ¡Raíces y frutas! ¡Corre!" },
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "¡Se aplaza la locura! ¡Curly, baja de ahí!" },
				},
			},
		},
		Steps = {
			{
				Hint = "Lleva cosecha variada a Moe, en las cajas del Mercado (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Own",
						Label = "Trae nabos, zanahorias o calabazas",
						Amount = 3,
						Items = ROOTS,
					},
					{ Kind = "Own", Label = "Trae fruta de tu granja", Amount = 3, Items = FRUITS },
					{
						Kind = "Talk",
						Label = "Entrega la cosecha a Moe",
						Amount = 1,
						NPC = "Moe",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Take = { Items = ROOTS, Amount = 3 },
					Pages = {
						"¡Qué colores! ¡Curly, el cartel! ¡Larry, respira!",
						"@Larry «Compre una y pague media». ¿Media qué, Curly? ¿Media QUÉ?",
					},
					Replies = {
						{
							Label = "Media sonrisa",
							Take = { Items = FRUITS, Amount = 3 },
							Pages = {
								"@Curly ¡Eso! ¡Lo entendió! ¡Ahí viene el primer cliente! ¡Todos naturales!",
							},
						},
						{
							Label = "Larry, quédate conmigo",
							Take = { Items = FRUITS, Amount = 3 },
							Pages = {
								"@Larry Vale. Contigo cuadro mejor. …Ahí viene un cliente. Ay.",
							},
						},
					},
				},
			},
			{
				Hint = "Lucien mira las ofertas con una ceja levantada (8:00 a 20:00).",
				Hours = OPEN,
				Stage = {
					NPC = "Lucien",
					Kind = "Wait",
					Place = "ClienteMercado",
					From = "PlazaEste",
				},
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Atiende a Lucien",
						Amount = 1,
						NPC = "Lucien",
						Place = "ClienteMercado",
					},
				},
				Scene = {
					Pages = {
						"¿Quién combinó el naranja de esa zanahoria con ese cartel? Es… valiente.",
						"Convénceme.",
					},
					Replies = {
						{
							Label = "El chiste de Curly",
							Pages = {
								"¿Qué hace un nabo en una sastrería? …¿Tomarse medidas? (Llora de risa.) Me llevo tres.",
							},
						},
						{
							Label = "La voz de mando de Moe",
							Pages = { "¡A la orden! (Compra dos.) …¿Por qué he comprado dos?" },
						},
						{
							Label = "Los datos exactos de Larry",
							Pages = {
								"¿El 94 % de los tomates combina con mi chaqueta? Eso no es un dato. Es poesía. Dos.",
							},
						},
					},
				},
			},
			{
				Hint = "Chen Bao ha dejado el horno solo un minuto (8:00 a 20:00).",
				Hours = OPEN,
				Stage = {
					NPC = "ChenBao",
					Kind = "Wait",
					Place = "ClienteMercado",
					From = "PlazaOeste",
				},
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Atiende a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
						Place = "ClienteMercado",
					},
				},
				Scene = {
					Pages = {
						"¡Ofertas! ¡LOCAS! ¡Tengo un pan en el horno y dos minutos! ¡Sorpréndeme!",
					},
					Replies = {
						{
							Label = "El chiste de Curly",
							Pages = {
								"¿Que la manzana estaba «en su punto y coma»? ¡No lo entiendo! ¡Me llevo cinco!",
							},
						},
						{
							Label = "La voz de mando de Moe",
							Pages = { "¡SÍ, SEÑOR! ¡Me llevo cinco! ¡Qué bien se obedece!" },
						},
						{
							Label = "Los datos exactos de Larry",
							Pages = {
								"¡¿Ciento doce tartas al año?! ¡Son pocas! ¡Me llevo cinco!",
							},
						},
					},
				},
			},
			{
				Hint = "Víctor lleva un rato en la cola. No ha dicho nada (8:00 a 20:00).",
				Hours = OPEN,
				Stage = {
					NPC = "Victor",
					Kind = "Wait",
					Place = "ClienteMercado",
					From = "PlazaEste",
				},
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Atiende a Víctor",
						Amount = 1,
						NPC = "Victor",
						Place = "ClienteMercado",
					},
				},
				Scene = {
					Pages = {
						"Hola. Mucha gente. (Mira al suelo. Mira la última caja.)",
					},
					Replies = {
						{
							Label = "Ofrecérsela sin decir nada",
							Pages = { "…Gracias. Es la mejor oferta. (Se lleva la caja entera.)" },
						},
						{
							Label = "Contarle el chiste, bajito",
							Pages = {
								"(Se ríe. Muy poco. Curly se seca una lágrima.) Me la llevo. Para las gallinas y para mí.",
							},
						},
					},
				},
			},
			{
				Hint = "No queda ni una fruta. Y Claudia lo ha visto todo (8:00 a 20:00).",
				Hours = OPEN,
				With = TRIO,
				Goals = {
					{
						Kind = "Talk",
						Label = "Cierra el festival con Moe",
						Amount = 1,
						NPC = "Moe",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Pages = {
						"@Claudia ¿Quién ha vendido hasta la última fruta? …Mañana lo hablamos. Bien hecho.",
						"@Larry Cuadra. No sé cómo. Pero cuadra.",
						"Me quejo todo el día de estos dos. No cambiaría este equipo por nada.",
					},
					Replies = {
						{
							Label = "¿Ni por un ascenso?",
							Pages = {
								"…¿Hay un ascenso? No. ¡No! Por nada. Y tú también eres del equipo.",
							},
						},
						{
							Label = "Te han oído los dos",
							Pages = {
								"@Curly ¡Abrazo! ¡Moe, ven! …Corre muy rápido cuando quiere.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 200,
			Gems = 15,
			Keepsakes = { BanderinesMercado = 1 },
			Text = "15 gemas · 200 monedas · Banderines de mercado para tu granja",
		},
	},
}

return Trio

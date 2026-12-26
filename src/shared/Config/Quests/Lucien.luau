--!strict
-- Misiones de Lucien. Guion: docs/NPC_STORIES.md, ficha 08. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 20 }

local FITTING: QuestMath.Stage = { NPC = "Lucas", Kind = "Wait", Place = "SastreriaProbador" }
local TAILOR: QuestMath.Stage = { NPC = "Lucien", Kind = "Wait", Place = "Sastreria" }

local Lucien: { QuestMath.Quest } = {
	{
		Id = "Lucien_1",
		Title = "Operación: vestir a Lucas",
		Giver = "Lucien",
		Summary = "Lucas lleva la misma camisa desde que llegó. Lucien lo considera una emergencia.",
		Day = 39,
		Hours = { 8, 16 },
		Requires = { Quests = { "Lucas_1" } },
		Offer = {
			Pages = {
				"Tu amigo Lucas pasó ayer por delante de mi escaparate. Con ESA camisa.",
				"Tiene un agujero. El agujero tiene una mancha. La mancha tiene nombre, seguro.",
				"Nadie se resiste a mi taller. Pero necesito a alguien que lo empuje. ¿Me ayudas?",
			},
			Replies = {
				{
					Label = "Será un honor empujarlo",
					Pages = {
						"Así se habla. Consulta antes a Mia. Toda operación necesita inteligencia.",
					},
				},
				{
					Label = "La mancha se llama Gertrudis",
					Pages = {
						"…Lo sabía. Habla con Mia. Ella conoce los puntos débiles del enemigo.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Cada hora que pasa, el agujero crece. Tú sabrás." },
				},
			},
		},
		Steps = {
			{
				Hint = "Mia está por la granja, de 6:00 a 22:00.",
				Hours = { 6, 22 },
				Goals = {
					{ Kind = "Talk", Label = "Pide consejo a Mia", Amount = 1, NPC = "Mia" },
				},
				Scene = {
					Pages = {
						"¿Vestir a LUCAS? ¿Con botones y todo? ¡Necesito verlo!",
						"No le digas «elegante». Sale corriendo. Dile «resistente». Con eso cae.",
					},
					Replies = {
						{
							Label = "Resistente. Entendido",
							Pages = { "Y si falla, pan. El pan no falla nunca." },
						},
						{
							Label = "¿Quieres mirar por la ventana?",
							Pages = {
								"¡Ya tengo elegida la ventana! ¡Y una manzana para el rato!",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas trabaja en la granja y pasa la tarde en la Ferretería (6:00 a 22:00).",
				Hours = { 6, 22 },
				Goals = {
					{ Kind = "Talk", Label = "Convence a Lucas", Amount = 1, NPC = "Lucas" },
				},
				Scene = {
					Choice = "Cebo",
					Pages = {
						"¿A la Sastrería? ¿Yo? Esta camisa está perfecta. Tiene ventilación.",
						"¿Qué tramas? Esa cara la conozco. Es la cara de Mia.",
					},
					Replies = {
						{
							Label = "Tiene tela que no se rompe",
							Pages = {
								"¿Que no se…? Mm. Voy a mirar. Solo a mirar. La toco y me voy.",
							},
						},
						{
							Label = "Hay pan de Chen Bao",
							Pages = {
								"¿Del de corteza? …Entro, como y salgo. Nadie me mide nada.",
							},
						},
						{
							Label = "Mia quiere verte con botones",
							Pages = {
								"Lo sabía. ¿Y si voy, se calla lo del fantasma? …Trato hecho.",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas está en la Sastrería, muy tieso, al sureste de la plaza (8:00 a 20:00).",
				Hours = DAYTIME,
				Stage = FITTING,
				With = { TAILOR },
				Goals = {
					{
						Kind = "Talk",
						Label = "Calma a Lucas",
						Amount = 1,
						NPC = "Lucas",
						Place = "SastreriaProbador",
					},
				},
				Scene = {
					Pages = {
						"Si esta cosa tiene volantes, salgo por la ventana.",
						"@Lucien ¿Volantes? Por favor. Son CASCADAS.",
					},
					Replies = {
						{
							Label = "Pruébate la elegante. Un segundo",
							Pages = {
								"Un segundo. Lo cuento yo. …Uno. Ya. ¿Por qué tiene plumas?",
							},
						},
						{
							Label = "Lucien, hazle algo con bolsillos",
							Pages = {
								"Eso. Bolsillos. ¿Ves? Tú sí sabes de moda. ¿Y estas plumas qué son?",
							},
						},
						{
							Label = "Mia ya viene con la cámara",
							Pages = {
								"¡¿Qué cámara?! ¡Quítame esto! ¡No, por la cabeza no! ¿Son PLUMAS?",
							},
						},
					},
				},
			},
			{
				Hint = "La capa de plumas ha sido un error. Habla con Lucien (8:00 a 20:00).",
				Hours = DAYTIME,
				Stage = TAILOR,
				With = { FITTING },
				Goals = {
					{
						Kind = "Talk",
						Label = "Elige otro diseño con Lucien",
						Amount = 1,
						NPC = "Lucien",
						Place = "Sastreria",
					},
				},
				Scene = {
					Choice = "Diseno",
					Pages = {
						"Parece un pavo que ha perdido una apuesta. …De acuerdo. Lo admito.",
						"He cosido para mí, no para él. ¿Qué necesita un hombre que lleva clavos en la boca?",
					},
					Replies = {
						{
							Label = "Bolsillos reforzados para los clavos",
							Pages = {
								"Doble costura. Forro de lona. (Ya no presume. Cose rápido y en silencio.)",
							},
						},
						{
							Label = "Codos que aguanten una caída",
							Pages = {
								"Coderas de cuero. Se cae mucho, ¿verdad? (Ya no presume. Cose en silencio.)",
							},
						},
						{
							Label = "Un gancho para colgarla",
							Pages = {
								"En casa tiene un gancho, dices. …Qué buen detalle. (Cose, y no presume.)",
							},
						},
					},
				},
			},
			{
				Hint = "Lucas se está mirando al espejo. Dice que no (8:00 a 20:00).",
				Hours = DAYTIME,
				Stage = FITTING,
				With = { TAILOR },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Lucas qué tal",
						Amount = 1,
						NPC = "Lucas",
						Place = "SastreriaProbador",
					},
				},
				Scene = {
					Recall = {
						Choice = "Diseno",
						Pages = {
							{ "Tiene un bolsillo para cada clase de clavo. ¿Cómo lo ha sabido?" },
							{ "Me he tirado al suelo dos veces, por probar. Los codos, nuevos." },
							{ "Tiene un ganchito cosido. Para mi gancho. El de casa." },
						},
					},
					Pages = {
						"Oye… esto sí sirve.",
						"@Lucien (De espaldas.) Es una prenda correcta. Nada más. Se me ha metido un hilo en el ojo.",
					},
					Replies = {
						{
							Label = "Te queda muy bien, Lucas",
							Pages = {
								"Ya. Bueno. No se lo cuentes a Mia. …¿Eso de la ventana es una manzana?",
							},
						},
						{
							Label = "¿Y la capa de plumas?",
							Pages = { "Para ti. Con mi bendición. Ponla lejos de mí. Muy lejos." },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { ManiquiPlumas = 1 },
			Text = "10 gemas · 60 monedas · Maniquí con la capa de plumas para tu casa",
		},
	},
	{
		Id = "Lucien_2",
		Title = "Tintes del valle",
		Giver = "Lucien",
		Summary = "Lucien prepara la colección «Colores del Valle». Los colores están en tu huerto.",
		Day = 58,
		Hours = { 8, 18 },
		Requires = { Quests = { "Lucien_1" } },
		Offer = {
			Pages = {
				"He tenido una visión. Una colección entera. «Colores del Valle».",
				"Nada de tintes de bote. Quiero el azul de un arándano enfadado. El rojo de un tomate feliz.",
				"Y un dorado. Cálido. Zanahoria, calabaza… Tú pones el huerto. Yo, el genio.",
			},
			Replies = {
				{
					Label = "Te traigo el arcoíris",
					Pages = {
						"Tres colores. No exageremos. El arcoíris nunca ha sabido combinar.",
					},
				},
				{
					Label = "¿Cómo se enfada un arándano?",
					Pages = {
						"Espera a exprimirlo y verás. Tres de azul, tres de rojo y dos de dorado.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "El genio aguarda. Mirando por la ventana. De perfil." },
				},
			},
		},
		Steps = {
			{
				Hint = "Azul: arándanos. Rojo: fresas o tomates. Dorado: zanahorias o calabazas.",
				Chain = true,
				Goals = {
					{
						Kind = "Own",
						Label = "Trae arándanos",
						Amount = 3,
						Items = { "BlueberryBush" },
					},
					{
						Kind = "Own",
						Label = "Trae fresas o tomates",
						Amount = 3,
						Items = { "Strawberry", "Tomato" },
					},
					{
						Kind = "Own",
						Label = "Trae zanahorias o calabazas",
						Amount = 2,
						Items = { "Carrot", "Pumpkin" },
					},
					{
						Kind = "Talk",
						Label = "Lleva los colores a Lucien",
						Amount = 1,
						NPC = "Lucien",
					},
				},
				Scene = {
					Take = { Items = { "BlueberryBush" }, Amount = 3 },
					Pages = {
						"¡Mira este azul! ¡Está furioso! ¡Es perfecto!",
						"(Remueve tres cubos a la vez. Tiene una fresa en el pelo. No lo sabe.)",
					},
					Replies = {
						{
							Label = "Tienes una fresa en el pelo",
							Take = { Items = { "Strawberry", "Tomato" }, Amount = 3 },
							Pages = { "¿Dónde? …Déjala. Combina con mis mejillas." },
						},
						{
							Label = "(No decir nada de la fresa)",
							Take = { Items = { "Strawberry", "Tomato" }, Amount = 3 },
							Pages = { "¿De qué te ríes? ¿Del cubo? El cubo es muy serio." },
						},
					},
				},
			},
			{
				Hint = "Lucien necesita que elijas la primera pieza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Elige la primera pieza",
						Amount = 1,
						NPC = "Lucien",
					},
				},
				Scene = {
					Take = { Items = { "Carrot", "Pumpkin" }, Amount = 2 },
					Choice = "Paleta",
					Pages = {
						"Los tres colores están listos. Uno abrirá la colección. En el escaparate.",
						"Tu huerto, tu decisión. Y tu título.",
					},
					Replies = {
						{
							Label = "Azul: «Medianoche con arándanos»",
							Pages = {
								"Misterioso. Un poco pegajoso. Vuelve mañana, coseré toda la noche.",
							},
						},
						{
							Label = "Rojo: «Tomate con carácter»",
							Pages = {
								"¡Atrevido! Claudia va a mirar dos veces. Vuelve mañana y lo verás.",
							},
						},
						{
							Label = "Dorado: «Las cinco de la tarde»",
							Pages = {
								"…Esa es la luz de mi ventana. ¿Cómo lo sabías? Vuelve mañana.",
							},
						},
					},
				},
			},
			{
				WaitDays = 1,
				RestHint = "En la Sastrería hay luz. Se oye una máquina de coser, y a alguien que tararea.",
				Hint = "La pieza ya está expuesta delante de la Sastrería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira la pieza con Lucien",
						Amount = 1,
						NPC = "Lucien",
					},
				},
				Scene = {
					Pages = {
						"Siéntate. Aún me falta un dobladillo. …Oye. ¿Te cuento lo de las tres mangas?",
						"Mi primera chaqueta. Tres. La llamé «vanguardia». Se rio toda la calle.",
						"Ese día casi cierro el taller. Cosía solo. Nadie que dijera: «Lucien, cuenta las mangas».",
					},
					Replies = {
						{
							Label = "Yo te las cuento: una, dos. Perfecta",
							Pages = {
								"(Se ríe sin posar.) Coso mejor con compañía. No lo repitas. O sí. Pero bien dicho.",
							},
						},
						{
							Label = "¿Aún tienes la de tres mangas?",
							Pages = {
								"En el fondo del armario. Alguna noche me la pongo. Es comodísima. Qué vergüenza.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 100,
			Gems = 10,
			Keepsakes = { TapizValle = 1 },
			Text = "10 gemas · 100 monedas · Tapiz «Colores del Valle» para tu casa · Tu pieza, expuesta",
		},
	},
	{
		Id = "Lucien_3",
		Title = "El misterio de la tela burdeos",
		Giver = "Lucien",
		Summary = "Ha desaparecido un rollo de tela burdeos. Lucien ya tiene culpable. Le faltan las pruebas.",
		Day = 75,
		Hours = { 9, 17 },
		Requires = { Quests = { "Lucien_2", "Claudia_2", "Nicolas_2" } },
		Offer = {
			Pages = {
				"Cierra la puerta. No hay puerta. Da igual. ¡Me han ROBADO!",
				"Un rollo de burdeos. El bueno. El que se mira y uno se vuelve mejor persona.",
				"Y sé quién ha sido. Una mujer. Con peras. Que me cobra el DOBLE.",
			},
			Replies = {
				{
					Label = "Busquemos pistas antes",
					Pages = {
						"Tú, la lupa. Yo, el drama. Hay un hilo en la entrada. Míralo. Yo no puedo.",
					},
				},
				{
					Label = "¡Que confiese la de las peras!",
					Pages = {
						"¡Por fin alguien me entiende! …Pero mira el hilo de la entrada. Por las formas.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Me quedaré aquí. Pálido. Junto al hueco que dejó." },
				},
			},
		},
		Steps = {
			{
				Hint = "Hay un hilo burdeos delante de la Sastrería.",
				Goals = {
					{
						Kind = "Event",
						Event = "Hilo1",
						Label = "Examina el hilo de la entrada",
						Amount = 1,
						Place = "Sastreria",
					},
				},
			},
			{
				Hint = "La sospechosa está en el Mercado, al norte de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Interroga a la Sra. Claudia",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Pages = {
						"¿Que yo QUÉ? ¿Para qué quiero yo un rollo de tela? ¿Para vestir a los nabos?",
						"Las peras las cobro al doble porque me dijo «el burdeos le disimula el carácter».",
					},
					Replies = {
						{
							Label = "Creo que era un piropo",
							Pages = {
								"Pues que aprenda a hacerlos. …Un hilo de esos pasó por aquí. Pregunta a Curly.",
							},
						},
						{
							Label = "¿Los nabos llevarían chaleco?",
							Pages = {
								"Los nabos, no. Los puerros, quizá. …Curly traía un hilo en la rueda. Ve.",
							},
						},
					},
				},
			},
			{
				Hint = "Curly está junto a las cajas del Mercado (8:00 a 20:00).",
				Hours = DAYTIME,
				Stage = { NPC = "Curly", Kind = "Wait", Place = "MercadoCajas" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Revisa la rueda con Curly",
						Amount = 1,
						NPC = "Curly",
						Place = "MercadoCajas",
					},
				},
				Scene = {
					Pages = {
						"¡Ramona es inocente! ¡Tiene coartada! ¡Estaba conmigo!",
						"¡Pero mira, lleva un hilo rojo en la rueda! ¡Muy elegante! ¡Viene del Teatro!",
					},
					Replies = {
						{
							Label = "Ramona queda libre",
							Pages = {
								"¡LIBRE! ¡Lo celebraremos con aceite! ¡Sigue el hilo, sigue!",
							},
						},
						{
							Label = "Le queda bien el burdeos",
							Pages = {
								"¿A que sí? ¡Le realza los clavos! ¡El hilo va hacia el Teatro!",
							},
						},
					},
				},
			},
			{
				Hint = "El hilo cruza la esquina de la plaza, delante del Teatro.",
				Goals = {
					{
						Kind = "Event",
						Event = "Hilo2",
						Label = "Sigue el hilo hasta el Teatro",
						Amount = 1,
						Place = "TeatroFrente",
					},
				},
			},
			{
				Hint = "Nicolás está delante del Teatro, y muy bien envuelto (9:00 a 23:00).",
				Hours = { 9, 23 },
				Stage = { NPC = "Nicolas", Kind = "Wait", Place = "TeatroFrente" },
				Goals = {
					{
						Kind = "Talk",
						Label = "Pregunta a Nicolás por la bolsa",
						Amount = 1,
						NPC = "Nicolas",
						Place = "TeatroFrente",
					},
				},
				Scene = {
					Pages = {
						"¿La bolsa de Lucien? Sí, la recogí ayer. Mi traje pesa muchísimo hoy. Y no tiene mangas.",
						"…No tiene nada. Es un rollo. Llevo todo el día ensayando con un rollo de tela.",
					},
					Replies = {
						{
							Label = "¿No notaste nada raro?",
							Pages = {
								"Que me quedaba largo. Pensé: «Es alta costura». Toma, toma. Qué bochorno.",
							},
						},
						{
							Label = "Lucien cree que fue un robo",
							Pages = {
								"¿Lloró? ¿De perfil? Dile que lo siento. Y que el rollo tiene muy buena voz.",
							},
						},
					},
				},
			},
			{
				Hint = "Devuelve el rollo a la Sastrería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Devuelve la tela a Lucien",
						Amount = 1,
						NPC = "Lucien",
					},
				},
				Scene = {
					Pages = {
						"¡MI BURDEOS! ¿Nicolás? ¿Cambió las bolsas? …Entonces Claudia no… Oh. Oh, no.",
						"(Algo cae del rollo. Un pañuelo a medio coser, con una pera bordada en la esquina.)",
						"No has visto nada. Era para ella. Para hacer las paces. Se me da mejor coser que hablar.",
					},
					Replies = {
						{
							Label = "Termínalo. Se lo llevo yo",
							Pages = {
								"Tres puntadas. …Ya. Dile que no es un disfraz para su carácter. Es al revés.",
							},
						},
						{
							Label = "La pera es un gran detalle",
							Pages = {
								"Me costó seis intentos. Una parecía Juan. Llévaselo tú, que a mí me cobra la entrada.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva el pañuelo a Claudia, en el Mercado.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Entrega el pañuelo a Claudia",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Pages = {
						"¿Un pañuelo? ¿Con una pera? (Lo dobla. Lo desdobla. Lo vuelve a doblar.)",
						"Las puntadas son rectas. …Dile a ese presumido que las peras vuelven a su precio.",
						"Los lunes. Solo los lunes. No soy de piedra, pero casi.",
					},
					Replies = {
						{
							Label = "Le queda muy bien",
							Pages = {
								"Ya lo sé. (Se lo ata al cuello.) Pero dilo delante de Moe, que tome nota.",
							},
						},
						{
							Label = "¿Eso es una tregua?",
							Pages = {
								"Es un descuento. Que para mí es más serio que una tregua.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 100,
			Gems = 15,
			Keepsakes = { EspejoSastre = 1 },
			Text = "15 gemas · 100 monedas · Espejo de sastre para tu casa",
		},
	},
}

return Lucien

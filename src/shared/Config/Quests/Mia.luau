--!strict
-- Misiones de Mia. Guion: docs/NPC_STORIES.md, ficha 01.

local QuestMath = require("../../Core/QuestMath")
local RepairConfig = require("../RepairConfig")

local FRUIT = { "Apple", "AppleTree", "WildBerry", "BlueberryBush" }
local CROPS = { "Turnip", "Carrot", "Strawberry", "Tomato", "Pumpkin" }
local HARVEST = {
	"Apple",
	"AppleTree",
	"WildBerry",
	"BlueberryBush",
	"Turnip",
	"Carrot",
	"Strawberry",
	"Tomato",
	"Pumpkin",
}

local APPLES = { "Apple", "AppleTree" }
local ISLAND_BRIDGE = RepairConfig.Structures.Puente_3
-- Los obstáculos entre los campos y el Puente de la Isla
local ISLAND_DEBRIS =
	{ "Ramas_3", "Piedra_4", "Maleza_5", "Tronco_2", "Ramas_4", "Hojas_4", "Maleza_3" }

-- Una menos de las que se cargan: Mia puede quedarse una manzana por el camino
local SOLD: QuestMath.Goal = {
	Kind = "Sell",
	Label = "Vende la cosecha en el Mercado",
	Amount = 5,
	Place = "Mercado",
}

local Mia: { QuestMath.Quest } = {
	{
		Id = "Mia_1",
		Title = "La revancha de la inspectora",
		Giver = "Mia",
		Summary = "Mia quiere llevarle a la Sra. Claudia la primera gran cosecha. Sin un solo mordisco.",
		Day = 1,
		Requires = { Cleared = 1 },
		Offer = {
			Pages = {
				"¿Te cuento algo? Mi abuelo me nombró inspectora de manzanas. Perdí el puesto el primer día.",
				"Las mordí todas. ¡Había que comprobar si estaban dulces!",
				"Quiero mi revancha: llevarle a la Sra. Claudia nuestra primera gran cosecha. Entera.",
			},
			Replies = {
				{
					Label = "Cuenta conmigo, inspectora",
					Pages = {
						"¡Sí! Tres frutas, tres cultivos y a la canasta. Yo vigilo… sin morder.",
					},
				},
				{
					Label = "¿Y a ti quién te vigila?",
					Pages = {
						"Tú. Por eso te necesito. Tres frutas, tres cultivos y ni un mordisco.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = {
						"Sin prisa. Las manzanas no se van a ningún lado. Creo.",
					},
				},
			},
		},
		Steps = {
			{
				Hint = "La fruta sale de los manzanos y arbustos. Los cultivos, de tus parcelas.",
				Goals = {
					{ Kind = "Own", Label = "Reúne fruta", Amount = 3, Items = FRUIT },
					{ Kind = "Own", Label = "Reúne cultivos", Amount = 3, Items = CROPS },
				},
			},
			{
				Hint = "Pon la cosecha en la canasta de la mesa de carga.",
				Follow = "Mia",
				SkipWhen = SOLD,
				Goals = {
					{
						Kind = "Cargo",
						Label = "Llena la canasta",
						Amount = 6,
						Items = HARVEST,
						Place = "MesaCarga",
					},
				},
			},
			{
				Hint = "Mia quiere revisar la canasta antes de salir.",
				SkipWhen = SOLD,
				Goals = { { Kind = "Talk", Label = "Habla con Mia", Amount = 1, NPC = "Mia" } },
				Scene = {
					Choice = "Manzana",
					Pages = {
						"¿Todas enteras? Qué profesional… aunque esa roja de arriba me está mirando raro.",
					},
					Replies = {
						{
							Label = "Ni se te ocurra morderla antes de llegar",
							Pages = {
								"Lo juro con la mano en el pecho. ¿Ves? La otra también está quieta.",
							},
						},
						{
							Label = "Quédate una, inspectora",
							Take = {
								Items = { "Apple", "AppleTree" },
								Amount = 1,
								CargoFirst = true,
							},
							Pages = {
								"¿De verdad? La guardo para la vuelta. La compartimos, ¿eh?",
							},
						},
						{
							Label = "Si Claudia nos ve, corremos",
							Pages = {
								"Tú llevas la canasta, así que te pilla primero. ¡Vamos!",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva la canasta por el camino del oeste. Mia va contigo.",
				Follow = "Mia",
				Goals = { SOLD },
			},
			{
				Hint = "La Sra. Claudia está revisando la carga.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con la Sra. Claudia",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Choice = "Caja",
					Pages = {
						"Ni un golpe ni un mordisco. La última inspectora de esa granja no podía decir lo mismo.",
						"Me queda un hueco en el puesto: la caja número tres. Está a prueba. Igual que ustedes.",
					},
					Replies = {
						{
							Label = "No le vamos a fallar",
							Pages = { "Eso dicen todos. Hablamos en la segunda carga." },
						},
						{
							Label = "¿Eso es un cumplido?",
							Pages = { "Es una caja. Los cumplidos no pesan nada." },
						},
						{
							Label = "Mia no ha mordido ninguna. Casi",
							Pages = { "Lo sé. La vi mirarlas. Yo lo veo todo." },
						},
					},
				},
			},
			{
				Hint = "Mia quiere probar una manzana de un árbol que hayas plantado tú.",
				GiftSeed = "AppleTree",
				Goals = {
					{
						Kind = "Own",
						Label = "Cosecha una manzana de tu árbol",
						Amount = 1,
						Items = { "AppleTree" },
					},
					{ Kind = "Talk", Label = "Compártela con Mia", Amount = 1, NPC = "Mia" },
				},
				Scene = {
					Choice = "Insignia",
					Take = { Items = { "AppleTree" }, Amount = 1 },
					Recall = {
						Choice = "Manzana",
						Pages = {
							[2] = {
								"¿Te acuerdas de la que me guardé? La partí en dos. La mitad grande es tuya.",
							},
						},
					},
					Pages = {
						"¡Una manzana de un árbol que plantaste tú! Esto exige una inspección oficial.",
						"Crac… Dulce. Dulcísima. Abuelo, he recuperado el puesto.",
					},
					Replies = {
						{
							Label = "Informe completo, inspectora",
							Pages = {
								"Color, diez. Sabor, diez. Toma: insignia casera. Desde hoy la inspección es cosa de dos.",
							},
						},
						{
							Label = "Te queda un trocito en la mejilla",
							Pages = {
								"¡Eso es una prueba, no la toques! Toma, esta insignia la hice yo. Te la has ganado.",
							},
						},
						{
							Label = "Tu abuelo estaría orgulloso",
							Pages = {
								"…Sí. Creo que sí. Toma, la hice yo. Para que no se nos olvide este día.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 60,
			Gems = 10,
			Keepsakes = { InsigniaInspectora = 1 },
			Text = "10 gemas · 60 monedas · Insignia de inspectora para tu casa",
		},
	},
	{
		Id = "Mia_2",
		Title = "El rincón de los caballos",
		Giver = "Mia",
		Summary = "En la isla del río, Mia y su abuelo merendaban a las cuatro. Hace años que nadie puede pasar.",
		Day = 11,
		Hours = { 16, 20 },
		Requires = { Quests = { "Mia_1" } },
		Offer = {
			Pages = {
				"¿Ves la isla del río? Ahí pastaban los caballos de mi abuelo. Nosotros merendábamos a las cuatro.",
				"El puente se rompió y la maleza se comió el paso. Hace años que no la piso.",
				"Quiero dejarla lista. Para cuando la granja vuelva a tener animales. ¿Me ayudas?",
			},
			Replies = {
				{
					Label = "A las cuatro hay merienda",
					Pages = { "¡A las cuatro en punto! Primero, abrir paso hasta el puente." },
				},
				{
					Label = "¿Los caballos también merendaban?",
					Pages = {
						"Mi manzana, casi siempre. Eran muy rápidos. O yo muy lenta. ¡Vamos a abrir paso!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "No pasa nada. La isla no se va a ir flotando. Espero." },
				},
			},
		},
		Steps = {
			{
				Hint = "Quita ramas, maleza o piedras entre los campos y el río.",
				Goals = {
					{
						Kind = "Clear",
						Label = "Despeja el camino al río",
						Amount = 3,
						Items = ISLAND_DEBRIS,
						Place = "IslaPaso",
					},
				},
			},
			{
				Hint = `El puente pide {ISLAND_BRIDGE.CostWood} de madera y {ISLAND_BRIDGE.CostCoins} monedas.`,
				Goals = {
					{
						Kind = "Repair",
						Structure = "Puente_3",
						Label = "Repara el Puente de la Isla",
						Amount = 1,
						Place = "IslaPaso",
					},
				},
			},
			{
				Hint = "Mia espera en la isla. Lleva madera para hacer un asiento.",
				Goals = {
					{ Kind = "Own", Label = "Consigue madera", Amount = 4, Items = { "Wood" } },
					{
						Kind = "Talk",
						Label = "Reúnete con Mia en la isla",
						Amount = 1,
						NPC = "Mia",
						Place = "IslaMerienda",
					},
				},
				Stage = {
					NPC = "Mia",
					Kind = "Wait",
					Place = "IslaMerienda",
					From = "IslaPaso",
				},
				Scene = {
					Choice = "Banco",
					Take = { Items = { "Wood" }, Amount = 4 },
					Pages = {
						"Las dos piedras planas siguen aquí. ¡Eran nuestras sillas! Yo no llegaba al suelo.",
						"Con una tabla encima cabemos los dos. ¿Hacia dónde la ponemos?",
					},
					Replies = {
						{
							Label = "Mirando al río",
							Pages = {
								"Así oímos el agua. Cuidado con el dedo… ¡Ay! El mío. Ya está.",
							},
						},
						{
							Label = "Mirando a la granja",
							Pages = {
								"Así vemos la casa encendida al volver. …Me gusta eso. Mucho.",
							},
						},
						{
							Label = "Donde caiga la sombra a las cuatro",
							Pages = {
								"¡Eso decía mi abuelo! Movía la merienda siguiendo la sombra. Aquí, justo aquí.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva dos manzanas a la isla entre las 16:00 y las 20:00.",
				Hours = { 16, 20 },
				Goals = {
					{ Kind = "Own", Label = "Trae manzanas", Amount = 2, Items = APPLES },
					{
						Kind = "Talk",
						Label = "Merienda con Mia (desde las 16:00)",
						Amount = 1,
						NPC = "Mia",
						Place = "IslaMerienda",
					},
				},
				Stage = {
					NPC = "Mia",
					Kind = "Wait",
					Place = "IslaMerienda",
					From = "IslaPaso",
				},
				Scene = {
					Choice = "Quedarse",
					Take = { Items = APPLES, Amount = 2 },
					Pages = {
						"Una para ti y otra para mí. Mordisco oficial… Aprobadas.",
						"¿Sabes? Cuando llegaste pensé que venderías este sitio al día siguiente.",
						"Tenía miedo de que te aburrieras y te fueras. Como se fue todo lo demás.",
					},
					Replies = {
						{
							Label = "Ni en broma, esto apenas empieza",
							Pages = {
								"…Vale. Ya puedo dejar de contar tus maletas cada mañana. Era una. La contaba igual.",
							},
						},
						{
							Label = "Me quedé al verte con ganas de arreglarlo",
							Pages = {
								"¿Por mí? …Se me ha metido una manzana en el ojo. Gracias. Ya vuelvo a tener casa.",
							},
						},
						{
							Label = "¡Si aún nos faltan los caballos!",
							Pages = {
								"¡Es verdad! No te puedes ir hasta que haya caballos. Es una norma. Acabo de hacerla.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { BancoMerienda = 1 },
			Seeds = { Strawberry = 4, Tomato = 4, Carrot = 6 },
			Text = "10 gemas · Banco de merienda para tu granja · 14 semillas surtidas",
		},
	},
	{
		Id = "Mia_3",
		Title = "El secreto del abuelo",
		Giver = "Mia",
		Summary = "Un mapa arrugado del abuelo lleva al suroeste del valle, hacia «el verdadero tesoro de la granja».",
		Day = 19,
		Hours = { 16, 20 },
		Requires = { Quests = { "Mia_2" } },
		Offer = {
			Pages = {
				"Estaba en el forro de su sombrero. Un mapa. Lo dibujó él: esas vacas parecen patatas.",
				"Y abajo pone: «El verdadero tesoro de la granja». No me habló nunca de ningún tesoro.",
				"Señala al suroeste. No quiero ir sin ti.",
			},
			Replies = {
				{
					Label = "Vamos a averiguarlo",
					Pages = { "La primera marca está detrás de la casa. Creo. O es una vaca." },
				},
				{
					Label = "¿Y si el tesoro son las vacas?",
					Pages = {
						"Entonces lo defenderé con mi vida. ¡Venga! La primera marca está detrás de la casa.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = {
						"Lo guardo en el sombrero. Ha esperado años; puede esperar un poco más.",
					},
				},
			},
		},
		Steps = {
			{
				Hint = "La primera marca del mapa está detrás de la casa.",
				Follow = "Mia",
				Goals = {
					{
						Kind = "Event",
						Event = "Marca1",
						Label = "Busca la primera marca",
						Amount = 1,
						Place = "CasaAtras",
					},
				},
			},
			{
				Hint = "La flecha señala al sur, hacia el sendero del bosque.",
				Goals = {
					{
						Kind = "Event",
						Event = "Marca2",
						Label = "Busca la segunda marca",
						Amount = 1,
						Place = "SenderoBosque",
					},
				},
			},
			{
				Hint = "El mapa acaba al oeste del sendero, bajando entre los árboles.",
				Goals = {
					{
						Kind = "Visit",
						Event = "Claro",
						Label = "Sigue el sendero hasta el final",
						Amount = 1,
						Place = "ClaroMagico",
					},
				},
			},
			{
				Hint = "Aquí solo hay setas y un estanque. Mia se ha sentado. Lleva dos manzanas.",
				Goals = {
					{ Kind = "Own", Label = "Trae manzanas", Amount = 2, Items = APPLES },
					{
						Kind = "Talk",
						Label = "Descansa con Mia junto al agua",
						Amount = 1,
						NPC = "Mia",
						Place = "EstanqueClaro",
					},
				},
				Stage = {
					NPC = "Mia",
					Kind = "Wait",
					Place = "EstanqueClaro",
					From = "ClaroMagico",
				},
				Scene = {
					Take = { Items = APPLES, Amount = 2 },
					Pages = {
						"Un árbol enorme, setas apagadas y un charco. Ni cofre, ni vacas.",
						"A lo mejor el tesoro ya no está. O a lo mejor era una broma suya.",
						"Me duelen los pies. ¿Nos sentamos un rato? Traes manzanas, ¿verdad?",
					},
					Replies = {
						{
							Label = "Compartir las manzanas en silencio",
							Pages = {
								"(Crac. Crac. El agua se queda muy quieta.)",
								"…¿Tú has visto eso?",
							},
						},
						{
							Label = "Tu abuelo no te mentiría",
							Pages = {
								"No. Mentía fatal. Se le movían las orejas.",
								"(Muerden las manzanas. El agua se queda muy quieta.) …¿Tú has visto eso?",
							},
						},
					},
				},
			},
			-- A partir de aquí el claro está despierto (Core/ForestStory.WakeStep)
			{
				Hint = "El claro entero se ha encendido. Hay alguien junto al árbol.",
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Acércate a quien ha aparecido",
						Amount = 1,
						NPC = "Flora",
						Place = "ArbolMagico",
					},
				},
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "EstanqueLado" },
					{ NPC = "Flora", Kind = "Wait", Place = "ArbolMagico" },
				},
				Scene = {
					Pages = {
						"El árbol los reconoció antes que yo.",
						"Llevaba años esperando volver a ver dos personas compartiendo manzanas aquí.",
						"@Mia ¿Años? ¿Quién… quién eres?",
					},
					Replies = {
						{
							Label = "Ponerte al lado de Mia",
							Pages = { "Eso mismo habría hecho él. Soy Flora. Cuido este claro." },
						},
						{
							Label = "Venimos en son de paz y con hambre",
							Pages = { "Los mejores vienen así. Soy Flora. Cuido este claro." },
						},
					},
				},
			},
			{
				Hint = "Flora conoció a los abuelos de Mia. Escúchala junto al Árbol Mágico.",
				Chain = true,
				Goals = { { Kind = "Talk", Label = "Escucha a Flora", Amount = 1, NPC = "Flora" } },
				With = { { NPC = "Mia", Kind = "Wait", Place = "EstanqueLado" } },
				Scene = {
					Pages = {
						"Conocí a tus abuelos, Mia. Un día, una empresa supo de mí. Quería llevarme para sus experimentos.",
						"Tu abuelo se negó a ceder la tierra. Así que fueron a por él: deudas, y más deudas.",
						"Lo dio todo por protegerme. La granja, la salud… hasta el final. Y jamás dijo mi nombre.",
					},
					Replies = {
						{
							Label = "Abrazar a Mia en silencio",
							Pages = {
								"@Mia Yo creía que se había equivocado con las cuentas. Y estaba cuidando de alguien.",
							},
						},
						{
							Label = "Nosotros protegeremos el claro",
							Pages = {
								"@Mia Los dos. Lo prometo, abuelo.",
								"Le creo. Tienes su misma forma de apretar los puños.",
							},
						},
						{
							Label = "¿Cómo eran?",
							Pages = {
								"Ella se reía antes de acabar los chistes. Él los contaba mal a propósito, para oírla.",
								"@Mia Nunca me lo había contado nadie. A ella no llegué a conocerla.",
							},
						},
					},
				},
			},
			{
				Hint = "Flora guarda algo para Mia.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira lo que guarda Flora",
						Amount = 1,
						NPC = "Flora",
					},
				},
				With = { { NPC = "Mia", Kind = "Wait", Place = "EstanqueLado" } },
				Scene = {
					Pages = {
						"Él llamaba tesoro a este árbol. Yo creo que hablaba de esto.",
						"(Es una fotografía antigua. Los abuelos de Mia, junto a este mismo estanque, comiendo manzanas.)",
						"@Mia Es… Estamos sentados en el mismo sitio.",
					},
					Replies = {
						{
							Label = "Hasta la manzana es la misma",
							Pages = { "@Mia La mía tiene más mordiscos. …Gracias, Flora." },
						},
						{
							Label = "Este es el tesoro",
							Pages = {
								"Tardé años en entenderlo. A ustedes les ha costado una merienda.",
							},
						},
					},
				},
			},
			{
				Hint = "Mia sigue junto al agua, con la foto en las manos.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con Mia",
						Amount = 1,
						NPC = "Mia",
						Place = "EstanqueLado",
					},
				},
				Stage = { NPC = "Mia", Kind = "Wait", Place = "EstanqueLado" },
				Scene = {
					Choice = "Foto",
					Pages = {
						"Llevo toda la vida pensando que perdió la granja. No la perdió. La cambió por alguien.",
						"Quiero que la foto esté en casa. En nuestra casa. Y plantar otro manzano, por ellos.",
					},
					Replies = {
						{
							Label = "En la pared, donde le dé el sol",
							Pages = {
								"Sí. Que vean la mañana. Y lo de Flora, ni una palabra. A nadie. Bueno… a Lucas ya veremos.",
							},
						},
						{
							Label = "Tu abuelo dibujaba fatal, por cierto",
							Pages = {
								"¡Las vacas! Ja… Ay, qué bien sienta reírse. De Flora, ni una palabra a nadie, ¿eh?",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 15,
			Keepsakes = { FotoAbuelos = 1 },
			Seeds = { AppleTree = 1 },
			Text = "15 gemas · Foto de los abuelos · Plantón de Manzano · El Árbol Mágico despierta",
		},
	},
}

return Mia

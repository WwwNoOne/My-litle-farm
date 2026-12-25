--!strict
-- Misiones de Mia. Guion: docs/NPC_STORIES.md, ficha 01.

local QuestMath = require("../../Core/QuestMath")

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
			Keepsakes = { InsigniaInspectora = 1 },
			Text = "60 monedas · Insignia de inspectora para tu casa",
		},
	},
}

return Mia

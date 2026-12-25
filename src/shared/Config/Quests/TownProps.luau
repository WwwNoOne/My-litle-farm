--!strict
-- Objetos del mapa de las misiones del pueblo (Tanda 2). Cajas provisionales con la medida del
-- modelo que las sustituirá; están catalogadas en docs/ASSETS_CATALOG.md.

local QuestMath = require("../../Core/QuestMath")

local WOOD = { 168, 118, 72 }
local WOOD_LIGHT = { 196, 150, 96 }
local PAPER = { 250, 246, 236 }
local FLOWER = { 255, 250, 252 }
local LEAF = { 88, 152, 76 }
local HEN = { 236, 214, 178 }

local function note(title: string, ...: string): { Title: string, Pages: { string } }
	return { Title = title, Pages = { ... } }
end

local Props: { QuestMath.Prop } = {
	-- Claudia 1
	{
		Id = "MesaVieja_1",
		Quest = "Claudia_1",
		Step = 4,
		Position = { -824.6, 22, 331 },
		Size = { 2, 1.6, 2 },
		Color = WOOD,
		Event = "MesaVieja",
		Action = "Mirar debajo",
		Note = note(
			"Tu caja en el Mercado",
			"El cartel de tu granja está recién pintado. Todavía huele.",
			"Debajo del mostrador hay una mesa vieja y dos cajas gastadas. Nadie las usa. Nadie las tira."
		),
	},

	-- Claudia 2
	{
		Id = "FrutaGolpeada_1",
		Quest = "Claudia_2",
		Step = 1,
		Position = { -797, 22, 341 },
		Size = { 3, 2, 2.4 },
		Color = WOOD_LIGHT,
		Event = "FrutaGolpeada",
		Action = "Recoger la caja",
		Note = note(
			"Fruta golpeada",
			"Manzanas con moretones y una pera muy digna. Huelen mejor que las otras.",
			"En la caja, con letra de Curly: «Perdón»."
		),
	},

	-- Alfred 1
	{
		Id = "BotonFlor_1",
		Quest = "Alfred_1",
		Step = 1,
		Position = { -866, 22, 496 },
		Size = { 0.6, 1.6, 0.6 },
		Color = LEAF,
	},
	{
		Id = "BotonFlor_2",
		Quest = "Alfred_1",
		Step = 1,
		Position = { -866, 22, 500 },
		Size = { 0.6, 1.6, 0.6 },
		Color = LEAF,
	},
	{
		Id = "HuecoTierra_1",
		Quest = "Alfred_1",
		Step = 3,
		Anchor = "PorcheCasa",
		Offset = { 8, 0, 2 },
		Size = { 1.6, 0.3, 1.6 },
		Color = { 92, 64, 42 },
		Event = "Plantar",
		Action = "Plantar la semilla",
		Note = note(
			"Un hueco de tierra",
			"Abres un hueco con el dedo. La semilla es más pequeña que una lenteja.",
			"La tapas y la riegas. Ahora le toca a ella."
		),
	},
	{
		Id = "HuecoTierra_2",
		Quest = "Alfred_1",
		AfterStep = 3,
		ToStep = 5,
		Anchor = "PorcheCasa",
		Offset = { 8, 0, 2 },
		Size = { 1.6, 0.3, 1.6 },
		Color = { 92, 64, 42 },
	},
	{
		Id = "BroteValiente_1",
		Quest = "Alfred_1",
		Step = 4,
		Anchor = "PorcheCasa",
		Offset = { 8, 0.3, 2 },
		Size = { 0.4, 0.8, 0.4 },
		Color = LEAF,
		Event = "Regar",
		Action = "Regar el brote",
		Note = note(
			"Un brote",
			"Ha salido un brote. Uno solo. Está torcido, pero mira al sol.",
			"Lo riegas despacio. Una gota se le queda en la hoja, como si la guardara."
		),
	},
	{
		Id = "BroteValiente_2",
		Quest = "Alfred_1",
		AfterStep = 4,
		ToStep = 5,
		Anchor = "PorcheCasa",
		Offset = { 8, 0.3, 2 },
		Size = { 0.4, 1.2, 0.4 },
		Color = LEAF,
	},
	{
		Id = "FlorValiente_1",
		Quest = "Alfred_1",
		Step = 5,
		Anchor = "PorcheCasa",
		Offset = { 8, 1.5, 2 },
		Size = { 1, 0.6, 1 },
		Color = FLOWER,
		Event = "Florecer",
		Action = "Ponerla en una maceta",
		Note = note(
			"La flor más valiente",
			"Es blanca y pequeña. Un pétalo le salió torcido. No parece importarle.",
			"La pasas a una maceta con toda su tierra. Alfred tiene que verla."
		),
	},
	{
		Id = "SillaAlfred_1",
		Quest = "Alfred_1",
		AfterStep = 6,
		Position = { -861.5, 22, 498 },
		Size = { 2, 3, 2 },
		Color = WOOD,
	},
	{
		Id = "SillaAlfred_2",
		Quest = "Alfred_1",
		AfterStep = 6,
		Position = { -861.5, 22, 501.2 },
		Size = { 2, 3, 2 },
		Color = WOOD,
	},
	{
		Id = "MacetaValiente_1",
		Quest = "Alfred_1",
		AfterStep = 6,
		Position = { -866, 22, 499.6 },
		Size = { 1.4, 2, 1.4 },
		Color = { 196, 108, 72 },
	},

	-- Alfred 2
	{
		Id = "FloresMirador_1",
		Quest = "Alfred_2",
		Step = 5,
		Position = { -956, 62, 149 },
		Size = { 4, 1, 3 },
		Color = FLOWER,
		Event = "Flores",
		Action = "Apartar la hierba",
		Note = note(
			"Entre la hierba",
			"Un corro de flores blancas mira al valle. Nadie las ha regado en años.",
			"Una tiene un pétalo torcido. A esa ya la conoces."
		),
	},
	{
		Id = "FloresMirador_2",
		Quest = "Alfred_2",
		AfterStep = 5,
		Position = { -956, 62, 149 },
		Size = { 4, 1, 3 },
		Color = FLOWER,
	},
	{
		Id = "BancoMirador_1",
		Quest = "Alfred_2",
		AfterStep = 6,
		Position = { -954, 62, 163 },
		Size = { 2, 1.8, 5 },
		Color = WOOD,
	},

	-- Alfred 3
	{
		Id = "LetreroVivero_1",
		Quest = "Alfred_3",
		Step = 1,
		Position = { -868, 22, 503 },
		Yaw = 90,
		Size = { 2.4, 2.6, 0.4 },
		Color = WOOD_LIGHT,
		Label = "Vuelvo en 5 minutos",
		Event = "Letrero",
		Action = "Leer",
		Note = note(
			"Letrero del Vivero",
			"«Vuelvo en 5 minutos». La tinta lleva seca un buen rato.",
			"Hay semillas sueltas en el suelo. Van hacia el este, una detrás de otra."
		),
	},
	{
		Id = "Gallina_1",
		Quest = "Alfred_3",
		Step = 2,
		ToStep = 3,
		Position = { -645, 22, 486.5 },
		Size = { 1, 1.2, 1.4 },
		Color = HEN,
	},
	{
		Id = "Gallina_2",
		Quest = "Alfred_3",
		Step = 2,
		ToStep = 3,
		Position = { -645.5, 22, 491.5 },
		Size = { 1, 1.2, 1.4 },
		Color = { 170, 96, 60 },
	},
	{
		Id = "Gallina_3",
		Quest = "Alfred_3",
		Step = 2,
		ToStep = 3,
		Position = { -642.5, 22, 488.8 },
		Size = { 1, 1.2, 1.4 },
		Color = { 250, 248, 240 },
	},

	-- Trío 1
	{
		Id = "Ramona_2",
		Quest = "Trio_1",
		Step = 1,
		ToStep = 6,
		Position = { -800.5, 23.3, 354 },
		Size = { 3, 2.6, 5 },
		Color = WOOD_LIGHT,
	},
	{
		Id = "PeraFreno_1",
		Quest = "Trio_1",
		Step = 3,
		Position = { -800.5, 23.3, 357.2 },
		Size = { 0.8, 1, 0.8 },
		Color = { 196, 206, 92 },
		Event = "Pera",
		Action = "Mirar la rueda",
		Note = note(
			"Debajo de la rueda",
			"La pera sujeta la carretilla ella sola. Está haciendo un gran trabajo.",
			"Haría falta otra cosa en su lugar. Un taco de madera, por ejemplo."
		),
	},
	{
		Id = "TacoRueda_1",
		Quest = "Trio_1",
		Step = 6,
		Position = { -800.5, 23.3, 357.2 },
		Size = { 1, 0.8, 0.8 },
		Color = { 196, 206, 92 },
	},

	-- Trío 2
	{
		Id = "FrutaRodada_1",
		Quest = "Trio_2",
		Step = 1,
		Position = { -774, 23.3, 420 },
		Size = { 1.6, 0.8, 1.6 },
		Color = { 218, 56, 52 },
		Event = "Rastro1",
		Action = "Recoger",
		Note = note(
			"Manzanas en la plaza",
			"Un vecino sigue abrazado a un farol. «Pasó muy educada», dice. «Pero pasó».",
			"Recoges cuatro manzanas. La quinta va camino del puente."
		),
	},
	{
		Id = "FrutaRodada_2",
		Quest = "Trio_2",
		Step = 1,
		Position = { -675, 23.5, 488 },
		Size = { 1.6, 0.8, 1.6 },
		Color = { 196, 206, 92 },
		Event = "Rastro2",
		Action = "Recoger",
		Note = note(
			"Peras en el puente",
			"Desde la orilla, Víctor levanta un pulgar. Sus gallinas ya se comieron una.",
			"Recoges tres peras. Hay una marca de rueda. Tira a la izquierda."
		),
	},
	{
		Id = "FrutaRodada_3",
		Quest = "Trio_2",
		Step = 1,
		Position = { -600, 22, 516 },
		Size = { 1.6, 0.8, 1.6 },
		Color = { 228, 114, 34 },
		Event = "Rastro3",
		Action = "Recoger",
		Note = note(
			"Una calabaza en la entrada",
			"Está de pie, sin un golpe, como si esperara un carro.",
			"En el camino de la granja, a lo lejos, algo chirría con alegría."
		),
	},
	{
		Id = "Ramona_3",
		Quest = "Trio_2",
		Step = 2,
		Position = { -304, 22, 480 },
		Size = { 3, 2.6, 5 },
		Color = WOOD_LIGHT,
		Event = "Atrapada",
		Action = "Sujetar a Ramona",
		Note = note(
			"Ramona",
			"Se ha parado contra una mata, con la rueda todavía girando. Parece contenta.",
			"La sujetas. Tira hacia la izquierda, como quien saluda."
		),
	},
	{
		Id = "Ramona_4",
		Quest = "Trio_2",
		AfterStep = 2,
		ToStep = 3,
		Position = { -304, 22, 480 },
		Size = { 3, 2.6, 5 },
		Color = WOOD_LIGHT,
	},
	{
		Id = "Ramona_5",
		Quest = "Trio_2",
		AfterStep = 3,
		Position = { -782, 22, 342 },
		Size = { 3, 2.6, 5 },
		Color = WOOD_LIGHT,
	},

	-- Trío 3
	{
		Id = "CartelOfertas_1",
		Quest = "Trio_3",
		Step = 1,
		ToStep = 5,
		Position = { -798, 22, 338 },
		Size = { 5, 3, 0.4 },
		Color = { 248, 204, 84 },
		Label = "OFERTAS LOCAS",
	},

	-- Juan 3
	{
		Id = "CercaFloja_1",
		Quest = "Juan_3",
		Step = 1,
		ToStep = 3,
		Position = { -864, 22, 422 },
		Yaw = 90,
		Size = { 9, 2.4, 0.6 },
		Color = WOOD_LIGHT,
	},
	{
		Id = "CercaFloja_2",
		Quest = "Juan_3",
		Step = 4,
		Position = { -864, 22, 422 },
		Yaw = 90,
		Size = { 9, 2.8, 0.6 },
		Color = WOOD_LIGHT,
		Event = "Clavo",
		Action = "Clavar el último clavo",
		Note = note(
			"El último clavo",
			"Pones el clavo. Tres personas aguantan la respiración. Toc, toc. Toc.",
			"Empujas la cerca con un dedo. No dice ñic. No dice nada."
		),
	},
	{
		Id = "CercaFirme_1",
		Quest = "Juan_3",
		AfterStep = 4,
		Position = { -864, 22, 422 },
		Yaw = 90,
		Size = { 9, 2.8, 0.6 },
		Color = WOOD,
	},

	-- Sofía 1
	{
		Id = "MataColina_1",
		Quest = "Sofia_1",
		Step = 4,
		Position = { -627, 42, 206 },
		Size = { 2, 1.8, 2 },
		Color = { 112, 158, 94 },
		Event = "Mata1",
		Action = "Oler la mata",
		Note = note(
			"Mata de hoja áspera",
			"El tallo tiene pelitos y huele a pimienta. Sofía estornuda tres veces.",
			"«Esta no. Pero me cae bien.»"
		),
	},
	{
		Id = "MataColina_2",
		Quest = "Sofia_1",
		Step = 4,
		Position = { -641, 42, 202 },
		Size = { 2, 1.8, 2 },
		Color = { 88, 152, 76 },
		Event = "Mata2",
		Action = "Oler la mata",
		Note = note(
			"Mata de hoja lisa",
			"Lisa, fría y con olor a limón limpio. Sofía sonríe de lado.",
			"«Esta huele a baño. Guárdame la idea.»"
		),
	},
	{
		Id = "MataColina_3",
		Quest = "Sofia_1",
		Step = 4,
		Position = { -634, 42, 197 },
		Size = { 1.2, 1, 1.2 },
		Color = { 246, 118, 162 },
		Event = "Mata3",
		Action = "Oler la mata",
		Note = note(
			"La mata más pequeña",
			"Pétalos finos como papel. Huele a miel y a lluvia de hace mucho.",
			"Sofía no dice nada. La toca con un dedo, como quien saluda a alguien."
		),
	},
	{
		Id = "EtiquetaJabon_1",
		Quest = "Sofia_1",
		AfterStep = 6,
		Position = { -857, 22, 490 },
		Yaw = 90,
		Size = { 2.6, 2, 0.3 },
		Color = PAPER,
		Label = "Jabón común. Florece en los baños",
	},

	-- Sofía 3
	{
		Id = "RamoVivero_1",
		Quest = "Sofia_3",
		Step = 3,
		Position = { -866, 22, 493 },
		Size = { 1.2, 1.6, 1.2 },
		Color = { 246, 118, 162 },
		Event = "Ramo",
		Action = "Recoger el ramo",
		Note = note(
			"Ramo para Madeline",
			"Lleva una etiqueta de Alfred: «Flores de verdad. Comprobado dos veces».",
			"Huele a lavanda, a romero y a tarde libre."
		),
	},

	-- Madeline 3
	{
		Id = "HojaCuaderno_1",
		Quest = "Madeline_3",
		Step = 1,
		Position = { -672, 23.5, 493 },
		Size = { 1.2, 0.1, 1.6 },
		Color = PAPER,
		Event = "Hoja1",
		Action = "Recoger la hoja",
		Note = note(
			"Sopa de bienvenida",
			"«Para veinte personas. Vinieron cuarenta. Cocinó Mei Wei, recién llegado.»",
			"Al margen: «Chen Bao lloró con la cebolla. Y luego sin la cebolla»."
		),
	},
	{
		Id = "HojaCuaderno_2",
		Quest = "Madeline_3",
		Step = 1,
		Position = { -650, 23.5, 400 },
		Size = { 1.2, 0.1, 1.6 },
		Color = PAPER,
		Event = "Hoja2",
		Action = "Recoger la hoja",
		Note = note(
			"Merengue",
			"«No abrir el horno. NO ABRIR EL HORNO.»",
			"Debajo, con una letra más joven: «Lo abrí. Perdón. Sofía»."
		),
	},
	{
		Id = "HojaCuaderno_3",
		Quest = "Madeline_3",
		Step = 1,
		Position = { -696, 22, 300 },
		Size = { 1.2, 0.1, 1.6 },
		Color = PAPER,
		Event = "Hoja3",
		Action = "Recoger la hoja",
		Note = note(
			"Para un día malo",
			"«Una taza caliente. Una silla. Alguien que no pregunte.»",
			"«Receta de Amelia. Funciona siempre. No cambiar nada.»"
		),
	},
}

-- Un objeto distinto según lo que el jugador eligió
for reply, crop in ipairs({ "NABOS", "FRESAS", "MANZANAS" }) do
	table.insert(
		Props,
		{
			Id = `CartelGranja_{reply}`,
			Quest = "Claudia_1",
			AfterStep = 3,
			Choice = { Name = "Estrella", Reply = reply },
			Position = { -821, 24.4, 331 },
			Size = { 3.8, 1.4, 0.3 },
			Color = PAPER,
			Label = `{crop} de tu granja`,
		} :: QuestMath.Prop
	)
end
for reply, name in ipairs({ "Sopa de gala", "Domingo de sábanas", "Limón con cosquillas" }) do
	table.insert(
		Props,
		{
			Id = `CartelAmelia_{reply}`,
			Quest = "Sofia_2",
			AfterStep = 5,
			Choice = { Name = "Nombre", Reply = reply },
			Position = { -839.5, 23.3, 351 },
			Size = { 3.6, 2.8, 0.4 },
			Color = PAPER,
			Label = `Hoy: {name}`,
		} :: QuestMath.Prop
	)
end
for reply, text in ipairs({
	"«Tostada. Paso uno: no hablar con Mia.»",
	"«Gracias por preguntar si he comido.»",
	"«Hizo viento. Valió la pena.»",
}) do
	table.insert(
		Props,
		{
			Id = `CuadernoMadeline_{reply}`,
			Quest = "Madeline_3",
			AfterStep = 3,
			Choice = { Name = "Nota", Reply = reply },
			Position = { -856, 23.3, 350.8 },
			Size = { 1.4, 2.4, 1.4 },
			Color = { 140, 60, 50 },
			Event = "NotaCuaderno",
			Action = "Leer la última página",
			Note = note(
				"Cuaderno de Madeline",
				text,
				"Al lado, Madeline dibujó un corazón y una cuchara."
			),
		} :: QuestMath.Prop
	)
end

return Props

--!strict
-- Objetos del mapa de las misiones de la Tanda 3 (Nicolás, Lucien, Amelia, Sara, Víctor, Mei Wei y
-- Chen Bao). Cajas provisionales con la medida del modelo final; catálogo en docs/ASSETS_CATALOG.md.

local QuestMath = require("../../Core/QuestMath")

local WOOD = { 168, 118, 72 }
local WOOD_LIGHT = { 196, 150, 96 }
local PAPER = { 250, 246, 236 }
local STONE = { 168, 164, 156 }
local METAL = { 84, 88, 96 }
local HONEY = { 238, 176, 62 }
local HEN = { 250, 248, 240 }
local BURGUNDY = { 122, 28, 48 }
local PUMPKIN = { 228, 114, 34 }

local function note(title: string, ...: string): { Title: string, Pages: { string } }
	return { Title = title, Pages = { ... } }
end

local Props: { QuestMath.Prop } = {
	-- Amelia
	{
		Id = "PanalColina_1",
		Quest = "Amelia_2",
		Step = 1,
		Position = { -642, 41.3, 208 },
		Size = { 1.4, 1.2, 1.4 },
		Color = HONEY,
		Event = "Panal",
		Action = "Recoger el panal",
		Note = note(
			"Un panal vacío",
			"Pesa más de lo que parece. Todavía gotea, muy despacio. A Amelia le va a encantar.",
			"Una abeja rezagada da una vuelta, cuenta que está todo y se va."
		),
	},
	{
		Id = "MesaReservada_1",
		Quest = "Amelia_3",
		AfterStep = 3,
		Position = { -833.5, 22, 345.5 },
		Size = { 3, 2.6, 3 },
		Color = WOOD_LIGHT,
	},

	-- Mei Wei y Chen Bao
	{
		Id = "MigasPan_1",
		Quest = "Hermanos_1",
		Step = 4,
		Position = { -902, 22, 375 },
		Size = { 1.6, 0.2, 1.6 },
		Color = WOOD_LIGHT,
		Event = "Migas",
		Action = "Mirar el suelo",
		Note = note(
			"Migas delante del Restaurante",
			"Son de corteza. De la que canta. Hay un caminito que va de la Panadería a la cocina.",
			"Mei Wei tose dentro. Tose con la boca llena."
		),
	},
	{
		Id = "CucharonCaldo_1",
		Quest = "Hermanos_1",
		Step = 4,
		Position = { -933, 22, 377 },
		Size = { 0.8, 0.6, 2.4 },
		Color = METAL,
		Event = "Cucharon",
		Action = "Mirar el cucharón",
		Note = note(
			"Un cucharón escondido",
			"Un cucharón del Restaurante, detrás de un saco de harina. Todavía está caliente.",
			"En el mango hay tres muescas. Una por cada vez que ha repetido."
		),
	},
	{
		Id = "MoldeGigante_1",
		Quest = "Hermanos_2",
		Step = 4,
		Position = { -920, 22, 390 },
		Size = { 6, 1.4, 6 },
		Color = METAL,
		Event = "Horno",
		Action = "Empujar el molde",
		Note = note(
			"El molde gigante",
			"Chen Bao tira. Mei Wei empuja. El molde no cabe. Lo giran. Tampoco. Lo inclinan…",
			"¡Dentro! Se ha escurrido un poco hacia un lado. «¡Es su lado bueno!», grita Chen Bao."
		),
	},
	{
		Id = "PastelGigante_1",
		Quest = "Hermanos_2",
		Step = 5,
		Position = { -920, 22, 389 },
		Size = { 6, 2.4, 6 },
		Color = PUMPKIN,
	},
	{
		Id = "OllaGigante_1",
		Quest = "Hermanos_3",
		Step = 6,
		ToStep = 10,
		Position = { -800, 23.3, 453 },
		Size = { 5, 4, 5 },
		Color = METAL,
	},
	{
		Id = "MesaFiesta_1",
		Quest = "Hermanos_3",
		Step = 6,
		ToStep = 10,
		Position = { -811, 23.3, 445.5 },
		Size = { 7, 3, 3 },
		Color = WOOD,
	},
	{
		Id = "MesaFiesta_2",
		Quest = "Hermanos_3",
		Step = 6,
		ToStep = 10,
		Position = { -789, 23.3, 445.5 },
		Size = { 7, 3, 3 },
		Color = WOOD,
	},
	{
		Id = "Farolito_1",
		Quest = "Hermanos_3",
		AfterStep = 6,
		ToStep = 10,
		Position = { -811, 26.3, 445.5 },
		Size = { 1, 1.2, 1 },
		Color = { 255, 232, 162 },
		Glow = true,
	},
	{
		Id = "Farolito_2",
		Quest = "Hermanos_3",
		AfterStep = 6,
		ToStep = 10,
		Position = { -789, 26.3, 445.5 },
		Size = { 1, 1.2, 1 },
		Color = { 255, 232, 162 },
		Glow = true,
	},
	{
		Id = "PlacaAniversario_1",
		Quest = "Hermanos_3",
		AfterStep = 10,
		Position = { -811, 23.3, 446 },
		Size = { 4.4, 2.6, 0.4 },
		Color = WOOD_LIGHT,
		Label = "Aquí hubo sopa para todos",
		Event = "Placa",
		Action = "Leer",
		Note = note(
			"Placa del Aniversario",
			"«Aquí hubo sopa para todos. Dos veces.»",
			"Debajo, con otra letra: «Está nivelada». Y un dibujo de una polilla."
		),
	},

	-- Nicolás
	{
		Id = "Partitura_1",
		Quest = "Nicolas_2",
		Step = 2,
		Position = { -788, 23.3, 430 },
		Size = { 1.2, 0.1, 1.6 },
		Color = PAPER,
		Event = "Partitura",
		Action = "Recoger",
		Note = note(
			"Partitura mojada",
			"Se ha pegado al suelo, junto a la fuente. Las notas están todas. Una ha intentado nadar.",
			"Al final pone: «Aquí, respirar». Está subrayado cuatro veces."
		),
	},
	{
		Id = "Butaca_1",
		Quest = "Nicolas_2",
		Step = 5,
		ToStep = 6,
		Position = { -762, 23.3, 353 },
		Size = { 2.2, 3.4, 2.2 },
		Color = BURGUNDY,
	},
	{
		Id = "ButacaReservada_1",
		Quest = "Nicolas_2",
		AfterStep = 6,
		Position = { -762, 23.3, 353 },
		Size = { 2.2, 3.4, 2.2 },
		Color = BURGUNDY,
		Label = "Reservada",
	},
	{
		Id = "GrietaCueva_1",
		Quest = "Nicolas_3",
		Step = 2,
		Position = { -577, 22, 330 },
		Size = { 1.2, 3.4, 0.6 },
		Color = { 60, 58, 62 },
		Event = "Grieta",
		Action = "Pegar la oreja",
		Note = note(
			"Una grieta que respira",
			"Uuuuu. El aire entra por aquí y sale por arriba, por la Roca de Pascua. Es un tubo de órgano.",
			"Pero lo de «croac» no lo hace el aire. Eso viene de arriba."
		),
	},
	{
		Id = "RanasRoca_1",
		Quest = "Nicolas_3",
		Step = 3,
		ToStep = 4,
		Position = { -533, 42, 250 },
		Size = { 2.4, 0.8, 1.8 },
		Color = { 88, 152, 76 },
		Event = "Ranas",
		Action = "Asomarse",
		Note = note(
			"El coro",
			"Cinco ranas en un charco, por orden de estatura. Dos grillos, a los lados, marcan el compás.",
			"El viento sopla en la roca. Uuuuu. La más pequeña infla la garganta y entra a tiempo."
		),
	},

	-- Lucien
	{
		Id = "HiloBurdeos_1",
		Quest = "Lucien_3",
		Step = 1,
		Position = { -694, 22, 566 },
		Size = { 2, 0.1, 0.4 },
		Color = BURGUNDY,
		Event = "Hilo1",
		Action = "Examinar",
		Note = note(
			"Un hilo burdeos",
			"Sale del taller y va hacia la plaza. No parece arrancado. Parece… enganchado.",
			"Lucien, desde dentro: «¿Es sangre de mi tela? ¡No me lo digas! ¡Dímelo!»."
		),
	},
	{
		Id = "HiloBurdeos_2",
		Quest = "Lucien_3",
		Step = 4,
		Position = { -764, 22, 346 },
		Size = { 2, 0.1, 0.4 },
		Color = BURGUNDY,
		Event = "Hilo2",
		Action = "Examinar",
		Note = note(
			"El hilo termina aquí",
			"El hilo dobla la esquina y sube hasta la puerta del Teatro. Dentro, alguien canta.",
			"«♪ Qué bien me abriga este traje… sin mangas… ♪»"
		),
	},

	-- Sara
	{
		Id = "LupaPrueba_1",
		Quest = "Sara_1",
		Step = 2,
		Position = { -840, 22, 499 },
		Size = { 1.8, 3.6, 1.8 },
		Color = METAL,
		Event = "Lupa1",
		Action = "Mirar por la lupa",
		Note = note(
			"Un ojo enorme",
			"Una nariz del tamaño de una calabaza, llena de hollín. Y dos ojos naranjas que no parpadean.",
			"«¿QUÉ VES? ¿QUÉ VES?», dice la nariz."
		),
	},
	{
		Id = "LupaPrueba_2",
		Quest = "Sara_1",
		Step = 4,
		Position = { -840, 22, 499 },
		Size = { 1.8, 3.6, 1.8 },
		Color = METAL,
		Event = "Lupa2",
		Action = "Mirar por la lupa",
		Note = note(
			"Un ala",
			"Hay una polilla dormida en la pared. Cada escama brilla por su lado, como un tejado mojado.",
			"Sara mira por encima de tu hombro. Por una vez, no dice nada."
		),
	},
	{
		Id = "LupaLuna_1",
		Quest = "Sara_1",
		AfterStep = 5,
		Position = { -869, 22, 356 },
		Size = { 1.8, 3.6, 1.8 },
		Color = METAL,
	},
	{
		Id = "TroncoPrueba_1",
		Quest = "Sara_2",
		Step = 2,
		Position = { 293, 22, 566 },
		Size = { 4, 1.6, 1.6 },
		Color = WOOD,
		Event = "Tronco",
		Action = "Usar la 3000",
		Note = note(
			"Contra el tronco",
			"¡BRRRRM! El tronco sale en doce rodajas iguales. Una sigue girando.",
			"Lucas recoge una y la mide. «Dos centímetros. Juan va a llorar.»"
		),
	},
	{
		Id = "PiedraPrueba_1",
		Quest = "Sara_2",
		Step = 2,
		Position = { 298, 22, 555 },
		Size = { 2.4, 1.8, 2.4 },
		Color = STONE,
		Event = "Piedra",
		Action = "Usar la 3000",
		Note = note(
			"Contra la piedra",
			"¡TAC-TAC-TAC-TAC! La piedra se rinde enseguida. El ruidito sube medio tono.",
			"Tu mano sigue vibrando un rato después de soltarla."
		),
	},
	{
		Id = "ChatarraPrueba_1",
		Quest = "Sara_2",
		Step = 2,
		Position = { 290, 22, 571 },
		Size = { 2.6, 1.2, 2.2 },
		Color = METAL,
		Event = "Chatarra",
		Action = "Usar la 3000",
		Note = note(
			"Contra la chatarra",
			"La herramienta barre, dobla y apila. Luego intenta apilar tu bota.",
			"«¡Eso es una FUNCIÓN!», grita Sara desde lejos."
		),
	},
	{
		Id = "TroncoPrueba_2",
		Quest = "Sara_2",
		Step = 4,
		Position = { 293, 22, 566 },
		Size = { 4, 1.6, 1.6 },
		Color = WOOD,
		Event = "Plink",
		Action = "El golpe fuerte",
		Note = note(
			"El último golpe",
			"Levantas la 3000. Zumba. Brilla. Golpeas y… ¡PLINK!",
			"Un tornillo sale volando, pasa junto a la oreja de Lucas y aterriza en la olla-casco."
		),
	},
	{
		Id = "BancoSara_1",
		Quest = "Sara_3",
		AfterStep = 2,
		Position = { -852, 22, 497.5 },
		Size = { 5, 1.8, 2 },
		Color = WOOD_LIGHT,
	},

	-- Víctor
	{
		Id = "Pepa_1",
		Quest = "Victor_1",
		Step = 2,
		Position = { -779, 23.3, 431 },
		Size = { 1, 1.2, 1.4 },
		Color = HEN,
		Event = "Pepa1",
		Action = "Acercarse despacio",
		Note = note(
			"Pepa",
			"Te mira con un ojo. Te mira con el otro. Das un paso. Ella da medio.",
			"Alguien grita «¡AHÍ ESTÁ!» y Pepa sale disparada hacia el Mercado."
		),
	},
	{
		Id = "Pepa_2",
		Quest = "Victor_1",
		Step = 4,
		Position = { -606, 22, 512 },
		Size = { 1, 1.2, 1.4 },
		Color = HEN,
		Event = "Pepa2",
		Action = "Ofrecer un bocado",
		Note = note(
			"Pepa, en el camino",
			"Te agachas. Partes un trocito. Nadie grita. Pepa mira el camino, mira el trocito… y viene.",
			"Echas a andar despacio. Detrás, unas patitas: tic, tic, tic."
		),
	},
	{
		Id = "Pepa_3",
		Quest = "Victor_1",
		AfterStep = 4,
		Position = { -634.5, 22, 490 },
		Size = { 1, 1.2, 1.4 },
		Color = HEN,
	},
	{
		Id = "Comedero_1",
		Quest = "Victor_2",
		Step = 3,
		Position = { -637, 22, 504 },
		Size = { 5, 1.4, 1.6 },
		Color = WOOD,
		Event = "Comedero",
		Action = "Rellenar",
		Note = note(
			"El comedero",
			"Echas la mezcla. Un segundo de silencio. Luego, picos, hocicos y una oveja muy decidida.",
			"Un pollito se sube a tu bota y se queda allí, como si fuera suya."
		),
	},
	{
		Id = "Comedero_2",
		Quest = "Victor_2",
		AfterStep = 3,
		Position = { -637, 22, 504 },
		Size = { 5, 1.4, 1.6 },
		Color = WOOD,
	},
	{
		Id = "Bebedero_1",
		Quest = "Victor_3",
		Step = 1,
		Position = { -640, 22, 499 },
		Size = { 3, 1.2, 1.6 },
		Color = { 92, 172, 206 },
		Event = "Agua",
		Action = "Cambiar el agua",
		Note = note(
			"El bebedero",
			"Viertes el agua muy despacio. La luna se rompe en el cubo y se vuelve a juntar.",
			"Una oveja abre un ojo, te reconoce y lo cierra."
		),
	},
	{
		Id = "LavandaNoche_1",
		Quest = "Victor_3",
		Step = 3,
		Choice = { Name = "Calma", Reply = 1 },
		Position = { -866, 22, 506 },
		Size = { 1.4, 1.4, 1.4 },
		Color = { 168, 140, 206 },
		Event = "Calma",
		Action = "Recoger el ramo",
		Note = note(
			"Lavanda para la noche",
			"Un ramo atado con cuerda. La etiqueta dice: «Para quien no duerme. No hay que pagar».",
			"Huele a tarde larga. Bostezas sin querer."
		),
	},
	{
		Id = "AtrilNicolas_1",
		Quest = "Victor_3",
		Step = 3,
		Choice = { Name = "Calma", Reply = 2 },
		Position = { -753, 22, 345 },
		Size = { 1.6, 3.2, 1 },
		Color = WOOD_LIGHT,
		Event = "Calma",
		Action = "Pedir una nana",
		Note = note(
			"El atril de Nicolás",
			"«¿Para gallinas? Es el público más exigente que he tenido.» Afina bajito.",
			"La nana cruza la plaza y el puente. En algún sitio, una oveja suspira."
		),
	},
}

-- Un objeto distinto según lo que el jugador eligió
for reply, name in ipairs({ "Miel de Fresa", "Miel de Manzana", "Miel del Bosque" }) do
	table.insert(
		Props,
		{
			Id = `MenuAmelia_{reply}`,
			Quest = "Amelia_2",
			AfterStep = 2,
			Choice = { Name = "Menu", Reply = reply },
			Position = { -828.5, 23.3, 351 },
			Size = { 3.6, 2.8, 0.4 },
			Color = HONEY,
			Label = name,
		} :: QuestMath.Prop
	)
end
for reply, name in ipairs({ "Plato de Mei Wei", "Pan de Chen Bao", "Menú de los Hermanos" }) do
	table.insert(
		Props,
		{
			Id = `CartelDuelo_{reply}`,
			Quest = "Hermanos_1",
			AfterStep = 5,
			Choice = { Name = "Veredicto", Reply = reply },
			Position = { -909.5, 22, 378 },
			Size = { 4, 2.8, 0.4 },
			Color = PAPER,
			Label = `Hoy: {name}`,
		} :: QuestMath.Prop
	)
end
for reply, color in ipairs({ { 52, 66, 128 }, { 196, 44, 48 }, { 232, 176, 72 } }) do
	table.insert(
		Props,
		{
			Id = `VitrinaLucien_{reply}`,
			Quest = "Lucien_2",
			AfterStep = 2,
			Choice = { Name = "Paleta", Reply = reply },
			Position = { -698, 22, 582 },
			Yaw = 45,
			Size = { 2.4, 5.4, 1.4 },
			Color = color,
		} :: QuestMath.Prop
	)
end
for reply, name in ipairs({ "Trueno", "Botón", "Migas" }) do
	table.insert(
		Props,
		{
			Id = `Pollito_{reply}`,
			Quest = "Victor_2",
			AfterStep = 4,
			Choice = { Name = "Pollito", Reply = reply },
			Position = { -633, 22, 503 },
			Size = { 0.8, 0.9, 0.9 },
			Color = { 252, 214, 88 },
			Event = "PollitoNombre",
			Action = "Saludar",
			Note = note(name, `{name} pía, da una vuelta sobre sí mismo y se sienta en tu bota.`),
		} :: QuestMath.Prop
	)
end

return Props

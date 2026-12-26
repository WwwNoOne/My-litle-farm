--!strict
-- Misiones de Mei Wei y Chen Bao. Guion: docs/NPC_STORIES.md, ficha 20–21. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")

local DAYTIME = { 8, 19 }
local PARTY = { 16, 24 }
local FRUIT = { "Strawberry", "BlueberryBush", "Apple", "AppleTree" }
local HARVEST =
	{ "Tomato", "Carrot", "Turnip", "Pumpkin", "Strawberry", "BlueberryBush", "AppleTree" }

local function wait(npc: string, place: string): QuestMath.Stage
	return { NPC = npc, Kind = "Wait", Place = place }
end

-- Todo el pueblo alrededor de la olla. Quien lleva la escena también está en la lista.
local function town(speaker: string): (QuestMath.Stage, { QuestMath.Stage })
	local cast = {
		wait("MeiWei", "FiestaMei"),
		wait("ChenBao", "FiestaChen"),
	}
	for index, npc in ipairs({
		"Juan",
		"Amelia",
		"Mia",
		"Madeline",
		"Lucas",
		"Luna",
		"Claudia",
		"Curly",
		"Larry",
		"Moe",
		"Sara",
		"Lucien",
		"Sofia",
		"Alfred",
		"Victor",
		"Nicolas",
	}) do
		table.insert(cast, wait(npc, `Fiesta_{index}`))
	end
	table.insert(cast, {
		NPC = "Flora",
		Kind = "Wait",
		Place = "Fiesta_17",
		Template = "NPC_Flora_B",
		Hat = true,
		Needs = "Flora_4",
	})
	for index, stage in ipairs(cast) do
		if stage.NPC == speaker then
			table.remove(cast, index)
			return stage, cast
		end
	end
	error(speaker)
end

local surprise, surpriseWith = town("MeiWei")
local song, songWith = town("Nicolas")
local toast, toastWith = town("ChenBao")

local Hermanos: { QuestMath.Quest } = {
	{
		Id = "Hermanos_1",
		Title = "El gran duelo culinario",
		Giver = "ChenBao",
		Summary = "¿Al pueblo lo conquista un plato o un pan? Los hermanos necesitan un juez. Imparcial. Más o menos.",
		Day = 34,
		Hours = { 8, 18 },
		Requires = { Quests = { "Madeline_1" } },
		Offer = {
			Pages = {
				"¡Tú! ¡Esa cara! ¡Es una cara imparcial! ¡Te necesito!",
				"Mi hermano dice que a un pueblo lo conquista un plato. ¡Un PLATO! ¡Lo conquista el pan!",
				"Serás juez. Y si me traes fruta de tu granja… ¡no es trampa! ¡Es fruta!",
			},
			Replies = {
				{
					Label = "Acepto el cargo",
					Pages = {
						"¡Su señoría! ¡Avisa a Mei Wei! ¡Dile que tiemble, pero con educación!",
					},
				},
				{
					Label = "¿Cobro en panecillos?",
					Pages = {
						"¡Eso sería soborno! …¿De cuántos hablamos? ¡Avisa primero a Mei Wei!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "¡La justicia espera! ¡El pan, regular!" },
				},
			},
		},
		Steps = {
			{
				Hint = "El Restaurante de Mei Wei está junto a la Panadería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Avisa a Mei Wei del duelo",
						Amount = 1,
						NPC = "MeiWei",
					},
				},
				Scene = {
					Pages = {
						"Así que un juez. Bien. No admito favoritismos.",
						"Trae tomates y zanahorias. De los tuyos. Eso no es favoritismo. Es criterio.",
					},
					Replies = {
						{
							Label = "Tu hermano dice que tiembles",
							Pages = { "Yo no tiemblo. Hiervo a fuego lento. Díselo así." },
						},
						{
							Label = "Seré imparcial",
							Pages = { "Mm. Todos lo son, hasta que prueban el caldo." },
						},
					},
				},
			},
			{
				Hint = "Cultiva tomates y zanahorias (semillas en el Vivero) y llévalos al Restaurante.",
				Goals = {
					{ Kind = "Own", Label = "Trae tomates", Amount = 3, Items = { "Tomato" } },
					{ Kind = "Own", Label = "Trae zanahorias", Amount = 3, Items = { "Carrot" } },
					{
						Kind = "Talk",
						Label = "Prueba el plato de Mei Wei",
						Amount = 1,
						NPC = "MeiWei",
					},
				},
				Scene = {
					Take = { Items = { "Tomato" }, Amount = 3 },
					Pages = {
						"Tomate asado, zanahoria en láminas, caldo de ocho horas. Prueba.",
						"No digas nada todavía. …Ahora. ¿Qué notas?",
					},
					Replies = {
						{
							Label = "Noto que es un abrazo",
							Take = { Items = { "Carrot" }, Amount = 3 },
							Pages = {
								"(Se gira a mover la olla. Tarda.) …Demasiada sal, quizá. En mis ojos.",
							},
						},
						{
							Label = "¿Repito? Por ser imparcial",
							Take = { Items = { "Carrot" }, Amount = 3 },
							Pages = {
								"La justicia exige una muestra amplia. Toma. Tienes buen paladar.",
							},
						},
					},
				},
			},
			{
				Hint = "Lleva fresas, arándanos o manzanas a la Panadería.",
				Goals = {
					{ Kind = "Own", Label = "Trae fruta dulce", Amount = 5, Items = FRUIT },
					{
						Kind = "Talk",
						Label = "Prueba el pan de Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Take = { Items = FRUIT, Amount = 5 },
					Pages = {
						"¡Pan de fruta! ¡Con corteza que canta! ¡Escucha! (Lo aprieta. Cruje.) ¡CANTA!",
						"¡Pruébalo! ¡Y por cierto, qué buen pelo tienes hoy! ¡No es soborno!",
					},
					Replies = {
						{
							Label = "Está de escándalo",
							Pages = {
								"¡ESCÁNDALO! ¡Lo ha dicho el juez! ¡Que conste! ¡Que lo escriba alguien!",
							},
						},
						{
							Label = "¿Eso de tu manga es caldo?",
							Pages = {
								"¿Caldo? ¡No! ¡Es… masa líquida! ¡Muy moderna! ¡No mires ahí!",
							},
						},
					},
				},
			},
			{
				Hint = "Algo no cuadra. Mira delante del Restaurante y delante de la Panadería.",
				Goals = {
					{
						Kind = "Event",
						Event = "Migas",
						Label = "Investiga en el Restaurante",
						Amount = 1,
						Place = "Restaurante",
					},
					{
						Kind = "Event",
						Event = "Cucharon",
						Label = "Investiga en la Panadería",
						Amount = 1,
						Place = "Panaderia",
					},
				},
			},
			{
				Hint = "Los dos esperan el veredicto entre las dos puertas (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("MeiWei", "CocinaMei"),
				With = { wait("ChenBao", "CocinaChen") },
				Goals = {
					{
						Kind = "Talk",
						Label = "Da tu veredicto",
						Amount = 1,
						NPC = "MeiWei",
						Place = "CocinaMei",
					},
				},
				Scene = {
					Choice = "Veredicto",
					Pages = {
						"¿Migas en mi chaqueta? Son de… investigación.",
						"@ChenBao ¡Y yo probé tu caldo para ver si estaba malo! ¡Tres veces! ¡No lo estaba!",
						"Silencio. Que hable el juez. ¿Quién gana?",
					},
					Replies = {
						{
							Label = "Gana el plato de Mei Wei",
							Pages = {
								"Lo sabía. …El pan ayudó. Un poco. Bastante.",
								"@ChenBao ¡Ha dicho BASTANTE! ¡He ganado yo también!",
							},
						},
						{
							Label = "Gana el pan de Chen Bao",
							Pages = {
								"@ChenBao ¡SÍ! ¡SÍ! …¿Por qué sonríes tú, si has perdido?",
								"Porque lo hizo mi hermano. No lo repitas.",
							},
						},
						{
							Label = "Lo mejor es mojar el pan en el caldo",
							Pages = {
								"(Se miran. Mojan. Mastican.) …Años discutiendo. Y era esto.",
								"@ChenBao ¡El Menú de los Hermanos! ¡Lo pongo yo en el cartel! ¡No, tú! ¡No, los dos!",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 100,
			Gems = 10,
			Keepsakes = { MenuHermanos = 1 },
			Seeds = { Tomato = 3, Strawberry = 3 },
			Text = "10 gemas · 100 monedas · 6 semillas · Menú de los Hermanos para tu casa",
		},
	},
	{
		Id = "Hermanos_2",
		Title = "El pastel de calabaza gigante",
		Giver = "ChenBao",
		Summary = "El sueño de Chen Bao: un pastel del tamaño de una rueda de carro. Hacen falta calabazas. Y un molde.",
		Day = 61,
		Hours = { 8, 18 },
		Requires = { Quests = { "Hermanos_1", "Sara_1" } },
		Offer = {
			Pages = {
				"¡Hoy he soñado con él otra vez! ¡El pastel! ¡El de calabaza! ¡Así de grande!",
				"(Abre los brazos. Tira una bandeja. No le importa.)",
				"¡Como una rueda de carro! ¡Mei Wei dice que es una locura! ¡Eso es un sí! ¿Me ayudas?",
			},
			Replies = {
				{
					Label = "Una locura, sí. Me apunto",
					Pages = {
						"¡TRES calabazas! ¡Plántalas ya, que tardan! ¡Y el molde, a Sara! ¡Grande! ¡MÁS!",
					},
				},
				{
					Label = "¿Cabe por la puerta?",
					Pages = {
						"¡Ya lo pensaremos! ¡Planta tres calabazas, que tardan! ¡Y el molde, a Sara!",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "¡Lo sueño otra noche más! ¡Cada vez es más grande!" },
				},
			},
		},
		Steps = {
			{
				Hint = "Sara está en la Herrería. Mientras, planta calabazas: tardan en crecer.",
				GiftSeed = "Pumpkin",
				Goals = {
					{
						Kind = "Talk",
						Label = "Encarga el molde a Sara",
						Amount = 1,
						NPC = "Sara",
					},
				},
				Scene = {
					Pages = {
						"¿Un molde como una rueda de carro? ¿Para un PASTEL?",
						"¡Por fin alguien pide algo normal! ¡Tengo una rueda! ¡Tengo un martillo!",
					},
					Replies = {
						{
							Label = "Sin tornillos, que se come",
							Pages = {
								"¡Claro! ¡Los tornillos los pongo por fuera! ¡Es broma! ¡Casi!",
							},
						},
						{
							Label = "¿Y si le pones asas?",
							Pages = {
								"¡Cuatro asas! ¡Se carga entre dos! ¡Qué bien trabajo contigo!",
							},
						},
					},
				},
			},
			{
				Hint = "La mantequilla buena la guarda Claudia, en el Mercado.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Consigue mantequilla de Claudia",
						Amount = 1,
						NPC = "Claudia",
					},
				},
				Scene = {
					Pages = {
						"¿Cuánta mantequilla? …Repite eso, que creo que he oído un kilo.",
						"Chen Bao me debe dos cajas desde enero. Una locura más y le cobro la puerta.",
					},
					Replies = {
						{
							Label = "Invitará a toda la plaza",
							Pages = {
								"¿Gratis? Este hombre no aprende. …Llévatela. Y guárdame un trozo del centro.",
							},
						},
						{
							Label = "Apúntalo a mi caja, la tres",
							Pages = {
								"Tu caja paga siempre. La suya, sonríe. Toma. Y quiero un trozo del centro.",
							},
						},
					},
				},
			},
			{
				Hint = "Cosecha tres calabazas y llévalas a la Panadería.",
				Goals = {
					{ Kind = "Own", Label = "Trae calabazas", Amount = 3, Items = { "Pumpkin" } },
					{
						Kind = "Talk",
						Label = "Entrega todo a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Take = { Items = { "Pumpkin" }, Amount = 3 },
					Pages = {
						"¡Mira qué tres! ¡Preciosas! ¡A esta la llamo Señora! ¡No, no la mires, que va al horno!",
						"@MeiWei Pasaba por aquí. Con mi delantal. Y mi cuchillo bueno. Casualidad.",
					},
					Replies = {
						{
							Label = "Qué casualidad tan preparada",
							Pages = {
								"@MeiWei Corto yo. Él corta torcido. …No me mires. Mira la calabaza.",
							},
						},
						{
							Label = "¿Empezamos los tres?",
							Pages = {
								"¡LOS TRES! ¡Tú, la mezcla! ¡Él, los cortes! ¡Yo, la emoción!",
							},
						},
					},
				},
			},
			{
				Hint = "El molde está delante de la Panadería. Hay que meterlo en el horno. Pesa.",
				Goals = {
					{
						Kind = "Event",
						Event = "Horno",
						Label = "Mete el pastel en el horno",
						Amount = 1,
						Place = "PanaderiaFrente",
					},
				},
			},
			{
				Hint = "Huele desde el puente. Media plaza ha venido a la Panadería (8:00 a 19:00).",
				Hours = DAYTIME,
				Stage = wait("ChenBao", "PanaderiaFrente"),
				With = {
					wait("MeiWei", "CocinaChen"),
					wait("Sofia", "HornoA"),
					wait("Curly", "HornoB"),
					wait("Mia", "HornoC"),
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Prueba el pastel gigante",
						Amount = 1,
						NPC = "ChenBao",
						Place = "PanaderiaFrente",
					},
				},
				Scene = {
					Pages = {
						"¡Ha salido torcido! ¡De este lado! ¡Es mi firma! Mei Wei… prueba tú.",
						"@MeiWei (Mastica. Muy serio. Nadie respira.) Está… aceptable.",
						"¡ACEPTABLE! ¡HA DICHO ACEPTABLE! ¡DELANTE DE GENTE!",
					},
					Replies = {
						{
							Label = "Eso merece un abrazo",
							Pages = {
								"@MeiWei Con harina, no. Con harina, n… (Demasiado tarde.) …Bueno.",
							},
						},
						{
							Label = "¡Un trozo para todos!",
							Pages = {
								"@Curly ¡El mío ya no está! ¡No sé qué ha pasado! ¡Ha sido rapidísimo!",
								"¡Y el centro, para Claudia! ¡Si no, me cobra la puerta!",
							},
						},
						{
							Label = "¿Y mañana, uno más grande?",
							Pages = { "@MeiWei No.", "¡Ha dicho que LO PENSARÁ!" },
						},
					},
				},
			},
		},
		Reward = {
			Coins = 200,
			Gems = 10,
			Keepsakes = { ExhibidorPasteles = 1 },
			Seeds = { Pumpkin = 3 },
			Text = "10 gemas · 200 monedas · 3 semillas de calabaza · Exhibidor de pasteles para tu casa",
		},
	},
	{
		Id = "Hermanos_3",
		Title = "La olla de bienvenida",
		Giver = "Madeline",
		Summary = "Hoy hace años que dos hermanos llegaron con una olla de sopa. El pueblo quiere devolvérsela.",
		Day = 82,
		Hours = { 8, 15 },
		Requires = {
			Quests = {
				"Hermanos_2",
				"Mia_2",
				"Lucas_2",
				"Luna_2",
				"Sofia_2",
				"Madeline_2",
				"Alfred_2",
				"Nicolas_2",
				"Lucien_2",
				"Amelia_2",
				"Flora_2",
				"Claudia_2",
				"Trio_2",
				"Juan_2",
				"Sara_2",
				"Victor_2",
			},
		},
		Offer = {
			Pages = {
				"Chist. Ven, tesoro. Hoy hace años que los hermanos llegaron, con dos maletas.",
				"Hicieron una olla de sopa para todos. No había platos. La sirvieron en tacitas de café.",
				"Hoy les devolvemos la olla. Todo el pueblo. Y ellos no saben nada. ¿Nos ayudas?",
			},
			Replies = {
				{
					Label = "Cuenten conmigo",
					Pages = {
						"Lo sabía. Primero, asegúrate de que no sospechan. Chen Bao no sabe disimular.",
					},
				},
				{
					Label = "¿Curly lo sabe? ¿Y no lo ha dicho?",
					Pages = {
						"Se lo hemos dicho hace diez minutos. Hay que darse prisa. Mira si ellos sospechan.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Te esperamos. Sin ti no se enciende nada." },
				},
			},
		},
		Steps = {
			{
				Hint = "Chen Bao está en la Panadería. Disimula.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira si Chen Bao sospecha",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¡Baja la voz! ¡¡BAJA LA VOZ!! ¡Hoy es el día! ¡El de la sopa!",
						"¡Le estoy haciendo a Mei Wei un pan con forma de olla! ¡En secreto! ¡Que no salga!",
					},
					Replies = {
						{
							Label = "Tu secreto está a salvo",
							Pages = {
								"¡Gracias! ¡A las cuatro abro la puerta y grito! ¡Llevo ensayando un mes!",
							},
						},
						{
							Label = "¿Y él no planea nada?",
							Pages = {
								"¿Mei Wei? ¡Ese ni se acuerda! ¡A las cuatro salgo y grito! ¡Verás qué cara!",
							},
						},
					},
				},
			},
			{
				Hint = "Ahora, Mei Wei. Está en el Restaurante, demasiado tranquilo.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira si Mei Wei sospecha",
						Amount = 1,
						NPC = "MeiWei",
					},
				},
				Scene = {
					Pages = {
						"Hoy cierro a las cuatro. Por inventario.",
						"…Está bien. Es un caldo con mantequilla. Lleva mantequilla porque a él le gusta.",
						"Hoy hace años. Él no se acuerda, claro. No le digas nada.",
					},
					Replies = {
						{
							Label = "Ni una palabra",
							Pages = {
								"Bien. A las cuatro. En punto. No voy a gritar. Quizá un poco.",
							},
						},
						{
							Label = "Qué hermanos tan distintos",
							Pages = {
								"Nada que ver. Él haría ruido. Yo salgo a las cuatro, y en silencio.",
							},
						},
					},
				},
			},
			{
				Hint = "El Mercado pone la fruta y tú, la cosecha: ocho de lo que quieras.",
				Hours = { 7, 20 },
				Stage = wait("Claudia", "Mercado"),
				With = {
					wait("Moe", "MercadoCajas"),
					wait("Larry", "MercadoPuesto"),
					wait("Curly", "ClienteMercado"),
				},
				Goals = {
					{ Kind = "Own", Label = "Trae cosecha fresca", Amount = 8, Items = HARVEST },
					{
						Kind = "Talk",
						Label = "Carga a Ramona con Claudia",
						Amount = 1,
						NPC = "Claudia",
						Place = "Mercado",
					},
				},
				Scene = {
					Take = { Items = HARVEST, Amount = 8 },
					Pages = {
						"Ocho. Bien. Hoy no se cobra. No te acostumbres.",
						"@Curly ¡Ramona lleva flores! ¡Y el taco de pera, lazo! ¡Está nerviosa!",
						"@Larry Cuarenta tazas, diecinueve cucharas. Alguien tendrá que compartir.",
					},
					Replies = {
						{
							Label = "Ramona está guapísima",
							Pages = { "@Curly ¡Se ha puesto roja! ¡Ah, no, son los tomates!" },
						},
						{
							Label = "Comparto yo la cuchara",
							Pages = {
								"Bien dicho. Moe, apunta eso como inversión. Vamos, a la plaza.",
							},
						},
					},
				},
			},
			{
				Hint = "Amelia y Luna guardan las tacitas originales en la Cafetería (11:00 a 20:00).",
				Hours = { 11, 20 },
				Stage = wait("Amelia", "Cafeteria"),
				With = { wait("Luna", "CafeteriaMesa") },
				Goals = {
					{
						Kind = "Talk",
						Label = "Recoge las tacitas con Amelia",
						Amount = 1,
						NPC = "Amelia",
						Place = "Cafeteria",
					},
				},
				Scene = {
					Pages = {
						"Son las mismas tazas de aquel día. Las he lavado una a una. Empecé el lunes.",
						"@Luna Yo he hecho farolitos. Tienen alas. Si sopla viento… bueno, ya verás.",
					},
					Replies = {
						{
							Label = "Luna, son preciosos",
							Pages = {
								"@Luna ¿Sí? …Sí. Me han salido bien. (Lo dice en voz alta. Y no se esconde.)",
							},
						},
						{
							Label = "¿Desde el lunes, Amelia?",
							Pages = {
								"Hice una pausa el miércoles. Y otra el jueves. Llegamos de sobra.",
							},
						},
					},
				},
			},
			{
				Hint = "Alfred y Sofía preparan las flores en el Vivero (8:00 a 20:00).",
				Hours = { 8, 20 },
				Stage = wait("Alfred", "Vivero"),
				With = { wait("Sofia", "ViveroFlores") },
				Goals = {
					{
						Kind = "Talk",
						Label = "Elige las flores con Alfred",
						Amount = 1,
						NPC = "Alfred",
						Place = "Vivero",
					},
				},
				Scene = {
					Pages = {
						"Van todas las que tengo. Y una maceta más: la valiente.",
						"Mi esposa tomó esa sopa. Repitió dos veces. Hoy viene conmigo.",
						"@Sofia Huele a fiesta. Y un poco a jabón. Eso he sido yo.",
					},
					Replies = {
						{
							Label = "La valiente, en el centro",
							Pages = { "Justo ahí. Para que vea a todo el mundo. …Gracias." },
						},
						{
							Label = "¿Le pusiste jabón a la fiesta?",
							Pages = {
								"@Sofia ¡Etiquetado! «Jabón común. Florece en las celebraciones».",
							},
						},
					},
				},
			},
			{
				Hint = "Juan, Sara, Mia y Lucas montan la olla en el sur de la plaza (8:00 a 20:00).",
				Hours = { 8, 20 },
				Stage = wait("Juan", "Fiesta_1"),
				With = {
					wait("Mia", "Fiesta_3"),
					wait("Lucas", "Fiesta_5"),
					wait("Sara", "Fiesta_7"),
				},
				Goals = {
					{
						Kind = "Talk",
						Label = "Revisa la olla con Juan",
						Amount = 1,
						NPC = "Juan",
						Place = "Fiesta_1",
					},
				},
				Scene = {
					Pages = {
						"Está nivelada. Dos veces. Y hoy sí sonrío. Mira.",
						"@Sara ¡Aguanta mil litros! ¡O una vaca! ¡No lo he probado con la vaca!",
						"@Mia ¡Trajimos las manzanas del abuelo! Lucas solo se comió dos.",
					},
					Replies = {
						{
							Label = "Juan, qué sonrisa tan recta",
							Pages = { "La he medido. Ve a buscarlos. Son casi las cuatro." },
						},
						{
							Label = "¿Solo dos, Lucas?",
							Pages = {
								"@Lucas Era control de calidad. Pasaron las dos. Ve por ellos, que casi es la hora.",
							},
						},
					},
				},
			},
			{
				Hint = "A las cuatro, entre el Restaurante y la Panadería. No te lo pierdas (16:00 a 24:00).",
				Hours = PARTY,
				Stage = wait("ChenBao", "CocinaChen"),
				With = { wait("MeiWei", "CocinaMei") },
				Goals = {
					{
						Kind = "Talk",
						Label = "Ve a buscar a los hermanos",
						Amount = 1,
						NPC = "ChenBao",
						Place = "CocinaChen",
					},
				},
				Scene = {
					Pages = {
						"¡¡SORPRESAAA!!",
						"@MeiWei Sorpresa. …¿Cómo que sorpresa? La sorpresa es mía.",
						"¿Te acordabas? ¡¿TE ACORDABAS?! ¡Eso es mantequilla! ¡Huele a mantequilla!",
					},
					Replies = {
						{
							Label = "Hay otra sorpresa. En la plaza",
							Pages = {
								"@MeiWei ¿Otra? No me gustan las… (Mira tu cara.) …Voy por la chaqueta.",
							},
						},
						{
							Label = "Traigan el pan y el caldo. Y vengan",
							Pages = {
								"¿Adónde? ¿Por qué sonríes así? ¡Mei Wei, está sonriendo ASÍ!",
							},
						},
					},
				},
			},
			{
				Hint = "Todos esperan en el sur de la plaza, con las tacitas en alto (16:00 a 24:00).",
				Hours = PARTY,
				Stage = surprise,
				With = surpriseWith,
				Goals = {
					{
						Kind = "Talk",
						Label = "Lleva a los hermanos a la plaza",
						Amount = 1,
						NPC = "MeiWei",
						Place = "FiestaMei",
					},
				},
				Scene = {
					Pages = {
						"Son… todos. Con las tazas. Son las mismas tazas.",
						"@ChenBao Mei. Mei, mira la olla. ¡Es más grande que la nuestra!",
						"@Madeline Ustedes dieron de cenar a un pueblo entero sin conocerlo. Hoy les toca sentarse.",
					},
					Replies = {
						{
							Label = "Bienvenidos a casa",
							Pages = {
								"…Aquel día hice sopa porque no sabía qué decir. (Se afloja el pañuelo.) Hoy tampoco.",
							},
						},
						{
							Label = "¿Es caldo o estás llorando?",
							Pages = {
								"Es vapor. De la olla. …La olla está apagada, ya lo sé. Es vapor.",
							},
						},
					},
				},
			},
			{
				Hint = "Nicolás ha traído la guitarra. Dice que hay una canción pendiente (16:00 a 24:00).",
				Hours = PARTY,
				Stage = song,
				With = songWith,
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide la canción a Nicolás",
						Amount = 1,
						NPC = "Nicolas",
						Place = "Fiesta_16",
					},
				},
				Scene = {
					Recall = {
						Quest = "Nicolas_1",
						Choice = "Cancion",
						Pages = {
							{ "¡Pueblo! Esta se llama «La granja que volvió a cantar»." },
							{
								"¡Pueblo! Esta se llama «Un, dos, tostada». Sí, Mia, va por ti.",
							},
							{ "¡Pueblo! Esta se llama «Donde acaba el camino»." },
						},
					},
					Pages = {
						"La escribí en tu granja. Hoy tiene por fin su público. Y hasta un coro.",
						"@Lucien Y un traje. Que alguien mencione el traje.",
					},
					Replies = {
						{
							Label = "¡Que suene!",
							Pages = {
								"(Un, dos, un, dos. Curly aplaude a destiempo. Víctor marca el compás con un dedo.)",
							},
						},
						{
							Label = "El traje es magnífico, Lucien",
							Pages = {
								"@Lucien Lo sé. Pero dilo más alto. Claudia no te ha oído.",
								"(Suena la canción. Hasta Juan mueve un pie. Dos centímetros.)",
							},
						},
					},
				},
			},
			{
				Hint = "Te han guardado sitio en la mesa del centro (16:00 a 24:00).",
				Hours = PARTY,
				Stage = toast,
				With = toastWith,
				Goals = {
					{
						Kind = "Talk",
						Label = "Brinda con todo el pueblo",
						Amount = 1,
						NPC = "ChenBao",
						Place = "FiestaChen",
					},
				},
				Scene = {
					Pages = {
						"¡Una taza para ti! ¡La primera! ¡Este valle estaba apagado, y llegaste con una azada!",
						"@Mia Mi abuelo decía que una granja no la levanta una persona. La levanta una mesa.",
					},
					Guest = {
						Quest = "Flora_4",
						Pages = {
							"@Flora (Con la boca llena.) ¡Salud, vecinos! ¡Qué fiesta tan elevada! (Te guiña un ojo.)",
						},
					},
					Replies = {
						{
							Label = "Por el valle",
							Pages = {
								"¡POR EL VALLE! (Veinte tazas chocan a la vez. Ninguna se rompe. Juan las cuenta.)",
							},
						},
						{
							Label = "Por quien llega con una maleta",
							Pages = {
								"@MeiWei …Por quien llega. (Levanta la taza.) Y por quien le guarda un sitio.",
							},
						},
						{
							Label = "Por repetir plato",
							Pages = {
								"@Madeline ¡Eso! ¡Que nadie se vaya sin repetir! ¿Tú has comido? ¿Seguro?",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 300,
			Gems = 15,
			Keepsakes = { TazaAniversario = 1, CuadroAniversario = 1 },
			Text = "15 gemas · 300 monedas · Taza del Aniversario y Cuadro del pueblo para tu casa",
		},
	},
}

return Hermanos

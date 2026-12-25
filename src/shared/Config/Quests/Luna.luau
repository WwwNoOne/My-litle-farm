--!strict
-- Misiones de Luna. Guion: docs/NPC_STORIES.md, ficha 03. Fechas: docs/NPC_TIMELINE.md.

local QuestMath = require("../../Core/QuestMath")
local RepairConfig = require("../RepairConfig")

local NIGHT = { 20, 5 }
local RAMP = RepairConfig.Structures.Escalera_6

local Luna: { QuestMath.Quest } = {
	{
		Id = "Luna_1",
		Title = "La luz que faltaba",
		Giver = "Luna",
		Summary = "Alguien caza insectos de noche, los dibuja y los suelta. Y sale corriendo si la miras.",
		Day = 5,
		Requires = {},
		-- Sin propuesta: empieza al verla por primera vez
		Steps = {
			-- I · La chica de la red
			{
				Hint = "Dicen que al anochecer hay alguien con una red en la plaza del pueblo.",
				Secret = 1,
				Quiet = true,
				Hours = { 18, 23 },
				Goals = {
					{
						Kind = "Event",
						Event = "Huida1",
						Label = "Busca a la chica de la red",
						Amount = 1,
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Meet",
					Place = "PlazaOeste",
					From = "CafeteriaMesa",
					Event = "Huida1",
					Net = true,
					Beats = {
						{ Say = "¡…!", Wait = 0.9 },
						{ To = "CafeteriaMesa", Speed = 19 },
					},
				},
			},
			{
				Hint = "Se le ha caído algo junto al farol.",
				Goals = {
					{
						Kind = "Event",
						Event = "Servilleta",
						Label = "Mira lo que se le cayó",
						Amount = 1,
						Place = "PlazaOeste",
					},
				},
			},
			-- II · Otra vez tú
			{
				Hint = "Le gustan los sitios sin faroles. Detrás de tu casa, de noche, no hay ninguno.",
				RestHint = "Una servilleta de la cafetería con unas alas dibujadas. Ya volverá a aparecer.",
				WaitDays = 3,
				Quiet = true,
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Huida2",
						Label = "Busca a la chica de la red",
						Amount = 1,
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Meet",
					Place = "CasaAtras",
					From = "MiradorLuna",
					Event = "Huida2",
					Net = true,
					Beats = {
						{ Say = "¡Otra vez tú!", Wait = 0.7 },
						{ To = "HuidaGranja", Speed = 18 },
						{ Wait = 0.5 },
						{ To = "CasaAtras", Speed = 12 },
						{ Say = "Por aquí no, pequeño. Te van a pisar.", Wait = 1.8 },
						{ To = "MiradorLuna", Speed = 19 },
					},
				},
			},
			{
				Hint = "Volvió dos pasos antes de irse. ¿Por qué?",
				Goals = {
					{
						Kind = "Event",
						Event = "Huella",
						Label = "Mira la huella de barro",
						Amount = 1,
						Place = "CasaAtras",
					},
				},
			},
			-- III · La ventana
			{
				Hint = "Hay algo enganchado en tu ventana. Si amanece, vuelve a mirar otra noche.",
				RestHint = "Una huella de barro, y otra de seis patas. Algo me dice que volverá.",
				WaitDays = 5,
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Cortina",
						Label = "Revisa tu casa (desde las 20:00)",
						Amount = 1,
						Place = "VentanaCasa",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "VentanaCasa",
					From = "MiradorLuna",
					Net = true,
					Jar = true,
				},
			},
			{
				Hint = "Esta vez no ha salido corriendo. Estará junto a tu ventana desde las 20:00.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Habla con ella en la ventana",
						Amount = 1,
						NPC = "Luna",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "VentanaCasa",
					From = "MiradorLuna",
					Net = true,
					Jar = true,
				},
				Scene = {
					Choice = "Invitacion",
					Pages = {
						"Perdón. El escarabajo entró solo. Yo… también, casi.",
						"Mira el frasco. Es una luciérnaga. Ya va a salir. Quiero soltarla con las demás, en el Lago Superior.",
						"Dibujé el camino, por la Rampa del Lago. ¿Me acompañas?",
					},
					Replies = {
						{
							Label = "Claro. Cuenta conmigo",
							Pages = {
								"¿De verdad? …Te espero al pie de la rampa. Con el frasco bien agarrado.",
							},
						},
						{
							Label = "¿No vas a salir corriendo esta vez?",
							Pages = {
								"No. Tiene las alas a medio abrir. Si corro, se marea.",
								"Te espero al pie de la rampa. Quieta. Lo prometo.",
							},
						},
						{
							Label = "Mejor lo planeamos en la cafetería",
							Pages = {
								"Entonces mañana… No. Si lo pienso mucho, me escondo detrás del menú.",
								"Te espero al pie de la rampa.",
							},
						},
					},
				},
			},
			-- IV · El camino al Lago Superior
			{
				Hint = `La rampa pide {RAMP.CostWood} de madera, {RAMP.CostStone} de piedra y {RAMP.CostCoins} monedas.`,
				Goals = {
					{
						Kind = "Repair",
						Structure = "Escalera_6",
						Label = "Repara la Rampa del Lago",
						Amount = 1,
						Place = "RampaPie",
					},
				},
				Hours = NIGHT, -- solo para verla esperar; reparar cuenta a cualquier hora
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "RampaPie",
					From = "CampoCentro",
					Net = true,
					Jar = true,
				},
			},
			{
				Hint = "Luna espera al pie de la rampa. Si amanece, volverá la noche siguiente.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Reúnete con Luna (desde las 20:00)",
						Amount = 1,
						NPC = "Luna",
						Place = "RampaPie",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "RampaPie",
					From = "CampoCentro",
					Net = true,
					Jar = true,
				},
				Scene = {
					Pages = {
						"¿Tú hiciste esto? He mirado todas las tablas. No cruje ninguna.",
						"Se está moviendo. Creo que ya sabe adónde vamos. Entonces… ¿subimos?",
					},
					Replies = {
						{
							Label = "Subir con Luna",
							Pages = { "Vale. Yo voy delante. Si te quedas atrás, te espero." },
						},
						{
							Label = "Dame la mano en la primera tabla",
							Pages = { "…Vale. Pero solo hasta la segunda. O hasta la última." },
						},
						{
							Label = "Espera, me falta algo",
							Decline = true,
							Pages = { "Tranquilidad. Ella tampoco tiene prisa. Aquí estamos." },
						},
					},
				},
			},
			{
				Hint = "Sigue a Luna hasta la orilla. Si amanece, saldrán otra vez de la rampa.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Orilla",
						Label = "Sube con Luna al Lago Superior",
						Amount = 1,
						NPC = "Luna",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Lead",
					Place = "OrillaLago",
					From = "RampaPie",
					Event = "Orilla",
					Net = true,
					Jar = true,
					Say = "Cuidado con la primera tabla. Dame la mano.",
					WaitSay = "Te espero. No corro, lo prometo.",
				},
			},
			-- V · Abre la mano
			{
				Hint = "Luna está en la orilla del Lago Superior, con el frasco. Solo de noche.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Acércate a Luna junto al agua",
						Amount = 1,
						NPC = "Luna",
						Place = "OrillaLago",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "OrillaLago",
					From = "RampaPie",
					Net = true,
					Jar = true,
				},
				Scene = {
					Choice = "Mano",
					Pages = {
						"Aquí. ¿Ves la orilla? Todavía está oscura.",
						"Se ha subido a mi dedo. Acerca la mano. Despacio…",
					},
					Replies = {
						{
							Label = "Ofrecerle el dedo",
							Pages = { "Camina por tu mano. Hace cosquillas, ¿verdad? …Ahí va." },
						},
						{
							Label = "Apartar la hoja",
							Pages = { "Ahora tiene sitio para abrir las alas. …Ahí va." },
						},
						{
							Label = "No mover ni un pelo",
							Pages = { "Así. Cree que eres un árbol. Es un cumplido. …Ahí va." },
						},
					},
				},
			},
			{
				Hint = "La orilla se ha llenado de luces. Luna sigue ahí.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Quédate un poco con Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "OrillaLago",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "OrillaLago",
					From = "RampaPie",
					Net = true,
				},
				Scene = {
					Choice = "Despedida",
					Pages = {
						"Primero una. Luego cinco. Luego todas… Le contestaron.",
						"¿Nos quedamos un poquito más?",
					},
					Replies = {
						{
							Label = "Todo lo que quieras",
							Pages = {
								"Entonces, hasta que cuente cien. Aviso: cuento muy despacio.",
							},
						},
						{
							Label = "Ya no sales corriendo",
							Pages = { "No. Es que tú no espantas nada." },
						},
					},
				},
			},
			-- VI · Otra salida
			{
				Hint = "Luna está en la cafetería y la plaza norte, de 11:00 a 18:00.",
				RestHint = "Las luciérnagas se quedaron en el lago. Mañana, Luna trabaja en la cafetería.",
				WaitDays = 1,
				Hours = { 11, 18 },
				Goals = {
					{
						Kind = "Talk",
						Label = "Visita a Luna (de 11:00 a 18:00)",
						Amount = 1,
						NPC = "Luna",
						Place = "CafeteriaMesa",
					},
				},
				Scene = {
					Choice = "Red",
					Pages = {
						"Salí a buscarte. Bueno… hasta la puerta. Es un avance.",
						"Esta red es más pequeña que la mía. Es para ti. Yo te enseño.",
					},
					Replies = {
						{
							Label = "¿Y el cuaderno?",
							Pages = {
								"También. A medias: tú miras y yo dibujo. O al revés, si te atreves.",
							},
						},
						{
							Label = "Prometo no espantar a nadie",
							Pages = {
								"Ni a mí, ¿vale? …Toma. El cuaderno, desde hoy, es compartido.",
							},
						},
						{
							Label = "Se te ve la red por encima de la cabeza",
							Pages = {
								"¿Desde el primer día? …¿Y no dijiste nada? Toma. El cuaderno también es tuyo.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 0,
			Gems = 10,
			Keepsakes = { RedInsectos = 1, CuadernoLuna = 1 },
			Text = "10 gemas · Red de insectos y cuaderno compartido para tu casa",
		},
	},
	{
		Id = "Luna_2",
		Title = "La polilla de las dos lunas",
		Giver = "Luna",
		Summary = "Hay una polilla con dos manchas que solo sale de noche. Luna quiere que estrene el cuaderno.",
		Day = 24,
		Hours = { 20, 24 },
		Requires = { Quests = { "Luna_1" } },
		Offer = {
			Pages = {
				"Shh. Traje el cuaderno. La primera página sigue en blanco. A propósito.",
				"Hay una polilla con dos manchas, como dos lunas. La he visto tres veces. Nunca quieta.",
				"¿Salimos a buscarla? Trae tu red. Empezamos por los faroles de la plaza.",
			},
			Replies = {
				{
					Label = "Red lista, pies de puntillas",
					Pages = {
						"No hace falta ir de puntillas todavía. …Pero me gusta. En la plaza oeste.",
					},
				},
				{
					Label = "¿Y si la espanto yo?",
					Pages = {
						"Entonces la buscamos otra noche. No me importa que haya otra noche. En la plaza oeste.",
					},
				},
				{
					Label = "Esta noche no",
					Decline = true,
					Pages = { "Vale. Las polillas también se toman noches libres." },
				},
			},
		},
		Steps = {
			{
				Hint = "Luna está en la plaza oeste con Curly, que no se atreve ni a respirar. Desde las 20:00.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Ve a la plaza (desde las 20:00)",
						Amount = 1,
						NPC = "Curly",
						Place = "PlazaRamona",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "PlazaOeste",
					From = "CafeteriaMesa",
					Net = true,
				},
				With = {
					{ NPC = "Curly", Kind = "Wait", Place = "PlazaRamona", From = "PlazaSur" },
				},
				Scene = {
					Pages = {
						"(Sin mover los labios.) No te acerques. Hay un bicho en la rueda de Ramona. Frené en seco.",
						"Llevo así veinte minutos. Me pica la nariz. Ramona está siendo muy valiente.",
						"@Luna Dos manchas… No. Esta tiene una sola. Pero es preciosa. Gracias, Curly.",
					},
					Replies = {
						{
							Label = "Ya puedes respirar, Curly",
							Pages = {
								"¡FFFUAAAH! ¡Se ha ido volando! ¿Ha sido por mí? Ha sido por mí. Perdón, bicho.",
							},
						},
						{
							Label = "Ramona se merece un aplauso",
							Pages = {
								"(Aplaude con un solo dedo.) Así, bajito. Que luego se lo cree.",
							},
						},
					},
				},
			},
			{
				Hint = "Luna sube a la Colina de flores, por la rampa del norte. Solo de noche.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Subida",
						Label = "Sube con Luna a la colina",
						Amount = 1,
						NPC = "Luna",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Lead",
					Place = "ColinaFlores",
					From = "PlazaOeste",
					Event = "Subida",
					Net = true,
					Say = "Arriba hay flores que se abren de noche. Ven.",
					WaitSay = "Te espero. Sin correr.",
				},
			},
			{
				Hint = "Algo aletea entre las flores de la colina. Solo de noche.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Polilla2",
						Label = "Mira entre las flores",
						Amount = 1,
						Place = "ColinaFlores",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "ColinaFlores",
					From = "RampaColina",
					Net = true,
				},
			},
			{
				Hint = "El último sitio es el borde de tu granja, detrás de la casa. Solo de noche.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Event",
						Event = "Polilla3",
						Label = "Usa la red detrás de tu casa",
						Amount = 1,
						Place = "MiradorLuna",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "MiradorLuna",
					From = "HuidaGranja",
					Net = true,
				},
			},
			{
				Hint = "Luna está dibujando a toda prisa, detrás de tu casa. Desde las 20:00.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Mira el dibujo de Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "MiradorLuna",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "MiradorLuna",
					From = "HuidaGranja",
					Net = true,
				},
				Scene = {
					Choice = "Polilla",
					Pages = {
						"Dos manchas. Dos. La has atrapado sin tocarle ni una escama.",
						"Ya está. Ya puede irse. (Abre la red. La polilla da una vuelta y se pierde.)",
						"Nunca había dibujado tan rápido… ¿Cómo la llamamos en el cuaderno?",
					},
					Replies = {
						{
							Label = "La viajera",
							Pages = {
								"La viajera. Sí. Venía de lejos, se le notaba. Firma aquí, en la primera página.",
							},
						},
						{
							Label = "Dos lunas",
							Pages = {
								"Dos lunas. Una es suya y la otra… Bueno. Firma aquí. En la primera página.",
							},
						},
						{
							Label = "Estrellita",
							Pages = {
								"Estrellita. Le va a hacer ilusión. Firma aquí, en la primera página. Al lado de mi nombre.",
							},
						},
					},
				},
			},
			{
				Hint = "Pásate por la Cafetería. Amelia tiene cara de saber algo.",
				RestHint = "La primera página del cuaderno tiene dos firmas. Mañana, un café.",
				WaitDays = 1,
				Goals = {
					{ Kind = "Talk", Label = "Pasa a ver a Amelia", Amount = 1, NPC = "Amelia" },
				},
				Scene = {
					Recall = {
						Choice = "Polilla",
						Pages = {
							{ "Buenos días. Ya me han presentado a La viajera." },
							{ "Buenos días. Ya me han presentado a Dos lunas." },
							{ "Buenos días. Ya me han presentado a Estrellita." },
						},
					},
					Pages = {
						"Luna me contó la salida entera. Dos veces. Luna, que habla tres palabras al día.",
						"Te ha dejado esto. Lo enmarqué yo, por eso tardó.",
					},
					Replies = {
						{
							Label = "¿Qué más dijo?",
							Pages = { "Eso, que te lo cuente ella. Tú dale tiempo. Y café." },
						},
						{
							Label = "Es un dibujo precioso",
							Pages = {
								"Díselo cuando no tenga una bandeja en la mano. Por las tazas.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 70,
			Gems = 10,
			Keepsakes = { CuadroPolilla = 1 },
			Text = "10 gemas · 70 monedas · Cuadro de la polilla para tu casa",
		},
	},
	{
		Id = "Luna_3",
		Title = "La constelación de La Cuchara",
		Giver = "Luna",
		Summary = "Las constelaciones de los libros aburren a Luna. Ella tiene las suyas, y quiere enseñártelas.",
		Day = 30,
		Hours = { 11, 24 },
		Requires = { Quests = { "Luna_2", "Mia_3" } },
		Offer = {
			Pages = {
				"Te voy a contar una cosa, pero no te rías. Me invento las constelaciones.",
				"Las de los libros son todas señores con espadas. Yo tengo La Cuchara.",
				"Esta noche va a estar despejado. ¿Subes conmigo a la Montaña Mirador?",
			},
			Replies = {
				{
					Label = "Quiero conocer La Cuchara",
					Pages = {
						"Está un poco torcida. Como las buenas. ¿Traes algo caliente? Amelia y Chen Bao sabrán qué.",
					},
				},
				{
					Label = "¿Hay también un Tenedor?",
					Pages = {
						"…No se me había ocurrido. Lo buscamos. ¿Traes algo caliente? Pregunta a Amelia y a Chen Bao.",
					},
				},
				{
					Label = "Ahora no puedo",
					Decline = true,
					Pages = { "Las estrellas no se mueven. Bueno, sí. Pero vuelven." },
				},
			},
		},
		Steps = {
			{
				Hint = "Amelia atiende la Cafetería, al norte de la plaza.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide dos tazas a Amelia",
						Amount = 1,
						NPC = "Amelia",
					},
				},
				Scene = {
					Pages = {
						"Dos tazas para la montaña. La grande es la de Luna. No se lo digas, se pone roja.",
						"Les pongo platito encima, para que las estrellas no caigan dentro.",
					},
					Replies = {
						{
							Label = "¿Caen muchas?",
							Pages = { "Si no miras, no. Suban despacio." },
						},
						{
							Label = "Mejor tres, por si viene alguien",
							Pages = {
								"Tres. Mia preguntó por el cielo esta mañana. Qué casualidad tan tranquila.",
							},
						},
					},
				},
			},
			{
				Hint = "La Panadería está al lado de la Cafetería.",
				Goals = {
					{
						Kind = "Talk",
						Label = "Pide panecillos a Chen Bao",
						Amount = 1,
						NPC = "ChenBao",
					},
				},
				Scene = {
					Pages = {
						"¿Merienda nocturna? ¿EN UNA MONTAÑA? ¿Y yo aquí, durmiendo a las ocho como un pan?",
						"Llévate los redondos. Son lunas. ¡No lo había pensado hasta ahora! ¡Soy un genio!",
					},
					Replies = {
						{
							Label = "Te guardaremos una estrella",
							Pages = { "¡Con mantequilla! ¡Que sea con mantequilla!" },
						},
						{
							Label = "Eres un genio con sueño",
							Pages = {
								"Los mejores lo somos. ¡Buenas noches! ¿O buenos días? ¡Da igual!",
							},
						},
					},
				},
			},
			{
				Hint = "La subida a la Montaña Mirador está al norte del pueblo, pasado el lago. Desde las 20:00.",
				Hours = NIGHT,
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Sube al mirador (desde las 20:00)",
						Amount = 1,
						NPC = "Luna",
						Place = "MiradorPueblo",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "MiradorPueblo",
					From = "MiradorSubida",
					Net = true,
				},
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "MiradorLado", From = "MiradorSubida" },
				},
				Scene = {
					Choice = "Brillo",
					Pages = {
						"@Mia ¡Traje un cartón con agujeros! Si miras por aquí, hay estrellas aunque se nuble.",
						"Es muy buena idea. …Oye. Una noche vi un brillo en el bosque. Hacia tu granja.",
						"No era una estrella. ¿Fuiste tú?",
					},
					Replies = {
						{
							Label = "Era una estrella que se perdió",
							Pages = {
								"@Mia (Tose muy fuerte.)",
								"…Vale. Las perdidas también necesitan que alguien les guarde el secreto. No pregunto más.",
							},
						},
						{
							Label = "Sonreír sin decir nada",
							Pages = {
								"Esa sonrisa la conozco. Es la que pongo yo con las polillas raras. Vale. No pregunto.",
							},
						},
						{
							Label = "Mia, que ronca con luces",
							Pages = {
								"@Mia ¡Oye!",
								"Jajaja. No es verdad. Pero es una respuesta muy buena. Me la quedo.",
							},
						},
					},
				},
			},
			{
				Hint = "Luna está señalando el cielo desde el mirador. Desde las 20:00.",
				Hours = NIGHT,
				Chain = true,
				Goals = {
					{
						Kind = "Talk",
						Label = "Inventa una constelación con Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "MiradorPueblo",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "MiradorPueblo",
					From = "MiradorSubida",
					Net = true,
				},
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "MiradorLado", From = "MiradorSubida" },
				},
				Scene = {
					Choice = "Constelacion",
					Pages = {
						"Mira. Esa curva y ese palito. La Cuchara. ¿La ves?",
						"Al lado hay un hueco con cinco estrellas sin dueño. Te lo regalo. Ponle nombre.",
					},
					Replies = {
						{
							Label = "La Tostada",
							Pages = {
								"¿La…? Jajaja. ¡Es que es cuadrada! ¡Es una tostada! Jajaja, ay, se me cae la taza.",
							},
						},
						{
							Label = "Curly persiguiendo a Ramona",
							Pages = {
								"Jajaja. ¡Es verdad! ¡Esa es la rueda! Jajaja. No puedo. No puedo respirar.",
							},
						},
						{
							Label = "La Red de Luna",
							Pages = {
								"¿La mía? …Pero si es grande. Se ve desde todas partes. Jaja. Me has puesto en el cielo.",
							},
						},
					},
				},
			},
			{
				Hint = "Luna quiere decirte algo antes de que amanezca.",
				Hours = NIGHT,
				Goals = {
					{
						Kind = "Talk",
						Label = "Escucha a Luna",
						Amount = 1,
						NPC = "Luna",
						Place = "MiradorPueblo",
					},
				},
				Stage = {
					NPC = "Luna",
					Kind = "Wait",
					Place = "MiradorPueblo",
					From = "MiradorSubida",
					Net = true,
				},
				With = {
					{ NPC = "Mia", Kind = "Wait", Place = "MiradorLado", From = "MiradorSubida" },
				},
				Scene = {
					Pages = {
						"Ya está en el cuaderno. Con tu nombre. Ahora existe.",
						"Antes siempre miraba el cielo a solas. Contigo ya no me dan ganas de esconderme.",
					},
					Replies = {
						{
							Label = "Aquí me tienes cuando quieras",
							Pages = {
								"Entonces, siempre que esté despejado. Y si se nubla, tenemos el cartón. Toma. Lo hice yo.",
							},
						},
						{
							Label = "Y yo sin haber visto el Tenedor",
							Pages = {
								"Tendremos que subir otra noche. …Lo digo a propósito. Toma. Para cuando se nuble.",
							},
						},
					},
				},
			},
		},
		Reward = {
			Coins = 80,
			Gems = 15,
			Keepsakes = { ProyectorEstrellas = 1 },
			Text = "15 gemas · 80 monedas · Proyector de estrellas para tu casa",
		},
	},
}

return Luna

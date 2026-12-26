--!strict
-- Repertorio fijo de cada NPC. Añadir una anécdota es añadir una línea en Talk:
--   { Pages = { "Primera página.", "Segunda página." }, Once = "Mia_Columpio", MinTalks = 3 }
-- Period = "Morning" | "Afternoon" | "Night" la limita a una parte del día.
-- MinTalks = conversaciones previas. Once = se cuenta una sola vez en la partida (id único).
-- Flag = estado del juego: "HasCrops", "Carrying", "MagicStarted", "BridgeRepaired", "Following",
-- el id de una misión ("Trio_1": el jugador ya la terminó) y
-- "Servilleta" (encontró el dibujo de Luna y aún no la conoce bien).

local DialogueMath = require("../Core/DialogueMath")

type Line = DialogueMath.Line

export type Repertoire = {
	First: { string }, -- primer encuentro
	Greetings: { Line }, -- al abrir la conversación
	Hello: { string }, -- saludo corto en burbuja al pasar cerca
	Talk: { Line },
	Bye: { string },
}

local function l(...: string): Line
	return { Pages = { ... } }
end

local function at(period: string, ...: string): Line
	return { Pages = { ... }, Period = period }
end

local function when(flag: string, ...: string): Line
	return { Pages = { ... }, Flag = flag }
end

local function later(talks: number, ...: string): Line
	return { Pages = { ... }, MinTalks = talks }
end

local Dialogue: { [string]: Repertoire } = {
	Mia = {
		First = {
			"¡Por fin te encuentro! Soy Mia.",
			"Mi abuelo cuidaba esta granja. Cada rincón me recuerda a él.",
			"Si quieres, te acompaño mientras trabajas. O dime qué necesitas y me pongo a ello.",
		},
		Greetings = {
			at("Morning", "¡Buenos días! ¿Por dónde empezamos hoy?"),
			at("Afternoon", "¿Un descanso? Te lo has ganado."),
			at("Night", "Qué tranquila está la granja a estas horas."),
			l("¡Hola! Justo estaba pensando en la granja."),
		},
		Hello = { "¡Hola!", "¡Por aquí!", "¿Cómo va todo?" },
		Talk = {
			{
				Pages = {
					"¡Ay! Esa rama casi me da en la frente.",
					"Antes necesitaba los hombros de mi abuelo para alcanzarla.",
				},
				Flag = "Cleared",
				Once = "Mia_Rama",
			},
			l("Mi abuelo decía que la tierra escucha. Yo le hablo a las semillas, por si acaso."),
			l(
				"Cuando era pequeña, esta casa me parecía enorme.",
				"Ahora me parece del tamaño justo."
			),
			l(
				"Si riegas los cultivos crecen más rápido. Parece obvio, pero siempre se nos olvida uno."
			),
			l("A veces encuentro una herramienta vieja y me quedo un rato mirándola."),
			l("Lucas arregla las cosas sin decir nada. Luego espera a ver si te das cuenta."),
			l("Quiero que el valle vuelva a oler a fruta madura."),
			at("Morning", "Me encanta el rocío. Te moja los zapatos, pero vale la pena."),
			at(
				"Afternoon",
				"La luz de la tarde sobre los campos… eso no lo tienen en la ciudad."
			),
			at("Night", "Mi abuelo salía a mirar el cielo antes de dormir. Yo hago lo mismo."),
			when("HasCrops", "¡Mira esos brotes! Hace nada aquí solo había tierra dura."),
			when(
				"MagicStarted",
				"El Árbol Mágico brilla más desde que lo cuidas. ¿Lo has notado?"
			),
			when(
				"BridgeRepaired",
				"¡Un puente arreglado! Llevaba años sin poder cruzar por ahí."
			),
			later(6, "Al principio dudaba de volver. Me alegra haberlo hecho contigo aquí."),
		},
		Bye = { "¡Nos vemos!", "Estaré por aquí.", "¡Ánimo con eso!" },
	},
	Lucas = {
		First = {
			"Hola. Soy Lucas.",
			"Se me da bien arreglar cosas y no me asusta madrugar.",
			"Si hay trabajo pendiente, dímelo sin rodeos.",
		},
		Greetings = {
			at("Morning", "Buenas. Ya llevo un rato despierto."),
			at("Afternoon", "Aquí sigo. ¿Qué hace falta?"),
			at("Night", "Mañana más. Pero dime."),
			l("Dime."),
		},
		Hello = { "Buenas.", "Hola.", "Todo en orden." },
		Talk = {
			l("Una cerca bien puesta dura años. Una mal puesta dura hasta el primer viento."),
			l("Revisa siempre los tablones antes de cruzar un puente. Créeme."),
			l("Mia habla con las plantas. No lo digas, pero creo que le funciona."),
			l("Los escombros grandes, con pico. Los troncos, con hacha. No al revés."),
			l("Me gusta el ruido del martillo. Sabes que algo está quedando mejor."),
			l("Juan, el de la ferretería, sabe el precio de cada clavo. De cada uno."),
			l("No soy de hablar mucho. Pero se está bien aquí."),
			at("Morning", "Por la mañana la madera está húmeda. Mejor cortar más tarde."),
			at("Afternoon", "Voy al pueblo de vez en cuando. Por materiales. Y por pan."),
			at(
				"Night",
				"De noche se oye todo: el río, los grillos y alguna bisagra que tengo que aceitar."
			),
			when("Carrying", "Esa canasta pesa. Déjala en la Mesa de Carga si vas a tardar."),
			when("BridgeRepaired", "Buen trabajo con el puente. Lo he probado saltando encima."),
			later(6, "Antes iba de trabajo en trabajo. Este es el primero que no quiero terminar."),
			when(
				"Lucien_1",
				"¿La chaqueta? Tiene bolsillos. No digas nada. Ya sé que me queda bien."
			),
		},
		Bye = { "Hasta luego.", "Vuelvo a lo mío.", "Bien." },
	},
	Flora = {
		First = {
			"Los hongos me avisaron de tus pasos.",
			"Soy Flora. Cuido de este árbol, o quizá él cuida de mí.",
			"Tráele esencia y despertarán sus ramas. Cada fruto de luz es una promesa cumplida.",
		},
		Greetings = {
			l("El bosque te reconoce."),
			l("Siéntate un momento. Aquí el tiempo no corre."),
			at("Night", "De noche el árbol respira más hondo. Escucha."),
			at("Morning", "La luz acaba de llegar al estanque. Igual que tú."),
		},
		Hello = { "Bienvenida sea tu calma.", "Pisa con cuidado.", "Shh… escucha." },
		Talk = {
			l(
				"La esencia mágica nace en los hongos luminosos. Recógela con respeto y volverá a brotar."
			),
			l("Cada rama guarda un don distinto: la tierra, las manos, la fuerza…"),
			l("Un árbol no crece deprisa. Crece bien."),
			l("Los nenúfares se cierran cuando alguien miente. Hoy están abiertos."),
			l("Las raíces de este árbol llegan más lejos que tus cercas."),
			l("¿Las luciérnagas? No las traje yo. Vinieron a ver quién eras."),
			l("Nunca preguntes su edad a un árbol. Es de mala educación."),
			at("Night", "Las luces de los frutos son las primeras estrellas del bosque."),
			at("Afternoon", "Al caer la tarde el musgo se vuelve dorado. Dura un suspiro."),
			when("MagicStarted", "Has despertado una rama. El árbol recuerda tu nombre."),
			when("HasCrops", "Tus cultivos beben de la misma agua que este estanque."),
			later(5, "Muchos vienen a pedir. Tú también vienes a conversar. Eso se nota."),
		},
		Bye = { "El sendero te guarda.", "Vuelve cuando el bosque te llame.", "Ve en calma." },
	},
	Claudia = {
		First = {
			"¿Vienes a vender o a mirar? Aquí se trabaja.",
			"Soy la señora Claudia y este mercado funciona porque yo lo hago funcionar.",
			"Trae buena cosecha y te pagaré lo justo. Ni una moneda menos.",
		},
		Greetings = {
			at("Morning", "Llegas a buena hora. Lo fresco se vende temprano."),
			l("A ver qué me traes hoy."),
			l("Rápido, que tengo cola. Bueno, la tendré."),
		},
		Hello = { "¡Producto fresco!", "¡Moe, esas cajas!", "Buenas. Pasa, pasa." },
		Talk = {
			l("Moe, Larry y Curly son buenos chicos. No se lo digas a ellos."),
			l("Una manzana golpeada no se tira. Se vende para tarta y se dice la verdad."),
			l("Yo no regateo. Pongo el precio correcto a la primera."),
			l("Empecé con una mesa y dos cajas. Ahora mira."),
			l("La calabaza ocupa mucho, pero da gusto verla en el puesto."),
			l("Quien riega todos los días vende todos los días. No hay más secreto."),
			l("Chen Bao me compra trigo y me paga en panecillos. Buen trato."),
			at(
				"Afternoon",
				"Por la tarde vienen los que se olvidaron de comprar por la mañana. Siempre los mismos."
			),
			at("Night", "¿A estas horas? El mercado cierra cuando yo digo. Pasa."),
			when("Carrying", "¿Eso que cargas es para mí? Pues no lo pasees más."),
			when(
				"HasCrops",
				"He oído que ya tienes cultivos. Los quiero en mi puesto, no en tu inventario."
			),
			later(5, "Trabajas bien. No lo repito, así que recuérdalo."),
			when("Claudia_1", "La número tres va bien. Llénala más."),
			when("Claudia_3", "Me senté ayer. Diez minutos. No se lo cuentes a los chicos."),
			when("Lucien_3", "¿Este pañuelo? Me lo encontré. En mi cuello. Circule."),
		},
		Bye = { "Vuelve con cosecha.", "Hala, a trabajar.", "Hasta pronto." },
	},
	Alfred = {
		First = {
			"Ah, visita nueva. Pasa, pasa, cuidado con las macetas.",
			"Soy Alfred. El viejo Alfred, dicen. No les falta razón.",
			"A mi esposa le encantaban las flores. Por eso sigo aquí, cuidándolas.",
		},
		Greetings = {
			at("Morning", "Buenos días. Las flores ya han desayunado."),
			l("Qué alegría verte. Tengo semillas nuevas… o eso creo."),
			at("Afternoon", "Buenas tardes. Justo iba a sentarme un rato."),
		},
		Hello = { "Buenos días tenga usted.", "Huele esa, huele.", "Hola, hola." },
		Talk = {
			l("Las semillas no entienden de prisa. A mi edad, yo tampoco."),
			l(
				"Ella elegía siempre la flor más pequeña del ramo. Decía que era la más valiente."
			),
			l("La zanahoria agradece la tierra suelta. Y yo una silla."),
			l("El arándano da fruto más de una vez. Es una planta generosa."),
			l("Un manzano se planta para uno mismo y también para quien venga después."),
			l("Hablo con las plantas. Lo preocupante sería que me contestaran."),
			l("Sofía reconoce mis flores por el aroma. Nunca se equivoca."),
			at("Morning", "Riego temprano, antes de que el sol se dé cuenta."),
			at(
				"Night",
				"De noche huele más fuerte el jardín. A ella le gustaba cenar aquí fuera."
			),
			when("HasCrops", "¿Ya brotaron? El primer brote no se olvida nunca."),
			later(4, "Le habrías caído bien. Te habría llenado los bolsillos de semillas."),
			later(8, "Cada primavera le guardo la primera flor. Es nuestra costumbre."),
			when(
				"Alfred_1",
				"Las dos sillas siguen juntas. Hoy se abre el botón de la derecha. ¿Apostamos?"
			),
			when("Sofia_1", "El jabón sigue en su maceta. No crece, pero no se queja."),
			when("Alfred_3", "Ayer contamos once gallinas. Siguen siendo tres."),
		},
		Bye = { "Ve con cuidado.", "Vuelve cuando quieras.", "Saluda a tus plantas de mi parte." },
	},
	Juan = {
		First = {
			"Buenas. Ferretería.",
			"Soy Juan. Vendo tablones, ladrillo y lo que haga falta para que algo no se caiga.",
			"Dime la medida y te digo la cantidad.",
		},
		Greetings = {
			l("¿Qué necesitas?"),
			l("Buenas. ¿Medidas?"),
			at("Morning", "Recién abierto. Todo en su sitio."),
		},
		Hello = { "Buenas.", "Hay tablones.", "Mm." },
		Talk = {
			l("Mide dos veces. Corta una. Compra tres, que siempre falta."),
			l("El tablón barato sale caro. Yo no vendo tablón barato."),
			l("Los clavos van ordenados por tamaño. No los toques."),
			l("Un puente necesita madera y paciencia. Solo vendo lo primero."),
			l("Lucas compra bien. Trae lista. Me gusta la gente con lista."),
			l("Sara hace las herramientas. Yo vendo lo demás. Cada uno a lo suyo."),
			l("Me preguntan si sonrío. Sí. Los domingos."),
			at("Afternoon", "Por la tarde cuento existencias. Me relaja."),
			at("Night", "Cierro en cuanto cuadren las cuentas. Faltan dos tornillos."),
			when("BridgeRepaired", "Vi el puente. Está recto. Bien."),
			later(5, "Te he guardado los tablones más derechos. No se lo digas a nadie."),
			when("Juan_1", "Hoy apunté tres panes. Uno es tuyo."),
			when("Juan_3", "La cerca no hace ñic. Paso a comprobarlo. Cada día."),
		},
		Bye = { "Bien.", "Suerte con la obra.", "Hasta otra." },
	},
	ChenBao = {
		First = {
			"¡Hola! ¿Hueles eso? Acaba de salir del horno.",
			"Soy Chen Bao, el panadero. Mi hermano Mei Wei lleva el restaurante.",
			"Él dice que su comida es la mejor del pueblo. Claro, porque la acompaña con mi pan.",
		},
		Greetings = {
			at("Morning", "¡Buenos días! El pan aún está caliente."),
			l("¡Hola, hola! Llegas justo a tiempo."),
			at("Afternoon", "¡Buenas! Ahora toca la hora de los pasteles."),
		},
		Hello = { "¡Pan recién hecho!", "¡Panecillos!", "¡Hola, hola!" },
		Talk = {
			l("La masa necesita reposo. Yo también, pero ella va primero."),
			l("Mei Wei prueba mis panecillos a escondidas. Encuentro las migas."),
			l("Sueño con un pastel de calabaza del tamaño de una rueda de carro."),
			l("¿El secreto? Mantequilla. ¿El otro secreto? Más mantequilla."),
			l("Mi hermano y yo llegamos juntos hace años. Trajimos dos maletas y un rodillo."),
			l("Un pan feo sabe igual de bien. Los feos me los como yo."),
			l("Amelia le pone miel a todo. A veces creo que también al pan de ajo."),
			at(
				"Morning",
				"Enciendo el horno cuando todavía es de noche. El pueblo despierta con el olor."
			),
			at("Night", "Dejo la masa lista para mañana. Le digo buenas noches y todo."),
			when("HasCrops", "Si algún día te sobran fresas, piensa en mis tartas."),
			later(
				5,
				"Mei Wei dijo que mi último pastel estaba «aceptable». ¡Casi lloro de emoción!"
			),
			when("Hermanos_1", "¡El Menú de los Hermanos! ¡Él firma arriba y yo encima!"),
			when("Hermanos_2", "¡«Aceptable»! ¡Lo he bordado en el delantal!"),
			when(
				"Hermanos_3",
				"¡Mei Wei se acordaba! ¡Se ha acordado todos los años, el muy callado!"
			),
		},
		Bye = { "¡Vuelve con hambre!", "¡Hasta luego!", "¡Cuidado, que quema!" },
	},
	MeiWei = {
		First = {
			"Bienvenida la gente con buen apetito.",
			"Soy Mei Wei, chef de este restaurante.",
			"Mi hermano Chen Bao hornea bien. Pero no le digas que lo he dicho.",
		},
		Greetings = {
			l("Si traes hambre, estás en buen sitio."),
			at("Morning", "Por la mañana solo afilo cuchillos y pienso el menú."),
			at("Night", "La cena es el momento importante. Habla, te escucho."),
		},
		Hello = { "Huele a caldo, ¿verdad?", "Buenas.", "Hoy hay tomate." },
		Talk = {
			l("Un buen plato empieza en la tierra. Yo solo lo termino."),
			l("El tomate maduro no necesita casi nada. Sal y respeto."),
			l("Chen Bao tararea mientras amasa. Lo oigo desde aquí. Desafina."),
			l("Cuando llegamos al pueblo, cociné una sola olla de sopa. Vinieron todos."),
			l("No corro en la cocina. El que corre, quema."),
			l("Un cocinero que no prueba su comida no es de fiar."),
			l("Claudia me aparta la mejor verdura. A cambio, no pregunto cómo la consigue."),
			at("Afternoon", "A esta hora el caldo lleva seis horas. Le faltan dos."),
			at(
				"Night",
				"Cuando se va el último cliente, ceno con mi hermano. Discutimos por el postre."
			),
			when("HasCrops", "Tus cultivos se ven bien cuidados. Eso se nota luego en el plato."),
			later(
				5,
				"Los panecillos de Chen Bao son los mejores que he probado. Si se lo cuentas, lo negaré."
			),
			when("Hermanos_1", "Mojo el pan en el caldo. A diario. No lo publiques."),
			when("Hermanos_3", "Guardo la olla grande. El año que viene, la sopa la hago yo."),
		},
		Bye = { "Come bien.", "Vuelve con apetito.", "Hasta la próxima." },
	},
	Sara = {
		First = {
			"¡Un segundo! Si dejo esto se enfría.",
			"¡Listo! Sara, de la herrería. Hago herramientas y las hago bien.",
			"Tengo mil ideas para mejorar tu hacha. ¡Mil!",
		},
		Greetings = {
			l("¡Habla, habla, que puedo escuchar y martillar!"),
			at("Morning", "¡Buenos días! Ya voy por la tercera pieza."),
			at("Night", "¿Dormir? En cuanto acabe esta. Y la siguiente."),
		},
		Hello = { "¡Cuidado, quema!", "¡Hola! ¡No puedo parar!", "¡Buen hierro, este!" },
		Talk = {
			l("Una buena herramienta te ahorra la mitad del camino. La otra mitad la pones tú."),
			l("El hierro te avisa con el color. Naranja: ahora. Rojo: tarde."),
			l("¿Has visto un filo recién hecho? Es precioso. ¿No? ¿Solo yo?"),
			l("Tengo tres encargos, dos reparaciones y ningún café. ¡Me encanta!"),
			l(
				"Juan me pide los clavos idénticos. Le hice uno distinto y lo encontró en un minuto."
			),
			l("Cuando algo se rompe, aprendo cómo hacerlo mejor. Por eso rompo cosas."),
			l("Luna me pidió una lupa enorme para mirar polillas. La mejor idea del mes."),
			at(
				"Afternoon",
				"A esta hora la fragua está perfecta. ¡No me distraigas! Es broma, quédate."
			),
			at("Night", "De noche se ven mejor las chispas. Es mi parte favorita."),
			when(
				"BridgeRepaired",
				"¡Arreglaste un puente! ¿Con qué martillo? Cuéntamelo todo."
			),
			later(5, "Si un día me ves sentada, avisa a alguien. Algo grave pasa."),
			when(
				"Sara_1",
				"¡Tengo la tarjeta de Luna en la fragua! ¡Lejos del fuego! ¡Bueno, un poco lejos!"
			),
			when("Sara_2", "¡La 3001 no vibra! ¡Ahora canta! ¡Estoy en ello!"),
			when("Sara_3", "¿Me sujetas la taza? Un minuto. Un minuto de los de verdad."),
		},
		Bye = { "¡Vuelve pronto!", "¡Al yunque!", "¡Adiós, adiós!" },
	},
	Victor = {
		First = {
			"Hola.",
			"Víctor. Cuido animales.",
			"Son buena compañía. Tú también pareces serlo.",
		},
		Greetings = {
			l("Hola. Sin prisa."),
			at("Morning", "Buenos días. Ya comieron todos."),
			at("Night", "Baja la voz. Duermen."),
		},
		Hello = { "Hola.", "Tranquilo todo.", "Mm. Buenas." },
		Talk = {
			l("Una gallina tranquila pone mejor."),
			l("Los animales saben cuándo estás triste. Se acercan."),
			l("Primero agua. Luego comida. Luego cariño."),
			l("No hablo mucho. Ellos tampoco. Nos entendemos."),
			l("Un establo limpio es media faena."),
			l("Las ovejas siguen a quien no corre."),
			l("Alfred viene a sentarse a veces. No decimos nada. Es agradable."),
			at("Morning", "El gallo cree que manda. Le dejo creerlo."),
			at("Afternoon", "A esta hora buscan sombra. Yo también."),
			at("Night", "La luna llena los inquieta. Me quedo un rato con ellos."),
			later(5, "Los animales te miran sin miedo. Eso no se finge."),
			when("Victor_1", "Pepa pregunta por ti. A su manera."),
			when("Victor_2", "Tu pollito crece. Come primero el postre."),
			when("Victor_3", "Anoche durmieron todos. Yo también."),
		},
		Bye = { "Cuídate.", "Aquí estaré.", "Bien." },
	},
	Lucien = {
		First = {
			"¡Alto ahí! Déjame verte. Mm… sí, hay potencial.",
			"Lucien, sastre. Convierto tela en confianza.",
			"Algún día vestiré a todo el valle. Empezaré contigo, si te atreves.",
		},
		Greetings = {
			l("Ah, mi visita favorita. Se lo digo a todos, pero hoy va en serio."),
			at("Morning", "Buenos días. La luz de la mañana favorece a cualquiera."),
			at("Night", "Vestir bien de noche es todo un arte."),
		},
		Hello = { "¡Qué porte!", "Esa manga… interesante.", "Bienvenida, elegancia." },
		Talk = {
			l("La ropa de trabajo también puede tener estilo. Lo difícil es convencer a Lucas."),
			l("Nicolás pide siempre «algo sencillo». Luego sale a escena brillando. De nada."),
			l("Un botón torcido me quita el sueño. Literalmente."),
			l("El barro de tus botas tiene un tono precioso. No, no es ironía."),
			l("Hay tres clases de personas: las que combinan, las que no y las que me visitan."),
			l(
				"Claudia lleva el burdeos como nadie. Se lo dije y me cobró el doble por las peras."
			),
			l("Mi primera chaqueta tenía tres mangas. La llamé «vanguardia»."),
			at(
				"Afternoon",
				"Por la tarde coso junto a la ventana. Así todos ven lo bien que lo hago."
			),
			at("Night", "Si hay función en el teatro, busca al mejor vestido. Es obra mía."),
			later(5, "Entre tú y yo: coso mejor cuando alguien me hace compañía."),
			when(
				"Lucien_1",
				"Lucas lleva la chaqueta. TODOS los días. No la ha lavado. Es lo más bonito que me han dicho."
			),
			when(
				"Nicolas_3",
				"Nicolás dice que llovió. Solo sobre sus botas. Qué clima tan preciso."
			),
			when(
				"Lucien_3",
				"Claudia lleva el pañuelo. No mira hacia aquí cuando paso. Es su forma de saludar."
			),
		},
		Bye = { "Espalda recta. Así.", "Hasta pronto, con estilo.", "Au revoir." },
	},
	Amelia = {
		First = {
			"Hola… bienvenida la visita. Siéntate donde quieras.",
			"Soy Amelia. Aquí todo va despacito, espero que no te importe.",
			"¿Te gusta la miel? A mí muchísimo.",
		},
		Greetings = {
			l("Hola. Hoy también vamos sin prisa."),
			at("Morning", "Buenos días… todavía estoy despertando."),
			at("Afternoon", "La tarde pide algo calentito, ¿no crees?"),
		},
		Hello = { "Hola…", "Huele a miel.", "Pasa, pasa." },
		Talk = {
			{
				Pages = {
					"¿Buscas a quien dibuja polillas en mis servilletas? Yo no digo nada.",
					"Solo digo que los menús no suelen tener ojos por encima.",
				},
				Flag = "Servilleta",
				Once = "Amelia_Menu",
			},
			l("Una cucharada de miel arregla casi todo. Dos arreglan el resto."),
			l("Luna llega con sueño y con historias de polillas. Me gustan las dos cosas."),
			l("Si el café se enfría, no pasa nada. Lo llamamos «café tranquilo»."),
			l("Las abejas trabajan mucho. Yo las admiro… desde mi silla."),
			l("Hoy conté las nubes. Había siete. Una parecía una taza."),
			l("Chen Bao me trae panecillos y yo les pongo miel. Somos un buen equipo."),
			l("No me gusta correr. Las cosas buenas te esperan."),
			at("Morning", "La primera taza del día es para mirar por la ventana."),
			at("Night", "Ya casi cierro. Puedes quedarte mientras recojo, tardo un rato."),
			later(4, "La miel cambia según las flores. Cada tarro sabe a un lugar distinto."),
			later(7, "Me gusta cuando vienes. No hace falta hablar todo el tiempo."),
			when("Amelia_1", "Sara volvió ayer. Se quedó dos minutos. Va mejorando."),
			when("Amelia_2", "Han pedido tu miel tres veces hoy. La tercera fui yo."),
			when("Amelia_3", "Tu mesa está libre. Siempre está libre. Para eso es tuya."),
		},
		Bye = { "Ve despacio…", "Hasta luego.", "Dulce día." },
	},
	-- Luna hasta terminar «La luz que faltaba»
	Luna_Timida = {
		First = {
			"¡Ah! Perdona. No te oí llegar. ¿Café?",
			"Soy Luna. Atiendo la caja. Es… más fácil hablar con la caja.",
		},
		Greetings = {
			l("Hola. …¿Café?"),
			at("Afternoon", "Hola… perdona, anoche dormí poco."),
		},
		Hello = { "¡Ah!", "Hola…", "…" },
		Talk = {
			{
				Pages = {
					"¿Esa servilleta? No es mía. Las alas tampoco.",
					"(Se tapa la cara con el menú. Lo tiene del revés.)",
				},
				Flag = "Servilleta",
				Once = "Luna_Menu",
			},
			l("El café está caliente. El té también. Yo… un poco."),
			l("Si no dices nada un rato, no me molesta. Al contrario."),
			l("¿Esto? Un dibujo. No. Una lista. De… azúcar."),
			l("Amelia habla con los clientes. Yo cuento el cambio."),
			l("Hay una polilla en el toldo. No la mires fijo, que se va."),
			l("Me gustan los sitios sin faroles. Y sin preguntas."),
			l("Trabajo hasta las seis. Después… después nada. Me voy a casa. Sí."),
		},
		Bye = { "Adiós. …Gracias.", "Hasta luego.", "(Vuelve a su cuaderno.)" },
	},
	Luna = {
		First = {
			"¡Ah! No te oí llegar. Estaba… contando.",
			"Soy Luna. De día sirvo cafés; de noche miro estrellas y polillas.",
			"Desde tu granja el cielo se ve mejor que en ningún otro sitio. ¿No te molesta que venga?",
		},
		Greetings = {
			at("Night", "Shh… mira arriba. Ahora sí, hola."),
			at("Afternoon", "Hola… perdona, anoche dormí poco."),
			at("Morning", "Mmm… demasiada luz."),
		},
		Hello = { "¿Has visto esa?", "Hola…", "No la espantes." },
		Talk = {
			l("Las polillas no son mariposas tristes. Son mariposas con mejores horarios."),
			l("Amelia me guarda la taza grande. Sabe a qué hora me acosté."),
			l("Le puse nombre a una polilla. Creo que era otra distinta cada noche."),
			l("Los escarabajos caminan como si llegaran tarde a algo importante."),
			l("Me gustan los sitios donde no hay faroles."),
			at("Afternoon", "Trabajo con los ojos medio cerrados. Nadie se ha quejado del café."),
			at("Night", "Si miras fijo una estrella débil, desaparece. Hay que mirarla de reojo."),
			at("Night", "Las luciérnagas y las estrellas se hacen señales. Es mi teoría."),
			at(
				"Night",
				"Esa de ahí la llamo La Cuchara. No existe en los libros, pero ahí está."
			),
			at("Night", "¿Oyes el silencio? Tiene grillos dentro."),
			when(
				"MagicStarted",
				"Anoche vi un brillo en el bosque. No era una estrella. ¿Fuiste tú?"
			),
			later(5, "Normalmente miro el cielo a solas. Contigo no me importa."),
			when(
				"Sara_1",
				"Con la lupa he contado mil cuatrocientas escamas. Luego la polilla bostezó."
			),
		},
		Bye = { "Buenas noches… o lo que sea.", "Voy a seguir contando.", "Pisa suave." },
	},
	Sofia = {
		First = {
			"¡Hola! No conozco esos pasos. Eres alguien nuevo, ¿verdad?",
			"Soy Sofía. No puedo verte, pero hueles a tierra recién regada. Me gusta.",
			"Vivo con mi tía Madeline. Y adoro las flores: cada aroma es un recuerdo.",
		},
		Greetings = {
			l("¡Eres tú! Reconozco tus pasos."),
			at("Morning", "¡Buenos días! El sol ya calienta la cara."),
			at("Afternoon", "¡Qué bien que vengas! Cuéntame algo."),
		},
		Hello = { "¿Quién anda ahí?", "¡Hola!", "Mmm, lavanda." },
		Talk = {
			l("Las rosas huelen distinto antes de llover. Pruébalo."),
			l("Alfred me deja adivinar sus flores. Voy ganando."),
			l("La plaza suena a fuente, a pasos y a Claudia dando órdenes."),
			l("Sé cuándo Chen Bao saca el pan. Todo el pueblo camina más rápido."),
			l("Mi tía se preocupa mucho. Yo le digo que conozco este pueblo mejor que nadie."),
			l("Nicolás toca más suave cuando sabe que estoy escuchando."),
			l("¿De qué color es hoy el cielo? Descríbemelo como si fuera un sabor."),
			at("Morning", "Por la mañana las flores hablan bajito. Hay que acercarse."),
			at("Afternoon", "La tarde huele a piedra caliente y a jazmín."),
			when("HasCrops", "Hueles a fresas y a tierra buena. Tu granja va bien, ¿a que sí?"),
			later(5, "Recuerdo el azul. Lo guardo bien, por si acaso."),
			when("Sofia_1", "Guardo la flor de la Colina en un libro. No lo leo, lo huelo."),
			when("Sofia_3", "¿Oyes eso? Es mi tía, pasando páginas. Sin prisa."),
		},
		Bye = { "¡Vuelve pronto!", "¡Te oiré llegar!", "¡Hasta luego!" },
	},
	Madeline = {
		First = {
			"Encantada. Soy Madeline, la tía de Sofía.",
			"Ella es lo más importante que tengo. Me alegra que haga amistades nuevas.",
			"Si algún día necesitas algo caliente y una silla, nuestra puerta está abierta.",
		},
		Greetings = {
			l("Qué gusto verte. ¿Has comido?"),
			at("Morning", "Buenos días. Abrígate, que refresca."),
			at("Afternoon", "Buenas tardes. ¿Has visto a Sofía?"),
		},
		Hello = { "Hola, tesoro.", "¿Has comido?", "Buenas tardes tengas." },
		Talk = {
			l("Sofía dice que me preocupo demasiado. Tiene razón. Pienso seguir."),
			l("Le dejo flores frescas en su cuarto. Siempre adivina cuáles son."),
			l("Trabajas mucho al sol. ¿Llevas agua? Lleva agua."),
			l("El pueblo es pequeño, pero cuida de los suyos."),
			l(
				"Mei Wei me dio su receta de caldo. Le falta un ingrediente y no quiere confesar cuál."
			),
			l("Ella se ríe y toda la casa cambia. Ojalá la oigas."),
			at("Morning", "Vengo temprano al mercado. A Claudia le gusta la gente puntual."),
			at("Afternoon", "Me siento un rato en la plaza. Desde aquí la oigo reír."),
			later(4, "Gracias por conversar con Sofía. Llega a casa contándolo todo."),
			later(
				8,
				"A veces la vida se rompe y hay que volver a armarla despacio. Nosotras sabemos hacerlo."
			),
			when(
				"Madeline_1",
				"Mei Wei vino a cenar. Repitió. Dijo que la manzana «estaba correcta»."
			),
			when("Sofia_3", "Voy por la página cuarenta. Con separador. Sin migas."),
		},
		Bye = { "Cuídate mucho.", "Come algo, ¿sí?", "Hasta pronto, tesoro." },
	},
	Nicolas = {
		First = {
			"¡Ey! ¿Escuchas eso? Es la fuente. Está en sol mayor.",
			"Soy Nicolás. Toco en el teatro del pueblo.",
			"Cuando tengas una tarde libre, ven a escucharme. Guardo un asiento para los amigos.",
		},
		Greetings = {
			l("¡Hola! Me pillas con una melodía a medias."),
			at("Morning", "Mmm, buenos días. Los músicos no madrugamos tanto."),
			at("Night", "La noche es la mejor sala de conciertos."),
		},
		Hello = { "♪ La, la… ♪", "¡Ey!", "Escucha este compás." },
		Talk = {
			l("Todo tiene ritmo. Tu azada, por ejemplo: un, dos, un, dos."),
			l("Lucien me viste para el escenario. Yo le pago con entradas y halagos."),
			l("La mejor parte de una canción es el silencio justo antes."),
			l("Una vez olvidé la letra y silbé la mitad. Me pidieron que la repitiera."),
			l("Sofía escucha con todo el cuerpo. Da gusto tocar para alguien así."),
			l("Escribí una canción sobre el pan de Chen Bao. Es corta: se acaba enseguida."),
			at(
				"Afternoon",
				"Por la tarde ensayo con la puerta abierta. Si a nadie le molesta, es que suena bien."
			),
			at("Night", "¿Nervios? Siempre. Si no los tuviera, cambiaría de oficio."),
			when(
				"HasCrops",
				"Tengo una melodía para tu granja. Le falta el final. A ti también, ¿no?"
			),
			later(5, "Cuando termine tu canción, serás la primera persona en oírla."),
			when("Nicolas_1", "Ayer la fuente intentó tocar tu canción. Le falta práctica."),
			when("Nicolas_2", "Tu butaca ya no se levanta. Creo que te espera."),
			when("Nicolas_3", "♪ Roca de Pascua, cara de seria… ♪ Perdona. No se me va."),
		},
		Bye = { "¡Que no pare la música!", "¡Nos oímos!", "♪ Hasta luego ♪" },
	},
	Moe = {
		First = {
			"¡Hola! Soy Moe. Me encargo de que aquí haya un orden.",
			"Bueno, el orden lo pone la señora Claudia. Yo lo repito más alto.",
		},
		Greetings = {
			l("Dime rápido, que si paro me ven."),
			at("Morning", "Buenos días. Doce cajas y contando."),
			l("¡Hola! ¿Has visto a Curly? Debería estar aquí."),
		},
		Hello = { "¡Paso, paso!", "¡Larry, la lista!", "Buenas." },
		Talk = {
			l("Yo organizo. Larry apunta. Curly… Curly anima."),
			l("Las cajas pesadas abajo. Lo aprendimos por las malas."),
			l("La señora Claudia sabe cuántas manzanas hay sin mirar. Da miedo."),
			l("Un día seré encargado. Se lo digo a las cajas para practicar."),
			l("Si ves una lechuga rodando, no fui yo."),
			at("Afternoon", "Por la tarde barro. Dos veces, porque Curly pasa en medio."),
			later(4, "Me quejo mucho, pero no cambiaría este equipo."),
			when(
				"Trio_1",
				"¡Abran paso a la Inspección de Ruedas! ¡Curly, esconde a Ramona! ¡No, enséñala!"
			),
			when("Trio_2", "Curly ata a Ramona por las noches. Con un lazo."),
		},
		Bye = { "¡A trabajar!", "¡Hasta luego!", "¡Curly, esa caja!" },
	},
	Larry = {
		First = {
			"Hola. Larry. Llevo las cuentas del puesto.",
			"Si algo falta, está en mi lista. Si sobra, también.",
		},
		Greetings = {
			l("Un momento… cuarenta y dos, cuarenta y tres. Ya. Hola."),
			at("Morning", "Buenos días. Todo cuadra, de momento."),
			l("Hola. Te tengo apuntado como «visita habitual»."),
		},
		Hello = { "Cuarenta y uno…", "Hola.", "Falta una pera." },
		Talk = {
			l("Curly estornudó y perdí la cuenta. Tres veces."),
			l("Los tomates se venden solos. Las calabazas necesitan un discurso."),
			l("Apunto hasta las nubes. Nunca se sabe."),
			l("Moe habla fuerte para que parezca que hay más trabajo. Funciona."),
			l("Juan y yo nos llevamos bien. Hablamos de listas."),
			at("Afternoon", "A esta hora reviso lo de la mañana. Por si la mañana se equivocó."),
			later(4, "Según mis notas, los días que vienes se nos da mejor. Dato, no cumplido."),
			when("Trio_1", "Cuarenta y dos peras. Todas en su sitio. Duermo mejor."),
			when("Juan_3", "Juan y yo vamos por el punto trece. Es el mejor."),
		},
		Bye = { "Apuntado.", "Hasta luego.", "¿Por dónde iba…?" },
	},
	Curly = {
		First = {
			"¡Buenas! Soy Curly, el simpático de los tres.",
			"No lo digo yo. Bueno, sí, lo digo yo.",
		},
		Greetings = {
			l("¡Eh! ¡Justo quien quería ver!"),
			at("Morning", "¡Buenos días! ¿Ya desayunaste? Yo dos veces."),
			l("¿Me buscabas? Di que sí, que Moe está mirando."),
		},
		Hello = { "¡Eeeh, hola!", "¡Lleva dos!", "¡Qué buen día!" },
		Talk = {
			l("Hice malabares con tres manzanas. Claudia me hizo comprar dos."),
			l("Mi trabajo es que la gente sonría. Y mover cajas, pero sobre todo lo primero."),
			l("Le puse nombre a la carretilla: Ramona. Tira hacia la izquierda."),
			l("Una gallina de Víctor me siguió hasta aquí. Nos despedimos con dignidad."),
			l("Moe dice que me distraigo. ¡Mira, una mariposa!"),
			at("Afternoon", "Por la tarde invento ofertas. Luego Larry me las borra."),
			later(
				4,
				"Si un día lo ves todo gris, pásate. Tengo un repertorio malísimo de chistes."
			),
			when(
				"Trio_1",
				"¡El taco sonríe! ¡Le doy los buenos días! ¡Y él a mí, a su manera!"
			),
			when(
				"Trio_3",
				"¿Otro día de ofertas locas? Larry dice que en diez años. ¡Ya falta menos!"
			),
			when("Victor_1", "¡Pepa y yo hemos quedado el jueves! ¡A no correr!"),
		},
		Bye = { "¡Vuelve, que me aburro!", "¡Chao, chao!", "¡Saluda a las gallinas!" },
	},
}

return Dialogue

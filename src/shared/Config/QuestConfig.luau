--!strict
-- Reúne las misiones de cada habitante y los objetos del mapa que aparecen con ellas.

local QuestMath = require("../Core/QuestMath")
local Alfred = require("./Quests/Alfred")
local Amelia = require("./Quests/Amelia")
local Claudia = require("./Quests/Claudia")
local Flora = require("./Quests/Flora")
local Hermanos = require("./Quests/Hermanos")
local Juan = require("./Quests/Juan")
local Lucas = require("./Quests/Lucas")
local Lucien = require("./Quests/Lucien")
local Luna = require("./Quests/Luna")
local Madeline = require("./Quests/Madeline")
local Mia = require("./Quests/Mia")
local Nicolas = require("./Quests/Nicolas")
local Sara = require("./Quests/Sara")
local Sofia = require("./Quests/Sofia")
local TownProps = require("./Quests/TownProps")
local Trio = require("./Quests/Trio")
local ValleyProps = require("./Quests/ValleyProps")
local Victor = require("./Quests/Victor")

export type Prop = QuestMath.Prop

local QuestConfig = {
	Quests = {} :: { QuestMath.Quest },

	-- Cajas provisionales con la medida del modelo que las sustituirá
	Props = {
		{
			Id = "CajaMercado_3",
			Quest = "Mia_1",
			AfterStep = 5,
			Position = { -821, 22, 331 },
			Size = { 4, 2.4, 3 },
			Color = { 196, 150, 96 },
			Label = "3",
		},
		{
			Id = "Servilleta_1",
			Quest = "Luna_1",
			Step = 2,
			Position = { -839, 23.3, 415 },
			Size = { 1.4, 0.15, 1.4 },
			Color = { 250, 246, 236 },
			Event = "Servilleta",
			Action = "Mirar",
			Note = {
				Title = "Servilleta",
				Pages = {
					"Es de la cafetería. Alguien dibujó unas alas de polilla, escama por escama.",
					"En una esquina pone: «La de hoy tenía prisa. Yo también».",
				},
			},
		},
		{
			Id = "Escarabajo_1",
			Quest = "Luna_1",
			Step = 3,
			Position = { 207, 22, 641 },
			Size = { 0.8, 0.5, 1.1 },
			Color = { 44, 66, 58 },
		},
		{
			Id = "Huella_1",
			Quest = "Luna_1",
			Step = 4,
			Position = { 205, 22, 641 },
			Size = { 1, 0.12, 1.8 },
			Color = { 92, 64, 42 },
			Event = "Huella",
			Action = "Mirar",
			Note = {
				Title = "Huella de barro",
				Pages = {
					"Una huella pequeña, de botín. Al lado hay otra mucho más pequeña: seis patas.",
					"Dio media vuelta solo para apartar al escarabajo.",
				},
			},
		},
		{
			Id = "CintaLuna_1",
			Quest = "Luna_1",
			Step = 5,
			Anchor = "VentanaCasa",
			Offset = { 0, 4.6, 0.6 },
			Size = { 0.5, 2.4, 0.3 },
			Color = { 126, 88, 168 },
			Event = "Cortina",
			Action = "Apartar la cortina",
			Note = {
				Title = "Tu ventana",
				Pages = {
					"Una cinta violeta se ha enganchado. Al otro lado, alguien aguanta la respiración.",
					"Apartas la cortina. Un escarabajo sale volando y la cinta queda libre.",
					"Ya podría irse corriendo. Esta vez no se mueve.",
				},
			},
		},
		-- Mia 2 y 3
		{
			Id = "PiedraMerienda_1",
			Quest = "Mia_2",
			Step = 1,
			ToStep = 4,
			Position = { 549.5, 22, 516 },
			Size = { 2, 1.4, 2 },
			Color = { 168, 164, 156 },
		},
		{
			Id = "PiedraMerienda_2",
			Quest = "Mia_2",
			Step = 1,
			ToStep = 4,
			Position = { 554.5, 22, 516 },
			Size = { 2, 1.4, 2 },
			Color = { 168, 164, 156 },
		},
		{
			Id = "BancoIsla_1",
			Quest = "Mia_2",
			AfterStep = 3,
			Position = { 552, 22, 516 },
			Size = { 7, 1.8, 2.2 },
			Color = { 168, 118, 72 },
		},
		{
			Id = "MarcaMapa_1",
			Quest = "Mia_3",
			Step = 1,
			Position = { 206, 22, 650 },
			Size = { 1.6, 2.4, 1.6 },
			Color = { 168, 118, 72 },
			Event = "Marca1",
			Action = "Comparar con el mapa",
			Note = {
				Title = "Tocón con una flecha",
				Pages = {
					"Un tocón viejo con una flecha tallada. Al lado, una vaca. O una patata.",
					"Mia pasa el dedo por la flecha. Señala al sur.",
				},
			},
		},
		{
			Id = "MarcaMapa_2",
			Quest = "Mia_3",
			Step = 2,
			Position = { 178, 22, 746 },
			Size = { 1.8, 2.6, 1.2 },
			Color = { 168, 164, 156 },
			Event = "Marca2",
			Action = "Comparar con el mapa",
			Note = {
				Title = "Piedra con unas letras",
				Pages = {
					"Hay dos letras talladas, una junto a la otra. Las iniciales de los abuelos de Mia.",
					"Debajo, otra flecha. Baja hacia los árboles del oeste.",
				},
			},
		},
		-- Lucas
		{
			Id = "GanchoBolsa_1",
			Quest = "Lucas_1",
			AfterStep = 5,
			Anchor = "PorcheCasa",
			Offset = { 2.6, 0, 1 },
			Size = { 1.6, 4.4, 1 },
			Color = { 112, 76, 46 },
		},
		{
			Id = "TablaFloja_1",
			Quest = "Lucas_2",
			Step = 1,
			Anchor = "PorcheCasa",
			Offset = { -5, 0, 3.4 },
			Size = { 3, 0.3, 1 },
			Color = { 168, 118, 72 },
			Event = "Golpes",
			Action = "Escuchar",
			Note = {
				Title = "Tabla floja",
				Pages = {
					"La tabla tiembla. Toc. Toc, toc. Algo la ha movido hace un momento.",
					"Lucas respira muy fuerte para no estar nervioso. Hay un rastro que va al río.",
				},
			},
		},
		{
			Id = "RastroErizo_1",
			Quest = "Lucas_2",
			Step = 2,
			Position = { 430, 22, 546 },
			Size = { 2.4, 0.12, 1 },
			Color = { 92, 64, 42 },
			Event = "Rastro",
			Action = "Mirar el rastro",
			Note = {
				Title = "Huellas diminutas",
				Pages = {
					"Unas huellas del tamaño de una moneda. Y una marca larga, como de arrastrar algo.",
					"Huele a manzana.",
				},
			},
		},
		{
			Id = "Erizo_1",
			Quest = "Lucas_2",
			Step = 4,
			ToStep = 5,
			Position = { 214, 22, 650 },
			Size = { 1.2, 0.9, 1.5 },
			Color = { 122, 96, 72 },
			Event = "Fantasma",
			Action = "Asomarse",
			Note = {
				Title = "El fantasma",
				Pages = {
					"Un erizo. Lleva una manzana clavada en la espalda y empuja otra con el hocico.",
					"Cada vez que pasa, la manzana golpea una tabla suelta. Toc. Toc, toc.",
				},
			},
		},
		{
			Id = "ErizoClavo_1",
			Quest = "Lucas_2",
			AfterStep = 4,
			Position = { 214, 22, 652 },
			Size = { 1.2, 0.9, 1.5 },
			Color = { 122, 96, 72 },
		},
		{
			Id = "VigaMina_1",
			Quest = "Lucas_3",
			AfterStep = 4,
			Position = { 730, 42, 189 },
			Size = { 1.6, 12, 1.6 },
			Color = { 168, 118, 72 },
		},
		{
			Id = "VigaMina_2",
			Quest = "Lucas_3",
			AfterStep = 4,
			Position = { 750, 42, 189 },
			Size = { 1.6, 12, 1.6 },
			Color = { 168, 118, 72 },
		},
		{
			Id = "CajaAbuelo_1",
			Quest = "Lucas_3",
			Step = 5,
			Position = { 806, 42, 230 },
			Size = { 2.4, 1.4, 1.4 },
			Color = { 140, 60, 50 },
			Event = "CajaAbuelo",
			Action = "Limpiar el polvo",
			Note = {
				Title = "Caja de herramientas",
				Pages = {
					"Una caja de herramientas roja, cubierta de polvo. Pesa.",
					"En la tapa hay dos iniciales. Las mismas que en la piedra del sendero.",
				},
			},
		},
		{
			Id = "BancoEstanque_1",
			Quest = "Lucas_4",
			AfterStep = 3,
			Position = { 31, 9, 808 },
			Size = { 5, 1.8, 2 },
			Color = { 168, 118, 72 },
		},
		{
			Id = "FlorTablon_1",
			Quest = "Lucas_4",
			AfterStep = 4,
			Position = { 29, 10.8, 808 },
			Size = { 0.6, 0.9, 0.6 },
			Color = { 255, 214, 240 },
			Glow = true,
		},
		-- Luna 2
		{
			Id = "Ramona_1",
			Quest = "Luna_2",
			Step = 1,
			Position = { -831, 23, 424 },
			Size = { 3, 2.6, 5 },
			Color = { 196, 150, 96 },
		},
		{
			Id = "PolillaNoche_1",
			Quest = "Luna_2",
			Step = 1,
			Position = { -829.4, 24.4, 423 },
			Size = { 0.2, 0.6, 0.8 },
			Color = { 226, 214, 190 },
		},
		{
			Id = "PolillaNoche_2",
			Quest = "Luna_2",
			Step = 3,
			Position = { -639, 43.5, 207 },
			Size = { 0.8, 0.2, 0.6 },
			Color = { 226, 214, 190 },
			Event = "Polilla2",
			Action = "Acercarse despacio",
			Note = {
				Title = "Entre las flores",
				Pages = {
					"Una polilla blanca bebe de una flor abierta. No tiene manchas.",
					"Luna la dibuja igual. «Para que no se sienta menos», susurra.",
				},
			},
		},
		{
			Id = "PolillaNoche_3",
			Quest = "Luna_2",
			Step = 4,
			Position = { 306, 24.5, 646 },
			Size = { 0.9, 0.2, 0.7 },
			Color = { 236, 226, 250 },
			Glow = true,
			Event = "Polilla3",
			Action = "Usar la red",
			Note = {
				Title = "Dos manchas",
				Pages = {
					"Una sombra gira sobre la hierba. Levantas la red y esperas. No la persigues.",
					"Se posa sola en el borde. Dos manchas redondas, como dos lunas.",
				},
			},
		},
		-- Flora
		{
			Id = "RaizLuz_1",
			Quest = "Flora_1",
			Step = 3,
			Position = { 104, 11.7, 796 },
			Size = { 3, 0.6, 1.2 },
			Color = { 170, 240, 200 },
			Glow = true,
			Event = "Raiz1",
			Action = "Tocar la raíz",
			Note = {
				Title = "Raíz luminosa",
				Pages = {
					"Late, muy despacio. La luz corre cuesta arriba, hacia el sendero.",
				},
			},
		},
		{
			Id = "RaizLuz_2",
			Quest = "Flora_1",
			Step = 3,
			Position = { 176, 22, 738 },
			Size = { 3, 0.6, 1.2 },
			Color = { 170, 240, 200 },
			Glow = true,
			Event = "Raiz2",
			Action = "Tocar la raíz",
			Note = {
				Title = "Raíz luminosa",
				Pages = {
					"Aquí la raíz es fina como un dedo. Se mete bajo tierra en dirección a tus campos.",
				},
			},
		},
		{
			Id = "RaizLuz_3",
			Quest = "Flora_1",
			Step = 3,
			Position = { 312, 22, 606 },
			Size = { 3, 0.6, 1.2 },
			Color = { 170, 240, 200 },
			Glow = true,
			Event = "Raiz3",
			Action = "Tocar la raíz",
			Note = {
				Title = "Punta de la raíz",
				Pages = {
					"Termina en tu campo del sur. Alrededor, la tierra está tibia y huele a lluvia.",
					"El árbol lleva años dándole de beber a esta granja.",
				},
			},
		},
		{
			Id = "MarcaRuna_1",
			Quest = "Flora_3",
			Step = 2,
			Position = { 190, 22, 746 },
			Size = { 2.4, 2.6, 1.4 },
			Color = { 168, 164, 156 },
			Event = "MarcaSendero",
			Action = "Limpiar la marca",
			Note = {
				Title = "Marca antigua",
				Pages = {
					"Arrancas la hiedra. Tres trazos y una raya. Parece una pata de gallina gigante.",
					"Dejas una fruta al pie. La piedra se templa.",
				},
			},
		},
		{
			Id = "MarcaRuna_2",
			Quest = "Flora_3",
			Step = 2,
			Position = { 552, 22, 502 },
			Size = { 2.4, 2.6, 1.4 },
			Color = { 168, 164, 156 },
			Event = "MarcaIsla",
			Action = "Limpiar la marca",
			Note = {
				Title = "Marca antigua",
				Pages = {
					"Apartas el barro del río. La marca se ilumina un instante, como un pez.",
					"Dejas una fruta. Algo pequeño se la llevará esta noche.",
				},
			},
		},
		{
			Id = "MarcaRuna_3",
			Quest = "Flora_3",
			Step = 2,
			Position = { 294, 42, 234 },
			Size = { 2.4, 2.6, 1.4 },
			Color = { 168, 164, 156 },
			Event = "MarcaLago",
			Action = "Limpiar la marca",
			Note = {
				Title = "Marca antigua",
				Pages = {
					"Quitas el musgo. Desde aquí se ve toda la granja.",
					"Dejas la última fruta. Abajo, en el bosque, el claro responde con una luz.",
				},
			},
		},
	} :: { Prop },
}

for _, list in ipairs({ TownProps, ValleyProps }) do
	for _, prop in ipairs(list) do
		table.insert(QuestConfig.Props, prop)
	end
end

local byId: { [string]: QuestMath.Quest } = {}
for _, list in ipairs({
	Mia,
	Lucas,
	Luna,
	Flora,
	Claudia,
	Alfred,
	Trio,
	Juan,
	Sofia,
	Madeline,
	Nicolas,
	Lucien,
	Amelia,
	Sara,
	Victor,
	Hermanos,
}) do
	for _, quest in ipairs(list) do
		table.insert(QuestConfig.Quests, quest)
		byId[quest.Id] = quest
	end
end
-- Por fecha: así el diario y el marcador siguen el orden de la historia
table.sort(QuestConfig.Quests, function(a, b)
	return a.Day < b.Day
end)

local function matchesChoice(prop: Prop, state: QuestMath.State): boolean
	local choice = prop.Choice
	return not choice or state.Choices[choice.Name] == choice.Reply
end

-- El objeto queda a la vista porque el jugador ya superó su paso.
function QuestConfig.IsPropLeft(prop: Prop, state: QuestMath.State): boolean
	local after = prop.AfterStep
	if not after or not matchesChoice(prop, state) then
		return false
	end
	local last = prop.ToStep
	return if last
		then not state.Done and state.Step > after and state.Step <= last
		else state.Done or state.Step > after
end

-- El objeto toca en el paso actual y nadie lo ha mirado aún (el horario lo comprueba quien pregunta).
function QuestConfig.IsPropStep(prop: Prop, state: QuestMath.State): boolean
	local first = prop.Step
	return first ~= nil
		and matchesChoice(prop, state)
		and not state.Done
		and state.Step >= first
		and state.Step <= (prop.ToStep or first)
		and (not prop.Event or (state.Counts[prop.Event] or 0) == 0)
end

function QuestConfig.Get(id: string): QuestMath.Quest?
	return byId[id]
end

return table.freeze(QuestConfig)

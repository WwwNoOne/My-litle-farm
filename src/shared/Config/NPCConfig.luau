--!strict
-- Elenco, lugares y rutinas de los NPC. Los textos están en NPCDialogueConfig.
-- Kind: "Fixed" atiende en un sitio; "Routine" sigue un horario; "Companion" vive en la granja,
-- pasea libremente, acompaña al jugador y acepta encargos.

local NPCRoutine = require("../Core/NPCRoutine")

export type NPCKind = "Fixed" | "Routine" | "Companion"

export type Place = {
	Area: "Farm" | "Town",
	X: number,
	Y: number, -- altura aproximada del suelo; el servicio la ajusta con un rayo
	Z: number,
	Yaw: number?, -- hacia dónde mira al llegar, en grados
	Inside: boolean?, -- al llegar entra en el edificio y deja de verse
}

export type Action = {
	Id: string,
	Label: string,
	ShopId: string?,
}

export type NPCDef = {
	Id: string,
	DisplayName: string,
	Kind: NPCKind,
	Enabled: boolean,
	Template: string, -- modelo de NPC_Modelos
	Place: string?, -- puesto de los fijos
	Pose: string?, -- "Sit" para los que atienden sentados
	WalkSpeed: number?,
	Idle: string?, -- nombre en NPCConfig.Idles
	Routine: { NPCRoutine.Block }?,
	Actions: { Action }?,
}

local NPCConfig = {
	WakeDistance = 120, -- el modelo existe solo cerca del jugador
	SleepDistance = 145,
	MaxAwake = 8, -- cada uno pesa unos 20 mil triángulos
	TalkDistance = 11,
	FollowTalkDistance = 5, -- al acompañar: su aviso no tapa el de la persona a la que visitas
	LeaveDistance = 22, -- al alejarse más, la conversación termina
	GreetDistance = 15,
	GreetCooldownSeconds = 75,
	DefaultWalkSpeed = 8,

	FollowNear = 8, -- distancia que mantiene un compañero al acompañar
	FollowSpeed = 21,
	FollowCatchUpDistance = 95, -- más lejos (o si reapareces) vuelve junto al jugador

	WaterTaskCells = 12, -- parcelas por encargo de riego
	WaterTaskSeconds = 1.6,

	-- Animaciones de reposo; quien no tiene Idle usa la de su modelo
	Idles = {
		Estilosa = "rbxassetid://616136790",
		Burbujeante = "rbxassetid://910004836",
		Natural = "rbxassetid://2510196951",
	} :: { [string]: string },

	-- Camino entre la granja y el pueblo, de este a oeste
	Road = { "GranjaSalida", "CaminoGranja", "CaminoMedio", "CaminoPueblo", "PuebloEntrada" },

	Places = {
		-- Granja
		GranjaSalida = { Area = "Farm", X = 62, Y = 22, Z = 440 },
		CaminoGranja = { Area = "Farm", X = -150, Y = 22, Z = 447 },
		CaminoMedio = { Area = "Farm", X = -312, Y = 22, Z = 485 },
		CaminoPueblo = { Area = "Farm", X = -476, Y = 22, Z = 523 },
		CasaFrente = { Area = "Farm", X = 186, Y = 22, Z = 468 },
		CasaLado = { Area = "Farm", X = 292, Y = 22, Z = 552 },
		CasaAtras = { Area = "Farm", X = 200, Y = 22, Z = 644 },
		CasaNoche = { Area = "Farm", X = 200, Y = 22, Z = 474, Inside = true },
		MesaCarga = { Area = "Farm", X = 84, Y = 22, Z = 404, Yaw = 90 },
		CampoNorte = { Area = "Farm", X = 130, Y = 22, Z = 402 },
		CampoCentro = { Area = "Farm", X = 262, Y = 22, Z = 430 },
		CampoSur = { Area = "Farm", X = 310, Y = 22, Z = 600 },
		SenderoBosque = { Area = "Farm", X = 170, Y = 22, Z = 740 },
		ClaroMagico = { Area = "Farm", X = 64, Y = 9, Z = 800, Yaw = 90 },

		-- Pueblo: puestos
		Mercado = { Area = "Town", X = -814.5, Y = 22, Z = 331.2, Yaw = 180 },
		Vivero = { Area = "Town", X = -882.8, Y = 22, Z = 502.5, Yaw = -90 },
		Ferreteria = { Area = "Town", X = -881.8, Y = 22, Z = 460.5, Yaw = -90 },
		Panaderia = { Area = "Town", X = -928.2, Y = 22, Z = 371.6, Yaw = 180 },
		Herreria = { Area = "Town", X = -846, Y = 22, Z = 502, Yaw = 0 },
		Restaurante = { Area = "Town", X = -897, Y = 22, Z = 370, Yaw = 145 },
		TiendaAnimales = { Area = "Town", X = -630, Y = 22, Z = 494, Yaw = 80 },
		Sastreria = { Area = "Town", X = -688, Y = 22, Z = 572, Yaw = 45 },
		Cafeteria = { Area = "Town", X = -846, Y = 22, Z = 346, Yaw = 165 },
		ArbolMagico = { Area = "Farm", X = 27.4, Y = 14, Z = 785, Yaw = -112 },

		-- Pueblo: paseos
		PuebloEntrada = { Area = "Town", X = -596, Y = 22, Z = 522 },
		CafeteriaMesa = { Area = "Town", X = -864, Y = 22, Z = 352, Yaw = 200 },
		MercadoCajas = { Area = "Town", X = -790, Y = 22, Z = 342, Yaw = 0 },
		MercadoPuesto = { Area = "Town", X = -828, Y = 22, Z = 344, Yaw = 0 },
		MercadoCalle = { Area = "Town", X = -806, Y = 22, Z = 352, Yaw = 180 },
		PlazaNorte = { Area = "Town", X = -800, Y = 23, Z = 380, Yaw = 180 },
		PlazaSur = { Area = "Town", X = -800, Y = 23, Z = 442, Yaw = 0 },
		PlazaEste = { Area = "Town", X = -766, Y = 23, Z = 410, Yaw = 90 },
		PlazaOeste = { Area = "Town", X = -836, Y = 23, Z = 410, Yaw = -90 },
		ViveroFlores = { Area = "Town", X = -872, Y = 22, Z = 488, Yaw = 90 },
		FerreteriaVisita = { Area = "Town", X = -868, Y = 22, Z = 452, Yaw = 90 },
		TeatroFrente = { Area = "Town", X = -748, Y = 22, Z = 342, Yaw = 180 },
		SastreriaVisita = { Area = "Town", X = -692, Y = 22, Z = 556, Yaw = -135 },
		MiradorLuna = { Area = "Farm", X = 300, Y = 22, Z = 640, Yaw = 0 },
		CasaSofia = { Area = "Town", X = -842, Y = 22, Z = 274, Inside = true },
		CasaNicolas = { Area = "Town", X = -748, Y = 22, Z = 338, Inside = true },
		CasaLuna = { Area = "Town", X = -856, Y = 22, Z = 344, Inside = true },
		CasaMercado = { Area = "Town", X = -800, Y = 22, Z = 340, Inside = true },
	} :: { [string]: Place },

	Order = {
		"Mia",
		"Lucas",
		"Flora",
		"Claudia",
		"Alfred",
		"Juan",
		"ChenBao",
		"MeiWei",
		"Sara",
		"Victor",
		"Lucien",
		"Amelia",
		"Luna",
		"Sofia",
		"Madeline",
		"Nicolas",
		"Moe",
		"Larry",
		"Curly",
		"Gabriel",
		"Santiago",
		"Manolin",
	},
}

local NPCS: { [string]: NPCDef } = {
	Mia = {
		Id = "Mia",
		DisplayName = "Mia",
		Kind = "Companion",
		Enabled = true,
		Template = "NPC_Mia_A",
		Idle = "Burbujeante",
		Routine = {
			{ From = 6, Places = { "CasaFrente", "MesaCarga", "CampoNorte" } },
			{ From = 10, Places = { "CampoNorte", "CampoCentro", "MesaCarga", "CasaLado" } },
			{
				From = 16,
				Places = { "SenderoBosque", "ClaroMagico", "CasaAtras" },
				Stay = { 25, 50 },
			},
			{ From = 20, Places = { "CasaFrente", "CasaLado" }, Stay = { 25, 50 } },
			{ From = 22, Places = { "CasaNoche" } },
		},
	},
	Lucas = {
		Id = "Lucas",
		DisplayName = "Lucas",
		Kind = "Companion",
		Enabled = true,
		Template = "NPC_Lucas_A",
		Routine = {
			{ From = 6, Places = { "CampoCentro", "CampoSur", "CasaAtras" } },
			{ From = 12, Places = { "CasaFrente", "CasaLado" }, Stay = { 25, 45 } },
			{
				From = 14,
				Places = { "FerreteriaVisita", "PlazaSur", "PlazaOeste" },
				Stay = { 25, 50 },
			},
			{ From = 17, Places = { "MesaCarga", "CampoSur", "CampoCentro" } },
			{ From = 22, Places = { "CasaNoche" } },
		},
	},
	Flora = {
		Id = "Flora",
		DisplayName = "Flora",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Flora_A",
		Idle = "Natural",
		Place = "ArbolMagico",
		Pose = "Sit",
		Actions = { { Id = "MagicTree", Label = "Ver las mejoras del árbol" } },
	},
	Claudia = {
		Id = "Claudia",
		DisplayName = "Sra. Claudia",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Claudia_A",
		Idle = "Estilosa",
		Place = "Mercado",
		Actions = { { Id = "Shop", Label = "Vender mi cosecha", ShopId = "Market" } },
	},
	Alfred = {
		Id = "Alfred",
		DisplayName = "Alfred",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Alfred_A",
		Place = "Vivero",
		Actions = { { Id = "Shop", Label = "Ver semillas", ShopId = "Nursery" } },
	},
	Juan = {
		Id = "Juan",
		DisplayName = "Juan",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Juan_A",
		Place = "Ferreteria",
		Actions = { { Id = "Shop", Label = "Ver materiales", ShopId = "Hardware" } },
	},
	ChenBao = {
		Id = "ChenBao",
		DisplayName = "Chen Bao",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_ChenBao_A",
		Place = "Panaderia",
	},
	MeiWei = {
		Id = "MeiWei",
		DisplayName = "Mei Wei",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_MeiWei_A",
		Place = "Restaurante",
	},
	Sara = {
		Id = "Sara",
		DisplayName = "Sara",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Sara_A",
		Idle = "Estilosa",
		Place = "Herreria",
	},
	Victor = {
		Id = "Victor",
		DisplayName = "Víctor",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Victor_A",
		Place = "TiendaAnimales",
	},
	Lucien = {
		Id = "Lucien",
		DisplayName = "Lucien",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Lucien_A",
		Place = "Sastreria",
	},
	Amelia = {
		Id = "Amelia",
		DisplayName = "Amelia",
		Kind = "Fixed",
		Enabled = true,
		Template = "NPC_Amelia_A",
		Idle = "Natural",
		Place = "Cafeteria",
	},
	Luna = {
		Id = "Luna",
		DisplayName = "Luna",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Luna_A",
		Idle = "Natural",
		Routine = {
			{ From = 5, Places = { "CasaLuna" } },
			{ From = 11, Places = { "CafeteriaMesa", "PlazaNorte" }, Stay = { 25, 45 } },
			{ From = 18, Places = { "PlazaSur", "PlazaOeste" }, Stay = { 20, 40 } },
			{ From = 20, Places = { "MiradorLuna", "CasaAtras" }, Stay = { 40, 80 } },
		},
	},
	Sofia = {
		Id = "Sofia",
		DisplayName = "Sofía",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Sofia_A",
		Idle = "Burbujeante",
		WalkSpeed = 6,
		Routine = {
			{ From = 8, Places = { "ViveroFlores", "PlazaOeste" }, Stay = { 30, 60 } },
			{ From = 13, Places = { "PlazaNorte", "PlazaSur" }, Stay = { 30, 60 } },
			{ From = 19, Places = { "CasaSofia" } },
		},
	},
	Madeline = {
		Id = "Madeline",
		DisplayName = "Madeline",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Madeline_A",
		Idle = "Natural",
		Routine = {
			{ From = 8, Places = { "MercadoCalle", "PlazaOeste" }, Stay = { 25, 50 } },
			{ From = 13, Places = { "PlazaNorte", "CafeteriaMesa" }, Stay = { 25, 50 } },
			{ From = 19, Places = { "CasaSofia" } },
		},
	},
	Nicolas = {
		Id = "Nicolas",
		DisplayName = "Nicolás",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Nicolas_A",
		Routine = {
			{ From = 9, Places = { "TeatroFrente", "PlazaEste" }, Stay = { 25, 50 } },
			{ From = 14, Places = { "SastreriaVisita", "PlazaSur" }, Stay = { 30, 60 } },
			{ From = 18, Places = { "TeatroFrente" }, Stay = { 60, 90 } },
			{ From = 23, Places = { "CasaNicolas" } },
		},
	},
	Moe = {
		Id = "Moe",
		DisplayName = "Moe",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Moe_A",
		Routine = {
			{ From = 7, Places = { "MercadoCajas", "MercadoCalle" } },
			{ From = 20, Places = { "CasaMercado" } },
		},
	},
	Larry = {
		Id = "Larry",
		DisplayName = "Larry",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Larry_A",
		Routine = {
			{ From = 7, Places = { "MercadoPuesto", "MercadoCajas" } },
			{ From = 20, Places = { "CasaMercado" } },
		},
	},
	Curly = {
		Id = "Curly",
		DisplayName = "Curly",
		Kind = "Routine",
		Enabled = true,
		Template = "NPC_Curly_A",
		Routine = {
			{ From = 7, Places = { "MercadoCalle", "MercadoPuesto", "PlazaNorte" } },
			{ From = 20, Places = { "CasaMercado" } },
		},
	},
	-- Llegan con su propio acontecimiento: Gabriel al reparar la mina, los pescadores tras el naufragio.
	Gabriel = {
		Id = "Gabriel",
		DisplayName = "Gabriel",
		Kind = "Fixed",
		Enabled = false,
		Template = "NPC_Gabriel_A",
	},
	Santiago = {
		Id = "Santiago",
		DisplayName = "Santiago",
		Kind = "Fixed",
		Enabled = false,
		Template = "NPC_Santiago_A",
	},
	Manolin = {
		Id = "Manolin",
		DisplayName = "Manolín",
		Kind = "Fixed",
		Enabled = false,
		Template = "NPC_Manolin_A",
	},
}

function NPCConfig.Get(id: string): NPCDef?
	return NPCS[id]
end

return NPCConfig

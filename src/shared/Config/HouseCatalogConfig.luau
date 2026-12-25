--!strict
-- Catálogo del Editor de Casa (solo dentro de ZonaCasa_1). Cada pieza toma su medida de MeasureConfig
-- con SizeId. HouseStation marca los muebles que usarán los NPC (Mia y Lucas).

local MeasureConfig = require("./MeasureConfig")

export type HouseItemDef = {
	Id: string,
	DisplayName: string,
	SizeId: string,
	CostGems: number, -- la casa se paga con gemas; la granja, con monedas
	ModelName: string, -- arte final opcional en ReplicatedStorage.Assets.House/<ModelName>
	HouseStation: string?, -- "Kitchen" | "TaskBoard" | "Bed" | "DiningTable"
	SurfaceY: number?, -- altura de la superficie si admite adornos de mesa encima
	Keepsake: boolean?, -- se gana en una misión: no se compra
	ShortIcon: string,
	Description: string,
}

export type SavedPlacement = {
	ItemId: string,
	Gx: number,
	Gz: number,
	RotDeg: number,
	Level: number,
	Finish: string?, -- acabado del piso (solo cuartos y terrazas)
	Free: boolean?, -- vino con la cabaña plantilla: al quitarla no devuelve gemas
}

local HouseCatalogConfig = {
	MaxFloorLevel = 4,
	ActionCooldownSeconds = 0.14,
	ZoneMargin = 6, -- studs fuera de la zona desde los que aún se puede editar

	-- Límites exactos de ZonaCasa_1 en Valle de la Estrella
	ZoneBounds = {
		MinX = 92,
		MaxX = 280,
		MinZ = 484,
		MaxZ = 628,
	},

	-- Cabaña plantilla: casa inicial y la que aparece si la zona se queda sin cuartos (HouseCabin).
	-- El cuarto va primero y HouseService le pone puerta y ventanas. Trae lo que piden la historia y
	-- los NPC: cama, mesa, cocina y tablero, y pared y mesa libres para los recuerdos.
	CabinTemplate = {
		{ ItemId = "Cuarto_M_Largo", Gx = 19, Gz = 16, RotDeg = 0, Level = 1 },
		{ ItemId = "CamaCozy", Gx = 25, Gz = 20, RotDeg = 0, Level = 1 },
		{ ItemId = "MesaRustica", Gx = 20, Gz = 18, RotDeg = 0, Level = 1 },
		{ ItemId = "CocinaEstufa", Gx = 19, Gz = 21, RotDeg = 0, Level = 1 },
		{ ItemId = "TableroEncargos", Gx = 21, Gz = 21, RotDeg = 0, Level = 1 },
		{ ItemId = "LamparaMesa", Gx = 24, Gz = 21, RotDeg = 0, Level = 1 },
	} :: { SavedPlacement },

	Items = {
		{
			Id = "Cuarto_P_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_P_Cuadrado",
			CostGems = 16,
			ModelName = "Cuarto_P_Cuadrado_1",
			ShortIcon = "CP",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_P_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_P_Largo",
			CostGems = 23,
			ModelName = "Cuarto_P_Largo_1",
			ShortIcon = "CP",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_M_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_M_Cuadrado",
			CostGems = 33,
			ModelName = "Cuarto_M_Cuadrado_1",
			ShortIcon = "CM",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_M_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_M_Largo",
			CostGems = 43,
			ModelName = "Cuarto_M_Largo_1",
			ShortIcon = "CM",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_G_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_G_Cuadrado",
			CostGems = 57,
			ModelName = "Cuarto_G_Cuadrado_1",
			ShortIcon = "CG",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_G_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_G_Largo",
			CostGems = 84,
			ModelName = "Cuarto_G_Largo_1",
			ShortIcon = "CG",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Terraza_P_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_P_Cuadrado",
			CostGems = 6,
			ModelName = "Terraza_P_Cuadrado_1",
			ShortIcon = "TP",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_P_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_P_Largo",
			CostGems = 9,
			ModelName = "Terraza_P_Largo_1",
			ShortIcon = "TP",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_M_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_M_Cuadrado",
			CostGems = 13,
			ModelName = "Terraza_M_Cuadrado_1",
			ShortIcon = "TM",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_M_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_M_Largo",
			CostGems = 17,
			ModelName = "Terraza_M_Largo_1",
			ShortIcon = "TM",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_G_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_G_Cuadrado",
			CostGems = 22,
			ModelName = "Terraza_G_Cuadrado_1",
			ShortIcon = "TG",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_G_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_G_Largo",
			CostGems = 32,
			ModelName = "Terraza_G_Largo_1",
			ShortIcon = "TG",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "EscaleraInterior",
			DisplayName = "Escalera",
			SizeId = "Escalera",
			CostGems = 5,
			ModelName = "EscaleraCasa_1",
			ShortIcon = "EC",
			Description = "Sube a la planta siguiente y abre sola el hueco del piso.",
		},
		{
			Id = "SofaMadera",
			DisplayName = "Sofá de Madera",
			SizeId = "Mueble_M",
			CostGems = 6,
			ModelName = "SofaCasa_1",
			ShortIcon = "SF",
			Description = "Sofá acogedor con cojines cálidos para la sala.",
		},
		{
			Id = "MesaRustica",
			DisplayName = "Mesa Comedor",
			SizeId = "Mueble_G",
			CostGems = 5,
			ModelName = "MesaComedor_1",
			HouseStation = "DiningTable",
			SurfaceY = 3.2,
			ShortIcon = "MR",
			Description = "Mesa artesanal para compartir comidas con Mia y Lucas.",
		},
		{
			Id = "MesaLarga",
			DisplayName = "Mesa Larga",
			SizeId = "Mueble_G_Largo",
			CostGems = 8,
			ModelName = "MesaLarga_1",
			HouseStation = "DiningTable",
			SurfaceY = 3.2,
			ShortIcon = "ML",
			Description = "Mesa alargada para muchos invitados.",
		},
		{
			Id = "CocinaEstufa",
			DisplayName = "Cocina Rústica",
			SizeId = "Mueble_M",
			CostGems = 9,
			ModelName = "CocinaCasa_1",
			HouseStation = "Kitchen",
			ShortIcon = "CO",
			Description = "Estación de cocina para preparar recetas con tus cosechas.",
		},
		{
			Id = "CamaCozy",
			DisplayName = "Cama Cozy",
			SizeId = "Mueble_G",
			CostGems = 7,
			ModelName = "CamaCasa_1",
			HouseStation = "Bed",
			ShortIcon = "CM",
			Description = "Cama cálida de madera para dormitorios de la granja.",
		},
		{
			Id = "SillonCozy",
			DisplayName = "Sillón Cozy",
			SizeId = "Mueble_P",
			CostGems = 5,
			ModelName = "SillonCasa_1",
			ShortIcon = "SC",
			Description = "Sillón individual acogedor.",
		},
		{
			Id = "Estanteria",
			DisplayName = "Estantería",
			SizeId = "Mueble_M",
			CostGems = 5,
			ModelName = "EstanteriaCasa_1",
			ShortIcon = "ES",
			Description = "Estantería de madera para libros y recuerdos.",
		},
		{
			Id = "Armario",
			DisplayName = "Armario",
			SizeId = "Mueble_M_Alto",
			CostGems = 8,
			ModelName = "ArmarioCasa_1",
			ShortIcon = "AR",
			Description = "Armario alto de dos puertas.",
		},
		{
			Id = "Chimenea",
			DisplayName = "Chimenea",
			SizeId = "Mueble_M_Alto",
			CostGems = 11,
			ModelName = "ChimeneaCasa_1",
			ShortIcon = "CH",
			Description = "Chimenea de piedra con fuego cálido.",
		},
		{
			Id = "TableroEncargos",
			DisplayName = "Tablero Tareas",
			SizeId = "Mueble_M",
			CostGems = 4,
			ModelName = "TableroCasa_1",
			HouseStation = "TaskBoard",
			ShortIcon = "TB",
			Description = "Organiza los encargos de Mia y Lucas.",
		},
		{
			Id = "LamparaMesa",
			DisplayName = "Lámpara Pie",
			SizeId = "Lampara_Pie",
			CostGems = 4,
			ModelName = "LamparaCasa_1",
			ShortIcon = "LM",
			Description = "Lámpara cálida con luz ambiental interior.",
		},
		{
			Id = "LamparaTecho",
			DisplayName = "Lámpara Techo",
			SizeId = "Lampara_Techo",
			CostGems = 5,
			ModelName = "LamparaTecho_1",
			ShortIcon = "LT",
			Description = "Cuelga de un techo o del piso de arriba.",
		},
		{
			Id = "LamparaPared",
			DisplayName = "Aplique",
			SizeId = "Lampara_Pared",
			CostGems = 3,
			ModelName = "LamparaPared_1",
			ShortIcon = "LP",
			Description = "Luz pequeña para colgar en una pared lisa.",
		},
		{
			Id = "AlfombraTejida",
			DisplayName = "Alfombra",
			SizeId = "Alfombra_M",
			CostGems = 4,
			ModelName = "AlfombraCasa_1",
			ShortIcon = "AF",
			Description = "Alfombra tejida; puedes colocar muebles encima.",
		},
		{
			Id = "AlfombraGrande",
			DisplayName = "Alfombra Grande",
			SizeId = "Alfombra_G",
			CostGems = 5,
			ModelName = "AlfombraGrande_1",
			ShortIcon = "AG",
			Description = "Alfombra amplia para la sala.",
		},
		{
			Id = "PlantaInterior",
			DisplayName = "Planta Maceta",
			SizeId = "Planta",
			CostGems = 3,
			ModelName = "PlantaCasa_1",
			ShortIcon = "PL",
			Description = "Maceta verde para dar vida a cada cuarto.",
		},
		{
			Id = "Jarron",
			DisplayName = "Jarrón",
			SizeId = "Adorno_Mesa",
			CostGems = 1,
			ModelName = "JarronMesa_1",
			ShortIcon = "JA",
			Description = "Jarrón con flores. Va encima de una mesa.",
		},
		{
			Id = "PlatoFruta",
			DisplayName = "Frutero",
			SizeId = "Adorno_Mesa",
			CostGems = 1,
			ModelName = "FruteroMesa_1",
			ShortIcon = "FR",
			Description = "Plato con fruta. Va encima de una mesa.",
		},
		{
			Id = "Trofeo",
			DisplayName = "Trofeo",
			SizeId = "Adorno_Mesa",
			CostGems = 2,
			ModelName = "TrofeoMesa_1",
			ShortIcon = "TF",
			Description = "Trofeo dorado. Va encima de una mesa.",
		},
		{
			Id = "CuadroPaisaje",
			DisplayName = "Cuadro",
			SizeId = "Adorno_Pared",
			CostGems = 2,
			ModelName = "CuadroCasa_1",
			ShortIcon = "CU",
			Description = "Paisaje enmarcado. Se cuelga en una pared lisa.",
		},

		-- Recuerdos de misiones
		{
			Id = "InsigniaInspectora",
			DisplayName = "Insignia Inspectora",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "InsigniaInspectora_1",
			ShortIcon = "II",
			Description = "Insignia casera de Mia. Va encima de una mesa.",
		},
		{
			Id = "RedInsectos",
			DisplayName = "Red de Insectos",
			SizeId = "Adorno_Pared",
			CostGems = 0,
			Keepsake = true,
			ModelName = "RedInsectos_1",
			ShortIcon = "RI",
			Description = "La red pequeña que te regaló Luna. Se cuelga en la pared.",
		},
		{
			Id = "CuadernoLuna",
			DisplayName = "Cuaderno Compartido",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "CuadernoLuna_1",
			ShortIcon = "CC",
			Description = "El cuaderno a medias con Luna. Va encima de una mesa.",
		},
		{
			Id = "FotoAbuelos",
			DisplayName = "Foto de los Abuelos",
			SizeId = "Adorno_Pared",
			CostGems = 0,
			Keepsake = true,
			ModelName = "FotoAbuelos_1",
			ShortIcon = "FA",
			Description = "Los abuelos de Mia junto al estanque. Se cuelga en la pared.",
		},
		{
			Id = "BancoTrabajo",
			DisplayName = "Banco de Trabajo",
			SizeId = "Mueble_M",
			CostGems = 0,
			Keepsake = true,
			ModelName = "BancoTrabajo_1",
			ShortIcon = "BT",
			Description = "El banco de Lucas, nivelado dos veces.",
		},
		{
			Id = "CampanillaPuerta",
			DisplayName = "Campanilla",
			SizeId = "Adorno_Pared",
			CostGems = 0,
			Keepsake = true,
			ModelName = "CampanillaPuerta_1",
			ShortIcon = "CP",
			Description = "Suena distinto si llama un erizo. Se cuelga en la pared.",
		},
		{
			Id = "CajaHerramientas",
			DisplayName = "Caja del Abuelo",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "CajaHerramientas_1",
			ShortIcon = "CH",
			Description = "Las herramientas del abuelo de Mia. Va encima de una mesa.",
		},
		{
			Id = "CuadroPolilla",
			DisplayName = "Cuadro de la Polilla",
			SizeId = "Adorno_Pared",
			CostGems = 0,
			Keepsake = true,
			ModelName = "CuadroPolilla_1",
			ShortIcon = "PO",
			Description = "La polilla de dos manchas, dibujada por Luna. Va en la pared.",
		},
		{
			Id = "ProyectorEstrellas",
			DisplayName = "Proyector de Estrellas",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "ProyectorEstrellas_1",
			ShortIcon = "PE",
			Description = "Para las noches nubladas. Va encima de una mesa.",
		},
		{
			Id = "HongoLuminosoMesa",
			DisplayName = "Hongo Luminoso",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "HongoLuminosoMesa_1",
			ShortIcon = "HL",
			Description = "Se enciende cuando quiere. Va encima de una mesa.",
		},
		{
			Id = "FarolEsporas",
			DisplayName = "Farol de Esporas",
			SizeId = "Adorno_Mesa",
			CostGems = 0,
			Keepsake = true,
			ModelName = "FarolEsporas_1",
			ShortIcon = "FE",
			Description = "Luz del claro en un farol. Va encima de una mesa.",
		},
		{
			Id = "SombreroFlora",
			DisplayName = "Sombrero de tu Prima",
			SizeId = "Adorno_Pared",
			CostGems = 0,
			Keepsake = true,
			ModelName = "SombreroFlora_1",
			ShortIcon = "SF",
			Description = "El disfraz de Flora. Se cuelga en la pared.",
		},
	} :: { HouseItemDef },
}

local byId: { [string]: HouseItemDef } = {}
for _, item in ipairs(HouseCatalogConfig.Items) do
	byId[item.Id] = item
end

function HouseCatalogConfig.GetById(id: string): HouseItemDef?
	return byId[id]
end

function HouseCatalogConfig.GetByCategory(category: string): { HouseItemDef }
	local out: { HouseItemDef } = {}
	for _, item in ipairs(HouseCatalogConfig.Items) do
		if MeasureConfig.Get(item.SizeId).Category == category then
			table.insert(out, item)
		end
	end
	return out
end

return table.freeze(HouseCatalogConfig)

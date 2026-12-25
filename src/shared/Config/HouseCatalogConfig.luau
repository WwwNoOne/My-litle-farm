--!strict
-- Catálogo del Editor de Casa (solo dentro de ZonaCasa_1). Cada pieza toma su medida de MeasureConfig
-- con SizeId. HouseStation marca los muebles que usarán los NPC (Mia y Lucas).

local MeasureConfig = require("./MeasureConfig")

export type HouseItemDef = {
	Id: string,
	DisplayName: string,
	SizeId: string,
	CostCoins: number,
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

	Items = {
		{
			Id = "Cuarto_P_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_P_Cuadrado",
			CostCoins = 160,
			ModelName = "Cuarto_P_Cuadrado_1",
			ShortIcon = "CP",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_P_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_P_Largo",
			CostCoins = 230,
			ModelName = "Cuarto_P_Largo_1",
			ShortIcon = "CP",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_M_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_M_Cuadrado",
			CostCoins = 330,
			ModelName = "Cuarto_M_Cuadrado_1",
			ShortIcon = "CM",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_M_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_M_Largo",
			CostCoins = 430,
			ModelName = "Cuarto_M_Largo_1",
			ShortIcon = "CM",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_G_Cuadrado",
			DisplayName = "Cuarto",
			SizeId = "Cuarto_G_Cuadrado",
			CostCoins = 570,
			ModelName = "Cuarto_G_Cuadrado_1",
			ShortIcon = "CG",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Cuarto_G_Largo",
			DisplayName = "Cuarto Largo",
			SizeId = "Cuarto_G_Largo",
			CostCoins = 840,
			ModelName = "Cuarto_G_Largo_1",
			ShortIcon = "CG",
			Description = "Cuarto completo con piso, paredes y techo automático.",
		},
		{
			Id = "Terraza_P_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_P_Cuadrado",
			CostCoins = 60,
			ModelName = "Terraza_P_Cuadrado_1",
			ShortIcon = "TP",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_P_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_P_Largo",
			CostCoins = 85,
			ModelName = "Terraza_P_Largo_1",
			ShortIcon = "TP",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_M_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_M_Cuadrado",
			CostCoins = 125,
			ModelName = "Terraza_M_Cuadrado_1",
			ShortIcon = "TM",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_M_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_M_Largo",
			CostCoins = 165,
			ModelName = "Terraza_M_Largo_1",
			ShortIcon = "TM",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_G_Cuadrado",
			DisplayName = "Terraza",
			SizeId = "Terraza_G_Cuadrado",
			CostCoins = 220,
			ModelName = "Terraza_G_Cuadrado_1",
			ShortIcon = "TG",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "Terraza_G_Largo",
			DisplayName = "Terraza Larga",
			SizeId = "Terraza_G_Largo",
			CostCoins = 320,
			ModelName = "Terraza_G_Largo_1",
			ShortIcon = "TG",
			Description = "Piso con baranda y sin techo: porche o azotea.",
		},
		{
			Id = "EscaleraInterior",
			DisplayName = "Escalera",
			SizeId = "Escalera",
			CostCoins = 45,
			ModelName = "EscaleraCasa_1",
			ShortIcon = "EC",
			Description = "Sube a la planta siguiente y abre sola el hueco del piso.",
		},
		{
			Id = "SofaMadera",
			DisplayName = "Sofá de Madera",
			SizeId = "Mueble_M",
			CostCoins = 60,
			ModelName = "SofaCasa_1",
			ShortIcon = "SF",
			Description = "Sofá acogedor con cojines cálidos para la sala.",
		},
		{
			Id = "MesaRustica",
			DisplayName = "Mesa Comedor",
			SizeId = "Mueble_G",
			CostCoins = 50,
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
			CostCoins = 80,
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
			CostCoins = 85,
			ModelName = "CocinaCasa_1",
			HouseStation = "Kitchen",
			ShortIcon = "CO",
			Description = "Estación de cocina para preparar recetas con tus cosechas.",
		},
		{
			Id = "CamaCozy",
			DisplayName = "Cama Cozy",
			SizeId = "Mueble_G",
			CostCoins = 70,
			ModelName = "CamaCasa_1",
			HouseStation = "Bed",
			ShortIcon = "CM",
			Description = "Cama cálida de madera para dormitorios de la granja.",
		},
		{
			Id = "SillonCozy",
			DisplayName = "Sillón Cozy",
			SizeId = "Mueble_P",
			CostCoins = 45,
			ModelName = "SillonCasa_1",
			ShortIcon = "SC",
			Description = "Sillón individual acogedor.",
		},
		{
			Id = "Estanteria",
			DisplayName = "Estantería",
			SizeId = "Mueble_M",
			CostCoins = 50,
			ModelName = "EstanteriaCasa_1",
			ShortIcon = "ES",
			Description = "Estantería de madera para libros y recuerdos.",
		},
		{
			Id = "Armario",
			DisplayName = "Armario",
			SizeId = "Mueble_M_Alto",
			CostCoins = 75,
			ModelName = "ArmarioCasa_1",
			ShortIcon = "AR",
			Description = "Armario alto de dos puertas.",
		},
		{
			Id = "Chimenea",
			DisplayName = "Chimenea",
			SizeId = "Mueble_M_Alto",
			CostCoins = 110,
			ModelName = "ChimeneaCasa_1",
			ShortIcon = "CH",
			Description = "Chimenea de piedra con fuego cálido.",
		},
		{
			Id = "TableroEncargos",
			DisplayName = "Tablero Tareas",
			SizeId = "Mueble_M",
			CostCoins = 40,
			ModelName = "TableroCasa_1",
			HouseStation = "TaskBoard",
			ShortIcon = "TB",
			Description = "Organiza los encargos de Mia y Lucas.",
		},
		{
			Id = "LamparaMesa",
			DisplayName = "Lámpara Pie",
			SizeId = "Lampara_Pie",
			CostCoins = 40,
			ModelName = "LamparaCasa_1",
			ShortIcon = "LM",
			Description = "Lámpara cálida con luz ambiental interior.",
		},
		{
			Id = "LamparaTecho",
			DisplayName = "Lámpara Techo",
			SizeId = "Lampara_Techo",
			CostCoins = 45,
			ModelName = "LamparaTecho_1",
			ShortIcon = "LT",
			Description = "Cuelga de un techo o del piso de arriba.",
		},
		{
			Id = "LamparaPared",
			DisplayName = "Aplique",
			SizeId = "Lampara_Pared",
			CostCoins = 30,
			ModelName = "LamparaPared_1",
			ShortIcon = "LP",
			Description = "Luz pequeña para colgar en una pared lisa.",
		},
		{
			Id = "AlfombraTejida",
			DisplayName = "Alfombra",
			SizeId = "Alfombra_M",
			CostCoins = 35,
			ModelName = "AlfombraCasa_1",
			ShortIcon = "AF",
			Description = "Alfombra tejida; puedes colocar muebles encima.",
		},
		{
			Id = "AlfombraGrande",
			DisplayName = "Alfombra Grande",
			SizeId = "Alfombra_G",
			CostCoins = 50,
			ModelName = "AlfombraGrande_1",
			ShortIcon = "AG",
			Description = "Alfombra amplia para la sala.",
		},
		{
			Id = "PlantaInterior",
			DisplayName = "Planta Maceta",
			SizeId = "Planta",
			CostCoins = 25,
			ModelName = "PlantaCasa_1",
			ShortIcon = "PL",
			Description = "Maceta verde para dar vida a cada cuarto.",
		},
		{
			Id = "Jarron",
			DisplayName = "Jarrón",
			SizeId = "Adorno_Mesa",
			CostCoins = 12,
			ModelName = "JarronMesa_1",
			ShortIcon = "JA",
			Description = "Jarrón con flores. Va encima de una mesa.",
		},
		{
			Id = "PlatoFruta",
			DisplayName = "Frutero",
			SizeId = "Adorno_Mesa",
			CostCoins = 10,
			ModelName = "FruteroMesa_1",
			ShortIcon = "FR",
			Description = "Plato con fruta. Va encima de una mesa.",
		},
		{
			Id = "Trofeo",
			DisplayName = "Trofeo",
			SizeId = "Adorno_Mesa",
			CostCoins = 20,
			ModelName = "TrofeoMesa_1",
			ShortIcon = "TF",
			Description = "Trofeo dorado. Va encima de una mesa.",
		},
		{
			Id = "CuadroPaisaje",
			DisplayName = "Cuadro",
			SizeId = "Adorno_Pared",
			CostCoins = 22,
			ModelName = "CuadroCasa_1",
			ShortIcon = "CU",
			Description = "Paisaje enmarcado. Se cuelga en una pared lisa.",
		},

		-- Recuerdos de misiones
		{
			Id = "InsigniaInspectora",
			DisplayName = "Insignia Inspectora",
			SizeId = "Adorno_Mesa",
			CostCoins = 0,
			Keepsake = true,
			ModelName = "InsigniaInspectora_1",
			ShortIcon = "II",
			Description = "Insignia casera de Mia. Va encima de una mesa.",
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

-- Cabaña inicial: un cuarto rectangular mediano (32 × 24) en el centro de ZonaCasa_1.
-- HouseService le pone su puerta y sus ventanas por defecto.
function HouseCatalogConfig.CreateStarterHouseItems(): { [string]: SavedPlacement }
	local function item(itemId: string, gx: number, gz: number): SavedPlacement
		return { ItemId = itemId, Gx = gx, Gz = gz, RotDeg = 0, Level = 1 }
	end
	return {
		["1"] = item("Cuarto_M_Largo", 19, 16),
		["2"] = item("CamaCozy", 25, 20),
		["3"] = item("MesaRustica", 20, 18),
		["4"] = item("LamparaMesa", 24, 21),
	}
end

return table.freeze(HouseCatalogConfig)

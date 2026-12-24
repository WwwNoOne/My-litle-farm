--!strict
-- Catálogo data-driven del Editor de Casa (acotado exclusivamente a ZonaCasa_1, grilla fina 4x4 studs).
-- Nuevos artículos generan nuevas páginas automáticamente en los 6 slots fijos.
-- Incluye hooks HouseStation ("Kitchen", "TaskBoard", "Bed", "DiningTable") para el agente de NPCs (Mia y Lucas).

export type HouseCategory = "Muebles" | "Paredes" | "Pisos" | "Iluminacion" | "Decoracion"
export type HouseLayer = "Floor" | "Rug" | "Wall" | "Object" | "Roof"

export type HouseItemDef = {
	Id: string,
	DisplayName: string,
	Category: HouseCategory,
	Layer: HouseLayer,
	FootprintX: number, -- en celdas de 4 studs
	FootprintZ: number,
	CostCoins: number,
	ModelName: string, -- NombreGeneral_id para reemplazo automático en ReplicatedStorage.Assets.House
	HouseStation: string?, -- Hook opcional para NPCs/cocina ("Kitchen" | "TaskBoard" | "Bed" | "DiningTable")
	ShortIcon: string,
	IconAsset: string,
	Description: string,
}

local HouseCatalogConfig = {
	SlotsPerPage = 6,
	CellSize = 4,
	FloorHeight = 12,
	MaxFloorLevel = 4,
	ActionCooldownSeconds = 0.14,
	MaxPlacementDistance = 96,

	-- Límites exactos de ZonaCasa_1 en Valle de la Estrella (X=92..280, Z=484..628)
	ZoneBounds = {
		MinX = 92,
		MaxX = 280,
		MinZ = 484,
		MaxZ = 628,
	},

	Categories = {
		{ Id = "Muebles", Label = "Muebles" },
		{ Id = "Paredes", Label = "Paredes" },
		{ Id = "Pisos", Label = "Pisos" },
		{ Id = "Iluminacion", Label = "Iluminación" },
		{ Id = "Decoracion", Label = "Decoración" },
	},

	Items = {
		-- === MUEBLES ===
		{
			Id = "SofaMadera",
			DisplayName = "Sofá de Madera",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 60,
			ModelName = "SofaCasa_1",
			HouseStation = nil,
			ShortIcon = "SF",
			IconAsset = "",
			Description = "Sofá acogedor con cojines cálidos para la sala.",
		},
		{
			Id = "MesaRustica",
			DisplayName = "Mesa Comedor",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 50,
			ModelName = "MesaComedor_1",
			HouseStation = "DiningTable",
			ShortIcon = "MR",
			IconAsset = "",
			Description = "Mesa artesanal para compartir comidas con Mia y Lucas.",
		},
		{
			Id = "CocinaEstufa",
			DisplayName = "Cocina Rústica",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 85,
			ModelName = "CocinaCasa_1",
			HouseStation = "Kitchen",
			ShortIcon = "CO",
			IconAsset = "",
			Description = "Estación de cocina para preparar recetas con tus cosechas.",
		},
		{
			Id = "CamaCozy",
			DisplayName = "Cama Cozy",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 70,
			ModelName = "CamaCasa_1",
			HouseStation = "Bed",
			ShortIcon = "CM",
			IconAsset = "",
			Description = "Cama cálida de madera para dormitorios de la granja.",
		},
		{
			Id = "SillonCozy",
			DisplayName = "Sillón Cozy",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 45,
			ModelName = "SillonCasa_1",
			HouseStation = nil,
			ShortIcon = "SC",
			IconAsset = "",
			Description = "Sillón individual acogedor.",
		},
		{
			Id = "Estanteria",
			DisplayName = "Estantería",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 50,
			ModelName = "EstanteriaCasa_1",
			HouseStation = nil,
			ShortIcon = "ES",
			IconAsset = "",
			Description = "Estantería de madera para libros y recuerdos.",
		},
		{
			Id = "TableroEncargos",
			DisplayName = "Tablero Tareas",
			Category = "Muebles",
			Layer = "Object",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 40,
			ModelName = "TableroCasa_1",
			HouseStation = "TaskBoard",
			ShortIcon = "TB",
			IconAsset = "",
			Description = "Tablero doméstico para organizar los encargos de Mia y Lucas.",
		},

		-- === PAREDES (construcción modular dentro de ZonaCasa_1) ===
		{
			Id = "ParedMadera",
			DisplayName = "Pared Madera",
			Category = "Paredes",
			Layer = "Wall",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 20,
			ModelName = "ParedCasa_1",
			HouseStation = nil,
			ShortIcon = "PM",
			IconAsset = "",
			Description = "Segmento de pared rústica (8 studs) para ampliar o dividir habitaciones.",
		},
		{
			Id = "ParedVentana",
			DisplayName = "Pared Ventana",
			Category = "Paredes",
			Layer = "Wall",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 35,
			ModelName = "ParedVentana_1",
			HouseStation = nil,
			ShortIcon = "PV",
			IconAsset = "",
			Description = "Pared con ventana luminosa de vidrio.",
		},
		{
			Id = "ParedPuerta",
			DisplayName = "Marco Puerta",
			Category = "Paredes",
			Layer = "Wall",
			FootprintX = 2,
			FootprintZ = 1,
			CostCoins = 30,
			ModelName = "ParedPuerta_1",
			HouseStation = nil,
			ShortIcon = "PP",
			IconAsset = "",
			Description = "Arco abierto para conectar habitaciones.",
		},
		{
			Id = "TechoTeja",
			DisplayName = "Techo Teja",
			Category = "Paredes",
			Layer = "Roof",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 20,
			ModelName = "TechoCasa_1",
			HouseStation = nil,
			ShortIcon = "TT",
			IconAsset = "",
			Description = "Módulo de techo (8×8) que se oculta automáticamente al editar el interior.",
		},
		{
			Id = "EscaleraInterior",
			DisplayName = "Escalera",
			Category = "Paredes",
			Layer = "Object",
			FootprintX = 1,
			FootprintZ = 3,
			CostCoins = 45,
			ModelName = "EscaleraCasa_1",
			HouseStation = nil,
			ShortIcon = "EC",
			IconAsset = "",
			Description = "Escalera interior de madera (4×12) para subir entre plantas (hasta 4 pisos).",
		},

		-- === PISOS ===
		{
			Id = "PisoTablones",
			DisplayName = "Piso Tablones",
			Category = "Pisos",
			Layer = "Floor",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 15,
			ModelName = "PisoTablones_1",
			HouseStation = nil,
			ShortIcon = "PT",
			IconAsset = "",
			Description = "Baldosa de tablones de roble (8×8); permite muebles encima.",
		},
		{
			Id = "PisoPiedra",
			DisplayName = "Piso Piedra",
			Category = "Pisos",
			Layer = "Floor",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 20,
			ModelName = "PisoPiedra_1",
			HouseStation = nil,
			ShortIcon = "PS",
			IconAsset = "",
			Description = "Piso de piedra rústica ideal para cocina y terraza.",
		},

		-- === ILUMINACIÓN ===
		{
			Id = "LamparaMesa",
			DisplayName = "Lámpara Pie",
			Category = "Iluminacion",
			Layer = "Object",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 40,
			ModelName = "LamparaCasa_1",
			HouseStation = nil,
			ShortIcon = "LM",
			IconAsset = "",
			Description = "Lámpara cálida con luz ambiental interior.",
		},

		-- === DECORACIÓN ===
		{
			Id = "AlfombraTejida",
			DisplayName = "Alfombra",
			Category = "Decoracion",
			Layer = "Rug",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 35,
			ModelName = "AlfombraCasa_1",
			HouseStation = nil,
			ShortIcon = "AF",
			IconAsset = "",
			Description = "Alfombra tejida acogedora; puedes colocar muebles encima.",
		},
		{
			Id = "PlantaInterior",
			DisplayName = "Planta Maceta",
			Category = "Decoracion",
			Layer = "Object",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 25,
			ModelName = "PlantaCasa_1",
			HouseStation = nil,
			ShortIcon = "PL",
			IconAsset = "",
			Description = "Maceta decorativa verde para dar vida a cada cuarto.",
		},
	} :: { HouseItemDef },
}

function HouseCatalogConfig.GetByCategory(category: string): { HouseItemDef }
	local out: { HouseItemDef } = {}
	for _, item in ipairs(HouseCatalogConfig.Items) do
		if item.Category == category then
			table.insert(out, item)
		end
	end
	return out
end

function HouseCatalogConfig.GetById(id: string): HouseItemDef?
	for _, item in ipairs(HouseCatalogConfig.Items) do
		if item.Id == id then
			return item
		end
	end
	return nil
end

-- Casa inicial 100% modular (cabaña 32x24 en el centro de ZonaCasa_1):
-- cada piso, pared, ventana, puerta, techo y mueble inicial se puede mover, rotar o quitar libremente.
function HouseCatalogConfig.CreateStarterHouseItems(): {
	[string]: { ItemId: string, Gx: number, Gz: number, RotDeg: number, Level: number },
}
	local out: {
		[string]: { ItemId: string, Gx: number, Gz: number, RotDeg: number, Level: number },
	} =
		{}
	local n = 0
	local function add(itemId: string, gx: number, gz: number, rotDeg: number, level: number?)
		n += 1
		out[tostring(n)] = {
			ItemId = itemId,
			Gx = gx,
			Gz = gz,
			RotDeg = rotDeg,
			Level = level or 1,
		}
	end

	-- Centro de ZonaCasa_1 (MinX=92, MinZ=484, CellSize=4): cabaña en Gx=19..26 (8 celdas=32 studs), Gz=16..21 (6 celdas=24 studs)
	-- 1. Pisos (4x3 módulos de 2x2) + Techos encima
	for gx = 19, 25, 2 do
		for gz = 16, 20, 2 do
			add("PisoTablones", gx, gz, 0)
			add("TechoTeja", gx, gz, 0)
		end
	end

	-- 2. Fachada Norte (Gz=16, puerta central en Gx=21..22, ventanas a los lados)
	add("ParedVentana", 19, 16, 0)
	add("ParedPuerta", 21, 16, 0)
	add("ParedVentana", 23, 16, 0)
	add("ParedMadera", 25, 16, 0)

	-- 3. Fachada Sur (Gz=21)
	add("ParedMadera", 19, 21, 180)
	add("ParedVentana", 21, 21, 180)
	add("ParedVentana", 23, 21, 180)
	add("ParedMadera", 25, 21, 180)

	-- 4. Paredes laterales Oeste (Gx=19, Gz=17..20) y Este (Gx=26, Gz=17..20) rotadas 90°
	add("ParedMadera", 19, 17, 90)
	add("ParedVentana", 19, 19, 90)
	add("ParedMadera", 26, 17, 270)
	add("ParedVentana", 26, 19, 270)

	-- 5. Mobiliario básico inicial (editable/retirable libremente)
	add("CamaCozy", 24, 19, 0)
	add("MesaRustica", 20, 18, 0)
	add("LamparaMesa", 23, 19, 0)

	return out
end

return table.freeze(HouseCatalogConfig)

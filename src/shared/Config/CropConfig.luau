--!strict
-- Tabla maestra de cultivos dirigida por datos y categorías reutilizables.
-- Para añadir una nueva especie (o reemplazar placeholders por modelos Blender en fase de Arte),
-- solo se agrega o edita su entrada aquí; la lógica de CropService/CropMath es 100% común.

export type CropCategory = "TilledCrop" | "BushCrop" | "TreeCrop" | "TimberTree"

export type CropDefinition = {
	Id: string,
	DisplayName: string,
	SeedDisplayName: string,
	Category: CropCategory,
	FootprintCells: number, -- 1 = 1x1 (8x8 studs), 2 = 2x2 (16x16 studs)
	RequiresTilledSoil: boolean,
	SeedPrice: number,
	BaseSellPrice: number,
	GrowthSeconds: number,
	PrototypeGrowthSeconds: number,
	Regrows: boolean,
	RegrowSeconds: number,
	PrototypeRegrowSeconds: number,
	RemoveTool: string, -- Herramienta requerida para quitar si el jugador desea removerlo
	Stages: number,
	YieldMin: number,
	YieldMax: number,
	ModelPrefix: string, -- Nombre base para reemplazar en fase de Arte (ej. CultivoNabo_1..4)
	PlaceholderColor: { number }, -- RGB temporal para distinguir especies en greybox
	FruitColor: { number }?, -- RGB de frutos visibles (si aplica)
}

local CropConfig = {
	-- En true permite ver crecer y rebrotar cultivos en segundos durante pruebas en Studio.
	UseFastPrototypeTimers = true,
	WateredSpeedMultiplier = 1.5, -- +50% velocidad al regar (bono cozy opcional)
	WateredDurationSeconds = 180, -- 3 min húmedo (en prueba cubre todo el ciclo)

	Crops = {
		-- === CATEGORÍA 1: TilledCrop (Anuales en casilla labrada 1x1) ===
		Turnip = {
			Id = "Turnip",
			DisplayName = "Nabo",
			SeedDisplayName = "Semilla de Nabo",
			Category = "TilledCrop",
			FootprintCells = 1,
			RequiresTilledSoil = true,
			SeedPrice = 10,
			BaseSellPrice = 22,
			GrowthSeconds = 120,
			PrototypeGrowthSeconds = 15,
			Regrows = false,
			RegrowSeconds = 0,
			PrototypeRegrowSeconds = 0,
			RemoveTool = "Shovel",
			Stages = 4,
			YieldMin = 1,
			YieldMax = 2,
			ModelPrefix = "CultivoNabo",
			PlaceholderColor = { 236, 224, 242 },
			FruitColor = nil,
		},
		Carrot = {
			Id = "Carrot",
			DisplayName = "Zanahoria",
			SeedDisplayName = "Semilla de Zanahoria",
			Category = "TilledCrop",
			FootprintCells = 1,
			RequiresTilledSoil = true,
			SeedPrice = 20,
			BaseSellPrice = 48,
			GrowthSeconds = 300,
			PrototypeGrowthSeconds = 21,
			Regrows = false,
			RegrowSeconds = 0,
			PrototypeRegrowSeconds = 0,
			RemoveTool = "Shovel",
			Stages = 4,
			YieldMin = 1,
			YieldMax = 2,
			ModelPrefix = "CultivoZanahoria",
			PlaceholderColor = { 242, 136, 46 },
			FruitColor = nil,
		},
		Pumpkin = {
			Id = "Pumpkin",
			DisplayName = "Calabaza",
			SeedDisplayName = "Semilla de Calabaza",
			Category = "TilledCrop",
			FootprintCells = 1,
			RequiresTilledSoil = true,
			SeedPrice = 60,
			BaseSellPrice = 180,
			GrowthSeconds = 3600,
			PrototypeGrowthSeconds = 30,
			Regrows = false,
			RegrowSeconds = 0,
			PrototypeRegrowSeconds = 0,
			RemoveTool = "Shovel",
			Stages = 5,
			YieldMin = 1,
			YieldMax = 1,
			ModelPrefix = "CultivoCalabaza",
			PlaceholderColor = { 228, 114, 34 },
			FruitColor = nil,
		},

		-- === CATEGORÍA 1b: TilledCrop Perennes (Rebrotan solos; quitar solo con Pala) ===
		Strawberry = {
			Id = "Strawberry",
			DisplayName = "Fresa",
			SeedDisplayName = "Semilla de Fresa",
			Category = "TilledCrop",
			FootprintCells = 1,
			RequiresTilledSoil = true,
			SeedPrice = 45,
			BaseSellPrice = 28,
			GrowthSeconds = 420,
			PrototypeGrowthSeconds = 20,
			Regrows = true,
			RegrowSeconds = 180,
			PrototypeRegrowSeconds = 12,
			RemoveTool = "Shovel",
			Stages = 4,
			YieldMin = 2,
			YieldMax = 3,
			ModelPrefix = "CultivoFresa",
			PlaceholderColor = { 76, 158, 68 },
			FruitColor = { 232, 54, 72 },
		},
		Tomato = {
			Id = "Tomato",
			DisplayName = "Tomate",
			SeedDisplayName = "Semilla de Tomate",
			Category = "TilledCrop",
			FootprintCells = 1,
			RequiresTilledSoil = true,
			SeedPrice = 50,
			BaseSellPrice = 32,
			GrowthSeconds = 480,
			PrototypeGrowthSeconds = 22,
			Regrows = true,
			RegrowSeconds = 200,
			PrototypeRegrowSeconds = 14,
			RemoveTool = "Shovel",
			Stages = 4,
			YieldMin = 2,
			YieldMax = 3,
			ModelPrefix = "CultivoTomate",
			PlaceholderColor = { 68, 148, 64 },
			FruitColor = { 228, 66, 48 },
		},

		-- === CATEGORÍA 2: BushCrop (Arbusto en pasto 1x1, rebrota solo; quitar con Pala) ===
		BlueberryBush = {
			Id = "BlueberryBush",
			DisplayName = "Arándano",
			SeedDisplayName = "Brote de Arándano",
			Category = "BushCrop",
			FootprintCells = 1,
			RequiresTilledSoil = false,
			SeedPrice = 75,
			BaseSellPrice = 24,
			GrowthSeconds = 600,
			PrototypeGrowthSeconds = 20,
			Regrows = true,
			RegrowSeconds = 240,
			PrototypeRegrowSeconds = 12,
			RemoveTool = "Shovel",
			Stages = 3,
			YieldMin = 3,
			YieldMax = 4,
			ModelPrefix = "ArbustoArandano",
			PlaceholderColor = { 56, 128, 74 },
			FruitColor = { 76, 118, 232 },
		},

		-- === CATEGORÍA 3: TreeCrop (Árbol frutal en pasto 2x2, rebrota solo; quitar con Hacha) ===
		AppleTree = {
			Id = "AppleTree",
			DisplayName = "Manzana",
			SeedDisplayName = "Plantón de Manzano",
			Category = "TreeCrop",
			FootprintCells = 2,
			RequiresTilledSoil = false,
			SeedPrice = 140,
			BaseSellPrice = 18,
			GrowthSeconds = 1200,
			PrototypeGrowthSeconds = 24,
			Regrows = true,
			RegrowSeconds = 180,
			PrototypeRegrowSeconds = 14,
			RemoveTool = "Axe",
			Stages = 4,
			YieldMin = 3,
			YieldMax = 3,
			ModelPrefix = "Manzano",
			PlaceholderColor = { 88, 162, 68 },
			FruitColor = { 218, 56, 52 },
		},

		-- === CATEGORÍA 4: TimberTree (Árbol de madera plantable en pasto 1x1; al madurar se vuelve árbol talable) ===
		TimberTree = {
			Id = "TimberTree",
			DisplayName = "Pino",
			SeedDisplayName = "Semilla de Pino",
			Category = "TimberTree",
			FootprintCells = 1,
			RequiresTilledSoil = false,
			SeedPrice = 15,
			BaseSellPrice = 0,
			GrowthSeconds = 900,
			PrototypeGrowthSeconds = 18,
			Regrows = false,
			RegrowSeconds = 0,
			PrototypeRegrowSeconds = 0,
			RemoveTool = "Shovel",
			Stages = 3,
			YieldMin = 4,
			YieldMax = 4,
			ModelPrefix = "ArbolTalable",
			PlaceholderColor = { 72, 146, 78 },
			FruitColor = nil,
		},
	} :: { [string]: CropDefinition },

	SeedOrder = {
		"Turnip",
		"Carrot",
		"Strawberry",
		"Tomato",
		"Pumpkin",
		"BlueberryBush",
		"AppleTree",
		"TimberTree",
	},
}

function CropConfig.GetGrowthSeconds(cropId: string): number
	local def = CropConfig.Crops[cropId]
	if not def then
		return 60
	end
	return if CropConfig.UseFastPrototypeTimers
		then def.PrototypeGrowthSeconds
		else def.GrowthSeconds
end

function CropConfig.GetRegrowSeconds(cropId: string): number
	local def = CropConfig.Crops[cropId]
	if not def or not def.Regrows then
		return 0
	end
	return if CropConfig.UseFastPrototypeTimers
		then def.PrototypeRegrowSeconds
		else def.RegrowSeconds
end

return table.freeze(CropConfig)

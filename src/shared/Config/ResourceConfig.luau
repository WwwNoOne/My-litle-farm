--!strict
-- Valores balanceables para la Capa 3: vegetación renovable (manchas de bosque) y árbol mágico.
-- Cambia UseFastPrototypeTimers a false para usar tiempos reales de producción (20–40 min).

export type ResourceRule = {
	ItemId: string,
	DisplayName: string,
	YieldAmount: number,
	ProductionRespawnSeconds: number,
	PrototypeRespawnSeconds: number,
	Stages: { string },
}

local ResourceConfig = {
	-- En true permite ver crecer Tocón -> Brote -> Joven -> Adulto en segundos durante pruebas en Studio.
	UseFastPrototypeTimers = true,
	InteractionMaxDistance = 22,
	ClickCooldownSeconds = 0.16,
	MobileTapMaxDragPixels = 16,
	RegrowthTickSeconds = 1,

	-- Golpes base para talar un árbol (10 a 15 según atributo MaxHp por tamaño; mejoras de Hacha suben potencia)
	TreeMaxHp = 12,
	FistChopDamage = 1,

	Rules = {
		ChoppableTree = {
			ItemId = "Wood",
			DisplayName = "Madera",
			YieldAmount = 4,
			ProductionRespawnSeconds = 1800, -- 30 min (hipótesis 20-40 min en MECHANICS.md)
			PrototypeRespawnSeconds = 24, -- 8s por etapa en modo prueba
			Stages = { "Stump", "Sprout", "Young", "Adult" },
		},
		FruitTree = {
			ItemId = "Apple",
			DisplayName = "Manzana",
			YieldAmount = 3,
			ProductionRespawnSeconds = 90,
			PrototypeRespawnSeconds = 15,
			Stages = { "Empty", "Ready" },
		},
		WildBerry = {
			ItemId = "WildBerry",
			DisplayName = "Bayas Silvestres",
			YieldAmount = 3,
			ProductionRespawnSeconds = 300,
			PrototypeRespawnSeconds = 15,
			Stages = { "Empty", "Ready" },
		},
		WildHerb = {
			ItemId = "WildHerb",
			DisplayName = "Hierba Silvestre",
			YieldAmount = 1,
			ProductionRespawnSeconds = 240,
			PrototypeRespawnSeconds = 12,
			Stages = { "Empty", "Ready" },
		},
		MagicEssence = {
			ItemId = "MagicEssence",
			DisplayName = "Esencia Mágica",
			YieldAmount = 1,
			ProductionRespawnSeconds = 600,
			PrototypeRespawnSeconds = 20,
			Stages = { "Empty", "Ready" },
		},
	} :: { [string]: ResourceRule },
}

function ResourceConfig.GetRespawnSeconds(ruleKey: string): number
	local rule = ResourceConfig.Rules[ruleKey]
	if not rule then
		return 60
	end
	return if ResourceConfig.UseFastPrototypeTimers
		then rule.PrototypeRespawnSeconds
		else rule.ProductionRespawnSeconds
end

return table.freeze(ResourceConfig)

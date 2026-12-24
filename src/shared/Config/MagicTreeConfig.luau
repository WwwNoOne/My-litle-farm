--!strict
-- Configuración data-driven del Árbol Mágico de Mejoras (BosqueHongos_1 — Bloque G / P1).
-- Todos los costes, niveles máximos y bonificaciones viven aquí (Regla 5).

export type BranchId = "Cultivos" | "Restauracion" | "Animales" | "Exploracion"

export type UpgradeTier = {
	Level: number,
	CostEssence: number,
	CostCoins: number,
	BonusValue: number,
	Summary: string,
}

export type UpgradeNodeDef = {
	Id: string,
	Branch: BranchId,
	DisplayName: string,
	Description: string,
	ModifierKey: string,
	ShortIcon: string,
	RequiresNodeId: string?,
	RequiresLevel: number?,
	Tiers: { UpgradeTier },
}

export type BranchDef = {
	Id: BranchId,
	Label: string,
	ActiveInV1: boolean,
	ComingSoonLabel: string?,
	AccentColor: { number },
	Description: string,
}

local MagicTreeConfig = {
	MaxInteractionDistance = 26,
	ActionCooldownSeconds = 0.2,
	EssenceItemId = "MagicEssence",

	-- Hitos automáticos de esencia durante juego normal (además de recolectar HongoLuminoso_1..8)
	DebrisMilestoneEvery = 10,
	HarvestMilestoneEvery = 12,

	Branches = {
		{
			Id = "Cultivos",
			Label = "Cultivos",
			ActiveInV1 = true,
			ComingSoonLabel = nil,
			AccentColor = { 108, 178, 92 },
			Description = "Acelera tus cosechas, rebrote de frutas y rendimiento del campo.",
		},
		{
			Id = "Restauracion",
			Label = "Restauración",
			ActiveInV1 = true,
			ComingSoonLabel = nil,
			AccentColor = { 216, 154, 72 },
			Description = "Aumenta tu fuerza de limpieza/tala y el rendimiento de materiales.",
		},
		{
			Id = "Animales",
			Label = "Animales",
			ActiveInV1 = false,
			ComingSoonLabel = "Próximamente (V2)",
			AccentColor = { 212, 126, 142 },
			Description = "Bonificaciones de crianza, confianza y productos animales.",
		},
		{
			Id = "Exploracion",
			Label = "Exploración",
			ActiveInV1 = false,
			ComingSoonLabel = "Próximamente (P3)",
			AccentColor = { 96, 168, 206 },
			Description = "Pistas de secretos del valle y mejoras de recolección natural.",
		},
	} :: { BranchDef },

	Nodes = {
		-- === RAMA CULTIVOS (P1 ACTIVA) ===
		{
			Id = "CropGrowthSpeed",
			Branch = "Cultivos",
			DisplayName = "Crecimiento Acelerado",
			Description = "Reduce el tiempo de crecimiento y rebrote de todos tus cultivos.",
			ModifierKey = "CropSpeedBonus",
			ShortIcon = "CR",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 3,
					CostCoins = 50,
					BonusValue = 0.10,
					Summary = "+10% velocidad de cultivo",
				},
				{
					Level = 2,
					CostEssence = 6,
					CostCoins = 120,
					BonusValue = 0.20,
					Summary = "+20% velocidad de cultivo",
				},
				{
					Level = 3,
					CostEssence = 10,
					CostCoins = 250,
					BonusValue = 0.30,
					Summary = "+30% velocidad de cultivo",
				},
			},
		},
		{
			Id = "CropBonusYield",
			Branch = "Cultivos",
			DisplayName = "Cosecha Abundante",
			Description = "Probabilidad de recibir +1 fruto o cosecha adicional al recoger.",
			ModifierKey = "CropExtraYieldChance",
			ShortIcon = "CA",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 4,
					CostCoins = 80,
					BonusValue = 0.15,
					Summary = "15% prob. de +1 cosecha extra",
				},
				{
					Level = 2,
					CostEssence = 8,
					CostCoins = 180,
					BonusValue = 0.30,
					Summary = "30% prob. de +1 cosecha extra",
				},
				{
					Level = 3,
					CostEssence = 12,
					CostCoins = 320,
					BonusValue = 0.50,
					Summary = "50% prob. de +1 cosecha extra",
				},
			},
		},
		{
			Id = "FruitRegrowSpeed",
			Branch = "Cultivos",
			DisplayName = "Frutos Generosos",
			Description = "Acelera la regeneración de manzanos silvestres y arbustos de bayas.",
			ModifierKey = "FruitRegrowBonus",
			ShortIcon = "FG",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 3,
					CostCoins = 60,
					BonusValue = 0.15,
					Summary = "+15% rebrote de frutas/bayas",
				},
				{
					Level = 2,
					CostEssence = 7,
					CostCoins = 150,
					BonusValue = 0.30,
					Summary = "+30% rebrote de frutas/bayas",
				},
				{
					Level = 3,
					CostEssence = 12,
					CostCoins = 280,
					BonusValue = 0.45,
					Summary = "+45% rebrote de frutas/bayas",
				},
			},
		},

		-- === RAMA RESTAURACIÓN (P1 ACTIVA) ===
		{
			Id = "ToolHitPower",
			Branch = "Restauracion",
			DisplayName = "Golpe Vigoroso",
			Description = "Suma potencia extra al talar árboles y romper rocas, troncos y escombros.",
			ModifierKey = "HitPowerBonus",
			ShortIcon = "GV",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 3,
					CostCoins = 60,
					BonusValue = 1,
					Summary = "+1 daño por golpe (tala y limpieza)",
				},
				{
					Level = 2,
					CostEssence = 6,
					CostCoins = 150,
					BonusValue = 2,
					Summary = "+2 daño por golpe (tala y limpieza)",
				},
				{
					Level = 3,
					CostEssence = 10,
					CostCoins = 300,
					BonusValue = 3,
					Summary = "+3 daño por golpe (tala y limpieza)",
				},
			},
		},
		{
			Id = "MaterialBonus",
			Branch = "Restauracion",
			DisplayName = "Aprovechamiento Natural",
			Description = "Obtén madera, piedra o fibra adicional al limpiar escombros y talar.",
			ModifierKey = "MaterialBonus",
			ShortIcon = "AN",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 4,
					CostCoins = 80,
					BonusValue = 1,
					Summary = "+1 material extra al limpiar/talar",
				},
				{
					Level = 2,
					CostEssence = 8,
					CostCoins = 180,
					BonusValue = 2,
					Summary = "+2 materiales extra al limpiar/talar",
				},
				{
					Level = 3,
					CostEssence = 12,
					CostCoins = 320,
					BonusValue = 3,
					Summary = "+3 materiales extra al limpiar/talar",
				},
			},
		},
		{
			Id = "TreeRegrowSpeed",
			Branch = "Restauracion",
			DisplayName = "Bosque Vivo",
			Description = "Acelera la regeneración de árboles talables y hongos luminosos.",
			ModifierKey = "TreeRegrowBonus",
			ShortIcon = "BV",
			RequiresNodeId = nil,
			RequiresLevel = nil,
			Tiers = {
				{
					Level = 1,
					CostEssence = 3,
					CostCoins = 60,
					BonusValue = 0.15,
					Summary = "+15% regeneración del bosque",
				},
				{
					Level = 2,
					CostEssence = 7,
					CostCoins = 140,
					BonusValue = 0.30,
					Summary = "+30% regeneración del bosque",
				},
				{
					Level = 3,
					CostEssence = 11,
					CostCoins = 260,
					BonusValue = 0.45,
					Summary = "+45% regeneración del bosque",
				},
			},
		},
	} :: { UpgradeNodeDef },
}

function MagicTreeConfig.GetBranch(branchId: string): BranchDef?
	for _, b in ipairs(MagicTreeConfig.Branches) do
		if b.Id == branchId then
			return b
		end
	end
	return nil
end

function MagicTreeConfig.GetNode(nodeId: string): UpgradeNodeDef?
	for _, n in ipairs(MagicTreeConfig.Nodes) do
		if n.Id == nodeId then
			return n
		end
	end
	return nil
end

function MagicTreeConfig.GetNodesByBranch(branchId: string): { UpgradeNodeDef }
	local out: { UpgradeNodeDef } = {}
	for _, n in ipairs(MagicTreeConfig.Nodes) do
		if n.Branch == branchId then
			table.insert(out, n)
		end
	end
	return out
end

return table.freeze(MagicTreeConfig)

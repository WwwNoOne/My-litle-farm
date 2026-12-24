--!strict
-- Lógica pura (sin APIs de Roblox, testeable en Lune) del Árbol Mágico de Mejoras.

local MagicTreeMath = {}

export type TierSpec = {
	Level: number,
	CostEssence: number,
	CostCoins: number,
	BonusValue: number,
	Summary: string,
}

export type NodeSpec = {
	Id: string,
	Branch: string,
	ModifierKey: string,
	RequiresNodeId: string?,
	RequiresLevel: number?,
	Tiers: { TierSpec },
}

export type BranchSpec = {
	Id: string,
	ActiveInV1: boolean,
}

export type MagicModifiers = {
	CropSpeedMult: number,
	CropExtraYieldChance: number,
	FruitRegrowSpeedMult: number,
	HitPowerBonus: number,
	MaterialBonus: number,
	TreeRegrowSpeedMult: number,
}

function MagicTreeMath.GetNodeLevel(upgrades: { [string]: number }?, nodeId: string): number
	if typeof(upgrades) ~= "table" then
		return 0
	end
	local raw = upgrades[nodeId]
	if typeof(raw) ~= "number" or raw ~= raw or raw < 0 then
		return 0
	end
	return math.floor(raw)
end

-- Frutos encendidos de una rama: el primero se enciende con la primera mejora.
function MagicTreeMath.CountLitOrbs(progress: number, total: number): number
	return math.clamp(math.ceil(progress * total - 1e-6), 0, total)
end

function MagicTreeMath.GetNextTier(node: NodeSpec, currentLevel: number): TierSpec?
	local nextLv = math.max(0, math.floor(currentLevel)) + 1
	return node.Tiers[nextLv]
end

function MagicTreeMath.GetCurrentBonus(node: NodeSpec, currentLevel: number): number
	local lv = math.floor(currentLevel)
	if lv <= 0 then
		return 0
	end
	local tier = node.Tiers[math.min(lv, #node.Tiers)]
	return if tier then tier.BonusValue else 0
end

function MagicTreeMath.CanPurchaseUpgrade(
	node: NodeSpec,
	branch: BranchSpec?,
	upgrades: { [string]: number }?,
	essence: number,
	coins: number
): (boolean, string?, TierSpec?)
	if not branch or not branch.ActiveInV1 then
		return false, "BranchLocked", nil
	end

	local curLv = MagicTreeMath.GetNodeLevel(upgrades, node.Id)
	local nextTier = MagicTreeMath.GetNextTier(node, curLv)
	if not nextTier then
		return false, "MaxLevel", nil
	end

	if node.RequiresNodeId and node.RequiresLevel then
		local reqLv = MagicTreeMath.GetNodeLevel(upgrades, node.RequiresNodeId)
		if reqLv < node.RequiresLevel then
			return false, "MissingPrerequisite", nextTier
		end
	end

	if essence < nextTier.CostEssence then
		return false, "InsufficientEssence", nextTier
	end
	if coins < nextTier.CostCoins then
		return false, "InsufficientCoins", nextTier
	end

	return true, nil, nextTier
end

function MagicTreeMath.ComputeModifiers(
	upgrades: { [string]: number }?,
	nodes: { NodeSpec }
): MagicModifiers
	local cropSpeedBonus = 0
	local cropYieldChance = 0
	local fruitRegrowBonus = 0
	local hitPowerBonus = 0
	local materialBonus = 0
	local treeRegrowBonus = 0

	for _, node in ipairs(nodes) do
		local lv = MagicTreeMath.GetNodeLevel(upgrades, node.Id)
		if lv > 0 then
			local val = MagicTreeMath.GetCurrentBonus(node, lv)
			if node.ModifierKey == "CropSpeedBonus" then
				cropSpeedBonus += val
			elseif node.ModifierKey == "CropExtraYieldChance" then
				cropYieldChance += val
			elseif node.ModifierKey == "FruitRegrowBonus" then
				fruitRegrowBonus += val
			elseif node.ModifierKey == "HitPowerBonus" then
				hitPowerBonus += val
			elseif node.ModifierKey == "MaterialBonus" then
				materialBonus += val
			elseif node.ModifierKey == "TreeRegrowBonus" then
				treeRegrowBonus += val
			end
		end
	end

	return {
		CropSpeedMult = 1 + math.max(0, cropSpeedBonus),
		CropExtraYieldChance = math.clamp(cropYieldChance, 0, 1),
		FruitRegrowSpeedMult = 1 + math.max(0, fruitRegrowBonus),
		HitPowerBonus = math.max(0, math.floor(hitPowerBonus)),
		MaterialBonus = math.max(0, math.floor(materialBonus)),
		TreeRegrowSpeedMult = 1 + math.max(0, treeRegrowBonus),
	}
end

function MagicTreeMath.GetBranchProgress(
	upgrades: { [string]: number }?,
	branchId: string,
	nodes: { NodeSpec }
): (number, number, number)
	local current = 0
	local maxTotal = 0
	for _, node in ipairs(nodes) do
		if node.Branch == branchId then
			local maxLv = #node.Tiers
			maxTotal += maxLv
			current += math.min(MagicTreeMath.GetNodeLevel(upgrades, node.Id), maxLv)
		end
	end
	local frac = if maxTotal > 0 then current / maxTotal else 0
	return current, maxTotal, frac
end

function MagicTreeMath.SanitizeUpgrades(raw: unknown, nodes: { NodeSpec }): { [string]: number }
	local out: { [string]: number } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	local maxById: { [string]: number } = {}
	for _, node in ipairs(nodes) do
		maxById[node.Id] = #node.Tiers
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if typeof(k) == "string" and typeof(v) == "number" and v == v and v > 0 then
			local cap = maxById[k]
			if cap then
				out[k] = math.clamp(math.floor(v), 1, cap)
			end
		end
	end
	return out
end

return MagicTreeMath

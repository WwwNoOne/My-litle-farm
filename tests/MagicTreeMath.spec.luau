--!strict

local MagicTreeConfig = require("../src/shared/Config/MagicTreeConfig")
local MagicTreeMath = require("../src/shared/Core/MagicTreeMath")

return {
	["CountLitOrbs grows with branch progress"] = function()
		assert(MagicTreeMath.CountLitOrbs(0, 7) == 0)
		assert(MagicTreeMath.CountLitOrbs(0.01, 7) == 1)
		assert(MagicTreeMath.CountLitOrbs(0.5, 7) == 4)
		assert(MagicTreeMath.CountLitOrbs(1, 7) == 7)
		assert(MagicTreeMath.CountLitOrbs(3, 7) == 7)
		assert(MagicTreeMath.CountLitOrbs(-1, 7) == 0)
	end,

	["CanPurchaseUpgrade validates active branch, cost, prerequisite, and max level"] = function()
		local node = MagicTreeConfig.GetNode("CropGrowthSpeed")
		local branch = MagicTreeConfig.GetBranch("Cultivos")
		local lockedBranch = MagicTreeConfig.GetBranch("Animales")
		assert(node and branch and lockedBranch)

		local okLocked, reasonLocked =
			MagicTreeMath.CanPurchaseUpgrade(node, lockedBranch, {}, 99, 999)
		assert(not okLocked and reasonLocked == "BranchLocked")

		local okNoEss, reasonNoEss = MagicTreeMath.CanPurchaseUpgrade(node, branch, {}, 1, 100)
		assert(not okNoEss and reasonNoEss == "InsufficientEssence")

		local okNoCoins, reasonNoCoins = MagicTreeMath.CanPurchaseUpgrade(node, branch, {}, 5, 10)
		assert(not okNoCoins and reasonNoCoins == "InsufficientCoins")

		local okBuy, _, tier = MagicTreeMath.CanPurchaseUpgrade(node, branch, {}, 3, 50)
		assert(okBuy and tier ~= nil and tier.Level == 1)

		local okMax, reasonMax =
			MagicTreeMath.CanPurchaseUpgrade(node, branch, { CropGrowthSpeed = 3 }, 99, 999)
		assert(not okMax and reasonMax == "MaxLevel")
	end,

	["ComputeModifiers aggregates crop speed, yield, hit power and material bonuses"] = function()
		local base = MagicTreeMath.ComputeModifiers({}, MagicTreeConfig.Nodes)
		assert(base.CropSpeedMult == 1)
		assert(base.CropExtraYieldChance == 0)
		assert(base.HitPowerBonus == 0)
		assert(base.MaterialBonus == 0)

		local upgraded = MagicTreeMath.ComputeModifiers({
			CropGrowthSpeed = 2,
			CropBonusYield = 3,
			FruitRegrowSpeed = 1,
			ToolHitPower = 2,
			MaterialBonus = 3,
			TreeRegrowSpeed = 2,
		}, MagicTreeConfig.Nodes)

		assert(math.abs(upgraded.CropSpeedMult - 1.20) < 0.0001)
		assert(math.abs(upgraded.CropExtraYieldChance - 0.50) < 0.0001)
		assert(math.abs(upgraded.FruitRegrowSpeedMult - 1.15) < 0.0001)
		assert(upgraded.HitPowerBonus == 2)
		assert(upgraded.MaterialBonus == 3)
		assert(math.abs(upgraded.TreeRegrowSpeedMult - 1.30) < 0.0001)
	end,

	["GetBranchProgress and SanitizeUpgrades clamp unknown or out-of-range levels"] = function()
		local clean = MagicTreeMath.SanitizeUpgrades({
			CropGrowthSpeed = 99,
			ToolHitPower = 2.9,
			FakeUpgrade = 5,
			MaterialBonus = -3,
		}, MagicTreeConfig.Nodes)
		assert(clean.CropGrowthSpeed == 3)
		assert(clean.ToolHitPower == 2)
		assert(clean.FakeUpgrade == nil)
		assert(clean.MaterialBonus == nil)

		local cur, maxTotal, frac =
			MagicTreeMath.GetBranchProgress(clean, "Cultivos", MagicTreeConfig.Nodes)
		assert(cur == 3 and maxTotal == 9 and math.abs(frac - (3 / 9)) < 0.0001)
	end,
}

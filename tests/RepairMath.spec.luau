--!strict

local RepairMath = require("../src/shared/Core/RepairMath")

return {
	["CanAfford returns true when player meets or exceeds all costs"] = function()
		local ok, missing = RepairMath.CanAfford(10, 5, 30, 8, 4, 25)
		assert(ok == true)
		assert(missing.Wood == 0 and missing.Stone == 0 and missing.Coins == 0)
	end,

	["CanAfford calculates exact missing amounts when short"] = function()
		local ok, missing = RepairMath.CanAfford(3, 0, 10, 8, 4, 15)
		assert(ok == false)
		assert(missing.Wood == 5)
		assert(missing.Stone == 4)
		assert(missing.Coins == 5)
		local text = RepairMath.FormatMissingSummary(missing)
		assert(text == "Madera x5, Piedra x4, 5 monedas", `Unexpected: {text}`)
	end,

	["DeductCost subtracts costs safely without going below zero"] = function()
		local w, s, c = RepairMath.DeductCost(10, 4, 20, 8, 4, 15)
		assert(w == 2 and s == 0 and c == 5)
	end,

	["FormatCostSummary omits zero-cost resources"] = function()
		assert(RepairMath.FormatCostSummary(8, 0, 15) == "Madera x8 · 15 M")
		assert(RepairMath.FormatCostSummary(0, 0, 0) == "Gratis")
	end,

	["ApplyDebrisHit clamps remaining HP and detects completion"] = function()
		local rem1, done1 = RepairMath.ApplyDebrisHit(3, 2)
		assert(rem1 == 1 and done1 == false)
		local rem2, done2 = RepairMath.ApplyDebrisHit(rem1, 2)
		assert(rem2 == 0 and done2 == true)
	end,
}

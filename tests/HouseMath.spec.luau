--!strict

local HouseMath = require("../src/shared/Core/HouseMath")

return {
	["IsRectInsideHouseZone accepts rects strictly inside ZonaCasa_1 and rejects outside"] = function()
		local bounds = { MinX = 92, MaxX = 280, MinZ = 484, MaxZ = 628 }
		assert(HouseMath.IsRectInsideHouseZone(186, 560, 4, 4, bounds) == true)
		assert(HouseMath.IsRectInsideHouseZone(94, 560, 4, 4, bounds) == false)
		assert(HouseMath.IsRectInsideHouseZone(300, 560, 2, 2, bounds) == false)
	end,

	["NormalizeFloorLevel clamps 1..4 and ComputeFloorBaseY stacks floors"] = function()
		assert(HouseMath.NormalizeFloorLevel(nil, 4) == 1)
		assert(HouseMath.NormalizeFloorLevel(0, 4) == 1)
		assert(HouseMath.NormalizeFloorLevel(3, 4) == 3)
		assert(HouseMath.NormalizeFloorLevel(9, 4) == 4)
		assert(HouseMath.ComputeFloorBaseY(22, 1, 12) == 22)
		assert(HouseMath.ComputeFloorBaseY(22, 4, 12) == 58)
	end,

	["IsPointInZone accepts the margin only"] = function()
		local bounds = { MinX = 92, MaxX = 280, MinZ = 484, MaxZ = 628 }
		assert(HouseMath.IsPointInZone(92, 484, bounds, 0))
		assert(not HouseMath.IsPointInZone(90, 500, bounds, 0))
		assert(HouseMath.IsPointInZone(90, 500, bounds, 6))
	end,

	["NextCorner always lands on a different corner"] = function()
		assert(HouseMath.NextCorner(45, 1) == 135 and HouseMath.NextCorner(45, -1) == -45)
		assert(HouseMath.NextCorner(60, 1) == 135 and HouseMath.NextCorner(60, -1) == 45)
		assert(HouseMath.NextCorner(-45, 1) == 45 and HouseMath.NextCorner(315, 1) == 405)
	end,

	["FitDistance grows with the radius, more on narrow screens, within limits"] = function()
		local wide = HouseMath.FitDistance(20, 50, 1.8, 20, 200)
		assert(HouseMath.FitDistance(30, 50, 1.8, 20, 200) > wide)
		assert(HouseMath.FitDistance(20, 50, 0.5, 20, 200) > wide)
		assert(HouseMath.FitDistance(500, 50, 1.8, 20, 200) == 200)
	end,
}

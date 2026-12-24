--!strict

local BuildMath = require("../src/shared/Core/BuildMath")

return {
	["IsRectInsideNoBuild detects overlap with protected zone"] = function()
		local zones = { { MinX = 88, MaxX = 284, MinZ = 478, MaxZ = 634 } }
		assert(BuildMath.IsRectInsideNoBuild(290, 550, 16, 12, zones) == true)
		assert(BuildMath.IsRectInsideNoBuild(350, 550, 16, 12, zones) == false)
	end,

	["ComputePathWalkSpeed adds +15% bonus only while on path"] = function()
		local normal = BuildMath.ComputePathWalkSpeed(16, false, 0.15)
		local boosted = BuildMath.ComputePathWalkSpeed(16, true, 0.15)
		assert(math.abs(normal - 16) < 0.001)
		assert(math.abs(boosted - 18.4) < 0.001)
	end,
}

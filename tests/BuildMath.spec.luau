--!strict

local BuildMath = require("../src/shared/Core/BuildMath")

return {
	["NormalizeRotation snaps and wraps angles to 0/90/180/270"] = function()
		assert(BuildMath.NormalizeRotation(0) == 0)
		assert(BuildMath.NormalizeRotation(90) == 90)
		assert(BuildMath.NormalizeRotation(360) == 0)
		assert(BuildMath.NormalizeRotation(-90) == 270)
		assert(BuildMath.NormalizeRotation(450) == 90)
	end,

	["GetRotatedFootprint swaps X and Z at 90 and 270 degrees"] = function()
		local x0, z0 = BuildMath.GetRotatedFootprint(5, 4, 0)
		assert(x0 == 5 and z0 == 4)
		local x90, z90 = BuildMath.GetRotatedFootprint(5, 4, 90)
		assert(x90 == 4 and z90 == 5)
		local x180, z180 = BuildMath.GetRotatedFootprint(5, 4, 180)
		assert(x180 == 5 and z180 == 4)
		local x270, z270 = BuildMath.GetRotatedFootprint(5, 4, 270)
		assert(x270 == 4 and z270 == 5)
	end,

	["GetRectFootprintCells returns exact cell count for rectangular buildings"] = function()
		local cells = BuildMath.GetRectFootprintCells(10, 20, 5, 4)
		assert(#cells == 20, `Expected 20 cells, got {#cells}`)
	end,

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

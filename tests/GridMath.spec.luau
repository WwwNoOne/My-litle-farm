--!strict

local GridMath = require("../src/shared/Core/GridMath")

return {
	["WorldToCell and CellToWorldCenter round-trip cleanly on 8x8 grid"] = function()
		local gx, gz = GridMath.WorldToCell(250, 385, 8, 0, 0)
		assert(gx == 31 and gz == 48, "expected cell (31, 48)")
		local cx, cz = GridMath.CellToWorldCenter(gx, gz, 8, 1, 0, 0)
		assert(cx == 252 and cz == 388, "1x1 center should be (252, 388)")
		local cx2, cz2 = GridMath.CellToWorldCenter(gx, gz, 8, 2, 0, 0)
		assert(cx2 == 256 and cz2 == 392, "2x2 center should be (256, 392)")
	end,

	["GetFootprintCells returns exact cell count for 1x1 and 2x2"] = function()
		assert(#GridMath.GetFootprintCells(5, 5, 1) == 1)
		assert(#GridMath.GetFootprintCells(5, 5, 2) == 4)
	end,

	["NoBuild zone overlap check protects house and bridges"] = function()
		local zones = { { MinX = 88, MaxX = 284, MinZ = 478, MaxZ = 634 } }
		assert(
			GridMath.IsInsideNoBuild(180, 550, 4, zones),
			"center inside ZonaCasa must be blocked"
		)
		assert(not GridMath.IsInsideNoBuild(350, 550, 4, zones), "outside ZonaCasa must be allowed")
	end,

	["IsSurfaceFlat rejects sloped cliffs and accepts flat terraces"] = function()
		assert(GridMath.IsSurfaceFlat({ 22.0, 22.0, 22.1, 21.9 }, 0.75))
		assert(not GridMath.IsSurfaceFlat({ 22.0, 22.0, 24.5, 22.0 }, 0.75))
	end,
}

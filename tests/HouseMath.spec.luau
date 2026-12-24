--!strict

local HouseMath = require("../src/shared/Core/HouseMath")

return {
	["IsRectInsideHouseZone accepts rects strictly inside ZonaCasa_1 and rejects outside"] = function()
		local bounds = { MinX = 92, MaxX = 280, MinZ = 484, MaxZ = 628 }
		assert(HouseMath.IsRectInsideHouseZone(186, 560, 4, 4, bounds) == true)
		assert(HouseMath.IsRectInsideHouseZone(94, 560, 4, 4, bounds) == false)
		assert(HouseMath.IsRectInsideHouseZone(300, 560, 2, 2, bounds) == false)
	end,

	["LayersConflict allows furniture on floors and rugs, blocks same-layer and wall-object overlap"] = function()
		assert(HouseMath.LayersConflict("Floor", "Object") == false)
		assert(HouseMath.LayersConflict("Rug", "Object") == false)
		assert(HouseMath.LayersConflict("Floor", "Rug") == false)
		assert(HouseMath.LayersConflict("Floor", "Wall") == false)
		assert(HouseMath.LayersConflict("Roof", "Object") == false)
		assert(HouseMath.LayersConflict("Roof", "Wall") == false)
		assert(HouseMath.LayersConflict("Roof", "Roof") == true)
		assert(HouseMath.LayersConflict("Object", "Object") == true)
		assert(HouseMath.LayersConflict("Wall", "Object") == true)
		assert(HouseMath.LayersConflict("Floor", "Floor") == true)
	end,

	["GetRotatedFootprint and CellToWorldCenter round-trip on 4-stud house grid"] = function()
		local fx, fz = HouseMath.GetRotatedFootprint(2, 1, 90)
		assert(fx == 1 and fz == 2)
		local cx, cz = HouseMath.CellToWorldCenter(10, 20, fx, fz, 4, 92, 484)
		assert(cx == 92 + 10.5 * 4 and cz == 484 + 21 * 4)
	end,

	["NormalizeFloorLevel clamps 1..4 and FloorLayerCellKey separates floors"] = function()
		assert(HouseMath.NormalizeFloorLevel(nil, 4) == 1)
		assert(HouseMath.NormalizeFloorLevel(0, 4) == 1)
		assert(HouseMath.NormalizeFloorLevel(3, 4) == 3)
		assert(HouseMath.NormalizeFloorLevel(9, 4) == 4)
		assert(HouseMath.ComputeFloorBaseY(22, 1, 12) == 22)
		assert(HouseMath.ComputeFloorBaseY(22, 4, 12) == 58)
		assert(
			HouseMath.FloorLayerCellKey(1, "Floor", 10, 10)
				~= HouseMath.FloorLayerCellKey(2, "Floor", 10, 10)
		)
	end,
}

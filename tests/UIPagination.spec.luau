--!strict

local UIPagination = require("../src/shared/Core/UIPagination")

return {
	["empty list always has 1 page and empty slice"] = function()
		assert(UIPagination.GetPageCount(0, 5) == 1)
		assert(UIPagination.ClampPage(3, 0, 5) == 1)
		assert(#UIPagination.GetPageSlice({}, 1, 5) == 0)
	end,

	["carousel splits 7 seeds across 2 pages of 5 fixed slots"] = function()
		local seeds =
			{ "Turnip", "Carrot", "Strawberry", "Tomato", "Pumpkin", "Blueberry", "Apple" }
		assert(UIPagination.GetPageCount(#seeds, 5) == 2)
		local p1 = UIPagination.GetPageSlice(seeds, 1, 5)
		local p2 = UIPagination.GetPageSlice(seeds, 2, 5)
		assert(#p1 == 5 and p1[1] == "Turnip" and p1[5] == "Pumpkin")
		assert(#p2 == 2 and p2[1] == "Blueberry" and p2[2] == "Apple")
	end,

	["page clamps out-of-range indices safely"] = function()
		local items = { 1, 2, 3, 4, 5, 6 }
		assert(UIPagination.ClampPage(0, #items, 4) == 1)
		assert(UIPagination.ClampPage(99, #items, 4) == 2)
		local last = UIPagination.GetPageSlice(items, 99, 4)
		assert(#last == 2 and last[1] == 5 and last[2] == 6)
	end,
}

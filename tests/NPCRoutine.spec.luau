--!strict

local NPCRoutine = require("../src/shared/Core/NPCRoutine")

local BLOCKS = {
	{ From = 8, Places = { "A", "B" } },
	{ From = 20, Places = { "C" }, Stay = { 10, 20 } },
}

return {
	["BlockAt changes by hour and keeps last night's block before dawn"] = function()
		assert(NPCRoutine.BlockAt(BLOCKS, 8) == BLOCKS[1])
		assert(NPCRoutine.BlockAt(BLOCKS, 19.9) == BLOCKS[1])
		assert(NPCRoutine.BlockAt(BLOCKS, 23) == BLOCKS[2])
		assert(NPCRoutine.BlockAt(BLOCKS, 3) == BLOCKS[2])
		assert(NPCRoutine.BlockAt({}, 3) == nil)
	end,

	["PickPlace avoids the current place when there is another"] = function()
		for roll = 0, 1, 0.1 do
			assert(NPCRoutine.PickPlace({ "A", "B" }, "A", roll) == "B")
			assert(NPCRoutine.PickPlace({ "C" }, "C", roll) == "C")
		end
	end,

	["StaySeconds respects its range"] = function()
		assert(NPCRoutine.StaySeconds(BLOCKS[2], 0) == 10)
		assert(NPCRoutine.StaySeconds(BLOCKS[2], 1) == 20)
	end,
}

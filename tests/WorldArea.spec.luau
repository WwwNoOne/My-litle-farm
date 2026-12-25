--!strict

local WorldArea = require("../src/shared/Core/WorldArea")

local ROAD = {
	{ Id = "Granja", X = 60 },
	{ Id = "Medio", X = -300 },
	{ Id = "Pueblo", X = -600 },
}

return {
	["AreaAt splits the world at the town edge"] = function()
		assert(WorldArea.AreaAt(40, -486) == "Farm")
		assert(WorldArea.AreaAt(-300, -486) == "Farm")
		assert(WorldArea.AreaAt(-800, -486) == "Town")
	end,

	["AreaAt does not flicker while standing on the edge"] = function()
		assert(WorldArea.AreaAt(-490, -486, "Farm", 8) == "Farm")
		assert(WorldArea.AreaAt(-495, -486, "Farm", 8) == "Town")
		assert(WorldArea.AreaAt(-482, -486, "Town", 8) == "Town")
		assert(WorldArea.AreaAt(-477, -486, "Town", 8) == "Farm")
	end,

	["RoadBetween follows the travel direction and skips points already passed"] = function()
		assert(table.concat(WorldArea.RoadBetween(ROAD, 200, -800), ",") == "Granja,Medio,Pueblo")
		assert(table.concat(WorldArea.RoadBetween(ROAD, -800, 200), ",") == "Pueblo,Medio,Granja")
		assert(table.concat(WorldArea.RoadBetween(ROAD, -350, -800), ",") == "Pueblo")
		assert(#WorldArea.RoadBetween(ROAD, -700, -800) == 0)
	end,
}

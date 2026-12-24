--!strict

local WorldClock = require("../src/shared/Core/WorldClock")

return {
	["HourAt covers the whole day and wraps"] = function()
		assert(WorldClock.HourAt(0, 24) == 0)
		assert(WorldClock.HourAt(720, 24) == 12)
		assert(WorldClock.HourAt(1440, 24) == 0)
		assert(math.abs(WorldClock.HourAt(1439, 24) - 23.983) < 0.01)
	end,

	["PeriodAt splits morning, afternoon and night"] = function()
		assert(WorldClock.PeriodAt(5.9) == "Night")
		assert(WorldClock.PeriodAt(6) == "Morning")
		assert(WorldClock.PeriodAt(12) == "Afternoon")
		assert(WorldClock.PeriodAt(19) == "Night")
	end,
}

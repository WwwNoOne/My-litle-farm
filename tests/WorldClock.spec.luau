--!strict

local WorldClock = require("../src/shared/Core/WorldClock")

return {
	["HourAt covers the whole day and wraps"] = function()
		assert(WorldClock.HourAt(0, 24) == 0)
		assert(WorldClock.HourAt(720, 24) == 12)
		assert(WorldClock.HourAt(1440, 24) == 0)
		assert(math.abs(WorldClock.HourAt(1439, 24) - 23.983) < 0.01)
	end,

	["DayIndexAt changes at dawn and IsWithin crosses midnight"] = function()
		local dawn = 1440 * 10 + 360
		assert(WorldClock.DayIndexAt(dawn - 1, 24, 6) == 9)
		assert(WorldClock.DayIndexAt(dawn, 24, 6) == 10)
		assert(WorldClock.DayIndexAt(dawn + 1439, 24, 6) == 10)
		assert(WorldClock.IsWithin(23, 20, 5) and WorldClock.IsWithin(4.9, 20, 5))
		assert(not WorldClock.IsWithin(5, 20, 5) and not WorldClock.IsWithin(19.9, 20, 5))
		assert(WorldClock.IsWithin(11, 11, 18) and not WorldClock.IsWithin(18, 11, 18))
	end,

	["PeriodAt splits morning, afternoon and night"] = function()
		assert(WorldClock.PeriodAt(5.9) == "Night")
		assert(WorldClock.PeriodAt(6) == "Morning")
		assert(WorldClock.PeriodAt(12) == "Afternoon")
		assert(WorldClock.PeriodAt(19) == "Night")
	end,
}

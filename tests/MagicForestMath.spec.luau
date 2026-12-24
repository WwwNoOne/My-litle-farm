--!strict

local MagicForestMath = require("../src/shared/Core/MagicForestMath")

return {
	["Weight is full inside, zero outside and monotonic between"] = function()
		assert(MagicForestMath.Weight(0, 60, 120) == 1)
		assert(MagicForestMath.Weight(60, 60, 120) == 1)
		assert(MagicForestMath.Weight(120, 60, 120) == 0)
		assert(MagicForestMath.Weight(500, 60, 120) == 0)
		local last = 1
		for d = 60, 120, 5 do
			local w = MagicForestMath.Weight(d, 60, 120)
			assert(w <= last)
			last = w
		end
		assert(math.abs(MagicForestMath.Weight(90, 60, 120) - 0.5) < 1e-6)
	end,

	["Weight handles equal radii without dividing by zero"] = function()
		assert(MagicForestMath.Weight(9, 10, 10) == 1)
		assert(MagicForestMath.Weight(11, 10, 10) == 0)
	end,

	["Approach never overshoots"] = function()
		assert(MagicForestMath.Approach(0, 1, 0.4) == 0.4)
		assert(MagicForestMath.Approach(0.9, 1, 0.4) == 1)
		assert(MagicForestMath.Approach(1, 0, 0.25) == 0.75)
		assert(MagicForestMath.Approach(0.1, 0, 0.25) == 0)
	end,
}

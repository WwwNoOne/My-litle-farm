--!strict

local DayLight = require("../src/shared/Core/DayLight")

local function look(v: number): DayLight.Look
	local c = { v, v, v }
	return {
		Ambient = c,
		OutdoorAmbient = c,
		Brightness = v,
		AtmosphereColor = c,
		AtmosphereDecay = c,
	}
end

local KEYS = {
	{ Hour = 5, Look = look(0) },
	{ Hour = 9, Look = look(100) },
	{ Hour = 17, Look = look(100) },
	{ Hour = 20, Look = look(0) },
}

return {
	["At blends between keys and holds day and night"] = function()
		assert(DayLight.At(KEYS, 5).Brightness == 0)
		assert(DayLight.At(KEYS, 7).Brightness == 50)
		assert(DayLight.At(KEYS, 12).Ambient[2] == 100)
		assert(DayLight.At(KEYS, 23).Brightness == 0)
		assert(DayLight.At(KEYS, 0).Brightness == 0)
	end,

	["At crosses midnight without a jump"] = function()
		local keys = { { Hour = 2, Look = look(0) }, { Hour = 22, Look = look(40) } }
		assert(math.abs(DayLight.At(keys, 23.999).Brightness - 20) < 0.1)
		assert(math.abs(DayLight.At(keys, 0).Brightness - 20) < 0.1)
	end,

	["LampsOn covers the night"] = function()
		assert(DayLight.LampsOn(19, 18.5, 6.3) and DayLight.LampsOn(2, 18.5, 6.3))
		assert(not DayLight.LampsOn(12, 18.5, 6.3))
	end,
}

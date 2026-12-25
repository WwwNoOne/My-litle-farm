--!strict
-- Color de la luz del valle según la hora (lógica pura, testeable en Lune).

export type Look = {
	Ambient: { number },
	OutdoorAmbient: { number },
	Brightness: number,
	AtmosphereColor: { number },
	AtmosphereDecay: { number },
}

export type Key = { Hour: number, Look: Look }

local DayLight = {}

local function mix(a: { number }, b: { number }, t: number): { number }
	return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

function DayLight.Lerp(a: Look, b: Look, t: number): Look
	return {
		Ambient = mix(a.Ambient, b.Ambient, t),
		OutdoorAmbient = mix(a.OutdoorAmbient, b.OutdoorAmbient, t),
		Brightness = a.Brightness + (b.Brightness - a.Brightness) * t,
		AtmosphereColor = mix(a.AtmosphereColor, b.AtmosphereColor, t),
		AtmosphereDecay = mix(a.AtmosphereDecay, b.AtmosphereDecay, t),
	}
end

-- keys va ordenado por hora; entre el último y el primero se cruza la medianoche.
function DayLight.At(keys: { Key }, hour: number): Look
	local previous = keys[#keys]
	local start = previous.Hour - 24
	for _, key in ipairs(keys) do
		if hour < key.Hour then
			return DayLight.Lerp(previous.Look, key.Look, (hour - start) / (key.Hour - start))
		end
		previous = key
		start = key.Hour
	end
	local first = keys[1]
	return DayLight.Lerp(previous.Look, first.Look, (hour - start) / (first.Hour + 24 - start))
end

-- Faroles encendidos, con el anochecer y el amanecer incluidos.
function DayLight.LampsOn(hour: number, onHour: number, offHour: number): boolean
	return hour >= onHour or hour < offHour
end

return DayLight

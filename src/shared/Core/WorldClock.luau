--!strict
-- Hora del valle (lógica pura, testeable en Lune). Sale del reloj UTC, así que es la misma
-- en todos los servidores personales y sigue avanzando sin el jugador.

export type Period = "Morning" | "Afternoon" | "Night"

local WorldClock = {}

-- Hora decimal de 0 a 24.
function WorldClock.HourAt(unixSeconds: number, dayMinutes: number): number
	local daySeconds = math.max(60, dayMinutes * 60)
	return (unixSeconds % daySeconds) / daySeconds * 24
end

function WorldClock.PeriodAt(hour: number): Period
	if hour >= 6 and hour < 12 then
		return "Morning"
	elseif hour >= 12 and hour < 19 then
		return "Afternoon"
	end
	return "Night"
end

return WorldClock

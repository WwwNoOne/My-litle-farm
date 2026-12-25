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

-- Número de día del valle. Cambia a dayStartHour, así la madrugada pertenece a la noche anterior.
function WorldClock.DayIndexAt(
	unixSeconds: number,
	dayMinutes: number,
	dayStartHour: number
): number
	local daySeconds = math.max(60, dayMinutes * 60)
	return math.floor((unixSeconds - dayStartHour / 24 * daySeconds) / daySeconds)
end

-- Si la hora cae entre from y to; el tramo puede cruzar la medianoche.
function WorldClock.IsWithin(hour: number, from: number, to: number): boolean
	if from <= to then
		return hour >= from and hour < to
	end
	return hour >= from or hour < to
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

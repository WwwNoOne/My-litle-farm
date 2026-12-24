--!strict
-- Selección de diálogos fijos (lógica pura, testeable en Lune).
-- Recorre todo el repertorio disponible antes de repetir una frase.

export type Line = {
	Pages: { string },
	Period: string?, -- "Morning" | "Afternoon" | "Night"
	MinTalks: number?, -- conversaciones previas necesarias
	Flag: string?, -- estado del juego necesario (ver NPCService.buildContext)
	Once: string?, -- identificador guardado: se cuenta una sola vez en la partida
}

export type Context = {
	Period: string,
	Talks: number,
	Flags: { [string]: boolean },
	Seen: { [string]: boolean },
}

local DialogueMath = {}

function DialogueMath.IsEligible(line: Line, ctx: Context): boolean
	if line.Period and line.Period ~= ctx.Period then
		return false
	end
	if line.MinTalks and ctx.Talks < line.MinTalks then
		return false
	end
	if line.Flag and not ctx.Flags[line.Flag] then
		return false
	end
	if line.Once and ctx.Seen[line.Once] then
		return false
	end
	return true
end

-- used guarda los índices ya contados y se vacía al completar la vuelta.
-- Las anécdotas (Once) tienen prioridad. roll va de 0 a 1.
function DialogueMath.Pick(
	lines: { Line },
	ctx: Context,
	used: { [number]: boolean },
	last: number?,
	roll: number
): number?
	local eligible: { number } = {}
	local stories: { number } = {}
	local fresh: { number } = {}
	for i, line in ipairs(lines) do
		if DialogueMath.IsEligible(line, ctx) then
			table.insert(eligible, i)
			if line.Once then
				table.insert(stories, i)
			elseif not used[i] then
				table.insert(fresh, i)
			end
		end
	end
	if #eligible == 0 then
		return nil
	end

	local pool = if #stories > 0 then stories else fresh
	if #pool == 0 then
		table.clear(used)
		for _, i in ipairs(eligible) do
			if i ~= last or #eligible == 1 then
				table.insert(pool, i)
			end
		end
	end
	local index = pool[math.clamp(math.floor(roll * #pool) + 1, 1, #pool)]
	used[index] = true
	return index
end

return DialogueMath

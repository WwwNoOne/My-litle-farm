--!strict
-- Rutinas diarias de los NPC (lógica pura, testeable en Lune).

export type Block = {
	From: number, -- hora de inicio; el bloque dura hasta el inicio del siguiente
	Places: { string },
	Stay: { number }?, -- segundos mínimos y máximos en cada lugar
	Activity: string?, -- animación al llegar
}

local NPCRoutine = {}

-- Bloque vigente. Antes del primero del día sigue activo el último de la víspera.
function NPCRoutine.BlockAt(blocks: { Block }, hour: number): Block?
	local current: Block? = nil
	local latest: Block? = nil
	for _, block in ipairs(blocks) do
		if block.From <= hour and (not current or block.From > current.From) then
			current = block
		end
		if not latest or block.From > latest.From then
			latest = block
		end
	end
	return current or latest
end

-- Elige un lugar distinto del actual siempre que haya otro. roll va de 0 a 1.
function NPCRoutine.PickPlace(places: { string }, current: string?, roll: number): string?
	local options: { string } = {}
	for _, id in ipairs(places) do
		if id ~= current then
			table.insert(options, id)
		end
	end
	if #options == 0 then
		return places[1]
	end
	return options[math.clamp(math.floor(roll * #options) + 1, 1, #options)]
end

function NPCRoutine.StaySeconds(block: Block, roll: number): number
	local stay = block.Stay or { 12, 28 }
	return stay[1] + (stay[2] - stay[1]) * math.clamp(roll, 0, 1)
end

return NPCRoutine

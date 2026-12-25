--!strict
-- Recuerdos de misiones (lógica pura): piezas del catálogo que no se compran.
-- Cada una se puede colocar tantas veces como se haya ganado.

local Keepsakes = {}

-- placed es HouseItems (ItemId) o PlacedStructures (BuildId) del perfil.
function Keepsakes.CountPlaced(placed: { [string]: any }?, itemId: string): number
	local total = 0
	for _, piece in pairs(placed or {}) do
		if piece.ItemId == itemId or piece.BuildId == itemId then
			total += 1
		end
	end
	return total
end

function Keepsakes.FindProblem(owned: number?, placedCount: number): string?
	if (owned or 0) <= 0 then
		return "Es un recuerdo de una misión"
	elseif placedCount >= (owned :: number) then
		return "Ya lo tienes colocado"
	end
	return nil
end

return Keepsakes

--!strict
-- Zona del mundo según la posición (lógica pura, testeable en Lune).

export type Area = "Farm" | "Town"
export type RoadPoint = { Id: string, X: number }

local WorldArea = {}

-- Con la zona actual, exige pasar el borde por margin antes de cambiar.
function WorldArea.AreaAt(x: number, edgeX: number, current: string?, margin: number?): Area
	local gap = margin or 0
	if current == "Town" then
		return if x > edgeX + gap then "Farm" else "Town"
	elseif current == "Farm" then
		return if x < edgeX - gap then "Town" else "Farm"
	end
	return if x < edgeX then "Town" else "Farm"
end

-- Puntos del camino que quedan entre dos posiciones, en el orden en que se recorren.
-- road va de este (granja) a oeste (pueblo).
function WorldArea.RoadBetween(road: { RoadPoint }, fromX: number, toX: number): { string }
	local ids: { string } = {}
	local low, high = math.min(fromX, toX), math.max(fromX, toX)
	for _, point in ipairs(road) do
		if point.X > low and point.X < high then
			if toX < fromX then
				table.insert(ids, point.Id)
			else
				table.insert(ids, 1, point.Id)
			end
		end
	end
	return ids
end

return WorldArea

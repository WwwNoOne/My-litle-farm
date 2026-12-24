--!strict
-- Lógica pura de grilla 8x8 studs (sin Instances ni Vector3, testeable en Lune).

local GridMath = {}

export type NoBuildRect = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

function GridMath.WorldToCell(
	x: number,
	z: number,
	cellSize: number,
	originX: number?,
	originZ: number?
): (number, number)
	local ox = originX or 0
	local oz = originZ or 0
	return math.floor((x - ox) / cellSize), math.floor((z - oz) / cellSize)
end

function GridMath.CellToWorldCenter(
	gx: number,
	gz: number,
	cellSize: number,
	footprint: number?,
	originX: number?,
	originZ: number?
): (number, number)
	local fp = math.max(1, math.floor(footprint or 1))
	local ox = originX or 0
	local oz = originZ or 0
	local cx = ox + (gx + fp * 0.5) * cellSize
	local cz = oz + (gz + fp * 0.5) * cellSize
	return cx, cz
end

function GridMath.CellKey(gx: number, gz: number): string
	return `{gx},{gz}`
end

function GridMath.GetFootprintCells(gx: number, gz: number, footprint: number): { { number } }
	local fp = math.max(1, math.floor(footprint))
	local cells: { { number } } = {}
	for dx = 0, fp - 1 do
		for dz = 0, fp - 1 do
			table.insert(cells, { gx + dx, gz + dz })
		end
	end
	return cells
end

function GridMath.IsInsideNoBuild(
	worldX: number,
	worldZ: number,
	halfSpan: number,
	zones: { NoBuildRect }
): boolean
	local minX = worldX - halfSpan
	local maxX = worldX + halfSpan
	local minZ = worldZ - halfSpan
	local maxZ = worldZ + halfSpan

	for _, z in ipairs(zones) do
		if maxX > z.MinX and minX < z.MaxX and maxZ > z.MinZ and minZ < z.MaxZ then
			return true
		end
	end
	return false
end

function GridMath.IsSurfaceFlat(cornerHeights: { number }, maxDelta: number): boolean
	if #cornerHeights == 0 then
		return false
	end
	local lo = cornerHeights[1]
	local hi = cornerHeights[1]
	for i = 2, #cornerHeights do
		local y = cornerHeights[i]
		if y < lo then
			lo = y
		end
		if y > hi then
			hi = y
		end
	end
	return (hi - lo) <= maxDelta
end

return GridMath

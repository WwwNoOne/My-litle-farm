--!strict
-- Lógica pura (sin APIs de Roblox) para el Modo Construcción en grilla 8x8, rotación 90° y caminos.

local BuildMath = {}

export type NoBuildRect = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

function BuildMath.NormalizeRotation(rotDeg: number): number
	local snapped = math.floor((rotDeg / 90) + 0.5) * 90
	local mod = snapped % 360
	if mod < 0 then
		mod += 360
	end
	return mod
end

function BuildMath.GetRotatedFootprint(fpX: number, fpZ: number, rotDeg: number): (number, number)
	local norm = BuildMath.NormalizeRotation(rotDeg)
	local sx = math.max(1, math.floor(fpX))
	local sz = math.max(1, math.floor(fpZ))
	if norm == 90 or norm == 270 then
		return sz, sx
	end
	return sx, sz
end

function BuildMath.RectCellToWorldCenter(
	gx: number,
	gz: number,
	fpX: number,
	fpZ: number,
	cellSize: number,
	originX: number?,
	originZ: number?
): (number, number)
	local ox = originX or 0
	local oz = originZ or 0
	local cx = ox + (gx + fpX * 0.5) * cellSize
	local cz = oz + (gz + fpZ * 0.5) * cellSize
	return cx, cz
end

function BuildMath.GetRectFootprintCells(
	gx: number,
	gz: number,
	fpX: number,
	fpZ: number
): { { number } }
	local cells: { { number } } = {}
	for dx = 0, fpX - 1 do
		for dz = 0, fpZ - 1 do
			table.insert(cells, { gx + dx, gz + dz })
		end
	end
	return cells
end

function BuildMath.IsRectInsideNoBuild(
	cx: number,
	cz: number,
	halfX: number,
	halfZ: number,
	zones: { NoBuildRect }
): boolean
	local minX = cx - halfX
	local maxX = cx + halfX
	local minZ = cz - halfZ
	local maxZ = cz + halfZ
	for _, z in ipairs(zones) do
		if maxX > z.MinX and minX < z.MaxX and maxZ > z.MinZ and minZ < z.MaxZ then
			return true
		end
	end
	return false
end

function BuildMath.ComputePathWalkSpeed(
	baseSpeed: number,
	onPath: boolean,
	bonusRatio: number
): number
	if not onPath then
		return baseSpeed
	end
	return baseSpeed * (1 + math.max(0, bonusRatio))
end

return BuildMath

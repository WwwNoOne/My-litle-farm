--!strict
-- Lógica pura (sin APIs de Roblox) para la grilla fina 4x4 del Editor de Casa dentro de ZonaCasa_1.

export type HouseZoneBounds = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

export type HouseLayer = "Floor" | "Rug" | "Wall" | "Object" | "Roof"

local HouseMath = {}

function HouseMath.NormalizeFloorLevel(level: unknown, maxLevel: number): number
	local cap = math.max(1, math.floor(maxLevel))
	if typeof(level) ~= "number" or level ~= level then
		return 1
	end
	local floored = math.floor(level)
	if floored < 1 then
		return 1
	end
	if floored > cap then
		return cap
	end
	return floored
end

function HouseMath.ComputeFloorBaseY(groundY: number, level: number, floorHeight: number): number
	local lv = math.max(1, math.floor(level))
	return groundY + (lv - 1) * floorHeight
end

function HouseMath.NormalizeRotation(rotDeg: number): number
	local snapped = math.floor((rotDeg / 90) + 0.5) * 90
	local mod = snapped % 360
	if mod < 0 then
		mod += 360
	end
	return mod
end

function HouseMath.GetRotatedFootprint(fpX: number, fpZ: number, rotDeg: number): (number, number)
	local norm = HouseMath.NormalizeRotation(rotDeg)
	local sx = math.max(1, math.floor(fpX))
	local sz = math.max(1, math.floor(fpZ))
	if norm == 90 or norm == 270 then
		return sz, sx
	end
	return sx, sz
end

function HouseMath.WorldToCell(
	x: number,
	z: number,
	cellSize: number,
	originX: number,
	originZ: number
): (number, number)
	return math.floor((x - originX) / cellSize), math.floor((z - originZ) / cellSize)
end

function HouseMath.CellToWorldCenter(
	gx: number,
	gz: number,
	fpX: number,
	fpZ: number,
	cellSize: number,
	originX: number,
	originZ: number
): (number, number)
	local cx = originX + (gx + fpX * 0.5) * cellSize
	local cz = originZ + (gz + fpZ * 0.5) * cellSize
	return cx, cz
end

function HouseMath.GetFootprintCells(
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

function HouseMath.LayerCellKey(layer: string, gx: number, gz: number): string
	return `{layer}:{gx},{gz}`
end

function HouseMath.FloorLayerCellKey(level: number, layer: string, gx: number, gz: number): string
	return `L{math.max(1, math.floor(level))}:{layer}:{gx},{gz}`
end

-- Garantiza que toda la huella del mueble/pared/piso quede estrictamente dentro de ZonaCasa_1.
function HouseMath.IsRectInsideHouseZone(
	cx: number,
	cz: number,
	halfX: number,
	halfZ: number,
	bounds: HouseZoneBounds
): boolean
	return (cx - halfX) >= bounds.MinX
		and (cx + halfX) <= bounds.MaxX
		and (cz - halfZ) >= bounds.MinZ
		and (cz + halfZ) <= bounds.MaxZ
end

-- Regla de capas compatibles:
-- Floor, Rug y Roof nunca chocan con Wall ni Object (puedes poner muebles encima de pisos/alfombras y techos arriba).
-- Dos objetos en la misma capa NO pueden solaparse.
function HouseMath.LayersConflict(layerA: string, layerB: string): boolean
	if layerA == layerB then
		return true
	end
	if (layerA == "Wall" and layerB == "Object") or (layerA == "Object" and layerB == "Wall") then
		return true
	end
	return false
end

return HouseMath

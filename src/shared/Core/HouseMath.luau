--!strict
-- Lógica pura (sin APIs de Roblox) de plantas y límites de ZonaCasa_1.

export type HouseZoneBounds = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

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

-- ¿Está el personaje en la zona de la casa? Fuera de ella no se puede editar.
function HouseMath.IsPointInZone(
	x: number,
	z: number,
	bounds: HouseZoneBounds,
	margin: number
): boolean
	return x >= bounds.MinX - margin
		and x <= bounds.MaxX + margin
		and z >= bounds.MinZ - margin
		and z <= bounds.MaxZ + margin
end

-- Siguiente esquina de la cámara (45°, 135°, 225°, 315°) girando en la dirección dada.
function HouseMath.NextCorner(yawDeg: number, direction: number): number
	local turn = (yawDeg - 45) / 90
	-- El pequeño margen evita quedarse en la misma esquina por redondeo
	local step = if direction > 0 then math.floor(turn + 0.01) + 1 else math.ceil(turn - 0.01) - 1
	return step * 90 + 45
end

-- Distancia de cámara para encuadrar un radio con el ángulo de visión menor de la pantalla.
function HouseMath.FitDistance(
	radius: number,
	fovDeg: number,
	aspect: number,
	minDistance: number,
	maxDistance: number
): number
	local half = math.rad(fovDeg) / 2
	if aspect < 1 then
		half = math.atan(math.tan(half) * aspect)
	end
	return math.clamp(radius / math.sin(half), minDistance, maxDistance)
end

return HouseMath

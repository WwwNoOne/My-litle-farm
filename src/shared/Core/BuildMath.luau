--!strict
-- Lógica pura (sin APIs de Roblox) del Modo Construcción: zonas protegidas y velocidad en caminos.
-- El encaje y la ocupación viven en PlacementGrid.

local BuildMath = {}

export type NoBuildRect = {
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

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

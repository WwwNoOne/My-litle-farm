--!strict
-- Utilidad reutilizable con conteo de referencias por voxel para quitar césped 3D (Grass -> LeafyGrass)
-- debajo de tierra labrada y futuras construcciones, y restaurarlo con precisión al retirar.
-- Garantías:
--   1. Al quitar una casilla labrada, también se limpia el anillo exterior de 1 voxel si ningún otro vecino lo usa.
--   2. Jamás modifica ni invade zonas protegidas (ZonaCasa_1, estructuras fijas) ni voxeles que ya eran LeafyGrass.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))

export type VoxelCoord = { number } -- { vx, vy, vz } en coordenadas de mundo alineadas a 4 studs
export type PaintHandle = {
	MinX: number,
	MaxX: number,
	MinY: number,
	MaxY: number,
	MinZ: number,
	MaxZ: number,
	Claimed: { VoxelCoord },
}

local TerrainPaint = {}

local VOXEL = 4

-- Conteo de referencias por voxel: solo restauramos a Grass cuando el conteo vuelve a 0.
local refCountByKey: { [string]: number } = {}

local function alignFloor(v: number): number
	return math.floor(v / VOXEL) * VOXEL
end

local function alignCeil(v: number): number
	return math.ceil(v / VOXEL) * VOXEL
end

local function voxelKey(vx: number, vy: number, vz: number): string
	return `{vx},{vy},{vz}`
end

-- Evita tocar voxeles dentro de NoBuildZones (incluye el jardín LeafyGrass de ZonaCasa_1)
-- o directamente debajo de estructuras fijas colisionables en Capa 2.
local function isProtectedVoxel(wx: number, wy: number, wz: number): boolean
	if GridMath.IsInsideNoBuild(wx, wz, VOXEL * 0.5, GridConfig.NoBuildZones) then
		return true
	end
	local capa2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	if capa2 then
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { capa2 }
		local hits = Workspace:GetPartBoundsInBox(
			CFrame.new(wx, wy + 5, wz),
			Vector3.new(VOXEL, 12, VOXEL),
			params
		)
		if #hits > 0 then
			return true
		end
	end
	return false
end

local function claimGrassInBox(
	cx: number,
	cy: number,
	cz: number,
	sizeX: number,
	sizeZ: number,
	targetMaterial: Enum.Material,
	trimGrassRing: boolean
): PaintHandle
	local terrain = Workspace.Terrain
	local innerMinX = alignFloor(cx - sizeX * 0.5)
	local innerMaxX = alignCeil(cx + sizeX * 0.5)
	local innerMinZ = alignFloor(cz - sizeZ * 0.5)
	local innerMaxZ = alignCeil(cz + sizeZ * 0.5)
	local minY = alignFloor(cy - VOXEL)
	local maxY = alignCeil(cy + VOXEL)

	if innerMaxX <= innerMinX then
		innerMaxX = innerMinX + VOXEL
	end
	if innerMaxZ <= innerMinZ then
		innerMaxZ = innerMinZ + VOXEL
	end
	if maxY <= minY then
		maxY = minY + VOXEL
	end

	local pad = if trimGrassRing then VOXEL else 0
	local minX = innerMinX - pad
	local maxX = innerMaxX + pad
	local minZ = innerMinZ - pad
	local maxZ = innerMaxZ + pad

	local region = Region3.new(Vector3.new(minX, minY, minZ), Vector3.new(maxX, maxY, maxZ))
	local mats, occs = terrain:ReadVoxels(region, VOXEL)
	local sz = mats.Size

	local claimed: { VoxelCoord } = {}
	local changed = false

	for ix = 1, sz.X do
		local vx = minX + (ix - 1) * VOXEL
		local wx = vx + VOXEL * 0.5
		local insideX = (wx >= innerMinX and wx <= innerMaxX)
		for iz = 1, sz.Z do
			local vz = minZ + (iz - 1) * VOXEL
			local wz = vz + VOXEL * 0.5
			local inside = insideX and (wz >= innerMinZ and wz <= innerMaxZ)

			if not isProtectedVoxel(wx, cy, wz) then
				for iy = 1, sz.Y do
					local vy = minY + (iy - 1) * VOXEL
					local m = mats[ix][iy][iz]
					if
						m ~= Enum.Material.Air
						and m ~= Enum.Material.Water
						and occs[ix][iy][iz] > 0
					then
						local key = voxelKey(vx, vy, vz)
						local existingRefs = refCountByKey[key] or 0

						-- Solo reclamamos voxeles que eran Grass originalmente (o ya reclamados por otro cultivo vecino).
						-- Los voxeles que el usuario pintó manualmente como LeafyGrass (ej. patio de la casa)
						-- nunca se reclaman y jamás se revertirán a Grass.
						if m == Enum.Material.Grass or existingRefs > 0 then
							refCountByKey[key] = existingRefs + 1
							table.insert(claimed, { vx, vy, vz })
							local desired = if inside
								then targetMaterial
								else Enum.Material.LeafyGrass
							if m ~= desired then
								mats[ix][iy][iz] = desired
								changed = true
							end
						end
					end
				end
			end
		end
	end

	if changed then
		terrain:WriteVoxels(region, VOXEL, mats, occs)
	end

	return {
		MinX = minX,
		MaxX = maxX,
		MinY = minY,
		MaxY = maxY,
		MinZ = minZ,
		MaxZ = maxZ,
		Claimed = claimed,
	}
end

-- Quita el césped 3D debajo y en el borde de una casilla labrada (LeafyGrass verde limpio).
function TerrainPaint.ClearGrassForSoil(
	cx: number,
	cy: number,
	cz: number,
	cellSize: number
): PaintHandle
	return claimGrassInBox(cx, cy, cz, cellSize, cellSize, Enum.Material.LeafyGrass, true)
end

-- Quita el césped 3D debajo y en el borde de una estructura/edificio/camino.
function TerrainPaint.ClearGrassForStructure(
	cx: number,
	cy: number,
	cz: number,
	sizeX: number,
	sizeZ: number,
	underMaterial: Enum.Material?
): PaintHandle
	return claimGrassInBox(
		cx,
		cy,
		cz,
		sizeX,
		sizeZ,
		underMaterial or Enum.Material.LeafyGrass,
		true
	)
end

-- Libera los voxeles reclamados (incluyendo el anillo de borde) y restaura Grass solo donde ya no quede ningún vecino activo.
function TerrainPaint.ReleaseHandle(handle: PaintHandle?)
	if not handle or #handle.Claimed == 0 then
		return
	end

	local toRestore: { [string]: boolean } = {}
	local anyRestore = false
	for _, coord in ipairs(handle.Claimed) do
		local key = voxelKey(coord[1], coord[2], coord[3])
		local count = (refCountByKey[key] or 0) - 1
		if count <= 0 then
			refCountByKey[key] = nil
			toRestore[key] = true
			anyRestore = true
		else
			refCountByKey[key] = count
		end
	end

	if not anyRestore then
		return
	end

	local terrain = Workspace.Terrain
	local region = Region3.new(
		Vector3.new(handle.MinX, handle.MinY, handle.MinZ),
		Vector3.new(handle.MaxX, handle.MaxY, handle.MaxZ)
	)
	local mats, occs = terrain:ReadVoxels(region, VOXEL)
	local sz = mats.Size
	local changed = false

	for ix = 1, sz.X do
		local vx = handle.MinX + (ix - 1) * VOXEL
		for iy = 1, sz.Y do
			local vy = handle.MinY + (iy - 1) * VOXEL
			for iz = 1, sz.Z do
				local vz = handle.MinZ + (iz - 1) * VOXEL
				if toRestore[voxelKey(vx, vy, vz)] then
					local m = mats[ix][iy][iz]
					if
						m ~= Enum.Material.Air
						and m ~= Enum.Material.Water
						and occs[ix][iy][iz] > 0
					then
						mats[ix][iy][iz] = Enum.Material.Grass
						changed = true
					end
				end
			end
		end
	end

	if changed then
		terrain:WriteVoxels(region, VOXEL, mats, occs)
	end
end

return TerrainPaint

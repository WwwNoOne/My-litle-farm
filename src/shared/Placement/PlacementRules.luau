--!strict
-- Reglas completas de colocación, usadas igual por la vista previa del cliente y por el servidor:
-- encaje y ocupación (PlacementGrid) más zona, distancia, terreno y obstáculos del mundo.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent
local BuildConfig = require(Shared:WaitForChild("Config"):WaitForChild("BuildConfig"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local MeasureConfig = require(Shared:WaitForChild("Config"):WaitForChild("MeasureConfig"))
local BuildMath = require(Shared:WaitForChild("Core"):WaitForChild("BuildMath"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))
local HouseLayout = require(Shared:WaitForChild("Core"):WaitForChild("HouseLayout"))
local HouseMath = require(Shared:WaitForChild("Core"):WaitForChild("HouseMath"))
local Keepsakes = require(Shared:WaitForChild("Core"):WaitForChild("Keepsakes"))
local PlacementGrid = require(Shared:WaitForChild("Core"):WaitForChild("PlacementGrid"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))

export type DomainId = "Farm" | "House"

-- Campos comunes de los dos catálogos
export type ItemDef = {
	Id: string,
	DisplayName: string,
	SizeId: string,
	CostCoins: number?, -- granja
	CostGems: number?, -- casa
	CostWood: number?,
	CostStone: number?,
	ModelName: string,
	HouseStation: string?,
	SurfaceY: number?,
	Hang: boolean?,
	Keepsake: boolean?,
	ShortIcon: string,
	Description: string,
}

export type Domain = {
	Id: DomainId,
	FolderName: string,
	AssetFolder: string,
	ResourceType: string,
	Currency: RepairMath.Currency, -- campo del perfil con el que se paga
	ItemAttribute: string,
	UidAttribute: string,
	OriginX: number,
	OriginZ: number,
	MaxDistance: number,
	Cooldown: number,
	Remotes: { Place: string, Move: string, Remove: string },
	Categories: { MeasureConfig.CategoryDef },
	GetItem: (string) -> ItemDef?,
	GetByCategory: (string) -> { ItemDef },
}

export type Result = {
	Problem: string?, -- texto para el jugador; nil si se puede colocar
	X: number,
	Z: number,
	GroundY: number,
	BaseY: number,
}

local FLOOR_THICKNESS = 0.4
local PATH_THICKNESS = 0.28
local RUG_THICKNESS = 0.18
local DEFAULT_GROUND_Y = 22

local PlacementRules = {}

PlacementRules.Farm = {
	Id = "Farm",
	FolderName = "Parcela_Construcciones",
	AssetFolder = "Buildings",
	ResourceType = "PlayerStructure",
	Currency = "Coins",
	ItemAttribute = "BuildId",
	UidAttribute = "BuildUid",
	OriginX = GridConfig.OriginX,
	OriginZ = GridConfig.OriginZ,
	MaxDistance = BuildConfig.MaxPlacementDistance,
	Cooldown = BuildConfig.ActionCooldownSeconds,
	Remotes = { Place = "PlaceStructure", Move = "MoveStructure", Remove = "RemoveStructure" },
	Categories = MeasureConfig.FarmCategories,
	GetItem = BuildConfig.GetById :: any,
	GetByCategory = BuildConfig.GetByCategory :: any,
} :: Domain

PlacementRules.House = {
	Id = "House",
	FolderName = "Parcela_Casa_Interior",
	AssetFolder = "House",
	ResourceType = "HouseItem",
	Currency = "Gems",
	ItemAttribute = "HouseItemId",
	UidAttribute = "HouseUid",
	OriginX = HouseCatalogConfig.ZoneBounds.MinX,
	OriginZ = HouseCatalogConfig.ZoneBounds.MinZ,
	MaxDistance = math.huge, -- basta con estar dentro de la zona (IsInRange)
	Cooldown = HouseCatalogConfig.ActionCooldownSeconds,
	Remotes = { Place = "PlaceHouseItem", Move = "MoveHouseItem", Remove = "RemoveHouseItem" },
	Categories = MeasureConfig.HouseCategories,
	GetItem = HouseCatalogConfig.GetById :: any,
	GetByCategory = HouseCatalogConfig.GetByCategory :: any,
} :: Domain

local PROBLEM_TEXT: { [string]: string } = {
	Occupied = "Ese espacio ya está ocupado",
	CrossesWall = "Hay una pared, cerca o seto en medio",
	CrossesObject = "Atravesaría un objeto",
	OnPath = "No cabe encima de un camino",
	NeedsWall = "Necesita una pared lisa detrás",
	NeedsSurface = "Colócalo encima de una mesa",
	NeedsCeiling = "Necesita el techo de un cuarto",
	NeedsFloor = "Necesita el piso de un cuarto",
	NeedsRoomAbove = "Primero pon un cuarto o terraza en la planta de arriba",
	NeedsRoomBelow = "Necesita cuartos debajo",
	HasRoomAbove = "Quita primero lo que tiene en la planta de arriba",
	HasStairs = "Quita primero la escalera que llega aquí",
	ContentsBlocked = "Sus muebles no caben ahí",
	HasDecoration = "Quita primero lo que cuelga de esa pared",
	OpensToVoid = "En un piso alto no puede dar al vacío",
}

function PlacementRules.GetProblemText(problem: string): string
	return PROBLEM_TEXT[problem] or "No se puede colocar ahí"
end

-- Reglas de rejilla: los cuartos tienen las suyas (HouseLayout).
function PlacementRules.FindProblem(
	index: PlacementGrid.Index,
	piece: PlacementGrid.Piece,
	ignoreUid: string?
): string?
	if piece.Size.Room then
		return HouseLayout.FindRoomProblem(index, piece, ignoreUid)
	end
	return PlacementGrid.FindProblem(index, piece, ignoreUid)
end

-- Madera, piedra y dinero (en la moneda del dominio)
function PlacementRules.GetCost(def: ItemDef): (number, number, number)
	return def.CostWood or 0, def.CostStone or 0, def.CostGems or def.CostCoins or 0
end

-- Los recuerdos no cuestan nada, pero solo se colocan los ganados en misiones.
function PlacementRules.FindKeepsakeProblem(def: ItemDef, profile: any): string?
	if not def.Keepsake then
		return nil
	end
	return Keepsakes.FindProblem(
		(profile.Keepsakes or {})[def.Id],
		Keepsakes.CountPlaced(profile.HouseItems, def.Id)
			+ Keepsakes.CountPlaced(profile.PlacedStructures, def.Id)
	)
end

function PlacementRules.MakePiece(
	domain: Domain,
	def: ItemDef,
	uid: string,
	gx: number,
	gz: number,
	rotDeg: number,
	level: number?
): PlacementGrid.Piece
	local size = MeasureConfig.Get(def.SizeId)
	local x, z = PlacementGrid.NormalizePosition(size, gx, gz)
	return {
		Uid = uid,
		ItemId = def.Id,
		Size = size,
		Gx = x,
		Gz = z,
		RotDeg = PlacementGrid.NormalizeRotation(rotDeg),
		Level = if domain.Id == "House"
			then HouseMath.NormalizeFloorLevel(level, HouseCatalogConfig.MaxFloorLevel)
			else 1,
		BaseY = 0,
		SurfaceY = def.SurfaceY,
		Hang = def.Hang,
	}
end

-- Guarda y lee la posición de una pieza en los atributos de su modelo.
function PlacementRules.Stamp(
	domain: Domain,
	model: Model,
	def: ItemDef,
	piece: PlacementGrid.Piece
)
	model:SetAttribute("ResourceType", domain.ResourceType)
	model:SetAttribute(domain.ItemAttribute, piece.ItemId)
	model:SetAttribute(domain.UidAttribute, piece.Uid)
	model:SetAttribute("Category", MeasureConfig.Get(def.SizeId).Category)
	model:SetAttribute("Layer", piece.Size.Layer)
	model:SetAttribute("Gx", piece.Gx)
	model:SetAttribute("Gz", piece.Gz)
	model:SetAttribute("RotDeg", piece.RotDeg)
	model:SetAttribute("BaseY", piece.BaseY)
	model:SetAttribute("IsReady", true)
	if domain.Id == "House" then
		model:SetAttribute("HouseFloorLevel", piece.Level)
		if def.HouseStation then
			model:SetAttribute("HouseStation", def.HouseStation)
		end
		if piece.Size.Room then
			model:SetAttribute("Room", piece.Size.Room)
			model:SetAttribute("Finish", piece.Finish or HouseLayout.DefaultFinish)
		end
	end
end

function PlacementRules.ReadPiece(domain: Domain, model: Instance): PlacementGrid.Piece?
	local id, uid =
		model:GetAttribute(domain.ItemAttribute), model:GetAttribute(domain.UidAttribute)
	local gx, gz = model:GetAttribute("Gx"), model:GetAttribute("Gz")
	if
		typeof(id) ~= "string"
		or typeof(uid) ~= "string"
		or typeof(gx) ~= "number"
		or typeof(gz) ~= "number"
	then
		return nil
	end
	local def = domain.GetItem(id)
	if not def then
		return nil
	end
	local rot = model:GetAttribute("RotDeg")
	local piece = PlacementRules.MakePiece(
		domain,
		def,
		uid,
		gx,
		gz,
		if typeof(rot) == "number" then rot else 0,
		model:GetAttribute("HouseFloorLevel") :: any
	)
	local baseY = model:GetAttribute("BaseY")
	piece.BaseY = if typeof(baseY) == "number" then baseY else 0
	piece.Finish = model:GetAttribute("Finish") :: any
	return piece
end

function PlacementRules.GetCFrame(domain: Domain, piece: PlacementGrid.Piece): CFrame
	local x, z = PlacementGrid.Center(
		piece.Size,
		piece.Gx,
		piece.Gz,
		piece.RotDeg,
		domain.OriginX,
		domain.OriginZ
	)
	return CFrame.new(x, piece.BaseY, z) * CFrame.Angles(0, math.rad(piece.RotDeg), 0)
end

----------------------------------------------------------------
-- Mundo
----------------------------------------------------------------
local terrainParams = RaycastParams.new()
terrainParams.FilterType = Enum.RaycastFilterType.Include
terrainParams.FilterDescendantsInstances = { Workspace.Terrain }

local function raycastTerrain(x: number, z: number): RaycastResult?
	return Workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -160, 0), terrainParams)
end

local houseGroundY: number? = nil

-- Toda la casa comparte la altura del centro de su zona, así las paredes siempre coinciden entre sí.
function PlacementRules.GetGroundY(domain: Domain, x: number, z: number): number
	if domain.Id == "House" then
		if houseGroundY then
			return houseGroundY
		end
		local b = HouseCatalogConfig.ZoneBounds
		local hit = raycastTerrain((b.MinX + b.MaxX) / 2, (b.MinZ + b.MaxZ) / 2)
		if hit then
			houseGroundY = hit.Position.Y
			return hit.Position.Y
		end
		return DEFAULT_GROUND_Y
	end
	local hit = raycastTerrain(x, z)
	return if hit then hit.Position.Y else DEFAULT_GROUND_Y
end

function PlacementRules.GetFloorY(domain: Domain, groundY: number, level: number): number
	return if domain.Id == "House"
		then HouseMath.ComputeFloorBaseY(groundY, level, MeasureConfig.FloorHeight)
		else groundY
end

-- Altura de la base según lo que haya debajo (piso, alfombra, camino, mesa) o encima (techo).
function PlacementRules.ComputeBaseY(
	domain: Domain,
	index: PlacementGrid.Index,
	piece: PlacementGrid.Piece,
	groundY: number
): number
	local size = piece.Size
	local floorY = PlacementRules.GetFloorY(domain, groundY, piece.Level)
	if size.Mount == "Surface" then
		local support = PlacementGrid.FindSurface(index, piece)
		if support and support.SurfaceY then
			return support.BaseY + support.SurfaceY
		end
	elseif size.Mount == "Wall" then
		return floorY + size.LiftY
	elseif size.Mount == "Ceiling" then
		return floorY + MeasureConfig.FloorHeight - size.Y
	elseif size.Mount == "Edge" or size.Layer == "Floor" or size.Layer == "Path" then
		return floorY
	end

	local lift = 0
	if domain.Id == "House" then
		if piece.Level > 1 or PlacementGrid.TouchesLayer(index, piece, "Floor") then
			lift += FLOOR_THICKNESS
		end
		if size.Layer == "Object" and PlacementGrid.TouchesLayer(index, piece, "Rug") then
			lift += RUG_THICKNESS
		end
	elseif PlacementGrid.TouchesLayer(index, piece, "Path") then
		lift += PATH_THICKNESS
	end
	return floorY + lift
end

local function hasPathNear(
	index: PlacementGrid.Index,
	domain: Domain,
	x: number,
	z: number
): boolean
	for _, o in ipairs({ { 0, 0 }, { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }) do
		local gx = (x + o[1] - domain.OriginX) / MeasureConfig.Module
		local gz = (z + o[2] - domain.OriginZ) / MeasureConfig.Module
		if PlacementGrid.GetCell(index, 1, "Path", gx, gz) then
			return true
		end
	end
	return false
end

local function getSamples(cx: number, cz: number, spanX: number, spanZ: number): { { number } }
	local ox = math.max(0.5, spanX / 2 - 1.2)
	local oz = math.max(0.5, spanZ / 2 - 1.2)
	return {
		{ cx, cz },
		{ cx - ox, cz - oz },
		{ cx + ox, cz - oz },
		{ cx - ox, cz + oz },
		{ cx + ox, cz + oz },
	}
end

local function findTerrainProblem(
	domain: Domain,
	index: PlacementGrid.Index,
	piece: PlacementGrid.Piece,
	cx: number,
	cz: number,
	groundY: number
): string?
	local spanX, spanZ = PlacementGrid.WorldSpan(piece.Size, piece.RotDeg)
	if domain.Id == "House" then
		local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
		local halfX, halfZ = fx * MeasureConfig.Module / 2, fz * MeasureConfig.Module / 2
		if
			not HouseMath.IsRectInsideHouseZone(cx, cz, halfX, halfZ, HouseCatalogConfig.ZoneBounds)
		then
			return "Fuera de la zona de tu casa"
		end
		if piece.Level == 1 and piece.Size.Mount == "Cell" then
			local samples = getSamples(cx, cz, spanX, spanZ)
			if piece.Size.Room then
				-- Un cuarto grande puede tener un desnivel entre sus esquinas
				for x = -spanX / 2 + 4, spanX / 2 - 4, 8 do
					for z = -spanZ / 2 + 4, spanZ / 2 - 4, 8 do
						table.insert(samples, { cx + x, cz + z })
					end
				end
			end
			for _, pt in ipairs(samples) do
				local hit = raycastTerrain(pt[1], pt[2])
				if not hit or math.abs(hit.Position.Y - groundY) > GridConfig.MaxSlopeDelta then
					return "El terreno no es plano ahí"
				end
			end
		end
		return nil
	end

	if BuildMath.IsRectInsideNoBuild(cx, cz, spanX / 2, spanZ / 2, GridConfig.NoBuildZones) then
		return "Zona protegida: aquí no se puede construir"
	end
	local heights: { number } = {}
	for _, pt in ipairs(getSamples(cx, cz, spanX, spanZ)) do
		local hit = raycastTerrain(pt[1], pt[2])
		if not hit then
			return "Aquí no hay suelo firme"
		end
		local material = hit.Material.Name
		if not GridConfig.AllowedMaterials[material] then
			-- Bajo los caminos colocados el terreno se pinta como Ground
			if material ~= "Ground" or not hasPathNear(index, domain, pt[1], pt[2]) then
				return "Solo se puede construir sobre césped"
			end
		end
		table.insert(heights, hit.Position.Y)
	end
	if not GridMath.IsSurfaceFlat(heights, GridConfig.MaxSlopeDelta) then
		return "El terreno no es plano ahí"
	end
	return nil
end

-- Árboles, escombros, cultivos y estructuras fijas del mapa. Las piezas del jugador las cubre el índice.
local function hasWorldObstacle(
	domain: Domain,
	piece: PlacementGrid.Piece,
	cx: number,
	cz: number,
	groundY: number
): boolean
	local exclude: { Instance } = { Workspace.Terrain }
	for _, name in ipairs({ "ValleEstrella_Capa1_Referencias", "HabitantesNPC", domain.FolderName }) do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			table.insert(exclude, folder)
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude

	-- El margen deja poner una cerca justo en el borde de un cultivo
	local spanX, spanZ = PlacementGrid.WorldSpan(piece.Size, piece.RotDeg)
	local box = Vector3.new(math.max(0.4, spanX - 1), 9.5, math.max(0.4, spanZ - 1))
	local debris = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	local crops = Workspace:FindFirstChild("Parcela_Cultivos")
	for _, part in
		ipairs(Workspace:GetPartBoundsInBox(CFrame.new(cx, groundY + 5, cz), box, params))
	do
		if
			part.CanCollide
			or (debris and part:IsDescendantOf(debris))
			or (crops and part:IsDescendantOf(crops))
		then
			return true
		end
	end
	return false
end

-- ¿Admite el sitio un cuarto, sin mirar dónde está el jugador? (cabaña automática)
function PlacementRules.IsSiteFree(
	domain: Domain,
	index: PlacementGrid.Index,
	piece: PlacementGrid.Piece
): boolean
	local cx, cz = PlacementGrid.Center(
		piece.Size,
		piece.Gx,
		piece.Gz,
		piece.RotDeg,
		domain.OriginX,
		domain.OriginZ
	)
	local groundY = PlacementRules.GetGroundY(domain, cx, cz)
	return findTerrainProblem(domain, index, piece, cx, cz, groundY) == nil
		and PlacementRules.FindProblem(index, piece) == nil
end

-- Comprobación completa. Devuelve el primer motivo que impide colocar la pieza.
function PlacementRules.Check(
	domain: Domain,
	index: PlacementGrid.Index,
	piece: PlacementGrid.Piece,
	rootPosition: Vector3?,
	ignoreUid: string?
): Result
	local cx, cz = PlacementGrid.Center(
		piece.Size,
		piece.Gx,
		piece.Gz,
		piece.RotDeg,
		domain.OriginX,
		domain.OriginZ
	)
	local groundY = PlacementRules.GetGroundY(domain, cx, cz)
	local result: Result = {
		Problem = nil,
		X = cx,
		Z = cz,
		GroundY = groundY,
		BaseY = PlacementRules.ComputeBaseY(domain, index, piece, groundY),
	}

	if not PlacementRules.IsInRange(domain, rootPosition, cx, cz) then
		result.Problem = PlacementRules.GetRangeText(domain)
		return result
	end
	local terrainProblem = findTerrainProblem(domain, index, piece, cx, cz, groundY)
	if terrainProblem then
		result.Problem = terrainProblem
		return result
	end
	local problem = PlacementRules.FindProblem(index, piece, ignoreUid)
	if problem then
		result.Problem = PlacementRules.GetProblemText(problem)
		return result
	end
	if domain.Id == "Farm" and hasWorldObstacle(domain, piece, cx, cz, groundY) then
		result.Problem = "Despeja obstáculos, árboles o cultivos primero"
	end
	return result
end

function PlacementRules.GetRangeText(domain: Domain): string
	return if domain.Id == "House" then "Acércate a tu casa" else "Acércate un poco más"
end

-- Mover un cuarto entero: comprueba la zona y cómo quedaría toda la casa.
function PlacementRules.CheckRoomMove(
	domain: Domain,
	index: PlacementGrid.Index,
	styles: HouseLayout.Styles,
	room: PlacementGrid.Piece,
	target: PlacementGrid.Piece,
	rootPosition: Vector3?
): (Result, HouseLayout.MovePlan?)
	local cx, cz = PlacementGrid.Center(
		target.Size,
		target.Gx,
		target.Gz,
		target.RotDeg,
		domain.OriginX,
		domain.OriginZ
	)
	local groundY = PlacementRules.GetGroundY(domain, cx, cz)
	local result: Result = {
		Problem = nil,
		X = cx,
		Z = cz,
		GroundY = groundY,
		BaseY = PlacementRules.GetFloorY(domain, groundY, target.Level),
	}
	if not PlacementRules.IsInRange(domain, rootPosition, cx, cz) then
		result.Problem = PlacementRules.GetRangeText(domain)
		return result, nil
	end
	result.Problem = findTerrainProblem(domain, index, target, cx, cz, groundY)
	if result.Problem then
		return result, nil
	end
	local plan, problem = HouseLayout.PlanMove(index, styles, room, target)
	if problem then
		result.Problem = PlacementRules.GetProblemText(problem)
	end
	return result, plan
end

function PlacementRules.IsInRange(
	domain: Domain,
	rootPosition: Vector3?,
	x: number,
	z: number
): boolean
	if not rootPosition then
		return false
	end
	if domain.Id == "House" then
		return HouseMath.IsPointInZone(
			rootPosition.X,
			rootPosition.Z,
			HouseCatalogConfig.ZoneBounds,
			HouseCatalogConfig.ZoneMargin
		)
	end
	local dx, dz = rootPosition.X - x, rootPosition.Z - z
	return dx * dx + dz * dz <= domain.MaxDistance ^ 2
end

return PlacementRules

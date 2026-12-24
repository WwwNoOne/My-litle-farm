--!strict
-- Servicio autoritativo de Modo Construcción en grilla libre 8x8:
-- colocación de edificios/cercas/caminos/maquinaria/decoración exterior, rotación 90°,
-- limpieza automática de césped 3D (TerrainPaint), caminos con Ground debajo + bono +15% WalkSpeed,
-- movimiento sin coste extra y demolición con reembolso completo (100%).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local BuildConfig = require(Shared:WaitForChild("Config"):WaitForChild("BuildConfig"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local BuildMath = require(Shared:WaitForChild("Core"):WaitForChild("BuildMath"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))
local TerrainPaint =
	require(script.Parent.Parent:WaitForChild("Modules"):WaitForChild("TerrainPaint"))

type PlacedRecord = {
	Uid: string,
	BuildId: string,
	Category: string,
	Gx: number,
	Gz: number,
	FpX: number,
	FpZ: number,
	RotDeg: number,
	GroundY: number,
	Model: Model,
	OccupiedKeys: { string },
	PaintHandle: TerrainPaint.PaintHandle?,
	Removed: boolean,
}

local BuildService = Knit.CreateService({
	Name = "BuildService",
	Client = {},
})

local buildFolder: Folder? = nil
local placedByCellKey: { [string]: PlacedRecord } = {}
local placedByModel: { [Model]: PlacedRecord } = {}
local pathCellKeys: { [string]: boolean } = {}
local lastActionByPlayer: { [Player]: number } = {}
local nextUidCounter = 0

local function getBuildFolder(): Folder
	if buildFolder and buildFolder.Parent then
		return buildFolder
	end
	local existing = Workspace:FindFirstChild("Parcela_Construcciones")
	if existing and existing:IsA("Folder") then
		buildFolder = existing
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "Parcela_Construcciones"
	f.Parent = Workspace
	buildFolder = f
	return f
end

local function checkCooldown(player: Player, now: number): boolean
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return false
	end
	local prev = lastActionByPlayer[player] or 0
	if now - prev < BuildConfig.ActionCooldownSeconds then
		return false
	end
	lastActionByPlayer[player] = now
	return true
end

local function isPlayerInRange(player: Player, cx: number, cz: number): boolean
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end
	local dx = hrp.Position.X - cx
	local dz = hrp.Position.Z - cz
	return (dx * dx + dz * dz) <= (BuildConfig.MaxPlacementDistance ^ 2)
end

local function validateRectTerrain(
	gx: number,
	gz: number,
	fpX: number,
	fpZ: number
): (boolean, number, number, number)
	local cellSize = GridConfig.CellSize
	local cx, cz = BuildMath.RectCellToWorldCenter(
		gx,
		gz,
		fpX,
		fpZ,
		cellSize,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	local halfX = (fpX * cellSize) * 0.5
	local halfZ = (fpZ * cellSize) * 0.5

	if BuildMath.IsRectInsideNoBuild(cx, cz, halfX, halfZ, GridConfig.NoBuildZones) then
		return false, 0, cx, cz
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }

	local ox = math.max(0.5, halfX - 1.2)
	local oz = math.max(0.5, halfZ - 1.2)
	local samples = {
		{ cx, cz },
		{ cx - ox, cz - oz },
		{ cx + ox, cz - oz },
		{ cx - ox, cz + oz },
		{ cx + ox, cz + oz },
	}

	local heights: { number } = {}
	for _, pt in ipairs(samples) do
		local res =
			Workspace:Raycast(Vector3.new(pt[1], 120, pt[2]), Vector3.new(0, -160, 0), params)
		if not res then
			return false, 0, cx, cz
		end
		if not GridConfig.AllowedMaterials[res.Material.Name] then
			return false, 0, cx, cz
		end
		table.insert(heights, res.Position.Y)
	end

	if not GridMath.IsSurfaceFlat(heights, GridConfig.MaxSlopeDelta) then
		return false, 0, cx, cz
	end

	return true, heights[1], cx, cz
end

local function hasBlockingObstacleRect(
	cx: number,
	gy: number,
	cz: number,
	sizeX: number,
	sizeZ: number,
	ignoreModel: Model?
): boolean
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { Workspace.Terrain }
	local refs = Workspace:FindFirstChild("ValleEstrella_Capa1_Referencias")
	if refs then
		table.insert(exclude, refs)
	end
	if ignoreModel then
		table.insert(exclude, ignoreModel)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(exclude, p.Character)
		end
	end
	overlapParams.FilterDescendantsInstances = exclude

	local parts = Workspace:GetPartBoundsInBox(
		CFrame.new(cx, gy + 5, cz),
		Vector3.new(math.max(1, sizeX - 1.0), 9.5, math.max(1, sizeZ - 1.0)),
		overlapParams
	)
	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	local cropsFolder = Workspace:FindFirstChild("Parcela_Cultivos")
	local constructed = getBuildFolder()
	for _, part in ipairs(parts) do
		if part.CanCollide then
			return true
		end
		if debrisFolder and part:IsDescendantOf(debrisFolder) then
			return true
		end
		if cropsFolder and part:IsDescendantOf(cropsFolder) then
			return true
		end
		if part:IsDescendantOf(constructed) then
			return true
		end
	end
	return false
end

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	shape: Enum.PartType?,
	collide: boolean
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = collide
	p.CanQuery = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	if shape then
		p.Shape = shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Construye el placeholder cozy (o clona ReplicatedStorage.Assets.Buildings[ModelName] cuando exista en fase de Arte).
local function buildStructureModel(
	def: BuildConfig.BuildItemDef,
	uid: string,
	cx: number,
	gy: number,
	cz: number,
	rotDeg: number
): Model
	local m = Instance.new("Model")
	m.Name = `{def.ModelName}_{uid}`
	m:SetAttribute("ResourceType", "PlayerStructure")
	m:SetAttribute("BuildId", def.Id)
	m:SetAttribute("BuildUid", uid)
	m:SetAttribute("Category", def.Category)
	m:SetAttribute("RotDeg", rotDeg)
	m:SetAttribute("IsReady", true)

	local baseCF = CFrame.new(cx, gy, cz) * CFrame.Angles(0, math.rad(rotDeg), 0)
	local rawW = def.FootprintX * GridConfig.CellSize
	local rawD = def.FootprintZ * GridConfig.CellSize

	-- Hook automático para fase de Arte: si existe ReplicatedStorage.Assets.Buildings[def.ModelName], se clona directo.
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local bAssets = if assets then assets:FindFirstChild("Buildings") else nil
	local artTemplate = if bAssets then bAssets:FindFirstChild(def.ModelName) else nil
	if artTemplate and artTemplate:IsA("Model") then
		local clone = artTemplate:Clone()
		clone.Name = "ArtVisual"
		clone:PivotTo(baseCF)
		clone.Parent = m
		m.PrimaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
		return m
	end

	local woodWarm = Color3.fromRGB(168, 118, 72)
	local woodDark = Color3.fromRGB(112, 76, 46)
	local stoneGray = Color3.fromRGB(146, 142, 136)
	local roofRed = Color3.fromRGB(186, 62, 54)
	local cream = Color3.fromRGB(244, 236, 218)

	if def.Id == "Granero" then
		local body = makePart(
			m,
			"BarnBody",
			Vector3.new(rawW - 2.5, 16, rawD - 2.5),
			baseCF * CFrame.new(0, 8, 0),
			roofRed,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"BarnRoof",
			Vector3.new(rawW - 0.5, 5.5, rawD - 0.5),
			baseCF * CFrame.new(0, 18.5, 0),
			woodDark,
			Enum.Material.Slate,
			nil,
			true
		)
		makePart(
			m,
			"BarnDoor",
			Vector3.new(10, 11, 0.8),
			baseCF * CFrame.new(0, 5.5, -(rawD - 2.5) * 0.5 - 0.2),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			false
		)
		m.PrimaryPart = body
	elseif def.Id == "Gallinero" then
		local body = makePart(
			m,
			"CoopBody",
			Vector3.new(rawW - 4, 10, rawD - 4),
			baseCF * CFrame.new(0, 5, 0),
			Color3.fromRGB(218, 174, 108),
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"CoopRoof",
			Vector3.new(rawW - 2.5, 3.2, rawD - 2.5),
			baseCF * CFrame.new(0, 11.4, 0),
			roofRed,
			Enum.Material.Slate,
			nil,
			true
		)
		makePart(
			m,
			"CoopDoor",
			Vector3.new(3.5, 4.2, 0.6),
			baseCF * CFrame.new(0, 2.1, -(rawD - 4) * 0.5 - 0.2),
			woodDark,
			Enum.Material.Wood,
			nil,
			false
		)
		m.PrimaryPart = body
	elseif def.Id == "Molino" then
		local tower = makePart(
			m,
			"MillTower",
			Vector3.new(rawW - 4, 24, rawD - 4),
			baseCF * CFrame.new(0, 12, 0),
			cream,
			Enum.Material.Concrete,
			nil,
			true
		)
		makePart(
			m,
			"MillCap",
			Vector3.new(rawW - 2.5, 5, rawD - 2.5),
			baseCF * CFrame.new(0, 26, 0),
			roofRed,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"BladeV",
			Vector3.new(1.8, 18, 0.7),
			baseCF * CFrame.new(0, 20, -(rawD - 4) * 0.5 - 1.1) * CFrame.Angles(0, 0, math.rad(20)),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			false
		)
		makePart(
			m,
			"BladeH",
			Vector3.new(18, 1.8, 0.7),
			baseCF * CFrame.new(0, 20, -(rawD - 4) * 0.5 - 1.1) * CFrame.Angles(0, 0, math.rad(20)),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			false
		)
		m.PrimaryPart = tower
	elseif def.Id == "Silo" then
		local body = makePart(
			m,
			"SiloCylinder",
			Vector3.new(26, rawW - 3.5, rawD - 3.5),
			baseCF * CFrame.new(0, 13, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(194, 102, 82),
			Enum.Material.Brick,
			Enum.PartType.Cylinder,
			true
		)
		makePart(
			m,
			"SiloDome",
			Vector3.new(rawW - 3.0, rawW - 3.0, rawD - 3.0),
			baseCF * CFrame.new(0, 26, 0),
			Color3.fromRGB(84, 88, 96),
			Enum.Material.Metal,
			Enum.PartType.Ball,
			true
		)
		m.PrimaryPart = body
	elseif def.Id == "CercaMadera" then
		local pL = makePart(
			m,
			"PostL",
			Vector3.new(0.9, 4.2, 0.9),
			baseCF * CFrame.new(-3.4, 2.1, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"PostR",
			Vector3.new(0.9, 4.2, 0.9),
			baseCF * CFrame.new(3.4, 2.1, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"RailTop",
			Vector3.new(7.8, 0.65, 0.5),
			baseCF * CFrame.new(0, 3.2, 0),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"RailLow",
			Vector3.new(7.8, 0.65, 0.5),
			baseCF * CFrame.new(0, 1.6, 0),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		m.PrimaryPart = pL
	elseif def.Id == "PuertaCerca" then
		local pL = makePart(
			m,
			"GatePostL",
			Vector3.new(1.1, 4.8, 1.1),
			baseCF * CFrame.new(-3.5, 2.4, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"GatePostR",
			Vector3.new(1.1, 4.8, 1.1),
			baseCF * CFrame.new(3.5, 2.4, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		-- Puerta abierta/transitable para paso cómodo del jugador
		makePart(
			m,
			"GateLeaf",
			Vector3.new(5.6, 3.0, 0.45),
			baseCF * CFrame.new(0, 1.8, 0),
			Color3.fromRGB(196, 146, 88),
			Enum.Material.WoodPlanks,
			nil,
			false
		)
		m.PrimaryPart = pL
	elseif def.Category == "Caminos" then
		local isStone = (def.Id == "CaminoPiedra")
		local pad = makePart(
			m,
			"PathPad",
			Vector3.new(rawW - 0.15, 0.28, rawD - 0.15),
			baseCF * CFrame.new(0, 0.14, 0),
			if isStone then Color3.fromRGB(168, 164, 156) else Color3.fromRGB(166, 128, 86),
			if isStone then Enum.Material.Cobblestone else Enum.Material.Ground,
			nil,
			false
		)
		pad.CastShadow = false
		m.PrimaryPart = pad
	elseif def.Id == "Compostador" then
		local box = makePart(
			m,
			"CompostBox",
			Vector3.new(5.4, 3.8, 5.4),
			baseCF * CFrame.new(0, 1.9, 0),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"CompostSoil",
			Vector3.new(4.6, 0.5, 4.6),
			baseCF * CFrame.new(0, 3.8, 0),
			Color3.fromRGB(92, 64, 42),
			Enum.Material.Ground,
			nil,
			false
		)
		m.PrimaryPart = box
	elseif def.Id == "BancoMadera" then
		local seat = makePart(
			m,
			"BenchSeat",
			Vector3.new(6.2, 0.6, 2.2),
			baseCF * CFrame.new(0, 1.8, 0),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"BenchBack",
			Vector3.new(6.2, 2.0, 0.45),
			baseCF * CFrame.new(0, 3.0, 0.9),
			woodWarm,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"BenchLegL",
			Vector3.new(0.6, 1.7, 2.0),
			baseCF * CFrame.new(-2.5, 0.85, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"BenchLegR",
			Vector3.new(0.6, 1.7, 2.0),
			baseCF * CFrame.new(2.5, 0.85, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		m.PrimaryPart = seat
	elseif def.Id == "FarolJardin" then
		local post = makePart(
			m,
			"LampPost",
			Vector3.new(0.8, 9.5, 0.8),
			baseCF * CFrame.new(0, 4.75, 0),
			Color3.fromRGB(64, 66, 72),
			Enum.Material.Metal,
			nil,
			true
		)
		local bulb = makePart(
			m,
			"LampBulb",
			Vector3.new(1.8, 2.0, 1.8),
			baseCF * CFrame.new(0, 10.2, 0),
			Color3.fromRGB(255, 232, 162),
			Enum.Material.Neon,
			nil,
			false
		)
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 224, 152)
		light.Brightness = 1.6
		light.Range = 28
		light.Parent = bulb
		m.PrimaryPart = post
	elseif def.Id == "MacetaFlores" then
		local pot = makePart(
			m,
			"FlowerPot",
			Vector3.new(3.2, 2.2, 3.2),
			baseCF * CFrame.new(0, 1.1, 0),
			Color3.fromRGB(196, 108, 72),
			Enum.Material.Concrete,
			nil,
			true
		)
		makePart(
			m,
			"Foliage",
			Vector3.new(3.6, 1.8, 3.6),
			baseCF * CFrame.new(0, 2.6, 0),
			Color3.fromRGB(88, 168, 76),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball,
			false
		)
		makePart(
			m,
			"Blossom",
			Vector3.new(1.4, 1.2, 1.4),
			baseCF * CFrame.new(0, 3.5, 0),
			Color3.fromRGB(246, 118, 162),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball,
			false
		)
		m.PrimaryPart = pot
	else
		local fallback = makePart(
			m,
			"PlaceholderBox",
			Vector3.new(rawW - 1.5, 6, rawD - 1.5),
			baseCF * CFrame.new(0, 3, 0),
			stoneGray,
			Enum.Material.SmoothPlastic,
			nil,
			true
		)
		m.PrimaryPart = fallback
	end

	return m
end

local function registerCells(rec: PlacedRecord)
	local isPath = (rec.Category == "Caminos")
	for _, key in ipairs(rec.OccupiedKeys) do
		placedByCellKey[key] = rec
		if isPath then
			pathCellKeys[key] = true
		end
	end
end

local function unregisterCells(rec: PlacedRecord)
	local isPath = (rec.Category == "Caminos")
	for _, key in ipairs(rec.OccupiedKeys) do
		if placedByCellKey[key] == rec then
			placedByCellKey[key] = nil
		end
		if isPath then
			pathCellKeys[key] = nil
		end
	end
end

function BuildService:_syncProfileStructures(player: Player)
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	local snapshot: { [string]: any } = {}
	for _, rec in pairs(placedByModel) do
		if not rec.Removed then
			snapshot[rec.Uid] = {
				BuildId = rec.BuildId,
				Gx = rec.Gx,
				Gz = rec.Gz,
				RotDeg = rec.RotDeg,
			}
		end
	end
	profile.PlacedStructures = snapshot
end

function BuildService:_handlePlace(
	player: Player,
	gx: unknown,
	gz: unknown,
	buildId: unknown,
	rotDeg: unknown
)
	if
		typeof(gx) ~= "number"
		or typeof(gz) ~= "number"
		or typeof(buildId) ~= "string"
		or typeof(rotDeg) ~= "number"
	then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local def = BuildConfig.GetById(buildId)
	if not def then
		return
	end

	local cellX = math.floor(gx)
	local cellZ = math.floor(gz)
	local normRot = BuildMath.NormalizeRotation(rotDeg)
	local fpX, fpZ = BuildMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
	local valid, gy, cx, cz = validateRectTerrain(cellX, cellZ, fpX, fpZ)
	if not valid then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, 22, cz),
			Message = "Terreno no válido o zona protegida",
		})
		return
	end

	if not isPlayerInRange(player, cx, cz) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, gy + 1, cz),
			Message = "Acércate un poco más para construir ahí",
		})
		return
	end

	local cells = BuildMath.GetRectFootprintCells(cellX, cellZ, fpX, fpZ)
	local keys: { string } = {}
	for _, c in ipairs(cells) do
		local k = GridMath.CellKey(c[1], c[2])
		if placedByCellKey[k] then
			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = def.Id,
				Amount = 0,
				VisualKind = "None",
				Origin = Vector3.new(cx, gy + 1, cz),
				Message = "Ese espacio ya está ocupado",
			})
			return
		end
		table.insert(keys, k)
	end

	local sizeX = fpX * GridConfig.CellSize
	local sizeZ = fpZ * GridConfig.CellSize
	if hasBlockingObstacleRect(cx, gy, cz, sizeX, sizeZ, nil) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, gy + 1, cz),
			Message = "Despeja obstáculos, árboles o cultivos primero",
		})
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	local canAfford, missing = RepairMath.CanAfford(
		profile.Wood,
		profile.Stone,
		profile.Coins,
		def.CostWood,
		def.CostStone,
		def.CostCoins
	)
	if not canAfford then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, gy + 1, cz),
			Message = `Falta para {def.DisplayName}: {RepairMath.FormatMissingSummary(missing)}`,
		})
		return
	end

	local newWood, newStone, newCoins = RepairMath.DeductCost(
		profile.Wood,
		profile.Stone,
		profile.Coins,
		def.CostWood,
		def.CostStone,
		def.CostCoins
	)
	profile.Wood = newWood
	profile.Stone = newStone
	profile.Coins = newCoins

	nextUidCounter += 1
	local uid = tostring(nextUidCounter)
	local model = buildStructureModel(def, uid, cx, gy, cz, normRot)
	model.Parent = getBuildFolder()

	local rec: PlacedRecord = {
		Uid = uid,
		BuildId = def.Id,
		Category = def.Category,
		Gx = cellX,
		Gz = cellZ,
		FpX = fpX,
		FpZ = fpZ,
		RotDeg = normRot,
		GroundY = gy,
		Model = model,
		OccupiedKeys = keys,
		PaintHandle = nil,
		Removed = false,
	}

	placedByModel[model] = rec
	registerCells(rec)

	local underMat = if def.Category == "Caminos"
		then Enum.Material.Ground
		else Enum.Material.LeafyGrass
	task.defer(function()
		if rec.Removed then
			return
		end
		rec.PaintHandle = TerrainPaint.ClearGrassForStructure(cx, gy, cz, sizeX, sizeZ, underMat)
	end)

	self:_syncProfileStructures(player)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 2,
		VisualKind = "Repair",
		Origin = Vector3.new(cx, gy + 2, cz),
		Message = `Construido: {def.DisplayName}`,
	})
end

local function findPlacedModel(rawTarget: Instance): Model?
	local folder = getBuildFolder()
	if not rawTarget:IsDescendantOf(folder) then
		return nil
	end
	local cur: Instance? = rawTarget
	while cur and cur ~= folder do
		if cur:IsA("Model") and placedByModel[cur] then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

function BuildService:_handleRemove(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local model = findPlacedModel(rawTarget)
	if not model then
		return
	end
	local rec = placedByModel[model]
	if not rec or rec.Removed then
		return
	end

	local cx, cz = BuildMath.RectCellToWorldCenter(
		rec.Gx,
		rec.Gz,
		rec.FpX,
		rec.FpZ,
		GridConfig.CellSize,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	rec.Removed = true
	unregisterCells(rec)
	placedByModel[model] = nil
	model:Destroy()

	local handleToRelease = rec.PaintHandle
	rec.PaintHandle = nil
	task.defer(function()
		TerrainPaint.ReleaseHandle(handleToRelease)
	end)

	local def = BuildConfig.GetById(rec.BuildId)
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if profile and def then
		profile.Wood += def.CostWood
		profile.Stone += def.CostStone
		profile.Coins += def.CostCoins
	end
	self:_syncProfileStructures(player)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = rec.BuildId,
		Amount = 1,
		VisualKind = "WoodHit",
		Origin = Vector3.new(cx, rec.GroundY + 1.5, cz),
		Message = if def
			then `Retirado: {def.DisplayName} (materiales devueltos)`
			else "Construcción retirada",
	})
end

function BuildService:_handleMove(
	player: Player,
	rawTarget: unknown,
	newGx: unknown,
	newGz: unknown,
	newRotDeg: unknown
)
	if
		typeof(rawTarget) ~= "Instance"
		or typeof(newGx) ~= "number"
		or typeof(newGz) ~= "number"
		or typeof(newRotDeg) ~= "number"
	then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local model = findPlacedModel(rawTarget)
	if not model then
		return
	end
	local rec = placedByModel[model]
	if not rec or rec.Removed then
		return
	end

	local def = BuildConfig.GetById(rec.BuildId)
	if not def then
		return
	end

	local cellX = math.floor(newGx)
	local cellZ = math.floor(newGz)
	local normRot = BuildMath.NormalizeRotation(newRotDeg)
	local fpX, fpZ = BuildMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
	local valid, gy, cx, cz = validateRectTerrain(cellX, cellZ, fpX, fpZ)
	if not valid or not isPlayerInRange(player, cx, cz) then
		return
	end

	local cells = BuildMath.GetRectFootprintCells(cellX, cellZ, fpX, fpZ)
	local keys: { string } = {}
	for _, c in ipairs(cells) do
		local k = GridMath.CellKey(c[1], c[2])
		if placedByCellKey[k] and placedByCellKey[k] ~= rec then
			return
		end
		table.insert(keys, k)
	end

	local sizeX = fpX * GridConfig.CellSize
	local sizeZ = fpZ * GridConfig.CellSize
	if hasBlockingObstacleRect(cx, gy, cz, sizeX, sizeZ, model) then
		return
	end

	-- Retira posición previa sin costo extra y reconstruye en el nuevo punto
	unregisterCells(rec)
	placedByModel[model] = nil
	model:Destroy()
	local oldHandle = rec.PaintHandle
	rec.PaintHandle = nil

	local newModel = buildStructureModel(def, rec.Uid, cx, gy, cz, normRot)
	newModel.Parent = getBuildFolder()

	rec.Gx = cellX
	rec.Gz = cellZ
	rec.FpX = fpX
	rec.FpZ = fpZ
	rec.RotDeg = normRot
	rec.GroundY = gy
	rec.Model = newModel
	rec.OccupiedKeys = keys

	placedByModel[newModel] = rec
	registerCells(rec)

	local underMat = if def.Category == "Caminos"
		then Enum.Material.Ground
		else Enum.Material.LeafyGrass
	task.defer(function()
		TerrainPaint.ReleaseHandle(oldHandle)
		if not rec.Removed then
			rec.PaintHandle =
				TerrainPaint.ClearGrassForStructure(cx, gy, cz, sizeX, sizeZ, underMat)
		end
	end)

	self:_syncProfileStructures(player)
	local DataService = Knit.GetService("DataService")
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 0,
		VisualKind = "Repair",
		Origin = Vector3.new(cx, gy + 2, cz),
		Message = `Movido: {def.DisplayName}`,
	})
end

function BuildService:IsCellOnPath(gx: number, gz: number): boolean
	return pathCellKeys[GridMath.CellKey(gx, gz)] == true
end

function BuildService:KnitStart()
	getBuildFolder()

	Net.Get("PlaceStructure").OnServerEvent
		:Connect(
			function(player: Player, gx: unknown, gz: unknown, buildId: unknown, rotDeg: unknown)
				self:_handlePlace(player, gx, gz, buildId, rotDeg)
			end
		)
	Net.Get("RemoveStructure").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleRemove(player, target)
	end)
	Net.Get("MoveStructure").OnServerEvent
		:Connect(
			function(player: Player, target: unknown, gx: unknown, gz: unknown, rotDeg: unknown)
				self:_handleMove(player, target, gx, gz, rotDeg)
			end
		)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastActionByPlayer[player] = nil
	end)

	-- Persistencia: restaurar construcciones y caminos guardados + sincronizar antes de guardar
	local DataService = Knit.GetService("DataService")
	local hydratedStructures = false
	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		if hydratedStructures or typeof(profile.PlacedStructures) ~= "table" then
			return
		end
		hydratedStructures = true

		for uid, entry in pairs(profile.PlacedStructures) do
			if
				typeof(entry) == "table"
				and typeof(entry.BuildId) == "string"
				and typeof(entry.Gx) == "number"
				and typeof(entry.Gz) == "number"
			then
				local def = BuildConfig.GetById(entry.BuildId)
				if def then
					local cellX = math.floor(entry.Gx)
					local cellZ = math.floor(entry.Gz)
					local normRot = BuildMath.NormalizeRotation(entry.RotDeg or 0)
					local fpX, fpZ =
						BuildMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
					local cx, cz = BuildMath.RectCellToWorldCenter(
						cellX,
						cellZ,
						fpX,
						fpZ,
						GridConfig.CellSize,
						GridConfig.OriginX,
						GridConfig.OriginZ
					)
					local tParams = RaycastParams.new()
					tParams.FilterType = Enum.RaycastFilterType.Include
					tParams.FilterDescendantsInstances = { Workspace.Terrain }
					local res = Workspace:Raycast(
						Vector3.new(cx, 120, cz),
						Vector3.new(0, -160, 0),
						tParams
					)
					local gy = if res then res.Position.Y else 22

					local cells = BuildMath.GetRectFootprintCells(cellX, cellZ, fpX, fpZ)
					local keys: { string } = {}
					local conflict = false
					for _, c in ipairs(cells) do
						local k = GridMath.CellKey(c[1], c[2])
						if placedByCellKey[k] then
							conflict = true
							break
						end
						table.insert(keys, k)
					end

					if not conflict then
						local uidStr = tostring(uid)
						local numUid = tonumber(uidStr)
						if numUid and numUid > nextUidCounter then
							nextUidCounter = numUid
						end
						local model = buildStructureModel(def, uidStr, cx, gy, cz, normRot)
						model.Parent = getBuildFolder()
						local rec: PlacedRecord = {
							Uid = uidStr,
							BuildId = def.Id,
							Category = def.Category,
							Gx = cellX,
							Gz = cellZ,
							FpX = fpX,
							FpZ = fpZ,
							RotDeg = normRot,
							GroundY = gy,
							Model = model,
							OccupiedKeys = keys,
							PaintHandle = nil,
							Removed = false,
						}
						placedByModel[model] = rec
						registerCells(rec)

						local sizeX = fpX * GridConfig.CellSize
						local sizeZ = fpZ * GridConfig.CellSize
						local underMat = if def.Category == "Caminos"
							then Enum.Material.Ground
							else Enum.Material.LeafyGrass
						task.defer(function()
							if not rec.Removed then
								rec.PaintHandle = TerrainPaint.ClearGrassForStructure(
									cx,
									gy,
									cz,
									sizeX,
									sizeZ,
									underMat
								)
							end
						end)
					end
				end
			end
		end
	end)

	DataService:RegisterBeforeSave(function(player: Player)
		self:_syncProfileStructures(player)
	end)

	-- Bono pasivo de velocidad (+15% WalkSpeed) al caminar sobre caminos colocados
	task.spawn(function()
		while true do
			task.wait(0.2)
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if hrp and hrp:IsA("BasePart") and hum then
					local gx, gz = GridMath.WorldToCell(
						hrp.Position.X,
						hrp.Position.Z,
						GridConfig.CellSize,
						GridConfig.OriginX,
						GridConfig.OriginZ
					)
					local onPath = pathCellKeys[GridMath.CellKey(gx, gz)] == true
					local targetSpeed = BuildMath.ComputePathWalkSpeed(
						BuildConfig.BaseWalkSpeed,
						onPath,
						BuildConfig.PathWalkSpeedBonus
					)
					if math.abs(hum.WalkSpeed - targetSpeed) > 0.05 then
						hum.WalkSpeed = targetSpeed
					end
				end
			end
		end
	end)
end

return BuildService

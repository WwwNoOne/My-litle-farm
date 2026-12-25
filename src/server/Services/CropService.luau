--!strict
-- Servicio autoritativo de cultivos y grilla libre 8x8 dirigido por categorías (CropConfig).
-- Categorías reutilizables: TilledCrop (anual o perenne), BushCrop (arbusto), TreeCrop (árbol frutal).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local CropMath = require(Shared:WaitForChild("Core"):WaitForChild("CropMath"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))
local InteractionRules = require(Shared:WaitForChild("Core"):WaitForChild("InteractionRules"))
local SaveSchema = require(Shared:WaitForChild("Core"):WaitForChild("SaveSchema"))
local TerrainPaint =
	require(script.Parent.Parent:WaitForChild("Modules"):WaitForChild("TerrainPaint"))

type SoilRecord = {
	Gx: number,
	Gz: number,
	GroundY: number,
	PaintHandle: TerrainPaint.PaintHandle?,
	Removed: boolean,
	Model: Model,
	Pad: BasePart,
	WateredUntil: number?,
	WateredUntilUnix: number?,
}

type PlantedRecord = {
	Gx: number,
	Gz: number,
	Footprint: number,
	GroundY: number,
	CropId: string,
	PlantedAt: number,
	PlantedAtUnix: number,
	IsRegrowing: boolean,
	WateredUntil: number?,
	WateredUntilUnix: number?,
	CurrentStage: number,
	Model: Model,
	OccupiedKeys: { string },
}

local CropService = Knit.CreateService({
	Name = "CropService",
	Client = {},
})

local SOIL_COLOR_DRY = Color3.fromRGB(132, 92, 58)
local SOIL_COLOR_WET = Color3.fromRGB(82, 54, 34)
local STEM_GREEN = Color3.fromRGB(78, 154, 62)
local TRUNK_BROWN = Color3.fromRGB(132, 88, 54)

local cropsFolder: Folder? = nil
local soilsByKey: { [string]: SoilRecord } = {}
local cropsByCellKey: { [string]: PlantedRecord } = {}
local cropsByModel: { [Model]: PlantedRecord } = {}
local soilsByModel: { [Model]: SoilRecord } = {}
local lastActionByPlayer: { [Player]: number } = {}

local function getCropsFolder(): Folder
	if cropsFolder and cropsFolder.Parent then
		return cropsFolder
	end
	local existing = Workspace:FindFirstChild("Parcela_Cultivos")
	if existing and existing:IsA("Folder") then
		cropsFolder = existing
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "Parcela_Cultivos"
	folder.Parent = Workspace
	cropsFolder = folder
	return folder
end

local function checkCooldown(player: Player, now: number): boolean
	local DataService = Knit.GetService("DataService")
	if DataService:IsCarryingCargo(player) then
		return false
	end
	local prev = lastActionByPlayer[player] or 0
	if now - prev < GridConfig.ActionCooldownSeconds then
		return false
	end
	lastActionByPlayer[player] = now
	return true
end

local function getPlayerToolKind(player: Player): string
	local DataService = Knit.GetService("DataService")
	return DataService:GetEquippedTool(player)
end

local function isPlayerInRange(player: Player, targetX: number, targetZ: number): boolean
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end
	local dx = hrp.Position.X - targetX
	local dz = hrp.Position.Z - targetZ
	return (dx * dx + dz * dz) <= (GridConfig.MaxInteractionDistance ^ 2)
end

local function validateTerrainFootprint(
	gx: number,
	gz: number,
	footprint: number
): (boolean, number)
	local cellSize = GridConfig.CellSize
	local cx, cz = GridMath.CellToWorldCenter(
		gx,
		gz,
		cellSize,
		footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	local halfSpan = (footprint * cellSize) * 0.5

	if GridMath.IsInsideNoBuild(cx, cz, halfSpan, GridConfig.NoBuildZones) then
		return false, 0
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }

	local sampleOffset = halfSpan - 1.2
	local samplePoints = {
		{ cx, cz },
		{ cx - sampleOffset, cz - sampleOffset },
		{ cx + sampleOffset, cz - sampleOffset },
		{ cx - sampleOffset, cz + sampleOffset },
		{ cx + sampleOffset, cz + sampleOffset },
	}

	local heights: { number } = {}
	for _, pt in ipairs(samplePoints) do
		local res =
			Workspace:Raycast(Vector3.new(pt[1], 120, pt[2]), Vector3.new(0, -160, 0), params)
		if not res then
			return false, 0
		end
		if not GridConfig.AllowedMaterials[res.Material.Name] then
			return false, 0
		end
		table.insert(heights, res.Position.Y)
	end

	if not GridMath.IsSurfaceFlat(heights, GridConfig.MaxSlopeDelta) then
		return false, 0
	end

	return true, heights[1]
end

local function hasBlockingObstacle(cx: number, cy: number, cz: number, span: number): boolean
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { Workspace.Terrain, getCropsFolder() }
	local refs = Workspace:FindFirstChild("ValleEstrella_Capa1_Referencias")
	if refs then
		table.insert(exclude, refs)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(exclude, p.Character)
		end
	end
	local npcs = Workspace:FindFirstChild("HabitantesNPC")
	if npcs then
		table.insert(exclude, npcs)
	end
	overlapParams.FilterDescendantsInstances = exclude

	local parts = Workspace:GetPartBoundsInBox(
		CFrame.new(cx, cy + 4, cz),
		Vector3.new(span - 1.0, 6, span - 1.0),
		overlapParams
	)
	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	local buildFolder = Workspace:FindFirstChild("Parcela_Construcciones")
	for _, part in ipairs(parts) do
		if part.CanCollide then
			return true
		end
		if debrisFolder and part:IsDescendantOf(debrisFolder) then
			return true
		end
		if buildFolder and part:IsDescendantOf(buildFolder) then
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

local function rgb(arr: { number }): Color3
	return Color3.fromRGB(arr[1], arr[2], arr[3])
end

-- Carga modelo de Arte en ReplicatedStorage.Assets.Crops si existe; si no, crea placeholder limpio por categoría y etapa.
local function rebuildCropVisual(rec: PlantedRecord, def: CropConfig.CropDefinition, stage: number)
	local model = rec.Model
	for _, child in ipairs(model:GetChildren()) do
		if child.Name ~= "TapHitbox" then
			child:Destroy()
		end
	end

	local cx, cz = GridMath.CellToWorldCenter(
		rec.Gx,
		rec.Gz,
		GridConfig.CellSize,
		rec.Footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	local baseY = if def.RequiresTilledSoil then rec.GroundY + 0.45 else rec.GroundY
	local isReady = stage >= def.Stages
	local t = if def.Stages > 1 then (stage - 1) / (def.Stages - 1) else 1

	-- Hook automático para fase de Arte: si existe ReplicatedStorage.Assets.Crops[ModelPrefix .. "_" .. stage], se clona solo.
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local cropsAssets = if assets then assets:FindFirstChild("Crops") else nil
	local artTemplate = if cropsAssets
		then cropsAssets:FindFirstChild(`{def.ModelPrefix}_{stage}`)
		else nil

	if artTemplate and artTemplate:IsA("Model") then
		local clone = artTemplate:Clone()
		clone.Name = "ArtVisual"
		clone:PivotTo(CFrame.new(cx, baseY, cz))
		clone.Parent = model
	elseif def.Category == "TimberTree" then
		-- Brote/Joven de Pino de Madera antes de convertirse en árbol talable adulto
		local scale = 0.35 + 0.45 * t
		local trunkH = 10.5 * scale
		local trunkW = 2.6 * scale
		local trunk = makePart(
			model,
			"Trunk",
			Vector3.new(trunkH, trunkW, trunkW),
			CFrame.new(cx, baseY + trunkH * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)),
			TRUNK_BROWN,
			Enum.Material.Wood,
			Enum.PartType.Cylinder,
			scale > 0.5
		)
		local crownW1 = 9.5 * scale
		local crownH1 = 5.4 * scale
		makePart(
			model,
			"CanopyLow",
			Vector3.new(crownW1, crownH1, crownW1),
			CFrame.new(cx, baseY + trunkH + crownH1 * 0.25, cz),
			rgb(def.PlaceholderColor),
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		model.PrimaryPart = trunk
	elseif def.Category == "TreeCrop" then
		local scale = 0.28 + 0.72 * t
		local trunkH = 9 * scale
		local trunk = makePart(
			model,
			"Trunk",
			Vector3.new(trunkH, 3.0 * scale, 3.0 * scale),
			CFrame.new(cx, baseY + trunkH * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)),
			TRUNK_BROWN,
			Enum.Material.Wood,
			Enum.PartType.Cylinder,
			scale > 0.5
		)
		local canopyS = 11.5 * scale
		makePart(
			model,
			"Canopy",
			Vector3.new(canopyS, canopyS * 0.85, canopyS),
			CFrame.new(cx, baseY + trunkH + canopyS * 0.25, cz),
			rgb(def.PlaceholderColor),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball,
			false
		)
		if isReady and def.FruitColor then
			local fCol = rgb(def.FruitColor)
			for i = 1, 3 do
				local ang = math.rad(i * 120)
				makePart(
					model,
					`Fruit_{i}`,
					Vector3.new(1.5, 1.5, 1.5),
					CFrame.new(
						cx + math.cos(ang) * 4.5,
						baseY + trunkH + 1.0,
						cz + math.sin(ang) * 4.5
					),
					fCol,
					Enum.Material.SmoothPlastic,
					Enum.PartType.Ball,
					false
				)
			end
		end
		model.PrimaryPart = trunk
	elseif def.Category == "BushCrop" then
		local scale = 0.35 + 0.65 * t
		local bs = 5.4 * scale
		local bush = makePart(
			model,
			"Bush",
			Vector3.new(bs, bs * 0.78, bs),
			CFrame.new(cx, baseY + bs * 0.38, cz),
			rgb(def.PlaceholderColor),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball,
			false
		)
		if isReady and def.FruitColor then
			local fCol = rgb(def.FruitColor)
			for i = 1, 3 do
				local ang = math.rad(i * 120)
				makePart(
					model,
					`Berry_{i}`,
					Vector3.new(1.1, 1.1, 1.1),
					CFrame.new(
						cx + math.cos(ang) * 2.1,
						baseY + bs * 0.52,
						cz + math.sin(ang) * 2.1
					),
					fCol,
					Enum.Material.SmoothPlastic,
					Enum.PartType.Ball,
					false
				)
			end
		end
		model.PrimaryPart = bush
	else
		-- TilledCrop (anual o perenne)
		local mainColor = if stage == 1 then STEM_GREEN else rgb(def.PlaceholderColor)
		local h = 0.8 + 3.2 * t
		local w = 1.4 + 2.8 * t
		local body = makePart(
			model,
			"CropBody",
			Vector3.new(w, h, w),
			CFrame.new(cx, baseY + h * 0.5, cz),
			mainColor,
			Enum.Material.SmoothPlastic,
			if def.FruitColor then Enum.PartType.Ball else nil,
			false
		)
		-- Hojas superiores visibles
		makePart(
			model,
			"Leaves",
			Vector3.new(w * 1.15, 0.9, w * 1.15),
			CFrame.new(cx, baseY + h + 0.3, cz),
			STEM_GREEN,
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		if isReady and def.FruitColor then
			local fCol = rgb(def.FruitColor)
			for i = 1, 3 do
				local ang = math.rad(i * 120)
				makePart(
					model,
					`Fruit_{i}`,
					Vector3.new(1.0, 1.0, 1.0),
					CFrame.new(cx + math.cos(ang) * 1.5, baseY + h * 0.7, cz + math.sin(ang) * 1.5),
					fCol,
					Enum.Material.SmoothPlastic,
					Enum.PartType.Ball,
					false
				)
			end
		end
		model.PrimaryPart = body
	end

	model:SetAttribute("Stage", stage)
	model:SetAttribute("IsReady", isReady)
end

local function updateSoilAppearance(soil: SoilRecord, now: number)
	local isWet = soil.WateredUntil ~= nil and now < soil.WateredUntil
	soil.Pad.Color = if isWet then SOIL_COLOR_WET else SOIL_COLOR_DRY
	soil.Model:SetAttribute("IsWatered", isWet)
end

local function evaluateCropStage(rec: PlantedRecord, now: number): number
	local def = CropConfig.Crops[rec.CropId]
	if not def then
		return 1
	end
	local effElapsed = CropMath.GetEffectiveElapsed(
		rec.PlantedAt,
		now,
		rec.WateredUntil,
		CropConfig.WateredSpeedMultiplier
	)
	local MagicTreeService = Knit.GetService("MagicTreeService")
	local mods = MagicTreeService:GetModifiers(nil)
	effElapsed *= mods.CropSpeedMult
	if rec.IsRegrowing and def.Regrows then
		return CropMath.GetRegrowStage(
			effElapsed,
			CropConfig.GetRegrowSeconds(rec.CropId),
			def.Stages
		)
	end
	return CropMath.GetStage(effElapsed, CropConfig.GetGrowthSeconds(rec.CropId), def.Stages)
end

function CropService:_handleTillSoil(player: Player, gx: unknown, gz: unknown)
	if typeof(gx) ~= "number" or typeof(gz) ~= "number" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end
	if getPlayerToolKind(player) ~= "Hoe" then
		return
	end

	local cellX = math.floor(gx)
	local cellZ = math.floor(gz)
	local key = GridMath.CellKey(cellX, cellZ)
	if soilsByKey[key] or cropsByCellKey[key] then
		return
	end

	local cx, cz = GridMath.CellToWorldCenter(
		cellX,
		cellZ,
		GridConfig.CellSize,
		1,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	local valid, gy = validateTerrainFootprint(cellX, cellZ, 1)
	if not valid or hasBlockingObstacle(cx, gy, cz, GridConfig.CellSize) then
		return
	end

	local m = Instance.new("Model")
	m.Name = `TilledSoil_{cellX}_{cellZ}`
	m:SetAttribute("ResourceType", "TilledSoil")
	m:SetAttribute("CellX", cellX)
	m:SetAttribute("CellZ", cellZ)
	m:SetAttribute("IsReady", true)

	local pad = makePart(
		m,
		"SoilPad",
		Vector3.new(GridConfig.CellSize - 0.6, 0.45, GridConfig.CellSize - 0.6),
		CFrame.new(cx, gy + 0.22, cz),
		SOIL_COLOR_DRY,
		Enum.Material.Ground,
		nil,
		false
	)
	pad.CanQuery = true
	m.PrimaryPart = pad
	m.Parent = getCropsFolder()

	local rec: SoilRecord = {
		Gx = cellX,
		Gz = cellZ,
		GroundY = gy,
		PaintHandle = nil,
		Removed = false,
		Model = m,
		Pad = pad,
		WateredUntil = nil,
		WateredUntilUnix = nil,
	}
	soilsByKey[key] = rec
	soilsByModel[m] = rec

	-- Quita el césped 3D en diferido con conteo de referencias por voxel (protegiendo ZonaCasa_1 y estructuras fijas)
	task.defer(function()
		if rec.Removed then
			return
		end
		rec.PaintHandle = TerrainPaint.ClearGrassForSoil(cx, gy, cz, GridConfig.CellSize)
	end)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Soil",
		Amount = 0,
		VisualKind = "SoilTill",
		Origin = Vector3.new(cx, gy + 0.6, cz),
		Message = "Tierra labrada",
	})
end

function CropService:_handlePlantCrop(player: Player, gx: unknown, gz: unknown, cropId: unknown)
	if typeof(gx) ~= "number" or typeof(gz) ~= "number" or typeof(cropId) ~= "string" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local def = CropConfig.Crops[cropId]
	if not def then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or (profile.Seeds[cropId] or 0) <= 0 then
		return
	end

	local cellX = math.floor(gx)
	local cellZ = math.floor(gz)
	local footprint = def.FootprintCells
	local cx, cz = GridMath.CellToWorldCenter(
		cellX,
		cellZ,
		GridConfig.CellSize,
		footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	local cells = GridMath.GetFootprintCells(cellX, cellZ, footprint)
	local keys: { string } = {}
	for _, c in ipairs(cells) do
		local k = GridMath.CellKey(c[1], c[2])
		if cropsByCellKey[k] then
			return
		end
		if def.RequiresTilledSoil then
			if not soilsByKey[k] then
				return
			end
		else
			if soilsByKey[k] then
				return
			end
		end
		table.insert(keys, k)
	end

	local groundY = 22
	local inheritedWater: number? = nil
	local inheritedWaterUnix: number? = nil
	if def.RequiresTilledSoil then
		local soil = soilsByKey[keys[1]]
		groundY = soil.GroundY
		inheritedWater = soil.WateredUntil
		inheritedWaterUnix = soil.WateredUntilUnix
	else
		local valid, gy = validateTerrainFootprint(cellX, cellZ, footprint)
		if not valid or hasBlockingObstacle(cx, gy, cz, footprint * GridConfig.CellSize) then
			return
		end
		groundY = gy
	end

	profile.Seeds[cropId] -= 1
	DataService:PushProfile(player)

	local m = Instance.new("Model")
	m.Name = `{def.ModelPrefix}_{cellX}_{cellZ}`
	m:SetAttribute("ResourceType", "PlantedCrop")
	m:SetAttribute("CropId", def.Id)
	m:SetAttribute("Category", def.Category)
	m:SetAttribute("RequiredTool", def.RemoveTool)
	m:SetAttribute("CellX", cellX)
	m:SetAttribute("CellZ", cellZ)

	local hitSpan = footprint * GridConfig.CellSize - 0.6
	local hitHeight = if def.Category == "TreeCrop" then 14 else 6
	local hit = makePart(
		m,
		"TapHitbox",
		Vector3.new(hitSpan, hitHeight, hitSpan),
		CFrame.new(cx, groundY + hitHeight * 0.5, cz),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		nil,
		false
	)
	hit.Transparency = 1
	hit.CastShadow = false
	hit.CanQuery = true

	local rec: PlantedRecord = {
		Gx = cellX,
		Gz = cellZ,
		Footprint = footprint,
		GroundY = groundY,
		CropId = def.Id,
		PlantedAt = now,
		PlantedAtUnix = os.time(),
		IsRegrowing = false,
		WateredUntil = inheritedWater,
		WateredUntilUnix = inheritedWaterUnix,
		CurrentStage = 1,
		Model = m,
		OccupiedKeys = keys,
	}

	rebuildCropVisual(rec, def, 1)
	m.Parent = getCropsFolder()

	for _, k in ipairs(keys) do
		cropsByCellKey[k] = rec
	end
	cropsByModel[m] = rec

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 0,
		VisualKind = "Plant",
		Origin = Vector3.new(cx, groundY + 1, cz),
		Message = `Plantado: {def.DisplayName}`,
	})
end

function CropService:_handleWaterCrop(player: Player, gx: unknown, gz: unknown)
	if typeof(gx) ~= "number" or typeof(gz) ~= "number" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end
	if getPlayerToolKind(player) ~= "WateringCan" then
		return
	end

	local cellX = math.floor(gx)
	local cellZ = math.floor(gz)
	local key = GridMath.CellKey(cellX, cellZ)
	local soil = soilsByKey[key]
	local crop = cropsByCellKey[key]
	if not soil and not crop then
		return
	end

	local cx, cz = GridMath.CellToWorldCenter(
		cellX,
		cellZ,
		GridConfig.CellSize,
		1,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	self:_waterCell(player, soil, crop, cx, cz, "Regado (+50% velocidad)")
end

function CropService:_waterCell(
	player: Player,
	soil: SoilRecord?,
	crop: PlantedRecord?,
	cx: number,
	cz: number,
	message: string?
)
	local now = os.clock()
	local untilTime = now + CropConfig.WateredDurationSeconds
	local untilUnix = os.time() + CropConfig.WateredDurationSeconds
	local gy = 22
	if soil then
		soil.WateredUntil = untilTime
		soil.WateredUntilUnix = untilUnix
		updateSoilAppearance(soil, now)
		gy = soil.GroundY
	end
	if crop then
		crop.WateredUntil = untilTime
		crop.WateredUntilUnix = untilUnix
		gy = crop.GroundY
	end

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Water",
		Amount = 0,
		VisualKind = "Water",
		Origin = Vector3.new(cx, gy + 1.5, cz),
		Message = message,
	})
end

function CropService:HasPlanted(cropId: string): boolean
	for _, rec in pairs(cropsByModel) do
		if rec.CropId == cropId then
			return true
		end
	end
	return false
end

-- Cultivos sin regar, para los encargos de los compañeros de la granja.
function CropService:GetThirstyCells(limit: number): { { Key: string, Position: Vector3 } }
	local out: { { Key: string, Position: Vector3 } } = {}
	local now = os.clock()
	for _, rec in pairs(cropsByModel) do
		if #out >= limit then
			break
		end
		if not rec.WateredUntil or now >= rec.WateredUntil then
			local cx, cz = GridMath.CellToWorldCenter(
				rec.Gx,
				rec.Gz,
				GridConfig.CellSize,
				rec.Footprint,
				GridConfig.OriginX,
				GridConfig.OriginZ
			)
			table.insert(out, {
				Key = GridMath.CellKey(rec.Gx, rec.Gz),
				Position = Vector3.new(cx, rec.GroundY, cz),
			})
		end
	end
	return out
end

-- Riego hecho por un compañero. Devuelve false si el cultivo ya no está.
function CropService:WaterAsCompanion(player: Player, key: string, position: Vector3): boolean
	local crop = cropsByCellKey[key]
	if not crop then
		return false
	end
	self:_waterCell(player, soilsByKey[key], crop, position.X, position.Z, nil)
	return true
end

function CropService:_handleHarvestCrop(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local folder = getCropsFolder()
	if not rawTarget:IsDescendantOf(folder) then
		return
	end

	local cur: Instance? = rawTarget
	local model: Model? = nil
	while cur and cur ~= folder do
		if cur:IsA("Model") and cropsByModel[cur] then
			model = cur
			break
		end
		cur = cur.Parent
	end
	if not model then
		return
	end

	local rec = cropsByModel[model]
	local def = CropConfig.Crops[rec.CropId]
	if not def then
		return
	end

	local cx, cz = GridMath.CellToWorldCenter(
		rec.Gx,
		rec.Gz,
		GridConfig.CellSize,
		rec.Footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	local stage = evaluateCropStage(rec, now)
	local isReady = stage >= def.Stages
	if
		not InteractionRules.CanInteract(
			"PlantedCrop",
			isReady,
			getPlayerToolKind(player),
			def.RemoveTool
		)
	then
		return
	end
	if not isReady then
		return
	end

	local yieldAmount = if def.YieldMax > def.YieldMin
		then math.random(def.YieldMin, def.YieldMax)
		else def.YieldMin

	local MagicTreeService = Knit.GetService("MagicTreeService")
	local mods = MagicTreeService:GetModifiers(player)
	local gotBonus = false
	if mods.CropExtraYieldChance > 0 and math.random() < mods.CropExtraYieldChance then
		yieldAmount += 1
		gotBonus = true
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	local msg = if gotBonus
		then `+{yieldAmount} {def.DisplayName} (Bono Árbol!)`
		else `+{yieldAmount} {def.DisplayName}`
	if profile then
		profile.Inventory[def.Id] = (profile.Inventory[def.Id] or 0) + yieldAmount
		DataService:PushProfile(player)
	end
	MagicTreeService:RecordCropHarvested(player, Vector3.new(cx, rec.GroundY + 2, cz))

	local visualKind = if def.Category == "TreeCrop"
		then "Apples"
		elseif def.Category == "BushCrop" then "Berries"
		else "Herb"

	if def.Regrows then
		-- Perenne: conserva la planta y entra en ciclo de rebrote
		rec.IsRegrowing = true
		rec.PlantedAt = now
		rec.PlantedAtUnix = os.time()
		local nextStage = math.max(1, def.Stages - 1)
		rec.CurrentStage = nextStage
		rebuildCropVisual(rec, def, nextStage)
	else
		-- Anual: quita la planta y deja la casilla de tierra labrada lista para replantar
		for _, k in ipairs(rec.OccupiedKeys) do
			cropsByCellKey[k] = nil
		end
		cropsByModel[model] = nil
		model:Destroy()
	end

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = yieldAmount,
		VisualKind = visualKind,
		Origin = Vector3.new(cx, rec.GroundY + (if def.Category == "TreeCrop" then 8 else 2), cz),
		Message = msg,
	})
end

function CropService:_handleRemove(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	local now = os.clock()
	if not checkCooldown(player, now) then
		return
	end

	local folder = getCropsFolder()
	if not rawTarget:IsDescendantOf(folder) then
		return
	end

	local equippedTool = getPlayerToolKind(player)
	local cur: Instance? = rawTarget
	while cur and cur ~= folder do
		if cur:IsA("Model") then
			if cropsByModel[cur] then
				local rec = cropsByModel[cur]
				local def = CropConfig.Crops[rec.CropId]
				if not def or equippedTool ~= def.RemoveTool then
					return
				end
				local cx, cz = GridMath.CellToWorldCenter(
					rec.Gx,
					rec.Gz,
					GridConfig.CellSize,
					rec.Footprint,
					GridConfig.OriginX,
					GridConfig.OriginZ
				)
				if not isPlayerInRange(player, cx, cz) then
					return
				end
				for _, k in ipairs(rec.OccupiedKeys) do
					cropsByCellKey[k] = nil
				end
				cropsByModel[cur] = nil
				cur:Destroy()
				Net.Get("ResourceFeedback"):FireClient(player, {
					ItemId = def.Id,
					Amount = 0,
					VisualKind = "WoodHit",
					Origin = Vector3.new(cx, rec.GroundY + 1, cz),
					Message = `Retirado: {def.DisplayName}`,
				})
				return
			elseif soilsByModel[cur] then
				if equippedTool ~= "Shovel" then
					return
				end
				local soil = soilsByModel[cur]
				local key = GridMath.CellKey(soil.Gx, soil.Gz)
				if cropsByCellKey[key] then
					return
				end
				local cx, cz = GridMath.CellToWorldCenter(
					soil.Gx,
					soil.Gz,
					GridConfig.CellSize,
					1,
					GridConfig.OriginX,
					GridConfig.OriginZ
				)
				if not isPlayerInRange(player, cx, cz) then
					return
				end
				soil.Removed = true
				soilsByKey[key] = nil
				soilsByModel[cur] = nil
				cur:Destroy()
				local handleToRelease = soil.PaintHandle
				soil.PaintHandle = nil
				task.defer(function()
					TerrainPaint.ReleaseHandle(handleToRelease)
				end)
				Net.Get("ResourceFeedback"):FireClient(player, {
					ItemId = "Soil",
					Amount = 0,
					VisualKind = "SoilTill",
					Origin = Vector3.new(cx, soil.GroundY + 0.5, cz),
					Message = "Casilla restaurada a pasto",
				})
				return
			end
		end
		cur = cur.Parent
	end
end

function CropService:GetCropStage(cropId: string, plantedAt: number, now: number): number
	local def = CropConfig.Crops[cropId]
	if not def then
		return 1
	end
	return CropMath.GetStage(now - plantedAt, CropConfig.GetGrowthSeconds(cropId), def.Stages)
end

function CropService:KnitStart()
	getCropsFolder()

	Net.Get("TillSoil").OnServerEvent:Connect(function(player: Player, gx: unknown, gz: unknown)
		self:_handleTillSoil(player, gx, gz)
	end)
	Net.Get("PlantCrop").OnServerEvent
		:Connect(function(player: Player, gx: unknown, gz: unknown, cropId: unknown)
			self:_handlePlantCrop(player, gx, gz, cropId)
		end)
	Net.Get("WaterCrop").OnServerEvent:Connect(function(player: Player, gx: unknown, gz: unknown)
		self:_handleWaterCrop(player, gx, gz)
	end)
	Net.Get("HarvestCrop").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleHarvestCrop(player, target)
	end)
	Net.Get("RemoveCropOrSoil").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleRemove(player, target)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastActionByPlayer[player] = nil
	end)

	-- Persistencia: restaurar tierra labrada y cultivos con cálculo real de crecimiento offline
	local DataService = Knit.GetService("DataService")
	local hydratedFarm = false

	local function createSoilAt(
		cellX: number,
		cellZ: number,
		wateredUntilClock: number?,
		wateredUntilUnix: number?
	)
		local key = GridMath.CellKey(cellX, cellZ)
		if soilsByKey[key] then
			return
		end
		local cx, cz = GridMath.CellToWorldCenter(
			cellX,
			cellZ,
			GridConfig.CellSize,
			1,
			GridConfig.OriginX,
			GridConfig.OriginZ
		)
		local tParams = RaycastParams.new()
		tParams.FilterType = Enum.RaycastFilterType.Include
		tParams.FilterDescendantsInstances = { Workspace.Terrain }
		local res = Workspace:Raycast(Vector3.new(cx, 120, cz), Vector3.new(0, -160, 0), tParams)
		local gy = if res then res.Position.Y else 22

		local m = Instance.new("Model")
		m.Name = `TilledSoil_{cellX}_{cellZ}`
		m:SetAttribute("ResourceType", "TilledSoil")
		m:SetAttribute("CellX", cellX)
		m:SetAttribute("CellZ", cellZ)
		m:SetAttribute("IsReady", true)

		local pad = makePart(
			m,
			"SoilPad",
			Vector3.new(GridConfig.CellSize - 0.6, 0.45, GridConfig.CellSize - 0.6),
			CFrame.new(cx, gy + 0.22, cz),
			SOIL_COLOR_DRY,
			Enum.Material.Ground,
			nil,
			false
		)
		pad.CanQuery = true
		m.PrimaryPart = pad
		m.Parent = getCropsFolder()

		local rec: SoilRecord = {
			Gx = cellX,
			Gz = cellZ,
			GroundY = gy,
			PaintHandle = nil,
			Removed = false,
			Model = m,
			Pad = pad,
			WateredUntil = wateredUntilClock,
			WateredUntilUnix = wateredUntilUnix,
		}
		updateSoilAppearance(rec, os.clock())
		soilsByKey[key] = rec
		soilsByModel[m] = rec

		task.defer(function()
			if not rec.Removed then
				rec.PaintHandle = TerrainPaint.ClearGrassForSoil(cx, gy, cz, GridConfig.CellSize)
			end
		end)
	end

	DataService:RegisterBeforeSave(function(_player: Player, profile: any)
		local savedSoils: { [string]: SaveSchema.SavedSoil } = {}
		for key, soil in pairs(soilsByKey) do
			if not soil.Removed then
				savedSoils[key] = {
					Gx = soil.Gx,
					Gz = soil.Gz,
					WateredUntilUnix = soil.WateredUntilUnix,
				}
			end
		end
		local savedCrops: { [string]: SaveSchema.SavedCrop } = {}
		for _, rec in pairs(cropsByModel) do
			local key = GridMath.CellKey(rec.Gx, rec.Gz)
			savedCrops[key] = {
				Gx = rec.Gx,
				Gz = rec.Gz,
				CropId = rec.CropId,
				PlantedAtUnix = rec.PlantedAtUnix,
				IsRegrowing = rec.IsRegrowing,
				WateredUntilUnix = rec.WateredUntilUnix,
			}
		end
		profile.TilledSoils = savedSoils
		profile.PlantedCrops = savedCrops
	end)

	-- Promueve un Pino de Madera maduro (TimberTree) a un árbol talable real en Parcela_Capa3_Vegetacion
	local function promoteTimberTree(rec: PlantedRecord)
		local cx, cz = GridMath.CellToWorldCenter(
			rec.Gx,
			rec.Gz,
			GridConfig.CellSize,
			rec.Footprint,
			GridConfig.OriginX,
			GridConfig.OriginZ
		)
		local y = rec.GroundY

		for _, k in ipairs(rec.OccupiedKeys) do
			cropsByCellKey[k] = nil
		end
		cropsByModel[rec.Model] = nil
		rec.Model:Destroy()

		local vegRoot = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
		if not vegRoot then
			local f = Instance.new("Folder")
			f.Name = "Parcela_Capa3_Vegetacion"
			f.Parent = Workspace
			vegRoot = f
		end
		local targetFolder = vegRoot:FindFirstChild("ArbolesDispersos") or vegRoot

		local tree = Instance.new("Model")
		tree.Name = `ArbolTalable_Plantado_{rec.Gx}_{rec.Gz}`
		tree:SetAttribute("ResourceType", "ChoppableTree")
		tree:SetAttribute("IsReady", true)
		tree:SetAttribute("MaxHp", 12)
		tree:SetAttribute("SizeTier", "Mediano")

		local trunkH = 10.5
		local trunk = makePart(
			tree,
			"Trunk",
			Vector3.new(trunkH, 2.6, 2.6),
			CFrame.new(cx, y + trunkH * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(122, 82, 48),
			Enum.Material.Wood,
			Enum.PartType.Cylinder,
			true
		)
		makePart(
			tree,
			"CanopyLow",
			Vector3.new(10.5, 6.0, 10.5),
			CFrame.new(cx, y + trunkH + 1.5, cz),
			Color3.fromRGB(72, 146, 78),
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		makePart(
			tree,
			"CanopyTop",
			Vector3.new(7.4, 5.2, 7.4),
			CFrame.new(cx, y + trunkH + 4.7, cz),
			Color3.fromRGB(88, 166, 86),
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		local hit = makePart(
			tree,
			"TapHitbox",
			Vector3.new(10.0, 16.0, 10.0),
			CFrame.new(cx, y + 8.0, cz),
			Color3.new(1, 1, 1),
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		hit.Transparency = 1
		hit.CastShadow = false
		hit.CanQuery = true

		tree.PrimaryPart = trunk
		tree.Parent = targetFolder

		local ResourceService = Knit.GetService("ResourceService")
		ResourceService:RegisterPlantedChoppableTree(tree)
	end

	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		if hydratedFarm then
			return
		end
		hydratedFarm = true

		local nowUnix = os.time()
		local nowClock = os.clock()

		if typeof(profile.TilledSoils) == "table" then
			for _, s in pairs(profile.TilledSoils) do
				if
					typeof(s) == "table"
					and typeof(s.Gx) == "number"
					and typeof(s.Gz) == "number"
				then
					local wClock =
						SaveSchema.FutureUnixToClockTime(s.WateredUntilUnix, nowUnix, nowClock)
					createSoilAt(s.Gx, s.Gz, wClock, if wClock then s.WateredUntilUnix else nil)
				end
			end
		end

		if typeof(profile.PlantedCrops) == "table" then
			for _, c in pairs(profile.PlantedCrops) do
				if
					typeof(c) == "table"
					and typeof(c.CropId) == "string"
					and typeof(c.Gx) == "number"
					and typeof(c.Gz) == "number"
				then
					local def = CropConfig.Crops[c.CropId]
					if def then
						local cellX = math.floor(c.Gx)
						local cellZ = math.floor(c.Gz)
						local footprint = def.FootprintCells
						local cells = GridMath.GetFootprintCells(cellX, cellZ, footprint)
						local keys: { string } = {}
						local okCells = true
						for _, cell in ipairs(cells) do
							local k = GridMath.CellKey(cell[1], cell[2])
							if cropsByCellKey[k] then
								okCells = false
								break
							end
							table.insert(keys, k)
						end
						if okCells then
							local cx, cz = GridMath.CellToWorldCenter(
								cellX,
								cellZ,
								GridConfig.CellSize,
								footprint,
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

							local m = Instance.new("Model")
							m.Name = `{def.ModelPrefix}_{cellX}_{cellZ}`
							m:SetAttribute("ResourceType", "PlantedCrop")
							m:SetAttribute("CropId", def.Id)
							m:SetAttribute("Category", def.Category)
							m:SetAttribute("RequiredTool", def.RemoveTool)
							m:SetAttribute("CellX", cellX)
							m:SetAttribute("CellZ", cellZ)

							local hitSpan = footprint * GridConfig.CellSize - 0.6
							local hitHeight = if def.Category == "TreeCrop" then 14 else 6
							local hit = makePart(
								m,
								"TapHitbox",
								Vector3.new(hitSpan, hitHeight, hitSpan),
								CFrame.new(cx, gy + hitHeight * 0.5, cz),
								Color3.new(1, 1, 1),
								Enum.Material.SmoothPlastic,
								nil,
								false
							)
							hit.Transparency = 1
							hit.CastShadow = false
							hit.CanQuery = true

							local plantedUnix = if typeof(c.PlantedAtUnix) == "number"
								then c.PlantedAtUnix
								else nowUnix
							local wClock = SaveSchema.FutureUnixToClockTime(
								c.WateredUntilUnix,
								nowUnix,
								nowClock
							)
							local rec: PlantedRecord = {
								Gx = cellX,
								Gz = cellZ,
								Footprint = footprint,
								GroundY = gy,
								CropId = def.Id,
								PlantedAt = SaveSchema.UnixToClockTime(
									plantedUnix,
									nowUnix,
									nowClock
								),
								PlantedAtUnix = plantedUnix,
								IsRegrowing = c.IsRegrowing == true,
								WateredUntil = wClock,
								WateredUntilUnix = if wClock then c.WateredUntilUnix else nil,
								CurrentStage = 1,
								Model = m,
								OccupiedKeys = keys,
							}

							local stage = evaluateCropStage(rec, nowClock)
							rec.CurrentStage = stage
							m.Parent = getCropsFolder()
							for _, k in ipairs(keys) do
								cropsByCellKey[k] = rec
							end
							cropsByModel[m] = rec

							if def.Category == "TimberTree" and stage >= def.Stages then
								promoteTimberTree(rec)
							else
								rebuildCropVisual(rec, def, stage)
							end
						end
					end
				end
			end
		end
	end)

	-- Ciclo de actualización visual de etapas y secado de tierra
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			local toPromote: { PlantedRecord } = {}
			for _, rec in pairs(cropsByModel) do
				local def = CropConfig.Crops[rec.CropId]
				if def then
					local stage = evaluateCropStage(rec, now)
					if stage ~= rec.CurrentStage then
						rec.CurrentStage = stage
						if def.Category == "TimberTree" and stage >= def.Stages then
							table.insert(toPromote, rec)
						else
							rebuildCropVisual(rec, def, stage)
						end
					end
				end
			end
			for _, rec in ipairs(toPromote) do
				promoteTimberTree(rec)
			end
			for _, soil in pairs(soilsByModel) do
				if soil.WateredUntil and now >= soil.WateredUntil then
					soil.WateredUntil = nil
					updateSoilAppearance(soil, now)
				end
			end
		end
	end)
end

return CropService

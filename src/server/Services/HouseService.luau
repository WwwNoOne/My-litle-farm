--!strict
-- Servicio autoritativo del Editor de Casa (acotado a ZonaCasa_1, grilla fina 4x4 studs):
-- soporta pisos, alfombras, paredes modulares, muebles, iluminación y decoración,
-- con capas compatibles (muebles encima de pisos y alfombras), Mover sin costo, Quitar (100% reembolso),
-- persistencia DataStoreService y atributos HouseStation listos para el agente de NPCs (Mia y Lucas).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local HouseMath = require(Shared:WaitForChild("Core"):WaitForChild("HouseMath"))
local SaveSchema = require(Shared:WaitForChild("Core"):WaitForChild("SaveSchema"))

type PlacedHouseRecord = {
	Uid: string,
	ItemId: string,
	Layer: string,
	Level: number,
	Gx: number,
	Gz: number,
	FpX: number,
	FpZ: number,
	RotDeg: number,
	BaseY: number,
	Model: Model,
	OccupiedCells: { { number } },
	Removed: boolean,
}

local HouseService = Knit.CreateService({
	Name = "HouseService",
	Client = {},
})

local houseFolder: Folder? = nil
local placedByModel: { [Model]: PlacedHouseRecord } = {}
local placedByLayerCell: { [string]: PlacedHouseRecord } = {}
local lastActionByPlayer: { [Player]: number } = {}
local nextUid = 0

local ALL_LAYERS = { "Floor", "Rug", "Wall", "Object", "Roof" }

local function getHouseFolder(): Folder
	if houseFolder and houseFolder.Parent then
		return houseFolder
	end
	local existing = Workspace:FindFirstChild("Parcela_Casa_Interior")
	if existing and existing:IsA("Folder") then
		houseFolder = existing
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = "Parcela_Casa_Interior"
	f.Parent = Workspace
	houseFolder = f
	return f
end

local function checkCooldown(player: Player): boolean
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return false
	end
	local now = os.clock()
	local prev = lastActionByPlayer[player] or 0
	if now - prev < HouseCatalogConfig.ActionCooldownSeconds then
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
	return (dx * dx + dz * dz) <= (HouseCatalogConfig.MaxPlacementDistance ^ 2)
end

local function sampleHouseFloorY(cx: number, cz: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local res = Workspace:Raycast(Vector3.new(cx, 60, cz), Vector3.new(0, -80, 0), params)
	return if res then res.Position.Y else 22.0
end

local function hasLayerConflict(
	level: number,
	layer: string,
	cells: { { number } },
	ignoreRec: PlacedHouseRecord?
): boolean
	for _, cell in ipairs(cells) do
		local gx, gz = cell[1], cell[2]
		for _, otherLayer in ipairs(ALL_LAYERS) do
			if HouseMath.LayersConflict(layer, otherLayer) then
				local key = HouseMath.FloorLayerCellKey(level, otherLayer, gx, gz)
				local existing = placedByLayerCell[key]
				if existing and existing ~= ignoreRec then
					return true
				end
			end
		end
	end
	return false
end

local function hasFloorTileUnder(level: number, cells: { { number } }): boolean
	for _, cell in ipairs(cells) do
		local key = HouseMath.FloorLayerCellKey(level, "Floor", cell[1], cell[2])
		if placedByLayerCell[key] then
			return true
		end
	end
	return false
end

local function registerRecord(rec: PlacedHouseRecord)
	placedByModel[rec.Model] = rec
	for _, cell in ipairs(rec.OccupiedCells) do
		local key = HouseMath.FloorLayerCellKey(rec.Level, rec.Layer, cell[1], cell[2])
		placedByLayerCell[key] = rec
	end
end

local function unregisterRecord(rec: PlacedHouseRecord)
	placedByModel[rec.Model] = nil
	for _, cell in ipairs(rec.OccupiedCells) do
		local key = HouseMath.FloorLayerCellKey(rec.Level, rec.Layer, cell[1], cell[2])
		if placedByLayerCell[key] == rec then
			placedByLayerCell[key] = nil
		end
	end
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

-- Construye el placeholder cozy del mueble/pared/piso (o clona ReplicatedStorage.Assets.House[ModelName] en fase de Arte).
local function buildHouseItemModel(
	def: HouseCatalogConfig.HouseItemDef,
	uid: string,
	cx: number,
	baseY: number,
	cz: number,
	rotDeg: number,
	level: number
): Model
	local m = Instance.new("Model")
	m.Name = `{def.ModelName}_{uid}`
	m:SetAttribute("ResourceType", "HouseItem")
	m:SetAttribute("HouseItemId", def.Id)
	m:SetAttribute("HouseUid", uid)
	m:SetAttribute("Layer", def.Layer)
	m:SetAttribute("HouseFloorLevel", level)
	m:SetAttribute("RotDeg", rotDeg)
	m:SetAttribute("IsReady", true)
	if def.HouseStation then
		m:SetAttribute("HouseStation", def.HouseStation)
	end

	local baseCF = CFrame.new(cx, baseY, cz) * CFrame.Angles(0, math.rad(rotDeg), 0)
	local rawW = def.FootprintX * HouseCatalogConfig.CellSize
	local rawD = def.FootprintZ * HouseCatalogConfig.CellSize

	-- Hook automático para fase de Arte
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local hAssets = if assets then assets:FindFirstChild("House") else nil
	local artTemplate = if hAssets then hAssets:FindFirstChild(def.ModelName) else nil
	if artTemplate and artTemplate:IsA("Model") then
		local clone = artTemplate:Clone()
		clone.Name = "ArtVisual"
		clone:PivotTo(baseCF)
		clone.Parent = m
		m.PrimaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
		return m
	end

	local wood = Color3.fromRGB(168, 118, 72)
	local woodDark = Color3.fromRGB(114, 78, 46)
	local cream = Color3.fromRGB(246, 236, 214)
	local sage = Color3.fromRGB(112, 158, 94)
	local warmRed = Color3.fromRGB(192, 78, 68)

	if def.Id == "SofaMadera" then
		local seat = makePart(
			m,
			"Seat",
			Vector3.new(rawW - 0.6, 1.4, rawD - 0.8),
			baseCF * CFrame.new(0, 1.1, 0),
			Color3.fromRGB(218, 178, 128),
			Enum.Material.Fabric,
			nil,
			true
		)
		makePart(
			m,
			"Back",
			Vector3.new(rawW - 0.6, 2.6, 0.8),
			baseCF * CFrame.new(0, 2.1, (rawD - 0.8) * 0.5 - 0.4),
			wood,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"ArmL",
			Vector3.new(0.7, 2.2, rawD - 0.8),
			baseCF * CFrame.new(-(rawW - 0.6) * 0.5 + 0.35, 1.5, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"ArmR",
			Vector3.new(0.7, 2.2, rawD - 0.8),
			baseCF * CFrame.new((rawW - 0.6) * 0.5 - 0.35, 1.5, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		m.PrimaryPart = seat
	elseif def.Id == "MesaRustica" then
		local top = makePart(
			m,
			"TableTop",
			Vector3.new(rawW - 1.0, 0.55, rawD - 1.0),
			baseCF * CFrame.new(0, 2.9, 0),
			wood,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		for _, off in ipairs({
			{ -rawW * 0.36, -rawD * 0.36 },
			{ rawW * 0.36, -rawD * 0.36 },
			{ -rawW * 0.36, rawD * 0.36 },
			{ rawW * 0.36, rawD * 0.36 },
		}) do
			makePart(
				m,
				"Leg",
				Vector3.new(0.55, 2.7, 0.55),
				baseCF * CFrame.new(off[1], 1.35, off[2]),
				woodDark,
				Enum.Material.Wood,
				nil,
				true
			)
		end
		m.PrimaryPart = top
	elseif def.Id == "CocinaEstufa" then
		local counter = makePart(
			m,
			"KitchenCounter",
			Vector3.new(rawW - 0.5, 3.2, rawD - 0.6),
			baseCF * CFrame.new(0, 1.6, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"CounterTop",
			Vector3.new(rawW - 0.3, 0.35, rawD - 0.4),
			baseCF * CFrame.new(0, 3.35, 0),
			Color3.fromRGB(116, 112, 108),
			Enum.Material.Slate,
			nil,
			true
		)
		makePart(
			m,
			"BurnerL",
			Vector3.new(1.3, 0.15, 1.3),
			baseCF * CFrame.new(-1.8, 3.6, 0),
			Color3.fromRGB(48, 48, 52),
			Enum.Material.Metal,
			nil,
			false
		)
		makePart(
			m,
			"BurnerR",
			Vector3.new(1.3, 0.15, 1.3),
			baseCF * CFrame.new(1.8, 3.6, 0),
			Color3.fromRGB(48, 48, 52),
			Enum.Material.Metal,
			nil,
			false
		)
		makePart(
			m,
			"Backsplash",
			Vector3.new(rawW - 0.4, 2.2, 0.4),
			baseCF * CFrame.new(0, 4.5, (rawD - 0.6) * 0.5 - 0.2),
			wood,
			Enum.Material.Wood,
			nil,
			false
		)
		m.PrimaryPart = counter
	elseif def.Id == "CamaCozy" then
		local frame = makePart(
			m,
			"BedFrame",
			Vector3.new(rawW - 1.0, 1.2, rawD - 0.8),
			baseCF * CFrame.new(0, 0.75, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"Mattress",
			Vector3.new(rawW - 1.4, 0.9, rawD - 1.4),
			baseCF * CFrame.new(0, 1.7, 0),
			cream,
			Enum.Material.Fabric,
			nil,
			true
		)
		makePart(
			m,
			"Quilt",
			Vector3.new(rawW - 1.3, 0.35, (rawD - 1.4) * 0.62),
			baseCF * CFrame.new(0, 2.25, -(rawD - 1.4) * 0.18),
			warmRed,
			Enum.Material.Fabric,
			nil,
			false
		)
		makePart(
			m,
			"Pillow",
			Vector3.new(rawW - 2.4, 0.55, 1.6),
			baseCF * CFrame.new(0, 2.35, (rawD - 1.4) * 0.32),
			Color3.fromRGB(255, 252, 246),
			Enum.Material.Fabric,
			nil,
			false
		)
		makePart(
			m,
			"Headboard",
			Vector3.new(rawW - 1.0, 3.4, 0.55),
			baseCF * CFrame.new(0, 2.0, (rawD - 0.8) * 0.5 - 0.25),
			wood,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		m.PrimaryPart = frame
	elseif def.Id == "SillonCozy" then
		local seat = makePart(
			m,
			"ChairSeat",
			Vector3.new(3.2, 1.4, 3.0),
			baseCF * CFrame.new(0, 1.0, 0),
			sage,
			Enum.Material.Fabric,
			nil,
			true
		)
		makePart(
			m,
			"ChairBack",
			Vector3.new(3.2, 2.4, 0.7),
			baseCF * CFrame.new(0, 2.2, 1.15),
			wood,
			Enum.Material.Wood,
			nil,
			true
		)
		m.PrimaryPart = seat
	elseif def.Id == "Estanteria" then
		local body = makePart(
			m,
			"ShelfBody",
			Vector3.new(rawW - 0.8, 7.6, 2.0),
			baseCF * CFrame.new(0, 3.8, 0),
			wood,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"BooksTop",
			Vector3.new(rawW - 1.6, 1.2, 1.4),
			baseCF * CFrame.new(0, 5.6, -0.35),
			Color3.fromRGB(82, 132, 186),
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		makePart(
			m,
			"BooksMid",
			Vector3.new(rawW - 1.8, 1.2, 1.4),
			baseCF * CFrame.new(0, 3.5, -0.35),
			warmRed,
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		m.PrimaryPart = body
	elseif def.Id == "TableroEncargos" then
		local board = makePart(
			m,
			"TaskBoardFrame",
			Vector3.new(rawW - 1.2, 4.4, 0.5),
			baseCF * CFrame.new(0, 4.8, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"CorkSurface",
			Vector3.new(rawW - 1.8, 3.6, 0.58),
			baseCF * CFrame.new(0, 4.8, -0.05),
			Color3.fromRGB(204, 158, 96),
			Enum.Material.Fabric,
			nil,
			false
		)
		makePart(
			m,
			"StandL",
			Vector3.new(0.5, 4.6, 0.5),
			baseCF * CFrame.new(-(rawW * 0.34), 2.3, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"StandR",
			Vector3.new(0.5, 4.6, 0.5),
			baseCF * CFrame.new(rawW * 0.34, 2.3, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		m.PrimaryPart = board
	elseif def.Id == "ParedMadera" then
		local wPart = makePart(
			m,
			"WallPanel",
			Vector3.new(rawW, 12.0, 1.1),
			baseCF * CFrame.new(0, 6.0, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"Baseboard",
			Vector3.new(rawW + 0.05, 1.2, 1.25),
			baseCF * CFrame.new(0, 0.6, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			false
		)
		m.PrimaryPart = wPart
	elseif def.Id == "ParedVentana" then
		local bot = makePart(
			m,
			"WallBottom",
			Vector3.new(rawW, 4.2, 1.1),
			baseCF * CFrame.new(0, 2.1, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"WallTop",
			Vector3.new(rawW, 3.0, 1.1),
			baseCF * CFrame.new(0, 10.5, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"PillarL",
			Vector3.new(1.5, 4.8, 1.1),
			baseCF * CFrame.new(-(rawW * 0.5 - 0.75), 6.6, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"PillarR",
			Vector3.new(1.5, 4.8, 1.1),
			baseCF * CFrame.new(rawW * 0.5 - 0.75, 6.6, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		local glass = makePart(
			m,
			"WindowGlass",
			Vector3.new(rawW - 3.0, 4.8, 0.35),
			baseCF * CFrame.new(0, 6.6, 0),
			Color3.fromRGB(196, 232, 246),
			Enum.Material.Glass,
			nil,
			true
		)
		glass.Transparency = 0.45
		m.PrimaryPart = bot
	elseif def.Id == "ParedPuerta" then
		local header = makePart(
			m,
			"DoorHeader",
			Vector3.new(rawW, 3.0, 1.1),
			baseCF * CFrame.new(0, 10.5, 0),
			cream,
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"DoorPillarL",
			Vector3.new(1.5, 9.0, 1.1),
			baseCF * CFrame.new(-(rawW * 0.5 - 0.75), 4.5, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		makePart(
			m,
			"DoorPillarR",
			Vector3.new(1.5, 9.0, 1.1),
			baseCF * CFrame.new(rawW * 0.5 - 0.75, 4.5, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		m.PrimaryPart = header
	elseif def.Id == "EscaleraInterior" then
		local floorH = HouseCatalogConfig.FloorHeight
		local startPt = Vector3.new(0, 0, rawD * 0.5)
		local endPt = Vector3.new(0, floorH, -rawD * 0.5)
		local midPt = (startPt + endPt) * 0.5
		local rampLen = (endPt - startPt).Magnitude
		local slopeLocalCF = CFrame.lookAt(midPt, endPt)

		-- Rampa colisionable invisible para subir suave sin tropezar en R15
		local ramp = makePart(
			m,
			"StairRamp",
			Vector3.new(rawW - 0.16, 0.55, rampLen),
			baseCF * slopeLocalCF * CFrame.new(0, -0.28, 0),
			wood,
			Enum.Material.SmoothPlastic,
			nil,
			true
		)
		ramp.Transparency = 1

		-- 12 peldaños visuales de madera + soporte lateral y pasamanos
		local numSteps = 12
		local stepH = floorH / numSteps
		local stepD = rawD / numSteps
		for i = 1, numSteps do
			local sy = (i - 0.5) * stepH
			local sz = (rawD * 0.5) - (i - 0.5) * stepD
			makePart(
				m,
				`Step_{i}`,
				Vector3.new(rawW - 0.24, stepH * 0.65, stepD + 0.12),
				baseCF * CFrame.new(0, sy, sz),
				if i % 2 == 0 then wood else Color3.fromRGB(182, 132, 84),
				Enum.Material.WoodPlanks,
				nil,
				false
			)
		end

		for _, side in ipairs({ -1, 1 }) do
			local sx = side * (rawW * 0.5 - 0.16)
			makePart(
				m,
				if side < 0 then "StringerL" else "StringerR",
				Vector3.new(0.28, 0.9, rampLen),
				baseCF * CFrame.new(sx, 0, 0) * slopeLocalCF * CFrame.new(0, -0.35, 0),
				woodDark,
				Enum.Material.Wood,
				nil,
				false
			)
			makePart(
				m,
				if side < 0 then "HandrailL" else "HandrailR",
				Vector3.new(0.22, 0.22, rampLen),
				baseCF * CFrame.new(sx, 0, 0) * slopeLocalCF * CFrame.new(0, 2.5, 0),
				woodDark,
				Enum.Material.Wood,
				nil,
				false
			)
		end
		m.PrimaryPart = ramp
	elseif def.Id == "TechoTeja" then
		local roofSlab = makePart(
			m,
			"RoofSlab",
			Vector3.new(rawW + 0.1, 1.1, rawD + 0.1),
			baseCF * CFrame.new(0, 0.55, 0),
			Color3.fromRGB(184, 62, 54),
			Enum.Material.WoodPlanks,
			nil,
			true
		)
		makePart(
			m,
			"RoofCeiling",
			Vector3.new(rawW, 0.25, rawD),
			baseCF * CFrame.new(0, -0.05, 0),
			cream,
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
		m.PrimaryPart = roofSlab
	elseif def.Category == "Pisos" then
		local isStone = (def.Id == "PisoPiedra")
		local tile = makePart(
			m,
			"FloorTile",
			Vector3.new(rawW - 0.08, 0.4, rawD - 0.08),
			baseCF * CFrame.new(0, 0.2, 0),
			if isStone then Color3.fromRGB(172, 166, 156) else Color3.fromRGB(192, 146, 94),
			if isStone then Enum.Material.Cobblestone else Enum.Material.WoodPlanks,
			nil,
			true
		)
		m.PrimaryPart = tile
	elseif def.Id == "LamparaMesa" then
		local stand = makePart(
			m,
			"LampStand",
			Vector3.new(0.5, 5.2, 0.5),
			baseCF * CFrame.new(0, 2.6, 0),
			woodDark,
			Enum.Material.Wood,
			nil,
			true
		)
		local shade = makePart(
			m,
			"LampShade",
			Vector3.new(2.0, 1.6, 2.0),
			baseCF * CFrame.new(0, 5.6, 0),
			Color3.fromRGB(255, 232, 168),
			Enum.Material.Neon,
			nil,
			false
		)
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 224, 152)
		light.Brightness = 1.6
		light.Range = 26
		light.Parent = shade
		m.PrimaryPart = stand
	elseif def.Id == "AlfombraTejida" then
		local rug = makePart(
			m,
			"RugBody",
			Vector3.new(rawW - 0.4, 0.16, rawD - 0.4),
			baseCF * CFrame.new(0, 0.08, 0),
			warmRed,
			Enum.Material.Fabric,
			nil,
			false
		)
		makePart(
			m,
			"RugCenter",
			Vector3.new(rawW - 2.0, 0.18, rawD - 2.0),
			baseCF * CFrame.new(0, 0.09, 0),
			cream,
			Enum.Material.Fabric,
			nil,
			false
		)
		m.PrimaryPart = rug
	elseif def.Id == "PlantaInterior" then
		local pot = makePart(
			m,
			"Pot",
			Vector3.new(1.8, 1.6, 1.8),
			baseCF * CFrame.new(0, 0.8, 0),
			Color3.fromRGB(194, 106, 72),
			Enum.Material.Concrete,
			nil,
			true
		)
		makePart(
			m,
			"Leaves",
			Vector3.new(2.6, 2.8, 2.6),
			baseCF * CFrame.new(0, 2.6, 0),
			sage,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball,
			false
		)
		m.PrimaryPart = pot
	else
		local fb = makePart(
			m,
			"HouseProp",
			Vector3.new(rawW - 0.6, 3.0, rawD - 0.6),
			baseCF * CFrame.new(0, 1.5, 0),
			wood,
			Enum.Material.SmoothPlastic,
			nil,
			true
		)
		m.PrimaryPart = fb
	end

	return m
end

function HouseService:_syncProfile(player: Player)
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	local snapshot: { [string]: SaveSchema.SavedHouseItem } = {}
	for _, rec in pairs(placedByModel) do
		if not rec.Removed then
			snapshot[rec.Uid] = {
				ItemId = rec.ItemId,
				Gx = rec.Gx,
				Gz = rec.Gz,
				RotDeg = rec.RotDeg,
				Level = rec.Level,
			}
		end
	end
	profile.HouseItems = snapshot
end

function HouseService:_spawnItemInternal(
	def: HouseCatalogConfig.HouseItemDef,
	uid: string,
	cellX: number,
	cellZ: number,
	normRot: number,
	rawLevel: number?
): PlacedHouseRecord?
	local level = HouseMath.NormalizeFloorLevel(rawLevel or 1, HouseCatalogConfig.MaxFloorLevel)
	local fpX, fpZ = HouseMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
	local cellSize = HouseCatalogConfig.CellSize
	local bounds = HouseCatalogConfig.ZoneBounds
	local cx, cz =
		HouseMath.CellToWorldCenter(cellX, cellZ, fpX, fpZ, cellSize, bounds.MinX, bounds.MinZ)
	local halfX = (fpX * cellSize) * 0.5
	local halfZ = (fpZ * cellSize) * 0.5
	if not HouseMath.IsRectInsideHouseZone(cx, cz, halfX, halfZ, bounds) then
		return nil
	end

	local cells = HouseMath.GetFootprintCells(cellX, cellZ, fpX, fpZ)
	if hasLayerConflict(level, def.Layer, cells, nil) then
		return nil
	end

	local groundY = sampleHouseFloorY(cx, cz)
	local floorBaseY = HouseMath.ComputeFloorBaseY(groundY, level, HouseCatalogConfig.FloorHeight)
	local layerLift = if def.Layer == "Roof"
		then HouseCatalogConfig.FloorHeight + 0.42
		elseif def.Layer == "Floor" then 0
		elseif level > 1 or hasFloorTileUnder(level, cells) then 0.42
		else 0.02
	if def.Layer == "Object" then
		-- Si hay alfombra debajo, eleva suavemente para que no haga z-fighting
		for _, cell in ipairs(cells) do
			if placedByLayerCell[HouseMath.FloorLayerCellKey(level, "Rug", cell[1], cell[2])] then
				layerLift += 0.16
				break
			end
		end
	end

	local baseY = floorBaseY + layerLift
	local model = buildHouseItemModel(def, uid, cx, baseY, cz, normRot, level)
	model.Parent = getHouseFolder()

	local rec: PlacedHouseRecord = {
		Uid = uid,
		ItemId = def.Id,
		Layer = def.Layer,
		Level = level,
		Gx = cellX,
		Gz = cellZ,
		FpX = fpX,
		FpZ = fpZ,
		RotDeg = normRot,
		BaseY = baseY,
		Model = model,
		OccupiedCells = cells,
		Removed = false,
	}
	registerRecord(rec)
	return rec
end

function HouseService:_handlePlace(
	player: Player,
	gx: unknown,
	gz: unknown,
	itemId: unknown,
	rotDeg: unknown,
	floorLevel: unknown
)
	if
		typeof(gx) ~= "number"
		or typeof(gz) ~= "number"
		or typeof(itemId) ~= "string"
		or typeof(rotDeg) ~= "number"
	then
		return
	end
	if not checkCooldown(player) then
		return
	end

	local def = HouseCatalogConfig.GetById(itemId)
	if not def then
		return
	end

	local cellX = math.floor(gx)
	local cellZ = math.floor(gz)
	local normRot = HouseMath.NormalizeRotation(rotDeg)
	local fpX, fpZ = HouseMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
	local cellSize = HouseCatalogConfig.CellSize
	local bounds = HouseCatalogConfig.ZoneBounds
	local cx, cz =
		HouseMath.CellToWorldCenter(cellX, cellZ, fpX, fpZ, cellSize, bounds.MinX, bounds.MinZ)

	if
		not HouseMath.IsRectInsideHouseZone(
			cx,
			cz,
			fpX * cellSize * 0.5,
			fpZ * cellSize * 0.5,
			bounds
		)
	then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, 23, cz),
			Message = "Solo puedes editar dentro de ZonaCasa_1",
		})
		return
	end

	if not isPlayerInRange(player, cx, cz) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, 23, cz),
			Message = "Acércate a la zona de la casa para colocar eso",
		})
		return
	end

	local level = HouseMath.NormalizeFloorLevel(floorLevel, HouseCatalogConfig.MaxFloorLevel)
	local cells = HouseMath.GetFootprintCells(cellX, cellZ, fpX, fpZ)
	if hasLayerConflict(level, def.Layer, cells, nil) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, 23, cz),
			Message = `Ese espacio ya está ocupado en Planta {level}`,
		})
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	if profile.Coins < def.CostCoins then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.new(cx, 23, cz),
			Message = `Necesitas {def.CostCoins} monedas (tienes {profile.Coins})`,
		})
		return
	end

	profile.Coins -= def.CostCoins
	nextUid += 1
	local rec = self:_spawnItemInternal(def, tostring(nextUid), cellX, cellZ, normRot, level)
	if not rec then
		profile.Coins += def.CostCoins
		return
	end

	self:_syncProfile(player)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 2,
		VisualKind = "Repair",
		Origin = Vector3.new(cx, rec.BaseY + 2, cz),
		Message = `P{level} · {def.DisplayName} (-{def.CostCoins} M)`,
	})
end

local function findPlacedModel(rawTarget: Instance): Model?
	local folder = getHouseFolder()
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

function HouseService:_handleRemove(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" or not checkCooldown(player) then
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

	rec.Removed = true
	unregisterRecord(rec)
	model:Destroy()

	local def = HouseCatalogConfig.GetById(rec.ItemId)
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if profile and def then
		profile.Coins += def.CostCoins
	end
	self:_syncProfile(player)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = rec.ItemId,
		Amount = 0,
		VisualKind = "None",
		Origin = Vector3.zero,
		Message = if def
			then `Retirado: {def.DisplayName} (+{def.CostCoins} M reembolsados)`
			else "Objeto retirado de la casa",
	})
end

function HouseService:_handleMove(
	player: Player,
	rawTarget: unknown,
	newGx: unknown,
	newGz: unknown,
	newRotDeg: unknown,
	newFloorLevel: unknown
)
	if
		typeof(rawTarget) ~= "Instance"
		or typeof(newGx) ~= "number"
		or typeof(newGz) ~= "number"
		or typeof(newRotDeg) ~= "number"
		or not checkCooldown(player)
	then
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

	local def = HouseCatalogConfig.GetById(rec.ItemId)
	if not def then
		return
	end

	local cellX = math.floor(newGx)
	local cellZ = math.floor(newGz)
	local normRot = HouseMath.NormalizeRotation(newRotDeg)
	local level = if newFloorLevel ~= nil
		then HouseMath.NormalizeFloorLevel(newFloorLevel, HouseCatalogConfig.MaxFloorLevel)
		else rec.Level
	local fpX, fpZ = HouseMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, normRot)
	local cellSize = HouseCatalogConfig.CellSize
	local bounds = HouseCatalogConfig.ZoneBounds
	local cx, cz =
		HouseMath.CellToWorldCenter(cellX, cellZ, fpX, fpZ, cellSize, bounds.MinX, bounds.MinZ)
	if
		not HouseMath.IsRectInsideHouseZone(
			cx,
			cz,
			fpX * cellSize * 0.5,
			fpZ * cellSize * 0.5,
			bounds
		)
	then
		return
	end
	if not isPlayerInRange(player, cx, cz) then
		return
	end

	local cells = HouseMath.GetFootprintCells(cellX, cellZ, fpX, fpZ)
	if hasLayerConflict(level, def.Layer, cells, rec) then
		return
	end

	unregisterRecord(rec)
	model:Destroy()

	local groundY = sampleHouseFloorY(cx, cz)
	local floorBaseY = HouseMath.ComputeFloorBaseY(groundY, level, HouseCatalogConfig.FloorHeight)
	local layerLift = if def.Layer == "Roof"
		then HouseCatalogConfig.FloorHeight + 0.42
		elseif def.Layer == "Floor" then 0
		elseif level > 1 or hasFloorTileUnder(level, cells) then 0.42
		else 0.02
	if def.Layer == "Object" then
		for _, cell in ipairs(cells) do
			if placedByLayerCell[HouseMath.FloorLayerCellKey(level, "Rug", cell[1], cell[2])] then
				layerLift += 0.16
				break
			end
		end
	end
	local baseY = floorBaseY + layerLift
	local newModel = buildHouseItemModel(def, rec.Uid, cx, baseY, cz, normRot, level)
	newModel.Parent = getHouseFolder()

	rec.Level = level
	rec.Gx = cellX
	rec.Gz = cellZ
	rec.FpX = fpX
	rec.FpZ = fpZ
	rec.RotDeg = normRot
	rec.BaseY = baseY
	rec.Model = newModel
	rec.OccupiedCells = cells
	registerRecord(rec)

	self:_syncProfile(player)
	local DataService = Knit.GetService("DataService")
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 0,
		VisualKind = "Repair",
		Origin = Vector3.new(cx, baseY + 2, cz),
		Message = `Movido a P{level}: {def.DisplayName}`,
	})
end

function HouseService:KnitStart()
	getHouseFolder()

	Net.Get("PlaceHouseItem").OnServerEvent:Connect(
		function(
			player: Player,
			gx: unknown,
			gz: unknown,
			itemId: unknown,
			rotDeg: unknown,
			floorLevel: unknown
		)
			self:_handlePlace(player, gx, gz, itemId, rotDeg, floorLevel)
		end
	)
	Net.Get("RemoveHouseItem").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleRemove(player, target)
	end)
	Net.Get("MoveHouseItem").OnServerEvent:Connect(
		function(
			player: Player,
			target: unknown,
			gx: unknown,
			gz: unknown,
			rotDeg: unknown,
			floorLevel: unknown
		)
			self:_handleMove(player, target, gx, gz, rotDeg, floorLevel)
		end
	)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastActionByPlayer[player] = nil
	end)

	-- Hidratar artículos de casa ordenados por capa (primero Floor -> Rug -> Wall -> Object -> Roof)
	-- Si es una partida nueva o sin casa inicializada, siembra la cabaña inicial 100% modular y editable.
	local DataService = Knit.GetService("DataService")
	local hydratedHouse = false
	DataService:OnProfileLoaded(function(player: Player, profile: any)
		if hydratedHouse then
			return
		end
		hydratedHouse = true

		local needsStarterHouse = (profile.HouseInitialized ~= true)

		local function spawnFromMap(itemMap: { [string]: any }, assignFreshUid: boolean)
			local byLayer: { [string]: { { Uid: string, Def: HouseCatalogConfig.HouseItemDef, Entry: any } } } =
				{
					Floor = {},
					Rug = {},
					Wall = {},
					Object = {},
					Roof = {},
				}
			for uid, entry in pairs(itemMap) do
				if typeof(entry) == "table" and typeof(entry.ItemId) == "string" then
					local def = HouseCatalogConfig.GetById(entry.ItemId)
					if def then
						if not assignFreshUid then
							local numUid = tonumber(tostring(uid))
							if numUid and numUid > nextUid then
								nextUid = numUid
							end
						end
						table.insert(byLayer[def.Layer], {
							Uid = tostring(uid),
							Def = def,
							Entry = entry,
						})
					end
				end
			end

			for _, layerName in ipairs(ALL_LAYERS) do
				for _, item in ipairs(byLayer[layerName]) do
					local finalUid = item.Uid
					if assignFreshUid then
						nextUid += 1
						finalUid = tostring(nextUid)
					end
					self:_spawnItemInternal(
						item.Def,
						finalUid,
						math.floor(item.Entry.Gx or 0),
						math.floor(item.Entry.Gz or 0),
						HouseMath.NormalizeRotation(item.Entry.RotDeg or 0),
						HouseMath.NormalizeFloorLevel(
							item.Entry.Level,
							HouseCatalogConfig.MaxFloorLevel
						)
					)
				end
			end
		end

		if typeof(profile.HouseItems) == "table" then
			spawnFromMap(profile.HouseItems, false)
		end

		if needsStarterHouse then
			spawnFromMap(HouseCatalogConfig.CreateStarterHouseItems(), true)
			profile.HouseInitialized = true
		end

		self:_syncProfile(player)
	end)

	DataService:RegisterBeforeSave(function(player: Player)
		self:_syncProfile(player)
	end)
end

return HouseService

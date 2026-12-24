--!strict
-- Controlador de grilla libre 8x8 para cultivos Y Modo Construcción:
-- preview fantasma exacto (ScreenPointToRay consistente), rotación 90°, colocación/movimiento/demolición,
-- labrado rápido sin desfase, plantar, regar, cosechar y quitar.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local BuildConfig = require(Shared:WaitForChild("Config"):WaitForChild("BuildConfig"))
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local ResourceConfig = require(Shared:WaitForChild("Config"):WaitForChild("ResourceConfig"))
local BuildMath = require(Shared:WaitForChild("Core"):WaitForChild("BuildMath"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))
local HouseMath = require(Shared:WaitForChild("Core"):WaitForChild("HouseMath"))

local FarmController = Knit.CreateController({
	Name = "FarmController",
})

local COLOR_VALID = Color3.fromRGB(92, 224, 118)
local COLOR_INVALID = Color3.fromRGB(232, 86, 78)

local ghostPart: Part? = nil
local ghostFrontMarker: Part? = nil
local pressStartPos: Vector3? = nil

local function getPlayerRoot(): BasePart?
	local char = Players.LocalPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if hrp and hrp:IsA("BasePart") then hrp else nil
end

-- Unifica coordenadas de pantalla: GetMouseLocation() incluye GuiInset, mientras input.Position NO lo incluye.
local function getMouseScreenPos(): Vector2
	local mPos = UserInputService:GetMouseLocation()
	local inset = GuiService:GetGuiInset()
	return Vector2.new(mPos.X - inset.X, mPos.Y - inset.Y)
end

local function raycastTerrainAtScreen(screenPos: Vector2): RaycastResult?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	return Workspace:Raycast(unitRay.Origin, unitRay.Direction * 280, params)
end

local cachedHouseGroundY: number? = nil

local function getHouseGroundY(): number
	if cachedHouseGroundY then
		return cachedHouseGroundY
	end
	local bounds = HouseCatalogConfig.ZoneBounds
	local cx = (bounds.MinX + bounds.MaxX) * 0.5
	local cz = (bounds.MinZ + bounds.MaxZ) * 0.5
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace.Terrain }
	local res = Workspace:Raycast(Vector3.new(cx, 80, cz), Vector3.new(0, -120, 0), params)
	local y = if res then res.Position.Y else 22.0
	cachedHouseGroundY = y
	return y
end

-- Intersecta el rayo de cámara con el plano horizontal de la planta activa (1..4) para poder construir pisos altos en el aire.
local function getHouseFloorPositionAtScreen(screenPos: Vector2, floorLevel: number): Vector3?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	if floorLevel <= 1 then
		local tHit = raycastTerrainAtScreen(screenPos)
		if tHit then
			return tHit.Position
		end
	end
	local planeY = HouseMath.ComputeFloorBaseY(
		getHouseGroundY(),
		floorLevel,
		HouseCatalogConfig.FloorHeight
	) + (if floorLevel > 1 then 0.42 else 0)
	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local dy = unitRay.Direction.Y
	if math.abs(dy) < 0.001 then
		return nil
	end
	local t = (planeY - unitRay.Origin.Y) / dy
	if t <= 0 or t > 340 then
		return nil
	end
	return unitRay.Origin + unitRay.Direction * t
end

local function raycastFolderAtScreen(screenPos: Vector2, folderName: string): RaycastResult?
	local camera = Workspace.CurrentCamera
	local folder = Workspace:FindFirstChild(folderName)
	if not camera or not folder then
		return nil
	end
	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	return Workspace:Raycast(unitRay.Origin, unitRay.Direction * 280, params)
end

local function findModelInFolder(inst: Instance, folder: Instance): Model?
	local cur: Instance? = inst
	while cur and cur ~= folder do
		if cur:IsA("Model") then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

local function isInRange(cx: number, cz: number, maxDist: number): boolean
	local root = getPlayerRoot()
	if not root then
		return false
	end
	local dx = root.Position.X - cx
	local dz = root.Position.Z - cz
	return (dx * dx + dz * dz) <= (maxDist ^ 2)
end

local function checkLocalRectValid(
	gx: number,
	gz: number,
	fpX: number,
	fpZ: number,
	maxDist: number,
	ignoreModel: Model?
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

	local tParams = RaycastParams.new()
	tParams.FilterType = Enum.RaycastFilterType.Include
	tParams.FilterDescendantsInstances = { Workspace.Terrain }
	local centerRes = Workspace:Raycast(Vector3.new(cx, 120, cz), Vector3.new(0, -160, 0), tParams)
	local gy = if centerRes then centerRes.Position.Y else 22

	if not centerRes or not isInRange(cx, cz, maxDist) then
		return false, gy, cx, cz
	end
	if BuildMath.IsRectInsideNoBuild(cx, cz, halfX, halfZ, GridConfig.NoBuildZones) then
		return false, gy, cx, cz
	end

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
			Workspace:Raycast(Vector3.new(pt[1], 120, pt[2]), Vector3.new(0, -160, 0), tParams)
		if not res or not GridConfig.AllowedMaterials[res.Material.Name] then
			return false, gy, cx, cz
		end
		table.insert(heights, res.Position.Y)
	end
	if not GridMath.IsSurfaceFlat(heights, GridConfig.MaxSlopeDelta) then
		return false, gy, cx, cz
	end

	-- Chequeo rápido local de obstáculos (edificios, árboles, escombros, cultivos, construcciones previas)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	local exclude: { Instance } = { Workspace.Terrain }
	if ghostPart then
		table.insert(exclude, ghostPart)
	end
	if ghostFrontMarker then
		table.insert(exclude, ghostFrontMarker)
	end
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
		Vector3.new(math.max(1, fpX * cellSize - 1.0), 9.5, math.max(1, fpZ * cellSize - 1.0)),
		overlapParams
	)
	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	local cropsFolder = Workspace:FindFirstChild("Parcela_Cultivos")
	local buildFolder = Workspace:FindFirstChild("Parcela_Construcciones")
	for _, part in ipairs(parts) do
		if part.CanCollide then
			return false, gy, cx, cz
		end
		if debrisFolder and part:IsDescendantOf(debrisFolder) then
			return false, gy, cx, cz
		end
		if cropsFolder and part:IsDescendantOf(cropsFolder) then
			return false, gy, cx, cz
		end
		if buildFolder and part:IsDescendantOf(buildFolder) then
			return false, gy, cx, cz
		end
	end

	return true, gy, cx, cz
end

local function checkLocalCropCellValid(
	gx: number,
	gz: number,
	footprint: number,
	requiresSoil: boolean
): (boolean, number)
	local cx, cz = GridMath.CellToWorldCenter(
		gx,
		gz,
		GridConfig.CellSize,
		footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	if not isInRange(cx, cz, GridConfig.MaxInteractionDistance) then
		return false, 22
	end
	local halfSpan = (footprint * GridConfig.CellSize) * 0.5
	if GridMath.IsInsideNoBuild(cx, cz, halfSpan, GridConfig.NoBuildZones) then
		return false, 22
	end

	local tParams = RaycastParams.new()
	tParams.FilterType = Enum.RaycastFilterType.Include
	tParams.FilterDescendantsInstances = { Workspace.Terrain }
	local res = Workspace:Raycast(Vector3.new(cx, 120, cz), Vector3.new(0, -160, 0), tParams)
	if not res then
		return false, 22
	end
	local gy = res.Position.Y
	if not GridConfig.AllowedMaterials[res.Material.Name] then
		return false, gy
	end

	local cropsFolder = Workspace:FindFirstChild("Parcela_Cultivos")
	if requiresSoil then
		local soil = if cropsFolder then cropsFolder:FindFirstChild(`TilledSoil_{gx}_{gz}`) else nil
		return soil ~= nil, gy
	end
	return true, gy
end

local function hideGhost()
	if ghostPart then
		ghostPart.Transparency = 1
	end
	if ghostFrontMarker then
		ghostFrontMarker.Transparency = 1
	end
end

local function updateGhostPreview(uiController: any)
	local ghost = ghostPart
	local marker = ghostFrontMarker
	if not ghost or not marker then
		return
	end

	if
		uiController:IsModalOpen()
		or uiController:IsCarryingCargo()
		or not UserInputService.MouseEnabled
	then
		hideGhost()
		return
	end

	-- === EDITOR DE CASA (ZonaCasa_1, grilla fina 4x4) ===
	if uiController:GetActiveMode() == "House" then
		local subMode = uiController:GetHouseSubMode()
		local houseItemId: string? = nil

		if subMode == "Place" then
			houseItemId = uiController:GetSelectedHouseItemId()
		elseif subMode == "Move" then
			local moving = uiController:GetMovingHouseItem()
			if moving then
				local attr = moving:GetAttribute("HouseItemId")
				if typeof(attr) == "string" then
					houseItemId = attr
				end
			end
		end

		local def = if houseItemId then HouseCatalogConfig.GetById(houseItemId) else nil
		if not def then
			hideGhost()
			return
		end

		local floorLevel = uiController:GetHouseFloorLevel()
		local hitPos = getHouseFloorPositionAtScreen(getMouseScreenPos(), floorLevel)
		if not hitPos then
			hideGhost()
			return
		end

		local cellSize = HouseCatalogConfig.CellSize
		local bounds = HouseCatalogConfig.ZoneBounds
		local rotDeg = HouseMath.NormalizeRotation(uiController:GetBuildRotationDeg())
		local fpX, fpZ = HouseMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, rotDeg)
		local gx, gz = HouseMath.WorldToCell(hitPos.X, hitPos.Z, cellSize, bounds.MinX, bounds.MinZ)
		local cx, cz =
			HouseMath.CellToWorldCenter(gx, gz, fpX, fpZ, cellSize, bounds.MinX, bounds.MinZ)
		local floorBaseY = HouseMath.ComputeFloorBaseY(
			if floorLevel <= 1 then hitPos.Y else getHouseGroundY(),
			floorLevel,
			HouseCatalogConfig.FloorHeight
		)
		local gy = floorBaseY
			+ (if def.Layer == "Roof" then HouseCatalogConfig.FloorHeight + 0.42 else 0.45)

		local valid = HouseMath.IsRectInsideHouseZone(
			cx,
			cz,
			fpX * cellSize * 0.5,
			fpZ * cellSize * 0.5,
			bounds
		) and isInRange(cx, cz, HouseCatalogConfig.MaxPlacementDistance)

		local spanX = fpX * cellSize - 0.15
		local spanZ = fpZ * cellSize - 0.15
		ghost.Size = Vector3.new(spanX, 0.35, spanZ)
		ghost.CFrame = CFrame.new(cx, gy, cz)
		ghost.Color = if valid then COLOR_VALID else COLOR_INVALID
		ghost.Transparency = 0.45

		local rawW = def.FootprintX * cellSize
		local rawD = def.FootprintZ * cellSize
		local frontCF = CFrame.new(cx, gy + 0.25, cz)
			* CFrame.Angles(0, math.rad(rotDeg), 0)
			* CFrame.new(0, 0, -(rawD * 0.5 - 0.45))
		marker.Size = Vector3.new(math.max(1.4, rawW * 0.55), 0.24, 0.7)
		marker.CFrame = frontCF
		marker.Color = if valid
			then Color3.fromRGB(238, 255, 192)
			else Color3.fromRGB(255, 198, 192)
		marker.Transparency = 0.2
		return
	end

	-- === MODO CONSTRUCCIÓN (Colocar o Mover) ===
	if uiController:GetActiveMode() == "Build" then
		local subMode = uiController:GetBuildSubMode()
		local buildId: string? = nil
		local ignoreModel: Model? = nil

		if subMode == "Place" then
			buildId = uiController:GetSelectedBuildId()
		elseif subMode == "Move" then
			local moving = uiController:GetMovingStructure()
			if moving then
				ignoreModel = moving
				local attr = moving:GetAttribute("BuildId")
				if typeof(attr) == "string" then
					buildId = attr
				end
			end
		end

		local def = if buildId then BuildConfig.GetById(buildId) else nil
		if not def then
			hideGhost()
			return
		end

		local hit = raycastTerrainAtScreen(getMouseScreenPos())
		if not hit then
			hideGhost()
			return
		end

		local rotDeg = BuildMath.NormalizeRotation(uiController:GetBuildRotationDeg())
		local fpX, fpZ = BuildMath.GetRotatedFootprint(def.FootprintX, def.FootprintZ, rotDeg)
		local gx, gz = GridMath.WorldToCell(
			hit.Position.X,
			hit.Position.Z,
			GridConfig.CellSize,
			GridConfig.OriginX,
			GridConfig.OriginZ
		)

		local valid, gy, cx, cz =
			checkLocalRectValid(gx, gz, fpX, fpZ, BuildConfig.MaxPlacementDistance, ignoreModel)
		local spanX = fpX * GridConfig.CellSize - 0.3
		local spanZ = fpZ * GridConfig.CellSize - 0.3

		ghost.Size = Vector3.new(spanX, 0.45, spanZ)
		ghost.CFrame = CFrame.new(cx, gy + 0.5, cz)
		ghost.Color = if valid then COLOR_VALID else COLOR_INVALID
		ghost.Transparency = 0.48

		-- Barra frontal que indica claramente hacia dónde mira la rotación (0/90/180/270°)
		local rawW = def.FootprintX * GridConfig.CellSize
		local rawD = def.FootprintZ * GridConfig.CellSize
		local frontCF = CFrame.new(cx, gy + 0.78, cz)
			* CFrame.Angles(0, math.rad(rotDeg), 0)
			* CFrame.new(0, 0, -(rawD * 0.5 - 0.8))
		marker.Size = Vector3.new(math.max(2, rawW * 0.55), 0.3, 1.0)
		marker.CFrame = frontCF
		marker.Color = if valid
			then Color3.fromRGB(238, 255, 192)
			else Color3.fromRGB(255, 198, 192)
		marker.Transparency = 0.2
		return
	end

	-- === MODO CULTIVO (Azada / Regadera / Semillas) ===
	marker.Transparency = 1
	local toolKind = uiController:GetEquippedTool()
	local seedId = uiController:GetSelectedSeed()
	local showMode = (toolKind == "Hoe") or (toolKind == "WateringCan") or (seedId ~= nil)
	if not showMode then
		hideGhost()
		return
	end

	local hit = raycastTerrainAtScreen(getMouseScreenPos())
	if not hit then
		hideGhost()
		return
	end

	local footprint = 1
	local requiresSoil = false
	if seedId then
		local def = CropConfig.Crops[seedId]
		if def then
			footprint = def.FootprintCells
			requiresSoil = def.RequiresTilledSoil
		end
	end

	local gx, gz = GridMath.WorldToCell(
		hit.Position.X,
		hit.Position.Z,
		GridConfig.CellSize,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)
	local cx, cz = GridMath.CellToWorldCenter(
		gx,
		gz,
		GridConfig.CellSize,
		footprint,
		GridConfig.OriginX,
		GridConfig.OriginZ
	)

	local valid, gy = checkLocalCropCellValid(gx, gz, footprint, requiresSoil)
	if toolKind == "WateringCan" then
		valid = isInRange(cx, cz, GridConfig.MaxInteractionDistance)
	end

	local span = footprint * GridConfig.CellSize - 0.3
	ghost.Size = Vector3.new(span, 0.35, span)
	ghost.CFrame = CFrame.new(cx, gy + 0.55, cz)
	ghost.Color = if valid then COLOR_VALID else COLOR_INVALID
	ghost.Transparency = 0.52
end

local function handleTapAt(screenPos: Vector2, uiController: any)
	if uiController:IsModalOpen() or uiController:IsCarryingCargo() then
		return
	end

	-- === EDITOR DE CASA ===
	if uiController:GetActiveMode() == "House" then
		local subMode = uiController:GetHouseSubMode()
		if subMode == "Demolish" then
			local hHit = raycastFolderAtScreen(screenPos, "Parcela_Casa_Interior")
			if hHit and hHit.Instance then
				Net.Get("RemoveHouseItem"):FireServer(hHit.Instance)
			end
			return
		end

		if subMode == "Move" then
			local moving = uiController:GetMovingHouseItem()
			if not moving then
				local hHit = raycastFolderAtScreen(screenPos, "Parcela_Casa_Interior")
				local folder = Workspace:FindFirstChild("Parcela_Casa_Interior")
				if hHit and hHit.Instance and folder then
					local m = findModelInFolder(hHit.Instance, folder)
					if m then
						uiController:SetMovingHouseItem(m)
					end
				end
				return
			else
				local floorLevel = uiController:GetHouseFloorLevel()
				local hitPos = getHouseFloorPositionAtScreen(screenPos, floorLevel)
				if not hitPos then
					return
				end
				local bounds = HouseCatalogConfig.ZoneBounds
				local gx, gz = HouseMath.WorldToCell(
					hitPos.X,
					hitPos.Z,
					HouseCatalogConfig.CellSize,
					bounds.MinX,
					bounds.MinZ
				)
				Net.Get("MoveHouseItem")
					:FireServer(moving, gx, gz, uiController:GetBuildRotationDeg(), floorLevel)
				uiController:SetMovingHouseItem(nil)
				return
			end
		end

		local itemId = uiController:GetSelectedHouseItemId()
		if itemId then
			local floorLevel = uiController:GetHouseFloorLevel()
			local hitPos = getHouseFloorPositionAtScreen(screenPos, floorLevel)
			if not hitPos then
				return
			end
			local bounds = HouseCatalogConfig.ZoneBounds
			local gx, gz = HouseMath.WorldToCell(
				hitPos.X,
				hitPos.Z,
				HouseCatalogConfig.CellSize,
				bounds.MinX,
				bounds.MinZ
			)
			Net.Get("PlaceHouseItem")
				:FireServer(gx, gz, itemId, uiController:GetBuildRotationDeg(), floorLevel)
		end
		return
	end

	-- === MODO CONSTRUCCIÓN ===
	if uiController:GetActiveMode() == "Build" then
		local subMode = uiController:GetBuildSubMode()

		if subMode == "Demolish" then
			local bHit = raycastFolderAtScreen(screenPos, "Parcela_Construcciones")
			if bHit and bHit.Instance then
				Net.Get("RemoveStructure"):FireServer(bHit.Instance)
			end
			return
		end

		if subMode == "Move" then
			local moving = uiController:GetMovingStructure()
			if not moving then
				local bHit = raycastFolderAtScreen(screenPos, "Parcela_Construcciones")
				local folder = Workspace:FindFirstChild("Parcela_Construcciones")
				if bHit and bHit.Instance and folder then
					local m = findModelInFolder(bHit.Instance, folder)
					if m then
						uiController:SetMovingStructure(m)
					end
				end
				return
			else
				local tHit = raycastTerrainAtScreen(screenPos)
				if not tHit then
					return
				end
				local gx, gz = GridMath.WorldToCell(
					tHit.Position.X,
					tHit.Position.Z,
					GridConfig.CellSize,
					GridConfig.OriginX,
					GridConfig.OriginZ
				)
				Net.Get("MoveStructure")
					:FireServer(moving, gx, gz, uiController:GetBuildRotationDeg())
				uiController:SetMovingStructure(nil)
				return
			end
		end

		-- subMode == "Place"
		local buildId = uiController:GetSelectedBuildId()
		if buildId then
			local tHit = raycastTerrainAtScreen(screenPos)
			if not tHit then
				return
			end
			local gx, gz = GridMath.WorldToCell(
				tHit.Position.X,
				tHit.Position.Z,
				GridConfig.CellSize,
				GridConfig.OriginX,
				GridConfig.OriginZ
			)
			Net.Get("PlaceStructure")
				:FireServer(gx, gz, buildId, uiController:GetBuildRotationDeg())
		end
		return
	end

	-- === MODO CULTIVO ===
	local toolKind = uiController:GetEquippedTool()
	local seedId = uiController:GetSelectedSeed()

	if seedId or toolKind == "Hoe" or toolKind == "WateringCan" then
		local tHit = raycastTerrainAtScreen(screenPos)
		if not tHit then
			return
		end
		local gx, gz = GridMath.WorldToCell(
			tHit.Position.X,
			tHit.Position.Z,
			GridConfig.CellSize,
			GridConfig.OriginX,
			GridConfig.OriginZ
		)

		if seedId then
			Net.Get("PlantCrop"):FireServer(gx, gz, seedId)
		elseif toolKind == "Hoe" then
			Net.Get("TillSoil"):FireServer(gx, gz)
		elseif toolKind == "WateringCan" then
			Net.Get("WaterCrop"):FireServer(gx, gz)
		end
		return
	end

	local cHit = raycastFolderAtScreen(screenPos, "Parcela_Cultivos")
	if cHit and cHit.Instance then
		if toolKind == "Shovel" or toolKind == "Axe" then
			Net.Get("RemoveCropOrSoil"):FireServer(cHit.Instance)
		elseif toolKind == "Fist" or toolKind == "Scythe" then
			Net.Get("HarvestCrop"):FireServer(cHit.Instance)
		end
	end
end

function FarmController:KnitStart()
	local uiController = Knit.GetController("UIController")

	local ghost = Instance.new("Part")
	ghost.Name = "GridPlacementGhost"
	ghost.Anchored = true
	ghost.CanCollide = false
	ghost.CanQuery = false
	ghost.CanTouch = false
	ghost.CastShadow = false
	ghost.Material = Enum.Material.SmoothPlastic
	ghost.Transparency = 1
	ghost.Size = Vector3.new(GridConfig.CellSize - 0.3, 0.35, GridConfig.CellSize - 0.3)
	ghost.Parent = Workspace
	ghostPart = ghost

	local marker = Instance.new("Part")
	marker.Name = "GridPlacementFrontMarker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CastShadow = false
	marker.Material = Enum.Material.Neon
	marker.Transparency = 1
	marker.Size = Vector3.new(4, 0.3, 1)
	marker.Parent = Workspace
	ghostFrontMarker = marker

	local function watchCharacter(char: Model)
		char.ChildAdded:Connect(function(child: Instance)
			if child:IsA("Tool") then
				uiController:ClearSelectedSeed()
			end
		end)
	end
	if Players.LocalPlayer.Character then
		watchCharacter(Players.LocalPlayer.Character)
	end
	Players.LocalPlayer.CharacterAdded:Connect(watchCharacter)

	RunService.Heartbeat:Connect(function()
		updateGhostPreview(uiController)
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or uiController:IsModalOpen() then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pressStartPos = input.Position
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or uiController:IsModalOpen() then
			pressStartPos = nil
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local startPos = pressStartPos
			pressStartPos = nil
			if not startPos then
				return
			end
			if (input.Position - startPos).Magnitude > ResourceConfig.MobileTapMaxDragPixels then
				return
			end
			handleTapAt(Vector2.new(startPos.X, startPos.Y), uiController)
		end
	end)
end

return FarmController

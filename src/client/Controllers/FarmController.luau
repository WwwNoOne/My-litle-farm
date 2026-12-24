--!strict
-- Controlador de grilla libre 8x8 para cultivos: vista previa de casilla, labrar, plantar, regar,
-- cosechar y quitar. Construir en la granja y la casa vive en PlacementController.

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
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local ResourceConfig = require(Shared:WaitForChild("Config"):WaitForChild("ResourceConfig"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))

local FarmController = Knit.CreateController({
	Name = "FarmController",
})

local COLOR_VALID = Color3.fromRGB(92, 224, 118)
local COLOR_INVALID = Color3.fromRGB(232, 86, 78)

local ghostPart: Part? = nil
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

local function isInRange(cx: number, cz: number, maxDist: number): boolean
	local root = getPlayerRoot()
	if not root then
		return false
	end
	local dx = root.Position.X - cx
	local dz = root.Position.Z - cz
	return (dx * dx + dz * dz) <= (maxDist ^ 2)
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
end

local function isPlacing(uiController: any): boolean
	local mode = uiController:GetActiveMode()
	return mode == "Build" or mode == "House"
end

local function updateGhostPreview(uiController: any)
	local ghost = ghostPart
	if not ghost then
		return
	end

	if
		uiController:IsModalOpen()
		or uiController:IsCarryingCargo()
		or isPlacing(uiController)
		or not UserInputService.MouseEnabled
	then
		hideGhost()
		return
	end

	-- === MODO CULTIVO (Azada / Regadera / Semillas) ===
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
	if uiController:IsModalOpen() or uiController:IsCarryingCargo() or isPlacing(uiController) then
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

--!strict
-- Controlador de interacción directa por clic/toque en rango (PC y Teléfono) + Highlight filtrado por herramienta.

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
local ResourceConfig = require(Shared:WaitForChild("Config"):WaitForChild("ResourceConfig"))
local RepairConfig = require(Shared:WaitForChild("Config"):WaitForChild("RepairConfig"))
local InteractionRules = require(Shared:WaitForChild("Core"):WaitForChild("InteractionRules"))

local InteractionController = Knit.CreateController({
	Name = "InteractionController",
})

local pressStartPos: Vector3? = nil
local activeHighlight: Highlight? = nil

local function getPlayerRoot(): BasePart?
	local char = Players.LocalPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if hrp and hrp:IsA("BasePart") then hrp else nil
end

local function findInteractableModel(
	inst: Instance?,
	roots: { Instance },
	equippedTool: string
): Model?
	local cur = inst
	while cur do
		for _, r in ipairs(roots) do
			if cur == r then
				return nil
			end
		end
		if cur:IsA("Model") then
			local rTypeAttr = cur:GetAttribute("ResourceType")
			local rType = if typeof(rTypeAttr) == "string" then rTypeAttr else nil
			local reqAttr = cur:GetAttribute("RequiredTool")
			local reqTool = if typeof(reqAttr) == "string" then reqAttr else nil
			local isReady = cur:GetAttribute("IsReady") ~= false

			if InteractionRules.CanInteract(rType, isReady, equippedTool, reqTool) then
				return cur
			end
			return nil
		end
		cur = cur.Parent
	end
	return nil
end

local function isWithinRange(model: Model): boolean
	local root = getPlayerRoot()
	if not root then
		return false
	end
	local cf, size = model:GetBoundingBox()
	local localPos = cf:PointToObjectSpace(root.Position)
	local half = size * 0.5
	local clamped = Vector3.new(
		math.clamp(localPos.X, -half.X, half.X),
		math.clamp(localPos.Y, -half.Y, half.Y),
		math.clamp(localPos.Z, -half.Z, half.Z)
	)
	local nearestWorld = cf:PointToWorldSpace(clamped)
	local dx = root.Position.X - nearestWorld.X
	local dz = root.Position.Z - nearestWorld.Z
	local maxDist = if model:GetAttribute("ResourceType") == "RepairableStructure"
		then RepairConfig.MaxInteractionDistance
		elseif model:GetAttribute("ResourceType") == "TownShop" then 34
		elseif model:GetAttribute("ResourceType") == "TeleportSign" then 26
		elseif model:GetAttribute("ResourceType") == "LoadingTableBasket" then 28
		else ResourceConfig.InteractionMaxDistance
	return (dx * dx + dz * dz) <= (maxDist ^ 2)
end

local function collectInteractableRoots(includeCrops: boolean): { Instance }
	local roots: { Instance } = {}
	local vegFolder = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	if vegFolder then
		table.insert(roots, vegFolder)
	end
	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	if debrisFolder then
		table.insert(roots, debrisFolder)
	end
	local c2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	if c2 then
		local puentes = c2:FindFirstChild("Puentes")
		if puentes then
			table.insert(roots, puentes)
		end
		local escaleras = c2:FindFirstChild("EscalerasYRampas")
		if escaleras then
			table.insert(roots, escaleras)
		end
		local sen = c2:FindFirstChild("Senalizacion")
		if sen then
			table.insert(roots, sen)
		end
		local zc = c2:FindFirstChild("ZonaCarga")
		if zc then
			table.insert(roots, zc)
		end
	end
	local pueblo = Workspace:FindFirstChild("Pueblo_Central")
	if pueblo then
		local tiendas = pueblo:FindFirstChild("Tiendas")
		if tiendas then
			table.insert(roots, tiendas)
		end
		local tpSign = pueblo:FindFirstChild("LetreroTP_Granja_1")
		if tpSign then
			table.insert(roots, tpSign)
		end
	end
	if includeCrops then
		local cropsFolder = Workspace:FindFirstChild("Parcela_Cultivos")
		if cropsFolder then
			table.insert(roots, cropsFolder)
		end
	end
	return roots
end

local function findAnyDebrisModel(inst: Instance?, roots: { Instance }): Model?
	local cur = inst
	while cur do
		for _, r in ipairs(roots) do
			if cur == r then
				return nil
			end
		end
		if cur:IsA("Model") and cur:GetAttribute("ResourceType") == "Debris" then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

local function raycastInteractableAtScreen(
	screenPos: Vector2,
	includeCrops: boolean,
	equippedTool: string,
	allowWrongToolDebrisHint: boolean?
): Model?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end

	local roots = collectInteractableRoots(includeCrops)
	if #roots == 0 then
		return nil
	end

	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = roots

	local res = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 250, params)
	if not res or not res.Instance then
		return nil
	end

	local model = findInteractableModel(res.Instance, roots, equippedTool)
	if model and isWithinRange(model) then
		return model
	end

	if allowWrongToolDebrisHint then
		local debrisModel = findAnyDebrisModel(res.Instance, roots)
		if debrisModel and isWithinRange(debrisModel) then
			return debrisModel
		end
	end
	return nil
end

local function setHighlightTarget(target: Model?)
	local hl = activeHighlight
	if not hl then
		return
	end
	if target then
		hl.Adornee = target
		hl.Enabled = true
	else
		hl.Enabled = false
		hl.Adornee = nil
	end
end

local function spawnFlyingOrb(
	startPos: Vector3,
	color: Color3,
	size: number,
	dropFirst: boolean,
	delaySec: number,
	isNeon: boolean
)
	task.delay(delaySec, function()
		local ok, err = pcall(function()
			local orb = Instance.new("Part")
			orb.Name = "PickupOrb_VFX"
			orb.Shape = Enum.PartType.Ball
			orb.Size = Vector3.new(size, size, size)
			orb.Color = color
			orb.Material = if isNeon then Enum.Material.Neon else Enum.Material.SmoothPlastic
			orb.Anchored = true
			orb.CanCollide = false
			orb.CanQuery = false
			orb.CanTouch = false
			orb.CastShadow = false
			orb.Position = startPos
			orb.Parent = Workspace

			local pos = startPos
			if dropFirst then
				local dropDuration = 0.28
				local t = 0
				local spread = Vector3.new((math.random() - 0.5) * 4, 0, (math.random() - 0.5) * 4)
				while t < dropDuration and orb.Parent do
					local dt = RunService.Heartbeat:Wait()
					t += dt
					local a = math.min(1, t / dropDuration)
					pos = startPos + spread * a + Vector3.new(0, -4.5 * a * a, 0)
					orb.Position = pos
				end
			end

			local flyStart = pos
			local flyDuration = 0.36
			local ft = 0
			while ft < flyDuration and orb.Parent do
				local dt = RunService.Heartbeat:Wait()
				ft += dt
				local root = getPlayerRoot()
				if not root then
					break
				end
				local a = math.min(1, ft / flyDuration)
				local ease = a * a * (3 - 2 * a)
				local arc = Vector3.new(0, math.sin(a * math.pi) * 2.8, 0)
				orb.Position = flyStart:Lerp(root.Position + Vector3.new(0, 1, 0), ease) + arc
				orb.Size = Vector3.new(size, size, size) * (1 - 0.45 * ease)
			end
			orb:Destroy()
		end)
		if not ok then
			warn(`[MyLittleFarm][InteractionController] Pickup VFX failed: {tostring(err)}`)
		end
	end)
end

local activeShakes: { [Model]: boolean } = {}

local function nudgeHitModel(target: unknown)
	if typeof(target) ~= "Instance" or not target:IsA("Model") then
		return
	end
	if activeShakes[target] then
		return
	end
	activeShakes[target] = true
	task.spawn(function()
		local ok, err = pcall(function()
			local origByPart: { [BasePart]: CFrame } = {}
			for _, desc in ipairs(target:GetDescendants()) do
				if desc:IsA("BasePart") and desc.Name ~= "TapHitbox" then
					origByPart[desc] = desc.CFrame
				end
			end
			local offset =
				Vector3.new((math.random() - 0.5) * 0.45, 0.18, (math.random() - 0.5) * 0.45)
			for part, cf in pairs(origByPart) do
				if part.Parent then
					part.CFrame = cf + offset
				end
			end
			task.wait(0.06)
			for part, cf in pairs(origByPart) do
				if part.Parent then
					part.CFrame = cf
				end
			end
		end)
		activeShakes[target] = nil
		if not ok then
			warn(`[MyLittleFarm][InteractionController] Hit nudge failed: {tostring(err)}`)
		end
	end)
end

local function spawnArcToPoint(
	startPos: Vector3,
	destPos: Vector3,
	color: Color3,
	size: number,
	delaySec: number
)
	task.delay(delaySec, function()
		local ok, err = pcall(function()
			local orb = Instance.new("Part")
			orb.Name = "DepositOrb_VFX"
			orb.Shape = Enum.PartType.Ball
			orb.Size = Vector3.new(size, size, size)
			orb.Color = color
			orb.Material = Enum.Material.SmoothPlastic
			orb.Anchored = true
			orb.CanCollide = false
			orb.CanQuery = false
			orb.CanTouch = false
			orb.CastShadow = false
			orb.Position = startPos
			orb.Parent = Workspace

			local dur = 0.34
			local t = 0
			while t < dur and orb.Parent do
				local dt = RunService.Heartbeat:Wait()
				t += dt
				local a = math.min(1, t / dur)
				local ease = a * a * (3 - 2 * a)
				local arc = Vector3.new(0, math.sin(a * math.pi) * 3.4, 0)
				orb.Position = startPos:Lerp(destPos, ease) + arc
			end
			orb:Destroy()
		end)
		if not ok then
			warn(`[MyLittleFarm][InteractionController] Deposit VFX failed: {tostring(err)}`)
		end
	end)
end

local function playFeedbackJuice(payload: { [string]: any })
	local kind = payload.VisualKind
	local origin = payload.Origin
	if typeof(kind) ~= "string" or typeof(origin) ~= "Vector3" then
		return
	end

	local count = if typeof(payload.Amount) == "number" and payload.Amount > 0
		then math.min(payload.Amount, 6)
		else 1

	if kind == "Apples" then
		for i = 1, count do
			local off =
				Vector3.new((math.random() - 0.5) * 6, math.random() * 2, (math.random() - 0.5) * 6)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(224, 58, 52),
				1.5,
				true,
				(i - 1) * 0.08,
				false
			)
		end
	elseif kind == "Berries" then
		for i = 1, count do
			local off = Vector3.new((math.random() - 0.5) * 3, 1.0, (math.random() - 0.5) * 3)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(204, 64, 118),
				1.1,
				false,
				(i - 1) * 0.11,
				false
			)
		end
	elseif kind == "Magic" then
		spawnFlyingOrb(
			origin + Vector3.new(0, 1.5, 0),
			Color3.fromRGB(122, 224, 255),
			1.4,
			false,
			0,
			true
		)
	elseif kind == "Herb" then
		spawnFlyingOrb(
			origin + Vector3.new(0, 1.2, 0),
			Color3.fromRGB(152, 224, 108),
			1.2,
			false,
			0,
			false
		)
	elseif kind == "WoodFall" then
		for i = 1, count do
			local off = Vector3.new(
				(math.random() - 0.5) * 4,
				2 + math.random() * 3,
				(math.random() - 0.5) * 4
			)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(168, 118, 72),
				1.4,
				true,
				(i - 1) * 0.06,
				false
			)
		end
	elseif kind == "WoodHit" then
		nudgeHitModel(payload.Target)
		spawnFlyingOrb(
			origin + Vector3.new(0, 4, 0),
			Color3.fromRGB(196, 152, 96),
			0.9,
			true,
			0,
			false
		)
	elseif kind == "Water" then
		for i = 1, 3 do
			local off = Vector3.new((math.random() - 0.5) * 3, 1.5, (math.random() - 0.5) * 3)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(92, 186, 242),
				0.75,
				true,
				(i - 1) * 0.05,
				false
			)
		end
	elseif kind == "StoneBreak" then
		for i = 1, count do
			local off = Vector3.new(
				(math.random() - 0.5) * 4,
				1.5 + math.random() * 2,
				(math.random() - 0.5) * 4
			)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(150, 146, 142),
				1.25,
				true,
				(i - 1) * 0.06,
				false
			)
		end
	elseif kind == "StoneHit" then
		nudgeHitModel(payload.Target)
		spawnFlyingOrb(
			origin + Vector3.new(0, 2.2, 0),
			Color3.fromRGB(172, 168, 162),
			0.85,
			true,
			0,
			false
		)
	elseif kind == "Repair" then
		for i = 1, 6 do
			local off = Vector3.new(
				(math.random() - 0.5) * 8,
				2 + math.random() * 4,
				(math.random() - 0.5) * 8
			)
			spawnFlyingOrb(
				origin + off,
				Color3.fromRGB(244, 198, 76),
				1.3,
				false,
				(i - 1) * 0.07,
				true
			)
		end
	elseif kind == "DepositToBasket" then
		local dest = payload.Destination
		if typeof(dest) == "Vector3" then
			local rgb = payload.Color
			local col = if typeof(rgb) == "table"
				then Color3.fromRGB(rgb[1] or 224, rgb[2] or 80, rgb[3] or 64)
				else Color3.fromRGB(224, 58, 52)
			for i = 1, count do
				local off = Vector3.new(
					(math.random() - 0.5) * 1.4,
					math.random() * 0.8,
					(math.random() - 0.5) * 1.4
				)
				spawnArcToPoint(origin + off, dest, col, 1.0, (i - 1) * 0.07)
			end
		end
	end
end

function InteractionController:KnitStart()
	local uiController = Knit.GetController("UIController")

	-- IMPORTANTE: Parent en PlayerGui (NUNCA en Workspace) y Enabled = false por defecto,
	-- para que un Adornee nil jamás ilumine todo el mapa.
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local hl = Instance.new("Highlight")
	hl.Name = "ResourceHoverHighlight"
	hl.Enabled = false
	hl.Adornee = nil
	hl.FillColor = Color3.fromRGB(255, 248, 210)
	hl.FillTransparency = 0.85
	hl.OutlineColor = Color3.fromRGB(255, 244, 186)
	hl.OutlineTransparency = 0.2
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = playerGui
	activeHighlight = hl

	RunService.Heartbeat:Connect(function()
		if not UserInputService.MouseEnabled or uiController:IsModalOpen() then
			setHighlightTarget(nil)
			return
		end

		local mPos = UserInputService:GetMouseLocation()
		local inset = GuiService:GetGuiInset()
		local screenPos = Vector2.new(mPos.X - inset.X, mPos.Y - inset.Y)

		if uiController:GetActiveMode() == "Build" or uiController:GetActiveMode() == "House" then
			local isHouse = (uiController:GetActiveMode() == "House")
			local subMode = if isHouse
				then uiController:GetHouseSubMode()
				else uiController:GetBuildSubMode()
			local picked = if isHouse
				then uiController:GetMovingHouseItem()
				else uiController:GetMovingStructure()
			local wantHover = (subMode == "Demolish") or (subMode == "Move" and picked == nil)
			if wantHover then
				local camera = Workspace.CurrentCamera
				local folderName = if isHouse
					then "Parcela_Casa_Interior"
					else "Parcela_Construcciones"
				local bFolder = Workspace:FindFirstChild(folderName)
				if camera and bFolder then
					local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Include
					params.FilterDescendantsInstances = { bFolder }
					local res = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 280, params)
					if res and res.Instance then
						local cur: Instance? = res.Instance
						while cur and cur ~= bFolder do
							if cur:IsA("Model") then
								setHighlightTarget(cur)
								return
							end
							cur = cur.Parent
						end
					end
				end
			end
			setHighlightTarget(nil)
			return
		end

		if uiController:IsCarryingCargo() then
			local target = raycastInteractableAtScreen(screenPos, false, "Fist")
			if target then
				local rType = target:GetAttribute("ResourceType")
				if
					rType == "LoadingTableBasket"
					or rType == "TownShop"
					or rType == "TeleportSign"
				then
					setHighlightTarget(target)
					return
				end
			end
			setHighlightTarget(nil)
			return
		end

		if uiController:GetSelectedSeed() == nil then
			local target =
				raycastInteractableAtScreen(screenPos, true, uiController:GetEquippedTool())
			setHighlightTarget(target)
		else
			setHighlightTarget(nil)
		end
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
			local dragDist = (input.Position - startPos).Magnitude
			if dragDist > ResourceConfig.MobileTapMaxDragPixels then
				return
			end
			if
				uiController:GetSelectedSeed() ~= nil
				or uiController:GetActiveMode() == "Build"
				or uiController:GetActiveMode() == "House"
			then
				return
			end

			local screenPos = Vector2.new(startPos.X, startPos.Y)
			local carrying = uiController:IsCarryingCargo()
			local target = raycastInteractableAtScreen(
				screenPos,
				false,
				uiController:GetEquippedTool(),
				not carrying
			)
			if target then
				local rType = target:GetAttribute("ResourceType")
				if carrying then
					if rType == "LoadingTableBasket" then
						Net.Get("OpenLoadingTable"):FireServer()
					elseif rType == "TownShop" then
						local shopId = target:GetAttribute("ShopId")
						if typeof(shopId) == "string" then
							Net.Get("OpenShop"):FireServer(shopId)
						end
					elseif rType == "TeleportSign" then
						local dest = target:GetAttribute("TeleportTarget")
						if typeof(dest) == "string" then
							Net.Get("RequestTeleport"):FireServer(dest)
						end
					end
					return
				end

				if rType == "LoadingTableBasket" then
					Net.Get("OpenLoadingTable"):FireServer()
				elseif rType == "Debris" then
					Net.Get("CleanDebris"):FireServer(target)
				elseif rType == "RepairableStructure" then
					Net.Get("RepairStructure"):FireServer(target)
				elseif rType == "TreeStump" then
					Net.Get("RemoveTreeStump"):FireServer(target)
				elseif rType == "TownShop" then
					local shopId = target:GetAttribute("ShopId")
					if typeof(shopId) == "string" then
						Net.Get("OpenShop"):FireServer(shopId)
					end
				elseif rType == "TeleportSign" then
					local dest = target:GetAttribute("TeleportTarget")
					if typeof(dest) == "string" then
						Net.Get("RequestTeleport"):FireServer(dest)
					end
				else
					Net.Get("InteractResource"):FireServer(target)
				end
			end
		end
	end)

	Net.Get("ResourceFeedback").OnClientEvent:Connect(function(payload)
		if typeof(payload) == "table" then
			playFeedbackJuice(payload)
		end
	end)
end

return InteractionController

--!strict
-- Servicio autoritativo de Parcelas: asignación de parcela, limpieza permanente de escombros (Capa 4)
-- y reparación/desbloqueo de Puentes (Puente_1..6) y Rampas/Escaleras (Escalera_1..6).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local GameConfig = require(Shared:WaitForChild("Config"):WaitForChild("GameConfig"))
local DebrisConfig = require(Shared:WaitForChild("Config"):WaitForChild("DebrisConfig"))
local RepairConfig = require(Shared:WaitForChild("Config"):WaitForChild("RepairConfig"))
local InteractionRules = require(Shared:WaitForChild("Core"):WaitForChild("InteractionRules"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))
local TownRamps = require(script.Parent.Parent:WaitForChild("Modules"):WaitForChild("TownRamps"))

type DebrisRecord = {
	Model: Model,
	DebrisType: string,
	MaxHp: number,
	CurrentHp: number,
	Cleared: boolean,
}

type OriginalPartState = {
	Transparency: number,
	CanCollide: boolean,
}

type RepairRecord = {
	Model: Model,
	Def: RepairConfig.RepairStructureDef,
	IsRepaired: boolean,
	OriginalStates: { [BasePart]: OriginalPartState },
	OverlayFolder: Folder?,
}

local PlotService = Knit.CreateService({
	Name = "PlotService",
	Client = {},
})

local assignedPlotByPlayer: { [Player]: number } = {}
local ownerByPlotIndex: { [number]: Player } = {}
local debrisByModel: { [Model]: DebrisRecord } = {}
local repairByModel: { [Model]: RepairRecord } = {}
local lastDebrisClickByPlayer: { [Player]: number } = {}
local lastRepairClickByPlayer: { [Player]: number } = {}

----------------------------------------------------------------
-- Helpers espaciales y de construcción visual
----------------------------------------------------------------
local function distanceToModelBoundsXZ(point: Vector3, model: Model): number
	local cf, size = model:GetBoundingBox()
	local localPos = cf:PointToObjectSpace(point)
	local half = size * 0.5
	local clamped = Vector3.new(
		math.clamp(localPos.X, -half.X, half.X),
		math.clamp(localPos.Y, -half.Y, half.Y),
		math.clamp(localPos.Z, -half.Z, half.Z)
	)
	local nearestWorld = cf:PointToWorldSpace(clamped)
	local dx = point.X - nearestWorld.X
	local dz = point.Z - nearestWorld.Z
	return math.sqrt(dx * dx + dz * dz)
end

local function getPlayerRoot(player: Player): BasePart?
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if hrp and hrp:IsA("BasePart") then hrp else nil
end

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	collide: boolean,
	transparency: number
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
	p.Transparency = transparency
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function createRepairBillboard(adornee: BasePart, def: RepairConfig.RepairStructureDef)
	local gui = Instance.new("BillboardGui")
	gui.Name = "RepairInfoBillboard"
	gui.Adornee = adornee
	gui.Size = UDim2.fromOffset(230, 74)
	gui.StudsOffset = Vector3.new(0, 6.5, 0)
	gui.MaxDistance = 78
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Parent = adornee

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(250, 243, 224)
	frame.BackgroundTransparency = 0.08
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(166, 120, 74)
	stroke.Thickness = 2
	stroke.Parent = frame

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -12, 0, 24)
	title.Position = UDim2.fromOffset(6, 5)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 16
	title.TextColor3 = Color3.fromRGB(78, 52, 32)
	title.Text = `Reparar: {def.DisplayName}`
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = frame

	local zone = Instance.new("TextLabel")
	zone.Size = UDim2.new(1, -12, 0, 18)
	zone.Position = UDim2.fromOffset(6, 28)
	zone.BackgroundTransparency = 1
	zone.Font = Enum.Font.GothamMedium
	zone.TextSize = 12
	zone.TextColor3 = Color3.fromRGB(112, 92, 68)
	zone.Text = `Abre acceso a {def.ZoneLabel}`
	zone.TextTruncate = Enum.TextTruncate.AtEnd
	zone.Parent = frame

	local cost = Instance.new("TextLabel")
	cost.Size = UDim2.new(1, -12, 0, 20)
	cost.Position = UDim2.fromOffset(6, 48)
	cost.BackgroundTransparency = 1
	cost.Font = Enum.Font.GothamBold
	cost.TextSize = 13
	cost.TextColor3 = Color3.fromRGB(178, 92, 36)
	cost.Text = RepairMath.FormatCostSummary(def.CostWood, def.CostStone, def.CostCoins)
	cost.TextTruncate = Enum.TextTruncate.AtEnd
	cost.Parent = frame
end

local function buildBarricadeAtEnd(
	overlay: Folder,
	suffix: string,
	endCFrame: CFrame,
	barWidth: number,
	def: RepairConfig.RepairStructureDef
)
	local woodColor = Color3.fromRGB(146, 98, 56)
	local stripeColor = Color3.fromRGB(224, 152, 48)
	local clampedWidth = math.max(12, barWidth)

	-- Dos postes laterales + travesaño de obra estilo cozy
	makePart(
		overlay,
		`BarricadePostL_{suffix}`,
		Vector3.new(1.4, 5.2, 1.4),
		endCFrame * CFrame.new(-clampedWidth * 0.42, 2.6, 0),
		woodColor,
		Enum.Material.Wood,
		true,
		0
	)
	makePart(
		overlay,
		`BarricadePostR_{suffix}`,
		Vector3.new(1.4, 5.2, 1.4),
		endCFrame * CFrame.new(clampedWidth * 0.42, 2.6, 0),
		woodColor,
		Enum.Material.Wood,
		true,
		0
	)
	local beam = makePart(
		overlay,
		`BarricadeBeam_{suffix}`,
		Vector3.new(clampedWidth, 1.5, 0.9),
		endCFrame * CFrame.new(0, 3.6, 0),
		stripeColor,
		Enum.Material.WoodPlanks,
		true,
		0
	)
	makePart(
		overlay,
		`BarricadeBeamLow_{suffix}`,
		Vector3.new(clampedWidth, 1.1, 0.8),
		endCFrame * CFrame.new(0, 1.7, 0),
		woodColor,
		Enum.Material.WoodPlanks,
		true,
		0
	)

	-- Muro invisible alto para impedir saltar la barricada antes de reparar
	local wall = makePart(
		overlay,
		`BlockWall_{suffix}`,
		Vector3.new(clampedWidth + 3, 18, 2.2),
		endCFrame * CFrame.new(0, 9, 0),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		true,
		1
	)
	wall.CastShadow = false
	wall.CanQuery = false

	-- Hitbox táctil amplio (PC y teléfono) para hacer clic/toque cómodamente desde la orilla
	local hit = makePart(
		overlay,
		`TapHitbox_{suffix}`,
		Vector3.new(clampedWidth + 4, 10, 10),
		endCFrame * CFrame.new(0, 5, 0),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		false,
		1
	)
	hit.CastShadow = false
	hit.CanQuery = true

	createRepairBillboard(beam, def)
end

local function applyBrokenState(rec: RepairRecord)
	local model = rec.Model
	local existingOverlay = model:FindFirstChild("RepairOverlay")
	if existingOverlay then
		existingOverlay:Destroy()
	end

	-- Deja la estructura original semi-transparente y sin colisión como guía visual del puente/rampa roto
	for part in pairs(rec.OriginalStates) do
		if part.Parent then
			part.CanCollide = false
			part.Transparency = math.max(rec.OriginalStates[part].Transparency, 0.72)
		end
	end

	local overlay = Instance.new("Folder")
	overlay.Name = "RepairOverlay"
	overlay.Parent = model
	rec.OverlayFolder = overlay

	local deck = model:FindFirstChild("Deck")
		or model:FindFirstChild("Walkway")
		or model.PrimaryPart
		or model:FindFirstChildWhichIsA("BasePart")

	if deck and deck:IsA("BasePart") then
		if rec.Def.Kind == "Bridge" then
			-- En los puentes, Deck tiene sz=(14, 1.4, 90..110) con el largo sobre su eje Z local.
			local halfLen = math.max(8, deck.Size.Z * 0.5 - 3)
			local width = deck.Size.X
			local endA = deck.CFrame * CFrame.new(0, deck.Size.Y * 0.5, -halfLen)
			local endB = deck.CFrame * CFrame.new(0, deck.Size.Y * 0.5, halfLen)
			buildBarricadeAtEnd(overlay, "A", endA, width, rec.Def)
			buildBarricadeAtEnd(overlay, "B", endB, width, rec.Def)
		else
			-- En las escaleras/rampas, Walkway tiene ancho X=26 y largo inclinado Z=~60.
			-- Colocamos barricadas niveladas horizontalmente en ambos extremos (abajo y arriba).
			local halfLen = math.max(8, deck.Size.Z * 0.5 - 4)
			local width = deck.Size.X
			local pA = (deck.CFrame * CFrame.new(0, deck.Size.Y * 0.5, -halfLen)).Position
			local pB = (deck.CFrame * CFrame.new(0, deck.Size.Y * 0.5, halfLen)).Position
			local flatLook = Vector3.new(deck.CFrame.LookVector.X, 0, deck.CFrame.LookVector.Z)
			if flatLook.Magnitude < 0.01 then
				flatLook = Vector3.new(0, 0, 1)
			else
				flatLook = flatLook.Unit
			end
			local endA = CFrame.lookAt(pA, pA + flatLook)
			local endB = CFrame.lookAt(pB, pB - flatLook)
			buildBarricadeAtEnd(overlay, "Low", endA, width, rec.Def)
			buildBarricadeAtEnd(overlay, "High", endB, width, rec.Def)
		end
	end

	rec.IsRepaired = false
	model:SetAttribute("ResourceType", "RepairableStructure")
	model:SetAttribute("RepairId", rec.Def.Id)
	model:SetAttribute("IsReady", true)
end

local function applyRepairedState(rec: RepairRecord)
	if rec.OverlayFolder then
		rec.OverlayFolder:Destroy()
		rec.OverlayFolder = nil
	end
	for part, orig in pairs(rec.OriginalStates) do
		if part.Parent then
			part.Transparency = orig.Transparency
			part.CanCollide = orig.CanCollide
		end
	end
	rec.IsRepaired = true
	rec.Model:SetAttribute("IsReady", false)
end

----------------------------------------------------------------
-- Gestión de parcelas
----------------------------------------------------------------
function PlotService:GetPlotIndex(player: Player): number?
	return assignedPlotByPlayer[player]
end

function PlotService:AssignPlot(player: Player): number?
	if assignedPlotByPlayer[player] then
		return assignedPlotByPlayer[player]
	end

	for index = 1, GameConfig.MaxPlotsPerServer do
		if not ownerByPlotIndex[index] then
			ownerByPlotIndex[index] = player
			assignedPlotByPlayer[player] = index
			return index
		end
	end

	return nil
end

function PlotService:ReleasePlot(player: Player)
	local index = assignedPlotByPlayer[player]
	if index then
		ownerByPlotIndex[index] = nil
		assignedPlotByPlayer[player] = nil
	end
end

----------------------------------------------------------------
-- Limpieza permanente de escombros (Capa 4)
----------------------------------------------------------------
function PlotService:_registerDebris(model: Model)
	local dTypeAttr = model:GetAttribute("DebrisType")
	if typeof(dTypeAttr) ~= "string" then
		return
	end
	local def = DebrisConfig.Types[dTypeAttr]
	if not def then
		return
	end

	model:SetAttribute("ResourceType", "Debris")
	model:SetAttribute("RequiredTool", def.RequiredTool)
	model:SetAttribute("IsReady", true)

	local hpAttr = model:GetAttribute("MaxHp")
	local maxHp = if typeof(hpAttr) == "number" and hpAttr >= 1
		then math.floor(hpAttr)
		else def.MaxHp

	debrisByModel[model] = {
		Model = model,
		DebrisType = dTypeAttr,
		MaxHp = maxHp,
		CurrentHp = maxHp,
		Cleared = false,
	}
end

function PlotService:_handleCleanDebris(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return
	end

	local now = os.clock()
	local prev = lastDebrisClickByPlayer[player] or 0
	if now - prev < DebrisConfig.ClickCooldownSeconds then
		return
	end
	lastDebrisClickByPlayer[player] = now

	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	if not debrisFolder or not rawTarget:IsDescendantOf(debrisFolder) then
		return
	end

	local cur: Instance? = rawTarget
	local model: Model? = nil
	while cur and cur ~= debrisFolder do
		if cur:IsA("Model") and debrisByModel[cur] then
			model = cur
			break
		end
		cur = cur.Parent
	end
	if not model then
		return
	end

	local rec = debrisByModel[model]
	if not rec or rec.Cleared then
		return
	end

	local root = getPlayerRoot(player)
	if not root then
		return
	end
	if distanceToModelBoundsXZ(root.Position, model) > DebrisConfig.MaxInteractionDistance then
		return
	end

	local def = DebrisConfig.Types[rec.DebrisType]
	if not def then
		return
	end

	local DataService = Knit.GetService("DataService")
	local equippedTool = DataService:GetEquippedTool(player)
	local cf = model:GetBoundingBox()

	if not InteractionRules.CanInteract("Debris", true, equippedTool, def.RequiredTool) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = cf.Position,
			Message = `Usa {def.ToolHintName} para quitar {def.DisplayName}`,
		})
		return
	end

	local effectiveTool, isAuto =
		InteractionRules.ResolveEffectiveTool("Debris", equippedTool, def.RequiredTool)
	if isAuto then
		DataService:FlashAutoTool(player, effectiveTool, 1.05)
	end

	local MagicTreeService = Knit.GetService("MagicTreeService")
	local mods = MagicTreeService:GetModifiers(player)
	local power = 1
	if effectiveTool == "Axe" or effectiveTool == "Pickaxe" then
		power = DataService:GetToolPowerForKind(player, effectiveTool) + mods.HitPowerBonus
	end

	local remaining, cleared = RepairMath.ApplyDebrisHit(rec.CurrentHp, power)
	rec.CurrentHp = remaining

	if not cleared then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = def.HitVisualKind,
			Origin = cf.Position,
			Target = model,
			Message = `Limpiando {def.DisplayName} ({rec.MaxHp - remaining}/{rec.MaxHp})`,
		})
		return
	end

	rec.Cleared = true
	debrisByModel[model] = nil

	local profile = DataService:GetProfile(player)
	local rewardParts: { string } = {}
	local matBonus = mods.MaterialBonus
	if profile then
		profile.ClearedDebris[model.Name] = true
		if def.RewardCoins > 0 then
			profile.Coins += def.RewardCoins
			table.insert(rewardParts, `+{def.RewardCoins} M`)
		end
		if def.RewardWood > 0 then
			local wGain = def.RewardWood + matBonus
			profile.Wood += wGain
			table.insert(rewardParts, `+{wGain} Madera`)
		end
		if def.RewardStone > 0 then
			local sGain = def.RewardStone + matBonus
			profile.Stone += sGain
			table.insert(rewardParts, `+{sGain} Piedra`)
		end
		if def.RewardItemId and def.RewardItemAmount > 0 then
			local itemGain = def.RewardItemAmount
				+ (if def.RewardWood == 0 and def.RewardStone == 0 then matBonus else 0)
			profile.Inventory[def.RewardItemId] = (profile.Inventory[def.RewardItemId] or 0)
				+ itemGain
			table.insert(rewardParts, `+{itemGain} {def.RewardItemLabel or def.RewardItemId}`)
		end
		DataService:PushProfile(player)
	end
	MagicTreeService:RecordDebrisCleared(player, cf.Position + Vector3.new(0, 1.5, 0))

	local amountVisual = math.max(1, def.RewardWood + def.RewardStone + def.RewardItemAmount)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = amountVisual,
		VisualKind = def.VisualKind,
		Origin = cf.Position + Vector3.new(0, 1.2, 0),
		Message = `{def.DisplayName} limpio: {table.concat(rewardParts, " · ")}`,
	})

	model:Destroy()
end

----------------------------------------------------------------
-- Reparación y desbloqueo de Puentes y Rampas
----------------------------------------------------------------
function PlotService:_registerRepairable(model: Model)
	local def = RepairConfig.Structures[model.Name]
	if not def then
		return
	end

	local origStates: { [BasePart]: OriginalPartState } = {}
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			origStates[desc] = {
				Transparency = desc.Transparency,
				CanCollide = desc.CanCollide,
			}
		end
	end

	local rec: RepairRecord = {
		Model = model,
		Def = def,
		IsRepaired = not def.StartsBroken,
		OriginalStates = origStates,
		OverlayFolder = nil,
	}
	repairByModel[model] = rec

	if def.StartsBroken then
		applyBrokenState(rec)
	end
end

function PlotService:_handleRepairStructure(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end

	local now = os.clock()
	local prev = lastRepairClickByPlayer[player] or 0
	if now - prev < RepairConfig.ClickCooldownSeconds then
		return
	end
	lastRepairClickByPlayer[player] = now

	local c2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	if not c2 or not rawTarget:IsDescendantOf(c2) then
		return
	end

	local cur: Instance? = rawTarget
	local model: Model? = nil
	while cur and cur ~= c2 do
		if cur:IsA("Model") and repairByModel[cur] then
			model = cur
			break
		end
		cur = cur.Parent
	end
	if not model then
		return
	end

	local rec = repairByModel[model]
	if not rec or rec.IsRepaired then
		return
	end

	local root = getPlayerRoot(player)
	if not root then
		return
	end
	if distanceToModelBoundsXZ(root.Position, model) > RepairConfig.MaxInteractionDistance then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	local def = rec.Def
	local canAfford, missing = RepairMath.CanAfford(
		profile.Wood,
		profile.Stone,
		profile.Coins,
		def.CostWood,
		def.CostStone,
		def.CostCoins
	)

	local cf = model:GetBoundingBox()
	if not canAfford then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = def.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = cf.Position,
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
	profile.RepairedStructures[def.Id] = true

	applyRepairedState(rec)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = def.Id,
		Amount = 6,
		VisualKind = "Repair",
		Origin = root.Position + Vector3.new(0, 2, 0),
		Message = `¡{def.DisplayName} reparado! Acceso abierto a {def.ZoneLabel}`,
	})
end

-- Muestra reparado todo lo que el perfil ya tiene reparado.
function PlotService:ShowRepaired(profile: any)
	for _, rec in pairs(repairByModel) do
		if profile.RepairedStructures[rec.Def.Id] == true and not rec.IsRepaired then
			applyRepairedState(rec)
		end
	end
end

function PlotService:KnitStart()
	TownRamps.Build()
	-- Registrar Capa 4 (escombros permanentes)
	local debrisFolder = Workspace:FindFirstChild("Parcela_Capa4_Escombros")
	if debrisFolder then
		for _, desc in ipairs(debrisFolder:GetDescendants()) do
			if desc:IsA("Model") then
				self:_registerDebris(desc)
			end
		end
	end

	-- Registrar Puentes y Escaleras/Rampas reparables de Capa 2
	local c2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	if c2 then
		for _, folderName in ipairs({ "Puentes", "EscalerasYRampas" }) do
			local sub = c2:FindFirstChild(folderName)
			if sub then
				for _, child in ipairs(sub:GetChildren()) do
					if child:IsA("Model") then
						self:_registerRepairable(child)
					end
				end
			end
		end
	end

	Net.Get("CleanDebris").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleCleanDebris(player, target)
	end)

	Net.Get("RepairStructure").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleRepairStructure(player, target)
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		self:AssignPlot(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		self:ReleasePlot(player)
		lastDebrisClickByPlayer[player] = nil
		lastRepairClickByPlayer[player] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		self:AssignPlot(player)
	end

	-- Hidratar escombros retirados y puentes/rampas reparados desde DataService (persistencia)
	local DataService = Knit.GetService("DataService")
	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		if typeof(profile.ClearedDebris) == "table" then
			local toRemove: { Model } = {}
			for model, rec in pairs(debrisByModel) do
				if profile.ClearedDebris[model.Name] == true and not rec.Cleared then
					table.insert(toRemove, model)
				end
			end
			for _, model in ipairs(toRemove) do
				local rec = debrisByModel[model]
				if rec then
					rec.Cleared = true
					debrisByModel[model] = nil
				end
				if model.Parent then
					model:Destroy()
				end
			end
		end

		if typeof(profile.RepairedStructures) == "table" then
			self:ShowRepaired(profile)
		end
	end)
end

return PlotService

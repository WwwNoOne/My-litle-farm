--!strict
-- Servicio autoritativo de recursos renovables (Capa 3: clic/toque directo en rango, puño o herramienta).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local GridConfig = require(Shared:WaitForChild("Config"):WaitForChild("GridConfig"))
local GridMath = require(Shared:WaitForChild("Core"):WaitForChild("GridMath"))
local ResourceConfig = require(Shared:WaitForChild("Config"):WaitForChild("ResourceConfig"))
local ResourceMath = require(Shared:WaitForChild("Core"):WaitForChild("ResourceMath"))
local InteractionRules = require(Shared:WaitForChild("Core"):WaitForChild("InteractionRules"))

type NodeRecord = {
	Model: Model,
	ResourceType: string,
	RuleKey: string,
	ClearTool: string?,
	HarvestedAt: number?,
	MaxHp: number,
	CurrentHp: number,
	LastVisualStage: string,
	OriginalSizes: { [BasePart]: Vector3 },
	OriginalPositions: { [BasePart]: Vector3 },
	BaseY: number,
}

local ResourceService = Knit.CreateService({
	Name = "ResourceService",
	Client = {},
})

local nodesByModel: { [Model]: NodeRecord } = {}
local nodeList: { NodeRecord } = {}
local lastClickByPlayer: { [Player]: number } = {}

local function getPartWorldBottomY(part: BasePart): number
	local cf = part.ExtentsCFrame
	local half = part.Size * 0.5
	local extentY = math.abs(cf.RightVector.Y) * half.X
		+ math.abs(cf.UpVector.Y) * half.Y
		+ math.abs(cf.LookVector.Y) * half.Z
	return cf.Position.Y - extentY
end

local function applyChoppableVisual(rec: NodeRecord, stage: ResourceMath.TreeStage)
	local model = rec.Model
	local trunk = model:FindFirstChild("Trunk")
	local hitbox = model:FindFirstChild("TapHitbox")

	if stage == "Stump" then
		for part, origSize in pairs(rec.OriginalSizes) do
			if part == hitbox then
				-- Mantiene el TapHitbox activo sobre el tocón para poder arrancarlo con la Pala
				part.Size = Vector3.new(6.2, 4.5, 6.2)
				part.Position = Vector3.new(
					rec.OriginalPositions[part].X,
					rec.BaseY + 2.25,
					rec.OriginalPositions[part].Z
				)
				part.CanQuery = true
			elseif part == trunk then
				-- Altura del tocón 2.4 studs hundido 0.2 studs en el terreno para que nunca flote
				part.Size = Vector3.new(2.4, origSize.Y, origSize.Z)
				part.Position = Vector3.new(
					rec.OriginalPositions[part].X,
					rec.BaseY + 1.0,
					rec.OriginalPositions[part].Z
				)
				part.Transparency = 0
				part.CanCollide = true
			else
				part.Transparency = 1
				part.CanCollide = false
			end
		end
		model:SetAttribute("ResourceType", "TreeStump")
		model:SetAttribute("RequiredTool", "Shovel")
		model:SetAttribute("IsReady", true)
		return
	elseif stage == "Sprout" then
		for part, origSize in pairs(rec.OriginalSizes) do
			if part == hitbox then
				part.Size = origSize
				part.Position = rec.OriginalPositions[part]
				part.CanQuery = false
			else
				local scale = 0.35
				part.Size = origSize * scale
				local dy = (rec.OriginalPositions[part].Y - rec.BaseY) * scale
				part.Position = Vector3.new(
					rec.OriginalPositions[part].X,
					rec.BaseY + dy,
					rec.OriginalPositions[part].Z
				)
				part.Transparency = 0
				part.CanCollide = (part == trunk)
			end
		end
	elseif stage == "Young" then
		for part, origSize in pairs(rec.OriginalSizes) do
			if part == hitbox then
				part.Size = origSize
				part.Position = rec.OriginalPositions[part]
				part.CanQuery = false
			else
				local scale = 0.68
				part.Size = origSize * scale
				local dy = (rec.OriginalPositions[part].Y - rec.BaseY) * scale
				part.Position = Vector3.new(
					rec.OriginalPositions[part].X,
					rec.BaseY + dy,
					rec.OriginalPositions[part].Z
				)
				part.Transparency = 0
				part.CanCollide = (part == trunk)
			end
		end
	else
		for part, origSize in pairs(rec.OriginalSizes) do
			if part == hitbox then
				part.Size = origSize
				part.Position = rec.OriginalPositions[part]
				part.CanQuery = true
			else
				part.Size = origSize
				part.Position = rec.OriginalPositions[part]
				part.Transparency = 0
				part.CanCollide = (part == trunk)
			end
		end
	end
	model:SetAttribute("ResourceType", "ChoppableTree")
	model:SetAttribute("RequiredTool", nil)
	model:SetAttribute("IsReady", stage == "Adult")
end

local function applySimpleNodeVisual(rec: NodeRecord, ready: boolean)
	local hitbox = rec.Model:FindFirstChild("TapHitbox")
	if hitbox and hitbox:IsA("BasePart") then
		hitbox.CanQuery = ready or rec.ClearTool ~= nil
	end

	if rec.ResourceType == "FruitTree" then
		for _, child in ipairs(rec.Model:GetChildren()) do
			if child:IsA("BasePart") and string.sub(child.Name, 1, 12) == "FrutaManzana" then
				child.Transparency = if ready then 0 else 1
			end
		end
	else
		for part in pairs(rec.OriginalSizes) do
			if part ~= hitbox then
				part.Transparency = if ready then 0 else 0.85
			end
		end
	end
	rec.Model:SetAttribute("IsReady", ready)
end

local function getEffectiveRespawnSeconds(rec: NodeRecord): number
	local base = ResourceConfig.GetRespawnSeconds(rec.RuleKey)
	local MagicTreeService = Knit.GetService("MagicTreeService")
	local mods = MagicTreeService:GetModifiers(nil)
	if rec.ResourceType == "FruitTree" or rec.RuleKey == "WildBerry" then
		return base / mods.FruitRegrowSpeedMult
	elseif rec.ResourceType == "ChoppableTree" or rec.RuleKey == "MagicEssence" then
		return base / mods.TreeRegrowSpeedMult
	end
	return base
end

local function refreshNodeVisual(rec: NodeRecord, now: number)
	local respawn = getEffectiveRespawnSeconds(rec)
	if rec.ResourceType == "ChoppableTree" then
		local stage = ResourceMath.GetTreeStage(rec.HarvestedAt, now, respawn)
		if stage ~= rec.LastVisualStage then
			rec.LastVisualStage = stage
			applyChoppableVisual(rec, stage)
			if stage == "Adult" then
				rec.HarvestedAt = nil
				rec.CurrentHp = rec.MaxHp
			end
		end
	else
		local ready = ResourceMath.IsReady(rec.HarvestedAt, now, respawn)
		local stageName = if ready then "Ready" else "Empty"
		if stageName ~= rec.LastVisualStage then
			rec.LastVisualStage = stageName
			applySimpleNodeVisual(rec, ready)
			if ready then
				rec.HarvestedAt = nil
			end
		end
	end
end

local function getPlayerToolKind(player: Player): string
	local DataService = Knit.GetService("DataService")
	return DataService:GetEquippedTool(player)
end

local function findResourceModel(target: Instance, vegFolder: Instance): Model?
	local cur: Instance? = target
	while cur and cur ~= vegFolder do
		if cur:IsA("Model") and typeof(cur:GetAttribute("ResourceType")) == "string" then
			return cur
		end
		cur = cur.Parent
	end
	return nil
end

function ResourceService:_grantReward(
	player: Player,
	itemId: string,
	amount: number,
	label: string,
	visualKind: string,
	origin: Vector3,
	targetModel: Model
)
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	local msg = `+{amount} {label}`
	if itemId == "Wood" then
		profile.Wood += amount
	else
		profile.Inventory[itemId] = (profile.Inventory[itemId] or 0) + amount
	end

	DataService:PushProfile(player)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = itemId,
		Amount = amount,
		VisualKind = visualKind,
		Origin = origin,
		Target = targetModel,
		Message = msg,
	})
end

local function unregister(rec: NodeRecord)
	nodesByModel[rec.Model] = nil
	local index = table.find(nodeList, rec)
	if index then
		table.remove(nodeList, index)
	end
	rec.Model:Destroy()
end

local function clearResource(player: Player, rec: NodeRecord, position: Vector3)
	local data = Knit.GetService("DataService")
	local profile = data:GetProfile(player)
	if not profile then
		return
	end
	local tree = rec.ClearTool == "Axe"
	if tree then
		local power = data:GetToolPowerForKind(player, "Axe")
			+ Knit.GetService("MagicTreeService"):GetModifiers(player).HitPowerBonus
		local hp, felled = ResourceMath.ApplyHit(rec.CurrentHp, power)
		rec.CurrentHp = hp
		if not felled then
			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = "Wood",
				Amount = 0,
				VisualKind = "WoodHit",
				Origin = position,
				Target = rec.Model,
				Message = `Tala ({rec.MaxHp - hp}/{rec.MaxHp})`,
			})
			return
		end
	end
	profile.ClearedDebris[rec.Model.Name] = true
	local amount = if tree then ResourceConfig.Rules.ChoppableTree.YieldAmount else 1
	if tree then
		profile.Wood += amount
	else
		profile.Inventory.Fiber = (profile.Inventory.Fiber or 0) + amount
	end
	unregister(rec)
	data:PushProfile(player)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = if tree then "Wood" else "Fiber",
		Amount = amount,
		VisualKind = if tree then "WoodFall" else "Herb",
		Origin = position,
		Message = if tree
			then `Árbol retirado (+{amount} Madera)`
			else "Planta retirada (+1 Fibra)",
	})
end

function ResourceService:_handleInteract(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return
	end

	local now = os.clock()
	local last = lastClickByPlayer[player] or 0
	if now - last < ResourceConfig.ClickCooldownSeconds then
		return
	end
	lastClickByPlayer[player] = now

	local vegFolder = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	if not vegFolder or not rawTarget:IsDescendantOf(vegFolder) then
		return
	end

	local model = findResourceModel(rawTarget, vegFolder)
	if not model then
		return
	end

	local char = player.Character
	local rootPart = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not rootPart or not rootPart:IsA("BasePart") then
		return
	end

	-- El árbol es mucho mayor que los demás recursos: su servicio valida la distancia al tronco.
	if model:GetAttribute("ResourceType") == "MagicUpgradeTree" then
		Knit.GetService("MagicTreeService"):OpenForPlayer(player)
		return
	end

	local cf = model:GetBoundingBox()
	local dist = (Vector3.new(rootPart.Position.X, 0, rootPart.Position.Z) - Vector3.new(
		cf.Position.X,
		0,
		cf.Position.Z
	)).Magnitude
	if dist > ResourceConfig.InteractionMaxDistance then
		return
	end

	local rTypeAttr = model:GetAttribute("ResourceType")
	local rType = if typeof(rTypeAttr) == "string" then rTypeAttr else nil
	local reqAttr = model:GetAttribute("RequiredTool")
	local reqTool = if typeof(reqAttr) == "string" then reqAttr else nil
	local equippedTool = getPlayerToolKind(player)

	local rec = nodesByModel[model]
	if not rec then
		return
	end

	if rec.ClearTool == equippedTool then
		if
			math.abs(rootPart.Position.Y - cf.Position.Y) <= ResourceConfig.InteractionMaxDistance
		then
			clearResource(player, rec, cf.Position)
		end
		return
	end
	if rType == "Decorative" then
		return
	end

	if
		rec.RuleKey == "MagicEssence"
		and not Knit.GetService("QuestService"):IsForestAwake(player)
	then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = cf.Position,
			Message = "Un hongo enorme, y apagado",
		})
		return
	end

	local respawn = getEffectiveRespawnSeconds(rec)
	local isReady = ResourceMath.IsReady(rec.HarvestedAt, now, respawn)
	if not InteractionRules.CanInteract(rType, isReady, equippedTool, reqTool) then
		return
	end

	local rule = ResourceConfig.Rules[rec.RuleKey]
	if not rule then
		return
	end

	if rec.ResourceType == "ChoppableTree" then
		local DataService = Knit.GetService("DataService")
		local effectiveTool, isAuto =
			InteractionRules.ResolveEffectiveTool(rType, equippedTool, reqTool)
		if isAuto then
			DataService:FlashAutoTool(player, effectiveTool, 1.05)
		end

		local MagicTreeService = Knit.GetService("MagicTreeService")
		local mods = MagicTreeService:GetModifiers(player)
		local dmg = DataService:GetToolPowerForKind(player, effectiveTool) + mods.HitPowerBonus
		local remaining, felled = ResourceMath.ApplyHit(rec.CurrentHp, dmg)
		rec.CurrentHp = remaining
		if not felled then
			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = "Wood",
				Amount = 0,
				VisualKind = "WoodHit",
				Origin = cf.Position,
				Target = model,
				Message = `Tala ({rec.MaxHp - remaining}/{rec.MaxHp})`,
			})
			return
		end

		rec.HarvestedAt = now
		refreshNodeVisual(rec, now)

		-- Además de Madera, talar suelta +1 Semilla de Pino para que el jugador cree su propio bosque
		local woodGain = rule.YieldAmount + mods.MaterialBonus
		local profile = DataService:GetProfile(player)
		if profile then
			profile.Wood += woodGain
			profile.Seeds.TimberTree = (profile.Seeds.TimberTree or 0) + 1
			DataService:PushProfile(player)
		end
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = rule.ItemId,
			Amount = woodGain,
			VisualKind = "WoodFall",
			Origin = cf.Position,
			Target = model,
			Message = `+{woodGain} Madera · +1 Semilla de Pino`,
		})
		return
	end

	-- FruitTree (whole tree click) or Forageable (whole bush / herb / glowing mushroom click)
	local DataService = Knit.GetService("DataService")
	local MagicTreeService = Knit.GetService("MagicTreeService")
	local mods = MagicTreeService:GetModifiers(player)
	local effectiveTool, isAuto =
		InteractionRules.ResolveEffectiveTool(rType, equippedTool, reqTool)
	if isAuto then
		DataService:FlashAutoTool(player, effectiveTool, 0.85)
	end

	rec.HarvestedAt = now
	refreshNodeVisual(rec, now)

	local visualKind = if rec.ResourceType == "FruitTree"
		then "Apples"
		elseif rec.RuleKey == "WildBerry" then "Berries"
		elseif rec.RuleKey == "MagicEssence" then "Magic"
		else "Herb"

	local origin = if rec.ResourceType == "FruitTree"
		then cf.Position + Vector3.new(0, 3, 0)
		else cf.Position

	local finalYield = rule.YieldAmount
	if
		(rec.ResourceType == "FruitTree" or rec.RuleKey == "WildBerry")
		and mods.CropExtraYieldChance > 0
		and math.random() < mods.CropExtraYieldChance
	then
		finalYield += 1
	end

	self:_grantReward(player, rule.ItemId, finalYield, rule.DisplayName, visualKind, origin, model)
	if rec.ResourceType == "FruitTree" or rec.RuleKey == "WildBerry" then
		MagicTreeService:RecordCropHarvested(player, origin)
	end
end

local function isFixed(model: Model): boolean
	-- En CSG el pivote puede quedar descentrado respecto al pie de la planta.
	local base = model:FindFirstChild("Trunk") or model.PrimaryPart
	local pos = if base and base:IsA("BasePart")
		then base.ExtentsCFrame.Position
		else model:GetPivot().Position
	if
		model:FindFirstAncestor("ArbolMagicoYHongos")
		or GridMath.IsInsideNoBuild(pos.X, pos.Z, 0, GridConfig.NoBuildZones)
	then
		return true
	end
	local refs = Workspace:FindFirstChild("ValleEstrella_Capa1_Referencias")
	if refs then
		for _, name in
			{ "BosqueHongos_1", "EntradaMina_1", "PlayaMuelle_1", "Cantera_1", "IslaCentral_1" }
		do
			local zone = refs:FindFirstChild(name)
			if zone and zone:IsA("BasePart") then
				local v = zone.CFrame:PointToObjectSpace(pos)
				if math.abs(v.X) <= zone.Size.X / 2 and math.abs(v.Z) <= zone.Size.Z / 2 then
					return true
				end
			end
		end
	end
	return false
end

function ResourceService:_registerNode(model: Model)
	local resourceType = model:GetAttribute("ResourceType")
	if typeof(resourceType) ~= "string" then
		return
	end
	if resourceType == "MagicUpgradeTree" then
		return
	end
	local clearTool = InteractionRules.ClearTool(model.Name, isFixed(model))
	if resourceType == "Decorative" and not clearTool then
		return
	end

	local ruleKey = if resourceType == "ChoppableTree" or resourceType == "FruitTree"
		then resourceType
		else tostring(model:GetAttribute("ItemId") or "")
	if resourceType ~= "Decorative" and not ResourceConfig.Rules[ruleKey] then
		return
	end

	if clearTool then
		model:SetAttribute("ClearTool", clearTool)
		model:SetAttribute("Protected", false)
		if not model:FindFirstChild("TapHitbox") then
			local cf, size = model:GetBoundingBox()
			local hit = Instance.new("Part")
			hit.Name = "TapHitbox"
			hit.Anchored = true
			hit.CanCollide = false
			hit.CanTouch = false
			hit.CastShadow = false
			hit.Transparency = 1
			hit.Size = size:Max(Vector3.new(5, 5, 5))
			hit.CFrame = cf
			hit.Parent = model
		end
	end
	local origSizes: { [BasePart]: Vector3 } = {}
	local origPos: { [BasePart]: Vector3 } = {}
	local minY = math.huge
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			origSizes[desc] = desc.Size
			origPos[desc] = desc.Position
			if desc.Name ~= "TapHitbox" then
				local bottomY = getPartWorldBottomY(desc)
				if bottomY < minY then
					minY = bottomY
				end
			end
		end
	end

	local hpAttr = model:GetAttribute("MaxHp")
	local maxHp = if typeof(hpAttr) == "number" and hpAttr >= 1
		then math.floor(hpAttr)
		else ResourceConfig.TreeMaxHp

	local rec: NodeRecord = {
		Model = model,
		ResourceType = resourceType,
		RuleKey = ruleKey,
		ClearTool = clearTool,
		HarvestedAt = nil,
		MaxHp = maxHp,
		CurrentHp = maxHp,
		LastVisualStage = if resourceType == "ChoppableTree" then "Adult" else "Ready",
		OriginalSizes = origSizes,
		OriginalPositions = origPos,
		BaseY = if minY < math.huge then minY else 22,
	}

	model:SetAttribute("IsReady", true)
	nodesByModel[model] = rec
	table.insert(nodeList, rec)
end

function ResourceService:_handleRemoveStump(player: Player, rawTarget: unknown)
	if typeof(rawTarget) ~= "Instance" then
		return
	end
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return
	end

	local now = os.clock()
	local last = lastClickByPlayer[player] or 0
	if now - last < ResourceConfig.ClickCooldownSeconds then
		return
	end
	lastClickByPlayer[player] = now

	local DataService = Knit.GetService("DataService")
	if DataService:GetEquippedTool(player) ~= "Shovel" then
		return
	end

	local vegFolder = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	if not vegFolder or not rawTarget:IsDescendantOf(vegFolder) then
		return
	end

	local model = findResourceModel(rawTarget, vegFolder)
	if not model or model:GetAttribute("ResourceType") ~= "TreeStump" then
		return
	end

	local rec = nodesByModel[model]
	if not rec or rec.LastVisualStage ~= "Stump" then
		return
	end

	local char = player.Character
	local rootPart = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not rootPart or not rootPart:IsA("BasePart") then
		return
	end
	local cf = model:GetBoundingBox()
	local dx = rootPart.Position.X - cf.Position.X
	local dz = rootPart.Position.Z - cf.Position.Z
	if (dx * dx + dz * dz) > (ResourceConfig.InteractionMaxDistance ^ 2) then
		return
	end

	-- Quita definitivamente el tocón y libera la celda para siempre
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	profile.Wood += 2
	profile.ClearedDebris[model.Name] = true
	unregister(rec)
	DataService:PushProfile(player)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Wood",
		Amount = 2,
		VisualKind = "WoodFall",
		Origin = cf.Position,
		Message = "Tocón retirado (+2 Madera) · Espacio libre",
	})
end

function ResourceService:RegisterPlantedChoppableTree(model: Model)
	self:_registerNode(model)
end

function ResourceService:KnitStart()
	local vegFolder = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	if vegFolder then
		for _, desc in ipairs(vegFolder:GetDescendants()) do
			if
				desc:IsA("BasePart")
				and desc.Name:match("^ArbustoDecorativo_%d+$")
				and not desc.Parent:IsA("Model")
			then
				local group = Instance.new("Model")
				group.Name = desc.Name
				group:SetAttribute("ResourceType", "Decorative")
				group.Parent = desc.Parent
				desc.Parent = group
				group.PrimaryPart = desc
				self:_registerNode(group)
			elseif desc:IsA("Model") then
				self:_registerNode(desc)
			end
		end
	end

	Net.Get("InteractResource").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleInteract(player, target)
	end)

	Net.Get("RemoveTreeStump").OnServerEvent:Connect(function(player: Player, target: unknown)
		self:_handleRemoveStump(player, target)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastClickByPlayer[player] = nil
	end)

	-- Restaurar la limpieza permanente de vegetación y tocones.
	local DataService = Knit.GetService("DataService")
	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		if typeof(profile.ClearedDebris) ~= "table" then
			return
		end
		for i = #nodeList, 1, -1 do
			local rec = nodeList[i]
			if
				(rec.ClearTool or rec.ResourceType == "ChoppableTree")
				and profile.ClearedDebris[rec.Model.Name] == true
			then
				unregister(rec)
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(ResourceConfig.RegrowthTickSeconds)
			local now = os.clock()
			for _, rec in ipairs(nodeList) do
				if rec.HarvestedAt then
					refreshNodeVisual(rec, now)
				end
			end
		end
	end)
end

return ResourceService

--!strict
-- Servicio autoritativo del Árbol Mágico de Mejoras (BosqueHongos_1 — Bloque G / P1):
-- gestiona ramas de mejora permanentes (Cultivos y Restauración activas en V1; Animales V2 y Exploración P3 en vista previa),
-- validación de Esencia Mágica y monedas en servidor, hitos automáticos de esencia e iluminación progresiva de ArbolMagico_1.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local MagicTreeConfig = require(Shared:WaitForChild("Config"):WaitForChild("MagicTreeConfig"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))
local MagicTreeMath = require(Shared:WaitForChild("Core"):WaitForChild("MagicTreeMath"))

local MagicTreeService = Knit.CreateService({
	Name = "MagicTreeService",
	Client = {},
})

local lastActionByPlayer: { [Player]: number } = {}
local debrisMilestoneCounter: { [Player]: number } = {}
local harvestMilestoneCounter: { [Player]: number } = {}
local cachedTreeModel: Model? = nil
local promptConnected = false

local BRANCH_ORB_OFFSETS: { [string]: Vector3 } = {
	Cultivos = Vector3.new(-6.5, 4.5, -5.5),
	Restauracion = Vector3.new(6.5, 4.5, -5.5),
	Animales = Vector3.new(-6.5, 4.5, 5.5),
	Exploracion = Vector3.new(6.5, 4.5, 5.5),
}

-- Apagado conserva el tono de la rama, más tenue, para que el árbol nunca se vea vacío.
local function orbColor(accent: { number }, lit: boolean): Color3
	local h, s, v = Color3.fromRGB(accent[1], accent[2], accent[3]):ToHSV()
	return if lit
		then Color3.fromHSV(h, math.min(1, s * 1.15), 1)
		else Color3.fromHSV(h, s * 0.85, v * 0.8)
end

local function findMagicTreeModel(): Model?
	if cachedTreeModel and cachedTreeModel.Parent then
		return cachedTreeModel
	end
	local veg = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	if not veg then
		return nil
	end
	local sub = veg:FindFirstChild("ArbolMagicoYHongos")
	local tree = if sub then sub:FindFirstChild("ArbolMagico_1") else nil
	if not tree then
		tree = veg:FindFirstChild("ArbolMagico_1", true)
	end
	if tree and tree:IsA("Model") then
		cachedTreeModel = tree
		return tree
	end
	return nil
end

local function isPlayerNearTree(player: Player): boolean
	local tree = findMagicTreeModel()
	if not tree then
		return true
	end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end
	local cf = tree:GetBoundingBox()
	local dx = hrp.Position.X - cf.Position.X
	local dz = hrp.Position.Z - cf.Position.Z
	if (dx * dx + dz * dz) <= (MagicTreeConfig.MaxInteractionDistance ^ 2) then
		return true
	end
	-- Flora también da acceso a las mejoras desde su roca
	local flora = NPCConfig.Places.ArbolMagico
	local fx, fz = hrp.Position.X - flora.X, hrp.Position.Z - flora.Z
	return (fx * fx + fz * fz) <= (NPCConfig.LeaveDistance ^ 2)
end

local function checkCooldown(player: Player): boolean
	local now = os.clock()
	local prev = lastActionByPlayer[player] or 0
	if now - prev < MagicTreeConfig.ActionCooldownSeconds then
		return false
	end
	lastActionByPlayer[player] = now
	return true
end

function MagicTreeService:GetModifiers(player: Player?): MagicTreeMath.MagicModifiers
	local DataService = Knit.GetService("DataService")
	local targetPlayer = player
	if not targetPlayer then
		local list = Players:GetPlayers()
		targetPlayer = list[1]
	end
	if not targetPlayer then
		return MagicTreeMath.ComputeModifiers(nil, MagicTreeConfig.Nodes)
	end
	local profile = DataService:GetProfile(targetPlayer)
	if not profile then
		return MagicTreeMath.ComputeModifiers(nil, MagicTreeConfig.Nodes)
	end
	return MagicTreeMath.ComputeModifiers(profile.MagicUpgrades, MagicTreeConfig.Nodes)
end

function MagicTreeService:_refreshTreeVisuals(upgrades: { [string]: number }?)
	local ok, err = pcall(function()
		local tree = findMagicTreeModel()
		if not tree then
			return
		end

		local totalLevels = 0
		local totalMax = 0
		local treeCF, treeSize = tree:GetBoundingBox()
		local canopyCenter = treeCF.Position + Vector3.new(0, treeSize.Y * 0.22, 0)

		for _, branch in ipairs(MagicTreeConfig.Branches) do
			local cur, maxLv, frac =
				MagicTreeMath.GetBranchProgress(upgrades, branch.Id, MagicTreeConfig.Nodes)
			totalLevels += cur
			totalMax += maxLv
			tree:SetAttribute(`BranchProgress_{branch.Id}`, frac)

			local orbName = `MagicNode_{branch.Id}`
			local orb = tree:FindFirstChild(orbName)
			if not orb then
				local p = Instance.new("Part")
				p.Name = orbName
				p.Shape = Enum.PartType.Ball
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CastShadow = false
				p.Material = Enum.Material.Neon
				local offset = BRANCH_ORB_OFFSETS[branch.Id] or Vector3.new(0, 4, 0)
				p.Position = canopyCenter + offset
				p.Parent = tree
				orb = p
			end

			if orb and orb:IsA("BasePart") then
				if branch.ActiveInV1 then
					local scale = 2.4 + frac * 1.4
					orb.Size = Vector3.new(scale, scale, scale)
					orb.Color = orbColor(branch.AccentColor, cur > 0)
					orb.Transparency = if cur > 0 then 0 else 0.25
				else
					orb.Size = Vector3.new(2, 2, 2)
					orb.Color = orbColor(branch.AccentColor, false)
					orb.Transparency = 0.35
				end
			end

			-- Los frutos pequeños de la rama se encienden uno a uno con las mejoras.
			local small: { BasePart } = {}
			for _, child in ipairs(tree:GetChildren()) do
				if child:IsA("BasePart") and child:GetAttribute("Rama") == branch.Id then
					table.insert(small, child)
				end
			end
			local lit = MagicTreeMath.CountLitOrbs(frac, #small)
			for _, fruit in ipairs(small) do
				local order = fruit:GetAttribute("Orden")
				local on = typeof(order) == "number" and order <= lit
				fruit.Color = orbColor(branch.AccentColor, on)
				fruit.Transparency = if on then 0 else 0.3
			end
		end

		tree:SetAttribute("TotalUpgradeLevels", totalLevels)

		-- Escalar la luz ambiental del Árbol Mágico conforme florecen sus ramas
		local totalFrac = if totalMax > 0 then totalLevels / totalMax else 0
		for _, desc in ipairs(tree:GetDescendants()) do
			if desc:IsA("PointLight") and not desc:GetAttribute("Fija") then
				desc.Brightness = 0.45 + totalFrac * 1.1
				desc.Range = 28 + totalFrac * 24
			end
		end
	end)
	if not ok then
		warn(`[MyLittleFarm][MagicTreeService] Visual refresh failed: {tostring(err)}`)
	end
end

function MagicTreeService:_connectTreePrompt()
	if promptConnected then
		return
	end
	local tree = findMagicTreeModel()
	if not tree then
		return
	end
	for _, desc in ipairs(tree:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			promptConnected = true
			desc.ActionText = "Ver Mejoras"
			desc.ObjectText = "Árbol Mágico"
			desc.Triggered:Connect(function(player: Player)
				self:OpenForPlayer(player)
			end)
			break
		end
	end
end

function MagicTreeService:OpenForPlayer(player: Player)
	local DataService = Knit.GetService("DataService")
	if DataService:IsCarryingCargo(player) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Deja tu canasta antes de consultar el Árbol Mágico",
		})
		return
	end
	if not isPlayerNearTree(player) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Acércate más al Árbol Mágico",
		})
		return
	end
	if not Knit.GetService("QuestService"):IsForestAwake(player) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Un árbol inmenso. Parece dormido",
		})
		return
	end
	DataService:PushProfile(player)
	Net.Get("OpenMagicTree"):FireClient(player)
end

function MagicTreeService:_handlePurchase(player: Player, rawNodeId: unknown)
	if typeof(rawNodeId) ~= "string" or not checkCooldown(player) then
		return
	end
	local DataService = Knit.GetService("DataService")
	if
		DataService:IsCarryingCargo(player)
		or not Knit.GetService("QuestService"):IsForestAwake(player)
	then
		return
	end
	if not isPlayerNearTree(player) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Hint",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Acércate al Árbol Mágico para activar mejoras",
		})
		return
	end

	local node = MagicTreeConfig.GetNode(rawNodeId)
	if not node then
		return
	end
	local branch = MagicTreeConfig.GetBranch(node.Branch)
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	if typeof(profile.MagicUpgrades) ~= "table" then
		profile.MagicUpgrades = {}
	end
	local essence = profile.Inventory[MagicTreeConfig.EssenceItemId] or 0
	local canBuy, reason, tier = MagicTreeMath.CanPurchaseUpgrade(
		node,
		branch,
		profile.MagicUpgrades,
		essence,
		profile.Coins
	)

	if not canBuy or not tier then
		local msg = if reason == "BranchLocked"
			then "Esta rama mágica estará disponible en una futura actualización"
			elseif reason == "MaxLevel" then `{node.DisplayName} ya está al nivel máximo`
			elseif
				reason == "InsufficientEssence" and tier
			then `Necesitas {tier.CostEssence} Esencia Mágica (tienes {essence})`
			elseif
				reason == "InsufficientCoins" and tier
			then `Necesitas {tier.CostCoins} monedas (tienes {profile.Coins})`
			else "Aún no cumples los requisitos de esta mejora"
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = node.Id,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = msg,
		})
		return
	end

	local remainingEssence = essence - tier.CostEssence
	if remainingEssence > 0 then
		profile.Inventory[MagicTreeConfig.EssenceItemId] = remainingEssence
	else
		profile.Inventory[MagicTreeConfig.EssenceItemId] = nil
	end
	profile.Coins -= tier.CostCoins
	profile.MagicUpgrades[node.Id] = tier.Level

	self:_refreshTreeVisuals(profile.MagicUpgrades)
	DataService:PushProfile(player)

	local tree = findMagicTreeModel()
	local origin = if tree then tree:GetBoundingBox().Position else Vector3.zero
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = node.Id,
		Amount = 3,
		VisualKind = "Magic",
		Origin = origin + Vector3.new(0, 6, 0),
		Target = tree,
		Message = `Árbol Mágico: {node.DisplayName} Nv.{tier.Level} ({tier.Summary})`,
	})
end

function MagicTreeService:_awardEssence(
	player: Player,
	amount: number,
	reasonText: string,
	origin: Vector3
)
	if amount <= 0 or not Knit.GetService("QuestService"):IsForestAwake(player) then
		return
	end
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end
	profile.Inventory[MagicTreeConfig.EssenceItemId] = (
		profile.Inventory[MagicTreeConfig.EssenceItemId] or 0
	) + amount
	DataService:PushProfile(player)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = MagicTreeConfig.EssenceItemId,
		Amount = amount,
		VisualKind = "Magic",
		Origin = origin,
		Message = `+{amount} Esencia Mágica ({reasonText})`,
	})
end

function MagicTreeService:RecordDebrisCleared(player: Player, origin: Vector3)
	local count = (debrisMilestoneCounter[player] or 0) + 1
	debrisMilestoneCounter[player] = count
	if count % MagicTreeConfig.DebrisMilestoneEvery == 0 then
		self:_awardEssence(player, 1, "Hito de restauración", origin)
	end
end

function MagicTreeService:RecordCropHarvested(player: Player, origin: Vector3)
	local count = (harvestMilestoneCounter[player] or 0) + 1
	harvestMilestoneCounter[player] = count
	if count % MagicTreeConfig.HarvestMilestoneEvery == 0 then
		self:_awardEssence(player, 1, "Hito de cosecha", origin)
	end
end

function MagicTreeService:KnitStart()
	self:_connectTreePrompt()

	Net.Get("PurchaseMagicUpgrade").OnServerEvent:Connect(function(player: Player, nodeId: unknown)
		self:_handlePurchase(player, nodeId)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastActionByPlayer[player] = nil
		debrisMilestoneCounter[player] = nil
		harvestMilestoneCounter[player] = nil
	end)

	local DataService = Knit.GetService("DataService")
	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		self:_connectTreePrompt()
		self:_refreshTreeVisuals(profile.MagicUpgrades)
	end)
end

return MagicTreeService

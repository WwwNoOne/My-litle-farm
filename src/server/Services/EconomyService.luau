--!strict
-- Servicio autoritativo de Economía V1, Zona de Carga (MesaCarga_1 con Canastas),
-- Transporte en mano (1 slot bloqueado mientras llevas la canasta), Tiendas del Pueblo y TP Natural.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local ShopConfig = require(Shared:WaitForChild("Config"):WaitForChild("ShopConfig"))
local TransportConfig = require(Shared:WaitForChild("Config"):WaitForChild("TransportConfig"))
local LogisticsMath = require(Shared:WaitForChild("Core"):WaitForChild("LogisticsMath"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))

local EconomyService = Knit.CreateService({
	Name = "EconomyService",
	Client = {},
})

local lastTpByPlayer: { [Player]: number } = {}
local lastActionByPlayer: { [Player]: number } = {}

local function buildSellPriceTable(): { [string]: number }
	local prices: { [string]: number } = {}
	for cropId, def in pairs(CropConfig.Crops) do
		if def.BaseSellPrice > 0 then
			prices[cropId] = def.BaseSellPrice
		end
	end
	for itemId, price in pairs(ShopConfig.ExtraSellPrices) do
		prices[itemId] = price
	end
	return prices
end

local SELL_PRICES = buildSellPriceTable()

local function getItemColorRgb(itemId: string): { number }
	local crop = CropConfig.Crops[itemId]
	if crop then
		return crop.FruitColor or crop.PlaceholderColor
	end
	return ShopConfig.ItemColors[itemId] or { 224, 152, 62 }
end

local function getItemDisplayName(itemId: string): string
	local crop = CropConfig.Crops[itemId]
	if crop then
		return crop.DisplayName
	end
	return ShopConfig.ExtraDisplayNames[itemId] or itemId
end

local function checkCooldown(player: Player, map: { [Player]: number }, cd: number): boolean
	local now = os.clock()
	local prev = map[player] or 0
	if now - prev < cd then
		return false
	end
	map[player] = now
	return true
end

local function getLoadingTableModel(): Model?
	local c2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	local zc = if c2 then c2:FindFirstChild("ZonaCarga") else nil
	local m = if zc then zc:FindFirstChild("MesaCarga_1") else nil
	return if m and m:IsA("Model") then m else nil
end

local function getActiveTableBasketPos(): Vector3
	local mesa = getLoadingTableModel()
	if mesa then
		local b1 = mesa:FindFirstChild("CanastaMesa_1")
		if b1 and b1:IsA("Model") and b1.PrimaryPart then
			return b1.PrimaryPart.Position + Vector3.new(0, 0.8, 0)
		end
		return mesa:GetBoundingBox().Position + Vector3.new(0, 2, 0)
	end
	return Vector3.new(38, 26, 386)
end

local function isNearLoadingTable(player: Player): boolean
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end
	local targetPos = getActiveTableBasketPos()
	local dx = hrp.Position.X - targetPos.X
	local dz = hrp.Position.Z - targetPos.Z
	return (dx * dx + dz * dz) <= (28 ^ 2)
end

-- Actualiza las esferas visibles dentro de CanastaMesa_1 y el letrero de la Mesa de Carga
local function refreshLoadingTableVisuals(profile: any)
	local mesa = getLoadingTableModel()
	if not mesa then
		return
	end

	local b1 = mesa:FindFirstChild("CanastaMesa_1")
	local carrying = profile.CarryingCargo == true
	if b1 and b1:IsA("Model") then
		for _, desc in ipairs(b1:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Transparency = if carrying then 1 else 0
			end
		end
	end

	local visFolder = mesa:FindFirstChild("BasketVisualItems")
	if visFolder and visFolder:IsA("Folder") then
		visFolder:ClearAllChildren()
		if not carrying then
			local center = getActiveTableBasketPos()
			local colors: { Color3 } = {}
			for itemId, qty in pairs(profile.Cargo) do
				local rgb = getItemColorRgb(itemId)
				local col = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
				for _ = 1, math.min(qty, 12) do
					if #colors >= 12 then
						break
					end
					table.insert(colors, col)
				end
			end
			for idx, col in ipairs(colors) do
				local row = math.floor((idx - 1) / 4)
				local colIdx = (idx - 1) % 4
				local layer = math.floor(row / 2)
				local zRow = row % 2
				local orb = Instance.new("Part")
				orb.Name = `TableCargo_{idx}`
				orb.Shape = Enum.PartType.Ball
				orb.Size = Vector3.new(0.68, 0.68, 0.68)
				orb.Color = col
				orb.Material = Enum.Material.SmoothPlastic
				orb.Anchored = true
				orb.CanCollide = false
				orb.CanQuery = false
				orb.Position = center
					+ Vector3.new((colIdx - 1.5) * 0.58, layer * 0.52, (zRow - 0.5) * 0.65)
				orb.Parent = visFolder
			end
		end
	end

	local awning = mesa:FindFirstChild("AwningRoof")
	local sign = if awning then awning:FindFirstChild("LoadingSign") else nil
	local sub = if sign then sign:FindFirstChild("Sub", true) else nil
	if sub and sub:IsA("TextLabel") then
		local tier = TransportConfig.GetTier(profile.TransportTier)
		local used = LogisticsMath.GetCargoCount(profile.Cargo)
		if carrying then
			sub.Text = `En mano ({used}/{tier.Capacity}) · Clic para dejar`
		else
			sub.Text = `{tier.DisplayName}: {used}/{tier.Capacity} · Clic para cargar`
		end
	end
end

function EconomyService:IsShopEnabled(shopId: string): boolean
	local shop = ShopConfig.GetShop(shopId)
	return if shop then shop.EnabledInV1 else false
end

----------------------------------------------------------------
-- Zona de Carga: abrir menú derecho, depositar, llevar en mano, soltar
----------------------------------------------------------------
function EconomyService:_handleOpenLoadingTable(player: Player)
	if not checkCooldown(player, lastActionByPlayer, 0.2) then
		return
	end
	if not isNearLoadingTable(player) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	-- Si ya traías la canasta en mano, al tocar la mesa la depositas de vuelta y abres el menú
	if profile.CarryingCargo then
		profile.CarryingCargo = false
		DataService:SyncCarriedBasketVisual(player)
		refreshLoadingTableVisuals(profile)
		DataService:PushProfile(player)
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Basket",
			Amount = 0,
			VisualKind = "None",
			Origin = getActiveTableBasketPos(),
			Message = "Dejaste la canasta sobre la mesa de carga",
		})
	end

	Net.Get("OpenLoadingTable"):FireClient(player)
end

function EconomyService:_handleDepositToBasket(player: Player, itemId: unknown, rawQty: unknown)
	if typeof(itemId) ~= "string" then
		return
	end
	if not checkCooldown(player, lastActionByPlayer, 0.12) then
		return
	end
	if not isNearLoadingTable(player) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or profile.CarryingCargo or profile.CurrentLocation ~= "Farm" then
		return
	end

	if not SELL_PRICES[itemId] then
		return
	end

	local owned = profile.Inventory[itemId] or 0
	if owned <= 0 then
		return
	end

	local tier = TransportConfig.GetTier(profile.TransportTier)
	local req = if typeof(rawQty) == "number" then math.clamp(math.floor(rawQty), 1, owned) else 1
	local loaded = LogisticsMath.AddCargo(profile.Cargo, itemId, req, tier.Capacity)
	if loaded <= 0 then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = itemId,
			Amount = 0,
			VisualKind = "None",
			Origin = getActiveTableBasketPos(),
			Message = `{tier.DisplayName} llena ({tier.Capacity}/{tier.Capacity})`,
		})
		return
	end

	local left = owned - loaded
	profile.Inventory[itemId] = if left > 0 then left else nil

	refreshLoadingTableVisuals(profile)
	DataService:PushProfile(player)

	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local origin = if hrp and hrp:IsA("BasePart")
		then hrp.Position + Vector3.new(0, 1.5, 0)
		else getActiveTableBasketPos() + Vector3.new(0, 3, 5)
	local used = LogisticsMath.GetCargoCount(profile.Cargo)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = itemId,
		Amount = math.min(loaded, 5),
		VisualKind = "DepositToBasket",
		Origin = origin,
		Destination = getActiveTableBasketPos(),
		Color = getItemColorRgb(itemId),
		Message = `+{loaded} {getItemDisplayName(itemId)} en {tier.DisplayName} ({used}/{tier.Capacity})`,
	})
end

function EconomyService:_handlePickupBasket(player: Player)
	if not checkCooldown(player, lastActionByPlayer, 0.25) then
		return
	end
	if not isNearLoadingTable(player) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or profile.CarryingCargo then
		return
	end

	local tier = TransportConfig.GetTier(profile.TransportTier)
	local used = LogisticsMath.GetCargoCount(profile.Cargo)
	if used <= 0 then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Basket",
			Amount = 0,
			VisualKind = "None",
			Origin = getActiveTableBasketPos(),
			Message = `Deposita al menos 1 producto en tu {tier.DisplayName} antes de llevarla`,
		})
		return
	end

	profile.CarryingCargo = true
	profile.EquippedTool = "Fist"
	DataService:SyncCarriedBasketVisual(player)
	refreshLoadingTableVisuals(profile)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Basket",
		Amount = 0,
		VisualKind = "None",
		Origin = getActiveTableBasketPos(),
		Message = `Llevas tu {tier.DisplayName} ({used}/{tier.Capacity}) — Ve a Salida para ir al Mercado`,
	})
end

function EconomyService:_handlePutDownBasket(player: Player)
	if not checkCooldown(player, lastActionByPlayer, 0.25) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or not profile.CarryingCargo then
		return
	end

	if profile.CurrentLocation ~= "Farm" or not isNearLoadingTable(player) then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Basket",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Acércate a la Mesa de Carga de tu granja para soltar la canasta",
		})
		return
	end

	profile.CarryingCargo = false
	DataService:SyncCarriedBasketVisual(player)
	refreshLoadingTableVisuals(profile)
	DataService:PushProfile(player)

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Basket",
		Amount = 0,
		VisualKind = "None",
		Origin = getActiveTableBasketPos(),
		Message = "Canasta devuelta a la mesa de carga",
	})
end

----------------------------------------------------------------
-- TP Natural (conserva la canasta en mano intacta)
----------------------------------------------------------------
function EconomyService:_teleportPlayer(player: Player, destination: string)
	if destination ~= "Town" and destination ~= "Farm" then
		return
	end
	if not checkCooldown(player, lastTpByPlayer, ShopConfig.TeleportCooldownSeconds) then
		return
	end

	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not char or not hrp or not hrp:IsA("BasePart") then
		return
	end

	local targetCFrame: CFrame? = nil
	if destination == "Town" then
		local pueblo = Workspace:FindFirstChild("Pueblo_Central")
		local spawnPad = if pueblo then pueblo:FindFirstChild("PuebloSpawn_1") else nil
		if spawnPad and spawnPad:IsA("BasePart") then
			targetCFrame = CFrame.new(spawnPad.Position + Vector3.new(0, 4, 0))
				* CFrame.Angles(0, math.rad(-90), 0)
		else
			targetCFrame = CFrame.new(-975, 26, 410) * CFrame.Angles(0, math.rad(-90), 0)
		end
	else
		local salida = Workspace:FindFirstChild("Salida")
		local spawnLoc = Workspace:FindFirstChild("SpawnLocation")
		if salida and salida:IsA("BasePart") then
			targetCFrame = CFrame.new(salida.Position + Vector3.new(26, 4, 0))
				* CFrame.Angles(0, math.rad(-90), 0)
		elseif spawnLoc and spawnLoc:IsA("BasePart") then
			targetCFrame = CFrame.new(spawnLoc.Position + Vector3.new(0, 4, 0))
		else
			targetCFrame = CFrame.new(76, 26, 448)
		end
	end

	if targetCFrame then
		char:PivotTo(targetCFrame)
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if profile then
		profile.CurrentLocation = destination
		DataService:SyncCarriedBasketVisual(player)
		DataService:PushProfile(player)

		local tier = TransportConfig.GetTier(profile.TransportTier)
		local used = LogisticsMath.GetCargoCount(profile.Cargo)
		local carryInfo = if profile.CarryingCargo
			then ` ({tier.DisplayName} en mano: {used}/{tier.Capacity})`
			else ""
		local msg = if destination == "Town"
			then `Bienvenido al Pueblo Central{carryInfo}`
			else `De vuelta en tu Granja{carryInfo}`

		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Teleport",
			Amount = 0,
			VisualKind = "None",
			Origin = hrp.Position,
			Message = msg,
		})
	end
end

function EconomyService:_requestOpenShop(player: Player, shopId: string)
	local shop = ShopConfig.GetShop(shopId)
	if not shop then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Shop",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Próximamente disponible en el pueblo",
		})
		return
	end

	if not shop.EnabledInV1 then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = shopId,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = `{shop.DisplayName} ({shop.MerchantName}) — Próximamente en V2`,
		})
		return
	end

	Net.Get("OpenShop"):FireClient(player, shopId)
end

function EconomyService:_handleSellProduce(player: Player, specificItemId: unknown)
	if not checkCooldown(player, lastActionByPlayer, 0.25) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	if profile.CurrentLocation ~= "Town" then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Market",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Lleva tu canasta al Mercado del Pueblo para venderla",
		})
		return
	end

	if not profile.CarryingCargo then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Market",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "No traes tu canasta en mano. Cárgala en la Mesa de Carga de tu granja.",
		})
		return
	end

	local shop = ShopConfig.GetShop("Market")
	local mult = if shop then shop.PriceMultiplier else 1.0

	local toSell: { [string]: number } = {}
	if typeof(specificItemId) == "string" and specificItemId ~= "" then
		local qty = profile.Cargo[specificItemId] or 0
		if qty > 0 then
			toSell[specificItemId] = qty
		end
	else
		for itemId, qty in pairs(profile.Cargo) do
			if qty > 0 then
				toSell[itemId] = qty
			end
		end
	end

	local earnedCoins, soldItems = LogisticsMath.ComputeSellTotal(toSell, SELL_PRICES, mult)
	if soldItems <= 0 or earnedCoins <= 0 then
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Market",
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = "Tu canasta está vacía.",
		})
		return
	end

	for itemId in pairs(toSell) do
		profile.Cargo[itemId] = nil
	end
	profile.Coins += earnedCoins

	-- Si ya se vendió toda la carga, se libera la mano automáticamente
	if LogisticsMath.GetCargoCount(profile.Cargo) == 0 then
		profile.CarryingCargo = false
	end
	DataService:SyncCarriedBasketVisual(player)
	refreshLoadingTableVisuals(profile)
	DataService:PushProfile(player)

	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local origin = if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.zero

	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = "Coins",
		Amount = math.min(6, soldItems),
		VisualKind = "Repair",
		Origin = origin + Vector3.new(0, 2, 0),
		Message = `¡Vendiste {soldItems} productos por +{earnedCoins} monedas!`,
	})
end

function EconomyService:_handleBuyItem(
	player: Player,
	shopId: unknown,
	itemId: unknown,
	rawQty: unknown
)
	if typeof(shopId) ~= "string" or typeof(itemId) ~= "string" then
		return
	end
	if not checkCooldown(player, lastActionByPlayer, 0.2) then
		return
	end

	local shop = ShopConfig.GetShop(shopId)
	if not shop or not shop.EnabledInV1 then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or profile.CurrentLocation ~= "Town" then
		return
	end

	local qty = if typeof(rawQty) == "number" then math.clamp(math.floor(rawQty), 1, 20) else 1

	if shopId == "Nursery" then
		local cropDef = CropConfig.Crops[itemId]
		if not cropDef then
			return
		end
		local totalCost = cropDef.SeedPrice * qty
		if profile.Coins < totalCost then
			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = itemId,
				Amount = 0,
				VisualKind = "None",
				Origin = Vector3.zero,
				Message = `Necesitas {totalCost} monedas (tienes {profile.Coins})`,
			})
			return
		end
		profile.Coins -= totalCost
		profile.Seeds[itemId] = (profile.Seeds[itemId] or 0) + qty
		DataService:PushProfile(player)

		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = itemId,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = `Compraste {cropDef.SeedDisplayName} ×{qty} (-{totalCost} M)`,
		})
		return
	end

	if shopId == "Hardware" then
		local offer = ShopConfig.GetHardwareOffer(itemId)
		if not offer then
			return
		end

		if offer.Kind == "TransportUpgrade" then
			local currentTier = TransportConfig.GetTier(profile.TransportTier)
			local nextTier = TransportConfig.GetTier(offer.TargetId)
			if currentTier.Order >= nextTier.Order then
				Net.Get("ResourceFeedback"):FireClient(player, {
					ItemId = itemId,
					Amount = 0,
					VisualKind = "None",
					Origin = Vector3.zero,
					Message = `Ya cuentas con {currentTier.DisplayName} (Cap. {currentTier.Capacity})`,
				})
				return
			end

			local ok, missing = RepairMath.CanAfford(
				profile.Wood,
				profile.Stone,
				profile.Coins,
				offer.CostWood,
				offer.CostStone,
				offer.CostCoins
			)
			if not ok then
				Net.Get("ResourceFeedback"):FireClient(player, {
					ItemId = itemId,
					Amount = 0,
					VisualKind = "None",
					Origin = Vector3.zero,
					Message = `Falta: {RepairMath.FormatMissingSummary(missing)}`,
				})
				return
			end

			local nw, ns, nc = RepairMath.DeductCost(
				profile.Wood,
				profile.Stone,
				profile.Coins,
				offer.CostWood,
				offer.CostStone,
				offer.CostCoins
			)
			profile.Wood = nw
			profile.Stone = ns
			profile.Coins = nc
			profile.TransportTier = nextTier.Id
			refreshLoadingTableVisuals(profile)
			DataService:PushProfile(player)

			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = nextTier.Id,
				Amount = 4,
				VisualKind = "Repair",
				Origin = Vector3.zero,
				Message = `¡Nuevo transporte: {nextTier.DisplayName} (Capacidad {nextTier.Capacity})!`,
			})
			return
		end

		local costCoins = offer.CostCoins * qty
		if profile.Coins < costCoins then
			Net.Get("ResourceFeedback"):FireClient(player, {
				ItemId = itemId,
				Amount = 0,
				VisualKind = "None",
				Origin = Vector3.zero,
				Message = `Necesitas {costCoins} monedas (tienes {profile.Coins})`,
			})
			return
		end
		profile.Coins -= costCoins
		local grant = offer.GrantAmount * qty
		if offer.TargetId == "Wood" then
			profile.Wood += grant
		elseif offer.TargetId == "Stone" then
			profile.Stone += grant
		end
		DataService:PushProfile(player)

		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = offer.TargetId,
			Amount = 0,
			VisualKind = "None",
			Origin = Vector3.zero,
			Message = `Compraste +{grant} {if offer.TargetId == "Wood" then "Madera" else "Piedra"} (-{costCoins} M)`,
		})
	end
end

function EconomyService:_handleManageCargo(player: Player, action: unknown)
	if typeof(action) ~= "string" then
		return
	end
	if not checkCooldown(player, lastActionByPlayer, 0.2) then
		return
	end

	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile or profile.CurrentLocation ~= "Farm" or profile.CarryingCargo then
		return
	end

	if action == "UnloadAll" then
		local moved = LogisticsMath.TransferItems(profile.Cargo, profile.Inventory, 999999, nil)
		refreshLoadingTableVisuals(profile)
		DataService:PushProfile(player)
		Net.Get("ResourceFeedback"):FireClient(player, {
			ItemId = "Cargo",
			Amount = 0,
			VisualKind = "None",
			Origin = getActiveTableBasketPos(),
			Message = if moved > 0
				then `Vaciados {moved} productos de vuelta al inventario`
				else "La canasta ya está vacía",
		})
	end
end

function EconomyService:_wireTouchPortal(part: Instance?, destination: string)
	if not part or not part:IsA("BasePart") then
		return
	end
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = true
	part.Touched:Connect(function(hit: BasePart)
		local model = hit:FindFirstAncestorOfClass("Model")
		if not model then
			return
		end
		local player = Players:GetPlayerFromCharacter(model)
		if player then
			self:_teleportPlayer(player, destination)
		end
	end)
end

function EconomyService:_wireWorldPrompts()
	-- Portales automáticos por contacto (tocar el camino de salida -> TP instantáneo)
	self:_wireTouchPortal(Workspace:FindFirstChild("Tp"), "Town")

	local c2 = Workspace:FindFirstChild("Parcela_Capa2_Estructuras")
	local sen = if c2 then c2:FindFirstChild("Senalizacion") else nil
	local farmTp = if sen then sen:FindFirstChild("LetreroTP_1") else nil
	if farmTp then
		farmTp:SetAttribute("TeleportTarget", "Town")
		farmTp:SetAttribute("ResourceType", "TeleportSign")
		farmTp:SetAttribute("IsReady", true)
		for _, desc in ipairs(farmTp:GetDescendants()) do
			if desc:IsA("ProximityPrompt") then
				desc.Triggered:Connect(function(player: Player)
					self:_teleportPlayer(player, "Town")
				end)
			end
		end
	end

	local pueblo = Workspace:FindFirstChild("Pueblo_Central")
	if pueblo then
		self:_wireTouchPortal(pueblo:FindFirstChild("PortalTP_Granja_1"), "Farm")

		local townTp = pueblo:FindFirstChild("LetreroTP_Granja_1")
		if townTp then
			for _, desc in ipairs(townTp:GetDescendants()) do
				if desc:IsA("ProximityPrompt") then
					desc.Triggered:Connect(function(player: Player)
						self:_teleportPlayer(player, "Farm")
					end)
				end
			end
		end

		local tiendas = pueblo:FindFirstChild("Tiendas")
		if tiendas then
			for _, shopModel in ipairs(tiendas:GetChildren()) do
				if shopModel:IsA("Model") then
					local shopIdAttr = shopModel:GetAttribute("ShopId")
					if typeof(shopIdAttr) == "string" then
						for _, desc in ipairs(shopModel:GetDescendants()) do
							if desc:IsA("ProximityPrompt") then
								desc.Triggered:Connect(function(player: Player)
									self:_requestOpenShop(player, shopIdAttr)
								end)
							end
						end
					end
				end
			end
		end
	end
end

function EconomyService:KnitStart()
	self:_wireWorldPrompts()

	Net.Get("RequestTeleport").OnServerEvent:Connect(function(player: Player, dest: unknown)
		if typeof(dest) == "string" then
			self:_teleportPlayer(player, dest)
		end
	end)

	Net.Get("OpenShop").OnServerEvent:Connect(function(player: Player, shopId: unknown)
		if typeof(shopId) == "string" then
			self:_requestOpenShop(player, shopId)
		end
	end)

	Net.Get("OpenLoadingTable").OnServerEvent:Connect(function(player: Player)
		self:_handleOpenLoadingTable(player)
	end)

	Net.Get("DepositToBasket").OnServerEvent
		:Connect(function(player: Player, itemId: unknown, qty: unknown)
			self:_handleDepositToBasket(player, itemId, qty)
		end)

	Net.Get("PickupBasket").OnServerEvent:Connect(function(player: Player)
		self:_handlePickupBasket(player)
	end)

	Net.Get("PutDownBasket").OnServerEvent:Connect(function(player: Player)
		self:_handlePutDownBasket(player)
	end)

	Net.Get("SellProduce").OnServerEvent:Connect(function(player: Player, itemId: unknown)
		self:_handleSellProduce(player, itemId)
	end)

	Net.Get("BuyItem").OnServerEvent
		:Connect(function(player: Player, shopId: unknown, itemId: unknown, qty: unknown)
			self:_handleBuyItem(player, shopId, itemId, qty)
		end)

	Net.Get("ManageCargo").OnServerEvent:Connect(function(player: Player, action: unknown)
		self:_handleManageCargo(player, action)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		lastTpByPlayer[player] = nil
		lastActionByPlayer[player] = nil
	end)

	local DataService = Knit.GetService("DataService")
	DataService:OnProfileLoaded(function(_player: Player, profile: any)
		refreshLoadingTableVisuals(profile)
	end)
end

return EconomyService

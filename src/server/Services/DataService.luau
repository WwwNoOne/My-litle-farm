--!strict
-- Servicio autoritativo de perfiles y persistencia real con DataStoreService:
-- session locking (UpdateAsync), migración segura (SaveSchema), autosave (60s),
-- guardado al salir (PlayerRemoving) y cierre seguro (BindToClose), con degradación segura en Studio si API Services está desactivado.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local GameConfig = require(Shared:WaitForChild("Config"):WaitForChild("GameConfig"))
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local ShopConfig = require(Shared:WaitForChild("Config"):WaitForChild("ShopConfig"))
local ToolConfig = require(Shared:WaitForChild("Config"):WaitForChild("ToolConfig"))
local TransportConfig = require(Shared:WaitForChild("Config"):WaitForChild("TransportConfig"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))
local SaveSchema = require(Shared:WaitForChild("Core"):WaitForChild("SaveSchema"))
local Net = require(Shared:WaitForChild("Net"))

export type PlayerProfile = {
	SchemaVersion: number,
	Coins: number,
	Gems: number, -- solo para la casa
	GemDay: number, -- último día del valle en que la venta dio gemas
	Wood: number,
	Stone: number,
	Day: number,
	DayStamp: number, -- último día del valle ya contado (StoryCalendar)
	Level: number,
	EquippedTool: string,
	ToolLevels: { [string]: number },
	IntroCompleted: boolean,
	Inventory: { [string]: number },
	Seeds: { [string]: number },
	TransportTier: string,
	Cargo: { [string]: number },
	CarryingCargo: boolean,
	CurrentLocation: string,
	ClearedDebris: { [string]: boolean },
	RepairedStructures: { [string]: boolean },
	PlacedStructures: { [string]: SaveSchema.SavedStructure },
	HouseItems: { [string]: SaveSchema.SavedHouseItem },
	HouseWalls: { [string]: string },
	TilledSoils: { [string]: SaveSchema.SavedSoil },
	PlantedCrops: { [string]: SaveSchema.SavedCrop },
	MagicUpgrades: { [string]: number },
	NPCTalks: { [string]: number }, -- conversaciones con cada NPC
	NPCSeen: { [string]: boolean }, -- anécdotas ya contadas
	Quests: QuestMath.States,
	QuestOffers: { [string]: number }, -- propuestas abiertas y día en que aparecieron
	Keepsakes: { [string]: number }, -- recuerdos ganados en misiones
}

local DataService = Knit.CreateService({
	Name = "DataService",
	Client = {},
})

local DATASTORE_NAME = "MyLittleFarm_Profile_v1"
local AUTOSAVE_INTERVAL_SECONDS = 60
local MAX_LOAD_RETRIES = 3
local JOB_ID = if game.JobId ~= "" then game.JobId else `Studio_{os.time()}`

local store: DataStore? = nil
local storeAvailable = false
local warnedStoreUnavailable = false

local profiles: { [Player]: PlayerProfile } = {}
local loadedFromStore: { [Player]: boolean } = {}
local savingPlayer: { [Player]: boolean } = {}
local autoToolTokenByPlayer: { [Player]: number } = {}
local profileLoadedCallbacks: { (Player, PlayerProfile) -> () } = {}
local beforeSaveCallbacks: { (Player, PlayerProfile) -> () } = {}
local beforePushCallbacks: { (Player, PlayerProfile) -> () } = {}

local function getStore(): DataStore?
	if store then
		return store
	end
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)
	if ok and result then
		store = result
		storeAvailable = true
		return result
	end
	if not warnedStoreUnavailable then
		warnedStoreUnavailable = true
		warn(
			`[MyLittleFarm][DataService] DataStoreService no disponible (¿API Services desactivado en Studio?): {tostring(
				result
			)}`
		)
	end
	storeAvailable = false
	return nil
end

local function createDefaultProfile(): PlayerProfile
	local toolLevels: { [string]: number } = {}
	for _, toolId in ipairs(ToolConfig.Order) do
		toolLevels[toolId] = 1
	end

	return {
		SchemaVersion = SaveSchema.CURRENT_VERSION,
		Coins = GameConfig.StartingCoins,
		Gems = GameConfig.StartingGems,
		GemDay = 0,
		Wood = GameConfig.StartingWood,
		Stone = 0,
		Day = 1,
		DayStamp = 0,
		Level = 1,
		EquippedTool = "Fist",
		ToolLevels = toolLevels,
		IntroCompleted = false,
		Inventory = {},
		Seeds = {
			Turnip = 6,
			Carrot = 6,
			Strawberry = 4,
			Tomato = 4,
			Pumpkin = 3,
			BlueberryBush = 3,
			AppleTree = 2,
			TimberTree = 4,
		},
		TransportTier = TransportConfig.DefaultTier,
		Cargo = {},
		CarryingCargo = false,
		CurrentLocation = "Farm",
		ClearedDebris = {},
		RepairedStructures = {},
		PlacedStructures = {},
		HouseItems = {},
		HouseWalls = {},
		TilledSoils = {},
		PlantedCrops = {},
		MagicUpgrades = {},
		NPCTalks = {},
		NPCSeen = {},
		Quests = {},
		QuestOffers = {},
		Keepsakes = {},
	}
end

local function playerKey(player: Player): string
	return `MLF_Player_{player.UserId}`
end

local function loadProfileFromStore(player: Player): (PlayerProfile, boolean)
	local defaults = createDefaultProfile()
	local ds = getStore()
	if not ds then
		return defaults, false
	end

	local key = playerKey(player)
	for attempt = 1, MAX_LOAD_RETRIES do
		local lockBlocked = false
		local loadedRaw: unknown = nil
		local ok, err = pcall(function()
			ds:UpdateAsync(key, function(oldData: unknown)
				local nowUnix = os.time()
				if typeof(oldData) == "table" then
					local tbl = oldData :: { [string]: any }
					if
						not SaveSchema.CanAcquireLock(
							tbl._SessionLock,
							JOB_ID,
							nowUnix,
							SaveSchema.SESSION_LOCK_STALE_SECONDS
						)
					then
						lockBlocked = true
						return nil -- aborta escritura para no pisar otro servidor activo
					end
					loadedRaw = tbl
					tbl._SessionLock = { JobId = JOB_ID, UpdatedAt = nowUnix }
					return tbl
				else
					local fresh: { [string]: any } = createDefaultProfile() :: any
					fresh._SessionLock = { JobId = JOB_ID, UpdatedAt = nowUnix }
					loadedRaw = fresh
					return fresh
				end
			end)
		end)

		if ok and not lockBlocked then
			local sanitized = SaveSchema.SanitizeProfile(loadedRaw, defaults) :: PlayerProfile
			return sanitized, true
		end

		if not ok then
			local errStr = tostring(err)
			-- En Studio sin API Services habilitado, degradar limpiamente a memoria sin reintentar
			if string.find(errStr, "Studio access to APIs") or string.find(errStr, "403") then
				if not warnedStoreUnavailable then
					warnedStoreUnavailable = true
					warn(
						`[MyLittleFarm][DataService] Guardado en nube desactivado en Studio (activa 'Enable Studio Access to API Services' en Game Settings para probar guardado persistente).`
					)
				end
				storeAvailable = false
				return defaults, false
			end
			warn(
				`[MyLittleFarm][DataService] Error cargando perfil de {player.Name} (intento {attempt}/{MAX_LOAD_RETRIES}): {errStr}`
			)
		else
			warn(
				`[MyLittleFarm][DataService] SessionLock ocupado para {player.Name} (intento {attempt}/{MAX_LOAD_RETRIES}), reintentando...`
			)
		end

		if attempt < MAX_LOAD_RETRIES then
			task.wait(2)
		end
	end

	warn(
		`[MyLittleFarm][DataService] No se pudo cargar perfil persistente para {player.Name}; iniciando en modo seguro sin sobrescribir DataStore.`
	)
	return defaults, false
end

local function saveProfileToStore(player: Player, releaseLock: boolean): boolean
	if not loadedFromStore[player] or not storeAvailable then
		return false
	end
	-- Pruebas en Studio: workspace:SetAttribute("PruebaSinGuardar", true) durante Play protege la partida
	if RunService:IsStudio() and Workspace:GetAttribute("PruebaSinGuardar") == true then
		return false
	end
	if savingPlayer[player] then
		return false
	end

	local profile = profiles[player]
	if not profile then
		return false
	end

	local ds = getStore()
	if not ds then
		return false
	end

	savingPlayer[player] = true

	-- Sincronizar snapshots de mundo (CropService, BuildService, etc.) antes de escribir
	for _, cb in ipairs(beforeSaveCallbacks) do
		local okCb, errCb = pcall(cb, player, profile)
		if not okCb then
			warn(`[MyLittleFarm][DataService] BeforeSave callback failed: {tostring(errCb)}`)
		end
	end

	local key = playerKey(player)
	local payload: { [string]: any } = {
		SchemaVersion = SaveSchema.CURRENT_VERSION,
		Coins = profile.Coins,
		Gems = profile.Gems,
		GemDay = profile.GemDay,
		Wood = profile.Wood,
		Stone = profile.Stone,
		Day = profile.Day,
		DayStamp = profile.DayStamp,
		Level = profile.Level,
		ToolLevels = profile.ToolLevels,
		IntroCompleted = profile.IntroCompleted,
		Inventory = profile.Inventory,
		Seeds = profile.Seeds,
		TransportTier = profile.TransportTier,
		Cargo = profile.Cargo,
		CarryingCargo = profile.CarryingCargo,
		ClearedDebris = profile.ClearedDebris,
		RepairedStructures = profile.RepairedStructures,
		PlacedStructures = profile.PlacedStructures,
		HouseItems = profile.HouseItems,
		HouseWalls = profile.HouseWalls,
		TilledSoils = profile.TilledSoils,
		PlantedCrops = profile.PlantedCrops,
		MagicUpgrades = profile.MagicUpgrades,
		NPCTalks = profile.NPCTalks,
		NPCSeen = profile.NPCSeen,
		Quests = profile.Quests,
		QuestOffers = profile.QuestOffers,
		Keepsakes = profile.Keepsakes,
		SavedAtUnix = os.time(),
		_SessionLock = if releaseLock then nil else { JobId = JOB_ID, UpdatedAt = os.time() },
	}

	local ok, err = pcall(function()
		ds:UpdateAsync(key, function(oldData: unknown)
			if typeof(oldData) == "table" then
				local lock = (oldData :: { [string]: any })._SessionLock
				if
					not SaveSchema.CanAcquireLock(
						lock,
						JOB_ID,
						os.time(),
						SaveSchema.SESSION_LOCK_STALE_SECONDS
					)
				then
					return nil -- otro servidor es dueño del lock; no sobrescribir
				end
			end
			return payload
		end)
	end)

	savingPlayer[player] = nil

	if not ok then
		warn(`[MyLittleFarm][DataService] Error guardando perfil de {player.Name}: {tostring(err)}`)
		return false
	end
	return true
end

----------------------------------------------------------------
-- Herramientas físicas y Canasta en mano
----------------------------------------------------------------
local function createPlaceholderTool(def: ToolConfig.ToolDefinition): Tool
	local tool = Instance.new("Tool")
	tool.Name = def.DisplayName
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool:SetAttribute("ToolKind", def.ToolKind)
	if def.ChopPower > 0 then
		tool:SetAttribute("ChopPower", def.ChopPower)
	end
	if def.MinePower > 0 then
		tool:SetAttribute("MinePower", def.MinePower)
	end

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.55, 2.3, 0.55)
	handle.Color = Color3.fromRGB(def.Color[1], def.Color[2], def.Color[3])
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Parent = tool

	return tool
end

local function grantFixedTools(player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not backpack then
		return
	end
	local char = player.Character
	for _, toolId in ipairs(ToolConfig.Order) do
		local def = ToolConfig.Tools[toolId]
		if def then
			local exists = backpack:FindFirstChild(def.DisplayName)
				or (char and char:FindFirstChild(def.DisplayName))
			if not exists then
				createPlaceholderTool(def).Parent = backpack
			end
		end
	end
end

local function syncPhysicalEquippedTool(player: Player, toolKind: string)
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not hum then
		return
	end

	if toolKind == "Fist" then
		hum:UnequipTools()
		return
	end

	local def = ToolConfig.Tools[toolKind]
	if not def then
		return
	end

	local tool = (if char then char:FindFirstChild(def.DisplayName) else nil)
		or (if backpack then backpack:FindFirstChild(def.DisplayName) else nil)
	if tool and tool:IsA("Tool") then
		hum:EquipTool(tool)
	end
end

local function getCargoItemColor(itemId: string): Color3
	local crop = CropConfig.Crops[itemId]
	if crop then
		local c = crop.FruitColor or crop.PlaceholderColor
		return Color3.fromRGB(c[1], c[2], c[3])
	end
	local extra = ShopConfig.ItemColors[itemId]
	if extra then
		return Color3.fromRGB(extra[1], extra[2], extra[3])
	end
	return Color3.fromRGB(224, 152, 62)
end

----------------------------------------------------------------
-- API pública de DataService
----------------------------------------------------------------
function DataService:OnProfileLoaded(callback: (Player, PlayerProfile) -> ())
	table.insert(profileLoadedCallbacks, callback)
	for player, profile in pairs(profiles) do
		task.spawn(function()
			local ok, err = pcall(callback, player, profile)
			if not ok then
				warn(`[MyLittleFarm][DataService] OnProfileLoaded failed: {tostring(err)}`)
			end
		end)
	end
end

function DataService:RegisterBeforeSave(callback: (Player, PlayerProfile) -> ())
	table.insert(beforeSaveCallbacks, callback)
end

-- Se ejecuta en cada cambio, antes de enviarlo al cliente. No debe esperar ni llamar a PushProfile.
function DataService:RegisterBeforePush(callback: (Player, PlayerProfile) -> ())
	table.insert(beforePushCallbacks, callback)
end

function DataService:GetProfile(player: Player): PlayerProfile?
	return profiles[player]
end

function DataService:IsCarryingCargo(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and profile.CarryingCargo == true
end

function DataService:SyncCarriedBasketVisual(player: Player)
	local char = player.Character
	local profile = profiles[player]
	if not char or not profile then
		return
	end

	local existing = char:FindFirstChild("CanastaMano_1")
	if existing then
		existing:Destroy()
	end

	if not profile.CarryingCargo then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum:UnequipTools()
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local model = Instance.new("Model")
	model.Name = "CanastaMano_1"

	local isCrate = profile.TransportTier == "Caja"
	local isCart = profile.TransportTier == "CarritoManual"
	local sizeVec = if isCart
		then Vector3.new(3.6, 2.2, 3.0)
		elseif isCrate then Vector3.new(2.8, 1.8, 2.4)
		else Vector3.new(2.4, 1.35, 2.0)

	local body = Instance.new("Part")
	body.Name = "BasketBody"
	body.Size = sizeVec
	body.Color = if isCrate
		then Color3.fromRGB(168, 118, 72)
		elseif isCart then Color3.fromRGB(142, 96, 56)
		else Color3.fromRGB(198, 154, 88)
	body.Material = if isCrate or isCart then Enum.Material.WoodPlanks else Enum.Material.Fabric
	body.CanCollide = false
	body.CanQuery = false
	body.Massless = true
	body.CFrame = hrp.CFrame * CFrame.new(0, -0.35, -2.1)
	body.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = body
	weld.Parent = body

	local rim = Instance.new("Part")
	rim.Name = "BasketRim"
	rim.Size = Vector3.new(sizeVec.X + 0.2, 0.24, sizeVec.Z + 0.2)
	rim.Color = Color3.fromRGB(132, 88, 48)
	rim.Material = Enum.Material.Wood
	rim.CanCollide = false
	rim.CanQuery = false
	rim.Massless = true
	rim.CFrame = body.CFrame * CFrame.new(0, sizeVec.Y * 0.5, 0)
	rim.Parent = model
	local wRim = Instance.new("WeldConstraint")
	wRim.Part0 = body
	wRim.Part1 = rim
	wRim.Parent = rim

	local itemColors: { Color3 } = {}
	for itemId, qty in pairs(profile.Cargo) do
		local col = getCargoItemColor(itemId)
		for _ = 1, math.min(qty, 8) do
			if #itemColors >= 8 then
				break
			end
			table.insert(itemColors, col)
		end
	end
	for idx, col in ipairs(itemColors) do
		local gx = ((idx - 1) % 4) - 1.5
		local gz = (math.floor((idx - 1) / 4)) - 0.5
		local orb = Instance.new("Part")
		orb.Name = `CargoItem_{idx}`
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(0.62, 0.62, 0.62)
		orb.Color = col
		orb.Material = Enum.Material.SmoothPlastic
		orb.CanCollide = false
		orb.CanQuery = false
		orb.Massless = true
		orb.CFrame = body.CFrame * CFrame.new(gx * 0.45, sizeVec.Y * 0.48, gz * 0.55)
		orb.Parent = model
		local wo = Instance.new("WeldConstraint")
		wo.Part0 = body
		wo.Part1 = orb
		wo.Parent = orb
	end

	model.PrimaryPart = body
	model.Parent = char
end

function DataService:GetEquippedTool(player: Player): string
	local profile = profiles[player]
	if profile and typeof(profile.EquippedTool) == "string" then
		return profile.EquippedTool
	end
	return "Fist"
end

function DataService:GetToolPowerForKind(player: Player, toolKind: string): number
	local def = ToolConfig.Tools[toolKind]
	if not def then
		return 1
	end
	local profile = profiles[player]
	local level = if profile and profile.ToolLevels then (profile.ToolLevels[toolKind] or 1) else 1
	local base = if toolKind == "Axe"
		then def.ChopPower
		elseif toolKind == "Pickaxe" then def.MinePower
		else 1
	if base <= 0 then
		return 1
	end
	return base + math.max(0, level - 1)
end

function DataService:GetToolChopPower(player: Player): number
	return self:GetToolPowerForKind(player, "Axe")
end

function DataService:GetToolMinePower(player: Player): number
	return self:GetToolPowerForKind(player, "Pickaxe")
end

function DataService:FlashAutoTool(player: Player, toolKind: string, durationSec: number?)
	local profile = profiles[player]
	if not profile or profile.CarryingCargo then
		return
	end
	if toolKind ~= "Fist" and not ToolConfig.Tools[toolKind] then
		return
	end

	local nextToken = (autoToolTokenByPlayer[player] or 0) + 1
	autoToolTokenByPlayer[player] = nextToken

	grantFixedTools(player)
	syncPhysicalEquippedTool(player, toolKind)

	local holdTime = if typeof(durationSec) == "number" and durationSec > 0
		then durationSec
		else 1.05
	task.delay(holdTime, function()
		if autoToolTokenByPlayer[player] ~= nextToken then
			return
		end
		local currentProfile = profiles[player]
		if currentProfile then
			syncPhysicalEquippedTool(player, currentProfile.EquippedTool)
		end
	end)
end

function DataService:SetEquippedTool(player: Player, toolKind: string)
	local profile = profiles[player]
	if not profile then
		return
	end
	if profile.CarryingCargo and toolKind ~= "Fist" then
		return
	end
	if toolKind ~= "Fist" and not ToolConfig.Tools[toolKind] then
		return
	end
	autoToolTokenByPlayer[player] = (autoToolTokenByPlayer[player] or 0) + 1
	profile.EquippedTool = toolKind
	syncPhysicalEquippedTool(player, toolKind)
	self:PushProfile(player)
end

function DataService:PushProfile(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	for _, callback in ipairs(beforePushCallbacks) do
		local ok, err = pcall(callback, player, profile)
		if not ok then
			warn(`[MyLittleFarm][DataService] BeforePush callback failed: {tostring(err)}`)
		end
	end
	Net.Get("ProfileUpdated"):FireClient(player, profile)
end

function DataService:SaveNow(player: Player): boolean
	return saveProfileToStore(player, false)
end

function DataService:KnitStart()
	getStore()

	Net.Get("EquipTool").OnServerEvent:Connect(function(player: Player, toolKind: unknown)
		if typeof(toolKind) ~= "string" then
			return
		end
		self:SetEquippedTool(player, toolKind)
	end)

	local function onPlayerAdded(player: Player)
		local profile, persisted = loadProfileFromStore(player)
		if not player.Parent then
			-- Jugador salió antes de terminar la carga: liberar lock si lo adquirimos
			if persisted then
				profiles[player] = profile
				loadedFromStore[player] = true
				saveProfileToStore(player, true)
				profiles[player] = nil
				loadedFromStore[player] = nil
			end
			return
		end

		profiles[player] = profile
		loadedFromStore[player] = persisted

		player.CharacterAdded:Connect(function()
			task.defer(function()
				grantFixedTools(player)
				local p = profiles[player]
				if p then
					if p.CarryingCargo then
						self:SyncCarriedBasketVisual(player)
					else
						syncPhysicalEquippedTool(player, p.EquippedTool)
					end
				end
			end)
		end)
		if player.Character then
			task.defer(function()
				grantFixedTools(player)
				if profile.CarryingCargo then
					self:SyncCarriedBasketVisual(player)
				end
			end)
		end

		-- Hidratar servicios del mundo (escombros limpiados, puentes reparados, cultivos offline, construcciones)
		for _, cb in ipairs(profileLoadedCallbacks) do
			task.spawn(function()
				local ok, err = pcall(cb, player, profile)
				if not ok then
					warn(`[MyLittleFarm][DataService] Hydration callback failed: {tostring(err)}`)
				end
			end)
		end

		self:PushProfile(player)
		print(
			`[MyLittleFarm][DataService] Perfil cargado para {player.Name} (DataStore={tostring(
				persisted
			)}, Monedas={profile.Coins})`
		)
	end

	local function onPlayerRemoving(player: Player)
		saveProfileToStore(player, true)
		profiles[player] = nil
		loadedFromStore[player] = nil
		savingPlayer[player] = nil
		autoToolTokenByPlayer[player] = nil
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(onPlayerAdded, player)
	end

	-- Autosave periódico
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_INTERVAL_SECONDS)
			for _, player in ipairs(Players:GetPlayers()) do
				if profiles[player] and loadedFromStore[player] then
					task.spawn(saveProfileToStore, player, false)
				end
			end
		end
	end)

	-- Guardado garantizado al cerrar servidor (BindToClose)
	game:BindToClose(function()
		local activePlayers = Players:GetPlayers()
		local pending = 0
		for _, player in ipairs(activePlayers) do
			if profiles[player] and loadedFromStore[player] then
				pending += 1
				task.spawn(function()
					saveProfileToStore(player, true)
					pending -= 1
				end)
			end
		end
		local maxWait = if RunService:IsStudio() then 4 else 20
		local waited = 0
		while pending > 0 and waited < maxWait do
			task.wait(0.25)
			waited += 0.25
		end
	end)
end

return DataService

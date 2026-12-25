--!strict
-- Lógica pura de persistencia (sin APIs de Roblox, testeable en Lune):
-- validación de esquema, migración segura, session locking y cálculo de crecimiento offline.
-- Versión 2: construcciones y casa en la rejilla común de 4 studs (ver LayoutMigration).
-- Versión 3: la casa guarda cuartos enteros y el estilo de sus tramos de pared (HouseWalls).

local HouseLayout = require("./HouseLayout")
local LayoutMigration = require("./LayoutMigration")
local MagicTreeConfig = require("../Config/MagicTreeConfig")
local MagicTreeMath = require("./MagicTreeMath")
local QuestMath = require("./QuestMath")

export type SessionLock = {
	JobId: string,
	UpdatedAt: number,
}

export type SavedSoil = {
	Gx: number,
	Gz: number,
	WateredUntilUnix: number?,
}

export type SavedCrop = {
	Gx: number,
	Gz: number,
	CropId: string,
	PlantedAtUnix: number,
	IsRegrowing: boolean,
	WateredUntilUnix: number?,
}

export type SavedStructure = {
	BuildId: string,
	Gx: number,
	Gz: number,
	RotDeg: number,
}

export type SavedHouseItem = {
	ItemId: string,
	Gx: number,
	Gz: number,
	RotDeg: number,
	Level: number,
	Finish: string?,
	Free: boolean?,
}

local COINS_PER_GEM = 10 -- las piezas de casa antiguas se pagaban con monedas

local SaveSchema = {
	CURRENT_VERSION = 3,
	SESSION_LOCK_STALE_SECONDS = 180,
}

local function sanitizeNumber(val: unknown, fallback: number, minVal: number): number
	if typeof(val) ~= "number" or val ~= val or val == math.huge or val == -math.huge then
		return fallback
	end
	return math.max(minVal, math.floor(val))
end

local function sanitizeCountMap(raw: unknown): { [string]: number }
	local out: { [string]: number } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if typeof(k) == "string" and typeof(v) == "number" and v > 0 and v == v then
			out[k] = math.floor(v)
		end
	end
	return out
end

local function sanitizeBoolMap(raw: unknown): { [string]: boolean }
	local out: { [string]: boolean } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if typeof(k) == "string" and v == true then
			out[k] = true
		end
	end
	return out
end

local function sanitizeSoils(raw: unknown): { [string]: SavedSoil }
	local out: { [string]: SavedSoil } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if
			typeof(k) == "string"
			and typeof(v) == "table"
			and typeof(v.Gx) == "number"
			and typeof(v.Gz) == "number"
		then
			out[k] = {
				Gx = math.floor(v.Gx),
				Gz = math.floor(v.Gz),
				WateredUntilUnix = if typeof(v.WateredUntilUnix) == "number"
					then math.floor(v.WateredUntilUnix)
					else nil,
			}
		end
	end
	return out
end

local function sanitizeCrops(raw: unknown): { [string]: SavedCrop }
	local out: { [string]: SavedCrop } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if
			typeof(k) == "string"
			and typeof(v) == "table"
			and typeof(v.Gx) == "number"
			and typeof(v.Gz) == "number"
			and typeof(v.CropId) == "string"
			and typeof(v.PlantedAtUnix) == "number"
		then
			out[k] = {
				Gx = math.floor(v.Gx),
				Gz = math.floor(v.Gz),
				CropId = v.CropId,
				PlantedAtUnix = math.floor(v.PlantedAtUnix),
				IsRegrowing = v.IsRegrowing == true,
				WateredUntilUnix = if typeof(v.WateredUntilUnix) == "number"
					then math.floor(v.WateredUntilUnix)
					else nil,
			}
		end
	end
	return out
end

-- Posición en módulos de 4 studs; los adornos usan medios módulos.
local function sanitizeGrid(val: unknown): number?
	if typeof(val) ~= "number" or val ~= val or math.abs(val) > 100000 then
		return nil
	end
	return math.floor(val * 2 + 0.5) / 2
end

local function sanitizeStructures(raw: unknown): { [string]: SavedStructure }
	local out: { [string]: SavedStructure } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if typeof(k) == "string" and typeof(v) == "table" and typeof(v.BuildId) == "string" then
			local gx, gz = sanitizeGrid(v.Gx), sanitizeGrid(v.Gz)
			if gx and gz then
				out[k] = {
					BuildId = v.BuildId,
					Gx = gx,
					Gz = gz,
					RotDeg = sanitizeNumber(v.RotDeg, 0, -math.huge),
				}
			end
		end
	end
	return out
end

local function sanitizeHouseItems(raw: unknown): { [string]: SavedHouseItem }
	local out: { [string]: SavedHouseItem } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if typeof(k) == "string" and typeof(v) == "table" and typeof(v.ItemId) == "string" then
			local gx, gz = sanitizeGrid(v.Gx), sanitizeGrid(v.Gz)
			if gx and gz then
				out[k] = {
					ItemId = v.ItemId,
					Gx = gx,
					Gz = gz,
					RotDeg = sanitizeNumber(v.RotDeg, 0, -math.huge),
					Level = math.clamp(sanitizeNumber(v.Level, 1, 1), 1, 4),
					Finish = if table.find(HouseLayout.Finishes, v.Finish) then v.Finish else nil,
					Free = if v.Free == true then true else nil,
				}
			end
		end
	end
	return out
end

local function sanitizeHouseWalls(raw: unknown): { [string]: string }
	local out: { [string]: string } = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for k, v in pairs(raw :: { [any]: any }) do
		if
			typeof(k) == "string"
			and string.match(k, "^%d:[VH]:%-?%d+,%-?%d+$")
			and (table.find(HouseLayout.WallStyles, v) or table.find(HouseLayout.RailStyles, v))
		then
			out[k] = v
		end
	end
	return out
end

-- Verifica si un servidor puede adquirir el bloqueo de sesión (evita doble carga / duping).
function SaveSchema.CanAcquireLock(
	existingLock: unknown,
	currentJobId: string,
	nowUnix: number,
	staleSeconds: number?
): boolean
	if existingLock == nil then
		return true
	end
	if typeof(existingLock) ~= "table" then
		return true
	end
	local lock = existingLock :: { [string]: any }
	if lock.JobId == currentJobId then
		return true
	end
	local updatedAt = if typeof(lock.UpdatedAt) == "number" then lock.UpdatedAt else 0
	local ttl = staleSeconds or SaveSchema.SESSION_LOCK_STALE_SECONDS
	return (nowUnix - updatedAt) >= ttl
end

-- Convierte un timestamp Unix guardado al marco de reloj local (os.clock) respetando tiempo offline.
function SaveSchema.UnixToClockTime(savedUnix: number, nowUnix: number, clockNow: number): number
	local elapsed = math.max(0, nowUnix - savedUnix)
	return clockNow - elapsed
end

-- Convierte un futuro deadline Unix (ej. WateredUntilUnix) a os.clock(), o nil si ya expiró.
function SaveSchema.FutureUnixToClockTime(
	deadlineUnix: number?,
	nowUnix: number,
	clockNow: number
): number?
	if not deadlineUnix then
		return nil
	end
	local remaining = deadlineUnix - nowUnix
	if remaining <= 0 then
		return nil
	end
	return clockNow + remaining
end

-- Sanitiza y migra un perfil crudo leído de DataStoreService combinándolo con los valores por defecto.
function SaveSchema.SanitizeProfile(raw: unknown, defaults: { [string]: any }): { [string]: any }
	if typeof(raw) ~= "table" then
		return defaults
	end
	local src = raw :: { [string]: any }

	local mergedToolLevels: { [string]: number } = {}
	if typeof(defaults.ToolLevels) == "table" then
		for k, v in pairs(defaults.ToolLevels) do
			mergedToolLevels[k] = v
		end
	end
	if typeof(src.ToolLevels) == "table" then
		for k, v in pairs(src.ToolLevels) do
			if typeof(k) == "string" and typeof(v) == "number" and v >= 1 then
				mergedToolLevels[k] = math.clamp(math.floor(v), 1, 5)
			end
		end
	end

	local cargo = sanitizeCountMap(src.Cargo)
	local hasCargo = false
	for _, qty in pairs(cargo) do
		if qty > 0 then
			hasCargo = true
			break
		end
	end

	-- Si el jugador tenía un perfil guardado pero sin Seeds (corrupto), no borrar su progreso; solo usar lo guardado
	local seeds = if typeof(src.Seeds) == "table"
		then sanitizeCountMap(src.Seeds)
		else sanitizeCountMap(defaults.Seeds)

	local structures = sanitizeStructures(src.PlacedStructures)
	local houseItems = sanitizeHouseItems(src.HouseItems)
	local houseWalls = sanitizeHouseWalls(src.HouseWalls)
	local refund = 0
	local version = sanitizeNumber(src.SchemaVersion, 1, 1)
	if version < 2 then
		structures = LayoutMigration.ConvertStructures(structures)
		houseItems = LayoutMigration.ConvertHouse(houseItems)
	end
	if version < 3 then
		houseItems, houseWalls, refund = LayoutMigration.ConvertRooms(houseItems)
	end

	return {
		SchemaVersion = SaveSchema.CURRENT_VERSION,
		Coins = sanitizeNumber(src.Coins, defaults.Coins or 25, 0),
		Gems = sanitizeNumber(src.Gems, defaults.Gems or 0, 0) + math.ceil(refund / COINS_PER_GEM),
		GemDay = sanitizeNumber(src.GemDay, 0, 0),
		Wood = sanitizeNumber(src.Wood, defaults.Wood or 0, 0),
		Stone = sanitizeNumber(src.Stone, defaults.Stone or 0, 0),
		Day = sanitizeNumber(src.Day, defaults.Day or 1, 1),
		DayStamp = sanitizeNumber(src.DayStamp, 0, 0),
		Level = sanitizeNumber(src.Level, defaults.Level or 1, 1),
		EquippedTool = "Fist",
		ToolLevels = mergedToolLevels,
		IntroCompleted = src.IntroCompleted == true,
		Inventory = sanitizeCountMap(src.Inventory),
		Seeds = seeds,
		TransportTier = if typeof(src.TransportTier) == "string"
				and src.TransportTier ~= ""
			then src.TransportTier
			else (defaults.TransportTier or "Canasta"),
		Cargo = cargo,
		CarryingCargo = (src.CarryingCargo == true) and hasCargo,
		CurrentLocation = "Farm", -- Siempre reaparece de forma segura en la granja
		ClearedDebris = sanitizeBoolMap(src.ClearedDebris),
		RepairedStructures = sanitizeBoolMap(src.RepairedStructures),
		PlacedStructures = structures,
		HouseItems = houseItems,
		HouseWalls = houseWalls,
		TilledSoils = sanitizeSoils(src.TilledSoils),
		PlantedCrops = sanitizeCrops(src.PlantedCrops),
		MagicUpgrades = MagicTreeMath.SanitizeUpgrades(src.MagicUpgrades, MagicTreeConfig.Nodes),
		NPCTalks = sanitizeCountMap(src.NPCTalks),
		NPCSeen = sanitizeBoolMap(src.NPCSeen),
		Quests = QuestMath.Sanitize(src.Quests),
		QuestOffers = sanitizeCountMap(src.QuestOffers),
		Keepsakes = sanitizeCountMap(src.Keepsakes),
	}
end

return SaveSchema

--!strict
-- Editor de Casa (solo dentro de ZonaCasa_1). El jugador coloca cuartos, terrazas y muebles con
-- PlacementHandler; los muros, pisos y techos se recalculan tras cada cambio (HouseLayout + HouseShell).
-- Los muebles con HouseStation quedan listos para los NPC (Mia y Lucas).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local HouseLayout = require(Shared:WaitForChild("Core"):WaitForChild("HouseLayout"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))
local Modules = script.Parent.Parent:WaitForChild("Modules")
local HouseShell = require(Modules:WaitForChild("HouseShell"))
local PlacementHandler = require(Modules:WaitForChild("PlacementHandler"))

local HouseService = Knit.CreateService({
	Name = "HouseService",
	Client = {},
})

local domain = PlacementRules.House
local handler: PlacementHandler.Handler
local styles: HouseLayout.Styles = {}
local walls: { [string]: HouseLayout.Wall } = {}
local floorSignatures: { [string]: string } = {}
local isNewHouse = false

-- Pone al día muros, huecos de piso y techo tras cualquier cambio.
local function refresh()
	walls = HouseLayout.RebuildWalls(handler.Index, styles)
	styles = HouseLayout.PruneStyles(walls, styles)
	for _, room in ipairs(HouseLayout.GetRooms(handler.Index)) do
		local signature = HouseShell.GetRoomSignature(handler.Index, room)
		if floorSignatures[room.Uid] ~= signature then
			handler:Rebuild(handler.Records[room.Uid]) -- borra la firma anterior
			floorSignatures[room.Uid] = signature
		end
	end
	HouseShell.Sync(handler.Index, walls, PlacementRules.GetGroundY(domain, 0, 0))
end

local function saveStyles(player: Player)
	local profile = Knit.GetService("DataService"):GetProfile(player)
	if profile then
		profile.HouseWalls = table.clone(styles)
	end
end

local function commit(player: Player)
	handler:_commit(player)
end

local function moveRoom(player: Player, record: PlacementHandler.Record, target: any)
	local result, plan = PlacementRules.CheckRoomMove(
		domain,
		handler.Index,
		styles,
		record.Piece,
		target,
		PlacementHandler.GetRootPosition(player)
	)
	local origin = Vector3.new(result.X, result.BaseY + 2, result.Z)
	if result.Problem or not plan then
		PlacementHandler.Notify(player, record.Def.Id, result.Problem or "No cabe ahí", origin)
		return
	end

	local defs: { [string]: PlacementRules.ItemDef } = {}
	for _, piece in ipairs(plan.Pieces) do
		local old = handler.Records[piece.Uid]
		defs[piece.Uid] = old.Def
		handler:_take(old)
	end
	styles = plan.Styles
	for i, piece in ipairs(plan.Pieces) do
		piece.BaseY = PlacementRules.ComputeBaseY(domain, handler.Index, piece, result.GroundY)
		handler:_add(defs[piece.Uid], piece, result.GroundY)
		if i == 1 then
			walls = HouseLayout.RebuildWalls(handler.Index, styles)
		end
	end
	for level = 1, HouseCatalogConfig.MaxFloorLevel do
		handler:_settle(level)
	end
	commit(player)

	local extra = if #plan.Pieces > 1 then ` con {#plan.Pieces - 1} cosas` else ""
	PlacementHandler.Notify(
		player,
		record.Def.Id,
		`Movido: {record.Def.DisplayName}{extra}`,
		origin,
		"Repair"
	)
end

local function setWall(player: Player, key: unknown, style: unknown)
	if typeof(key) ~= "string" or typeof(style) ~= "string" or not handler:_ready(player) then
		return
	end
	local wall = walls[key]
	if not wall or wall.Style == style then
		return
	end
	local problem: string? = nil
	if not PlacementRules.IsInRange(domain, PlacementHandler.GetRootPosition(player), 0, 0) then
		problem = PlacementRules.GetRangeText(domain)
	else
		local found = HouseLayout.CheckStyle(handler.Index, wall, style)
		problem = if found then PlacementRules.GetProblemText(found) else nil
	end
	if problem then
		PlacementHandler.Notify(player, "HouseWall", problem, Vector3.zero)
		return
	end
	styles[key] = style
	commit(player)
end

local function setFinish(player: Player, target: unknown, finish: unknown)
	if not table.find(HouseLayout.Finishes, finish :: any) or not handler:_ready(player) then
		return
	end
	local record = handler:_findRecord(target)
	if
		not record
		or not record.Piece.Size.Room
		or not PlacementRules.IsInRange(domain, PlacementHandler.GetRootPosition(player), 0, 0)
	then
		return
	end
	record.Piece.Finish = finish :: string
	commit(player)
end

function HouseService:KnitStart()
	HouseShell.Init()
	handler = PlacementHandler.new(domain, {
		ProfileField = "HouseItems",
		ToSaved = function(piece)
			return {
				ItemId = piece.ItemId,
				Gx = piece.Gx,
				Gz = piece.Gz,
				RotDeg = piece.RotDeg,
				Level = piece.Level,
				Finish = piece.Finish,
			}
		end,
		FromSaved = function(raw)
			return raw :: any
		end,
		BuildModel = function(_def, piece)
			return if piece.Size.Room then HouseShell.BuildRoom(handler.Index, piece) else nil
		end,
		OnPlaced = function(record)
			if record.Piece.Size.Room then
				HouseLayout.Connect(handler.Index, styles, record.Piece, true)
			end
		end,
		OnFloorsLoaded = function()
			if isNewHouse then
				for _, room in ipairs(HouseLayout.GetRooms(handler.Index)) do
					HouseLayout.Connect(handler.Index, styles, room, true)
				end
			end
			walls = HouseLayout.RebuildWalls(handler.Index, styles)
		end,
		OnRemoved = function(record)
			floorSignatures[record.Piece.Uid] = nil
		end,
		BeforeCommit = refresh,
		PlanRemove = function(room)
			return HouseLayout.PlanRemove(handler.Index, styles, room)
		end,
		MoveRoom = moveRoom,
	})

	Net.Get(domain.Remotes.Place).OnServerEvent:Connect(function(player: Player, ...)
		handler:Place(player, ...)
	end)
	Net.Get(domain.Remotes.Remove).OnServerEvent:Connect(function(player: Player, target)
		handler:Remove(player, target)
	end)
	Net.Get(domain.Remotes.Move).OnServerEvent:Connect(function(player: Player, ...)
		handler:Move(player, ...)
	end)
	Net.Get("SetHouseWall").OnServerEvent:Connect(setWall)
	Net.Get("SetRoomFinish").OnServerEvent:Connect(setFinish)
	Players.PlayerRemoving:Connect(function(player: Player)
		handler:Forget(player)
	end)

	local DataService = Knit.GetService("DataService")
	local loaded = false
	DataService:OnProfileLoaded(function(player: Player, profile: any)
		if loaded then
			return
		end
		loaded = true
		if typeof(profile.HouseWalls) == "table" then
			styles = table.clone(profile.HouseWalls)
		end
		isNewHouse = profile.HouseInitialized ~= true
		if isNewHouse then
			handler:Load(player, HouseCatalogConfig.CreateStarterHouseItems(), true)
			profile.HouseInitialized = true
		else
			handler:Load(player, profile.HouseItems)
		end
		refresh()
		saveStyles(player)
	end)
	DataService:RegisterBeforeSave(function(player: Player)
		if loaded then
			handler:Sync(player)
			saveStyles(player)
		end
	end)
end

return HouseService

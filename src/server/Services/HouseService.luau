--!strict
-- Editor de Casa (solo dentro de ZonaCasa_1). El jugador coloca cuartos, terrazas y muebles con
-- PlacementHandler; los muros, pisos y techos se recalculan tras cada cambio (HouseLayout + HouseShell).
-- Los muebles con HouseStation quedan listos para los NPC (Mia y Lucas).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local HouseCabin = require(Shared:WaitForChild("Core"):WaitForChild("HouseCabin"))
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
local owner: Player? = nil -- de quien es la casa cargada

local CABIN_CHECK_SECONDS = 1
local PORCH_OFFSET = 5 -- al lado de la puerta, sin taparla

-- Las misiones usan una ventana y una puerta reales de la casa: marco a ras de suelo que mira hacia
-- fuera. Si no hay, vale cualquier tramo exterior; sin casa se usa el lugar de NPCConfig.
local function findWall(placeId: string, style: string): CFrame?
	local default = NPCConfig.Places[placeId]
	local best: CFrame? = nil
	local bestScore = math.huge
	for _, wall in pairs(walls) do
		if wall.Level == 1 and wall.Kind == "Muro" and (wall.OutX ~= 0 or wall.OutZ ~= 0) then
			local position = PlacementRules.GetCFrame(domain, HouseLayout.WallPiece(wall)).Position
			local spot =
				Vector3.new(position.X, PlacementRules.GetGroundY(domain, 0, 0), position.Z)
			local score = (spot - Vector3.new(default.X, default.Y, default.Z)).Magnitude
				+ (if wall.Style == style then 0 else 1000)
			if score < bestScore then
				bestScore = score
				best = CFrame.lookAt(spot, spot + Vector3.new(wall.OutX, 0, wall.OutZ))
			end
		end
	end
	return best
end

local function publishAnchors()
	Workspace:SetAttribute("Ancla_VentanaCasa", findWall("VentanaCasa", "Ventana"))
	local door = findWall("PorcheCasa", "Puerta")
	Workspace:SetAttribute(
		"Ancla_PorcheCasa",
		if door then door * CFrame.new(PORCH_OFFSET, 0, 0) else nil
	)
end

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
	publishAnchors()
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

-- La historia necesita una casa: si no queda ningún cuarto, vuelve la cabaña plantilla.
-- Devuelve false si el patio está tan lleno que no cabe.
local function ensureCabin(): boolean
	local plan = HouseCabin.Plan(handler.Index, function(room)
		return PlacementRules.IsSiteFree(domain, handler.Index, room)
	end)
	if not plan then
		return false
	end
	for _, entry in ipairs(plan) do
		handler:PlaceGift(entry)
	end
	return true
end

-- Mientras el jugador siga en su parcela puede estar rehaciendo la casa: se espera a que se aleje.
local function watchEmptyHouse()
	while task.wait(CABIN_CHECK_SECONDS) do
		local player = owner
		if player and player.Parent and not HouseCabin.HasRoom(handler.Index) then
			local root = PlacementHandler.GetRootPosition(player)
			if root and not PlacementRules.IsInRange(domain, root, 0, 0) and ensureCabin() then
				commit(player)
				PlacementHandler.Notify(
					player,
					"HouseCabin",
					"Tu parcela se quedó sin casa: te pusimos una cabaña",
					root
				)
			end
		end
	end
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
				Free = piece.Free,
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
			walls = HouseLayout.RebuildWalls(handler.Index, styles)
		end,
		OnRemoved = function(record)
			floorSignatures[record.Piece.Uid] = nil
		end,
		BeforeCommit = refresh,
		RemoveNote = function()
			return if HouseCabin.HasRoom(handler.Index)
				then nil
				else "Si te alejas sin construir otro cuarto, aparecerá una cabaña"
		end,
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
		owner = player
		handler:Load(player, profile.HouseItems)
		if not HouseCabin.HasRoom(handler.Index) then
			ensureCabin()
		end
		refresh()
		handler:Sync(player)
		saveStyles(player)
	end)
	DataService:RegisterBeforeSave(function(player: Player)
		if loaded then
			handler:Sync(player)
			saveStyles(player)
		end
	end)
	task.spawn(watchEmptyHouse)
end

return HouseService

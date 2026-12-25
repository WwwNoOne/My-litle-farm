--!strict
-- Autoridad de colocación, movimiento, retiro y carga de piezas, común para la granja y la casa.
-- Repite en el servidor todas las comprobaciones de PlacementRules y es el único que cobra o reembolsa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local HouseLayout = require(Shared:WaitForChild("Core"):WaitForChild("HouseLayout"))
local PlacementGrid = require(Shared:WaitForChild("Core"):WaitForChild("PlacementGrid"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))
local PieceBuilder = require(Shared:WaitForChild("Placement"):WaitForChild("PieceBuilder"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))

export type Record = {
	Piece: PlacementGrid.Piece,
	Def: PlacementRules.ItemDef,
	Model: Model,
	GroundY: number,
	Removed: boolean,
	Paint: any?, -- césped retirado (solo granja)
}

type Entry = {
	ItemId: string,
	Gx: number,
	Gz: number,
	RotDeg: number,
	Level: number,
	Finish: string?,
	Free: boolean?,
}

export type Options = {
	ProfileField: string,
	ToSaved: (PlacementGrid.Piece) -> { [string]: any },
	FromSaved: ({ [string]: any }) -> Entry,
	OnAdded: ((Record) -> ())?,
	OnRemoved: ((Record) -> ())?,
	-- Solo la casa: los cuartos no usan la receta del catálogo y arrastran su contenido
	BuildModel: ((PlacementRules.ItemDef, PlacementGrid.Piece) -> Model?)?,
	OnPlaced: ((Record) -> ())?,
	OnFloorsLoaded: (() -> ())?,
	BeforeCommit: (() -> ())?,
	RemoveNote: (() -> string?)?, -- aviso extra al retirar
	PlanRemove: ((PlacementGrid.Piece) -> ({ PlacementGrid.Piece }?, string?))?,
	MoveRoom: ((Player, Record, PlacementGrid.Piece) -> ())?,
}

local LOAD_ORDER = HouseLayout.LayerOrder

local PlacementHandler = {}
PlacementHandler.__index = PlacementHandler

function PlacementHandler.new(domain: PlacementRules.Domain, options: Options)
	local folder = Workspace:FindFirstChild(domain.FolderName)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = domain.FolderName
		folder.Parent = Workspace
	end
	return setmetatable({
		Domain = domain,
		Options = options,
		Folder = folder :: Instance,
		Index = PlacementGrid.NewIndex(),
		Records = {} :: { [string]: Record },
		Unknown = {} :: { [string]: any }, -- piezas guardadas que este catálogo no conoce: se conservan
		LastAction = {} :: { [Player]: number },
		NextUid = 0,
	}, PlacementHandler)
end

export type Handler = typeof(PlacementHandler.new(
	(nil :: any) :: PlacementRules.Domain,
	(nil :: any) :: Options
))

local function getRootPosition(player: Player): Vector3?
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function notify(
	player: Player,
	itemId: string,
	message: string,
	origin: Vector3,
	kind: string?
)
	Net.Get("ResourceFeedback"):FireClient(player, {
		ItemId = itemId,
		Amount = if kind then 2 else 0,
		VisualKind = kind or "None",
		Origin = origin,
		Message = message,
	})
end

PlacementHandler.Notify = notify
PlacementHandler.GetRootPosition = getRootPosition

function PlacementHandler._ready(self: Handler, player: Player): boolean
	if Knit.GetService("DataService"):IsCarryingCargo(player) then
		return false
	end
	local now = os.clock()
	if now - (self.LastAction[player] or 0) < self.Domain.Cooldown then
		return false
	end
	self.LastAction[player] = now
	return true
end

function PlacementHandler.Forget(self: Handler, player: Player)
	self.LastAction[player] = nil
end

function PlacementHandler._findRecord(self: Handler, target: unknown): Record?
	if typeof(target) ~= "Instance" or not target:IsDescendantOf(self.Folder) then
		return nil
	end
	local current: Instance? = target
	while current and current ~= self.Folder do
		local uid = current:GetAttribute(self.Domain.UidAttribute)
		local record = if typeof(uid) == "string" then self.Records[uid] else nil
		if record and record.Model == current then
			return record
		end
		current = current.Parent
	end
	return nil
end

function PlacementHandler._add(
	self: Handler,
	def: PlacementRules.ItemDef,
	piece: PlacementGrid.Piece,
	groundY: number
): Record
	local domain = self.Domain
	local custom = if self.Options.BuildModel then self.Options.BuildModel(def, piece) else nil
	local model = custom
		or PieceBuilder.Build(
			domain.AssetFolder,
			def.Id,
			def.ModelName,
			PlacementRules.GetCFrame(domain, piece)
		)
	model.Name = `{def.ModelName}_{piece.Uid}`
	PlacementRules.Stamp(domain, model, def, piece)
	model.Parent = self.Folder

	local record: Record = {
		Piece = piece,
		Def = def,
		Model = model,
		GroundY = groundY,
		Removed = false,
		Paint = nil,
	}
	self.Records[piece.Uid] = record
	PlacementGrid.Add(self.Index, piece)
	if self.Options.OnAdded then
		self.Options.OnAdded(record)
	end
	return record
end

function PlacementHandler._take(self: Handler, record: Record)
	record.Removed = true
	self.Records[record.Piece.Uid] = nil
	PlacementGrid.Remove(self.Index, record.Piece.Uid)
	record.Model:Destroy()
	if self.Options.OnRemoved then
		self.Options.OnRemoved(record)
	end
end

-- Vuelve a crear el modelo de una pieza sin tocar sus datos (cambió el acabado o el hueco del piso).
function PlacementHandler.Rebuild(self: Handler, record: Record)
	local piece = record.Piece
	self:_take(record)
	self:_add(record.Def, piece, record.GroundY)
end

-- Al poner o quitar un piso, alfombra o camino, sube o baja lo que ya estaba encima.
function PlacementHandler._settle(self: Handler, level: number)
	for _, layer in ipairs({ "Rug", "Object", "Surface" }) do
		for _, record in pairs(self.Records) do
			local piece = record.Piece
			if piece.Level == level and piece.Size.Layer == layer then
				local baseY =
					PlacementRules.ComputeBaseY(self.Domain, self.Index, piece, record.GroundY)
				if math.abs(baseY - piece.BaseY) > 0.01 then
					piece.BaseY = baseY
					record.Model:PivotTo(PlacementRules.GetCFrame(self.Domain, piece))
					record.Model:SetAttribute("BaseY", baseY)
				end
			end
		end
	end
end

function PlacementHandler.Sync(self: Handler, player: Player)
	local profile = Knit.GetService("DataService"):GetProfile(player)
	if not profile then
		return
	end
	local snapshot: { [string]: any } = table.clone(self.Unknown)
	for uid, record in pairs(self.Records) do
		snapshot[uid] = self.Options.ToSaved(record.Piece)
	end
	profile[self.Options.ProfileField] = snapshot
end

function PlacementHandler._commit(self: Handler, player: Player)
	if self.Options.BeforeCommit then
		self.Options.BeforeCommit()
	end
	self:Sync(player)
	Knit.GetService("DataService"):PushProfile(player)
end

-- Lo regalado con la cabaña no devuelve nada: si no, quitarla una y otra vez daría gemas.
function PlacementHandler._refund(
	self: Handler,
	profile: any,
	def: PlacementRules.ItemDef,
	free: boolean?
)
	if free then
		return
	end
	local wood, stone, money = PlacementRules.GetCost(def)
	profile.Wood += wood
	profile.Stone += stone
	profile[self.Domain.Currency] += money
end

-- Coloca una pieza regalada, ya comprobada por quien llama.
function PlacementHandler.PlaceGift(self: Handler, entry: Entry)
	local def = self.Domain.GetItem(entry.ItemId) :: PlacementRules.ItemDef
	self.NextUid += 1
	local piece = PlacementRules.MakePiece(
		self.Domain,
		def,
		tostring(self.NextUid),
		entry.Gx,
		entry.Gz,
		entry.RotDeg,
		entry.Level
	)
	piece.Free = true
	local x, z = PlacementGrid.Center(
		piece.Size,
		piece.Gx,
		piece.Gz,
		piece.RotDeg,
		self.Domain.OriginX,
		self.Domain.OriginZ
	)
	local groundY = PlacementRules.GetGroundY(self.Domain, x, z)
	piece.BaseY = PlacementRules.ComputeBaseY(self.Domain, self.Index, piece, groundY)
	local record = self:_add(def, piece, groundY)
	if self.Options.OnPlaced then
		self.Options.OnPlaced(record)
	end
end

function PlacementHandler.Place(
	self: Handler,
	player: Player,
	gx: unknown,
	gz: unknown,
	itemId: unknown,
	rotDeg: unknown,
	level: unknown
)
	if
		not PlacementGrid.IsValidNumber(gx)
		or not PlacementGrid.IsValidNumber(gz)
		or not PlacementGrid.IsValidNumber(rotDeg)
		or typeof(itemId) ~= "string"
		or not self:_ready(player)
	then
		return
	end
	local def = self.Domain.GetItem(itemId)
	local profile = Knit.GetService("DataService"):GetProfile(player)
	if not def or not profile then
		return
	end

	local piece = PlacementRules.MakePiece(
		self.Domain,
		def,
		tostring(self.NextUid + 1),
		gx :: number,
		gz :: number,
		rotDeg :: number,
		level :: any
	)
	local result =
		PlacementRules.Check(self.Domain, self.Index, piece, getRootPosition(player), nil)
	local origin = Vector3.new(result.X, result.BaseY + 2, result.Z)
	if result.Problem then
		notify(player, def.Id, result.Problem, origin)
		return
	end

	local keepsakeProblem = PlacementRules.FindKeepsakeProblem(def, profile)
	if keepsakeProblem then
		notify(player, def.Id, keepsakeProblem, origin)
		return
	end

	local currency = self.Domain.Currency
	local balance: number = (profile :: any)[currency]
	local wood, stone, money = PlacementRules.GetCost(def)
	local affordable, missing =
		RepairMath.CanAfford(profile.Wood, profile.Stone, balance, wood, stone, money)
	if not affordable then
		local text = RepairMath.FormatMissingSummary(missing, currency)
		notify(player, def.Id, `Te falta: {text}`, origin)
		return
	end
	profile.Wood, profile.Stone, balance =
		RepairMath.DeductCost(profile.Wood, profile.Stone, balance, wood, stone, money);
	(profile :: any)[currency] = balance

	self.NextUid += 1
	piece.BaseY = result.BaseY
	local record = self:_add(def, piece, result.GroundY)
	if self.Options.OnPlaced then
		self.Options.OnPlaced(record)
	end
	self:_settle(piece.Level)
	self:_commit(player)
	notify(player, def.Id, `Colocado: {def.DisplayName}`, origin, "Repair")
end

function PlacementHandler.Remove(self: Handler, player: Player, target: unknown)
	local record = self:_findRecord(target)
	if not record or not self:_ready(player) then
		return
	end
	local position = record.Model:GetPivot().Position
	if
		not PlacementRules.IsInRange(self.Domain, getRootPosition(player), position.X, position.Z)
	then
		notify(player, record.Def.Id, PlacementRules.GetRangeText(self.Domain), position)
		return
	end

	local dependents: { PlacementGrid.Piece }
	if record.Piece.Size.Room and self.Options.PlanRemove then
		local contents, problem = self.Options.PlanRemove(record.Piece)
		if not contents then
			notify(player, record.Def.Id, PlacementRules.GetProblemText(problem or ""), position)
			return
		end
		dependents = contents
	else
		dependents = PlacementGrid.GetDependents(self.Index, record.Piece.Uid)
	end
	local taken = { record }
	for _, piece in ipairs(dependents) do
		table.insert(taken, self.Records[piece.Uid])
	end
	local profile = Knit.GetService("DataService"):GetProfile(player)
	for _, item in ipairs(taken) do
		self:_take(item)
		if profile then
			self:_refund(profile, item.Def, item.Piece.Free)
		end
	end
	self:_settle(record.Piece.Level)
	self:_commit(player)

	local extra = if #dependents > 0 then ` y {#dependents} más con él` else ""
	local refunded = if record.Piece.Free then "" else " (reembolsado)"
	local note = if self.Options.RemoveNote then self.Options.RemoveNote() else nil
	notify(
		player,
		record.Def.Id,
		`Retirado: {record.Def.DisplayName}{extra}{refunded}{if note then `. {note}` else ""}`,
		position
	)
end

function PlacementHandler.Move(
	self: Handler,
	player: Player,
	target: unknown,
	gx: unknown,
	gz: unknown,
	rotDeg: unknown,
	level: unknown
)
	local record = self:_findRecord(target)
	if
		not record
		or not PlacementGrid.IsValidNumber(gx)
		or not PlacementGrid.IsValidNumber(gz)
		or not PlacementGrid.IsValidNumber(rotDeg)
		or not self:_ready(player)
	then
		return
	end

	local old = record.Piece
	local def = record.Def
	local piece = PlacementRules.MakePiece(
		self.Domain,
		def,
		old.Uid,
		gx :: number,
		gz :: number,
		rotDeg :: number,
		if level == nil then old.Level else level :: any
	)
	piece.Free = old.Free
	if old.Size.Room and self.Options.MoveRoom then
		self.Options.MoveRoom(player, record, piece)
		return
	end
	local result =
		PlacementRules.Check(self.Domain, self.Index, piece, getRootPosition(player), old.Uid)
	local origin = Vector3.new(result.X, result.BaseY + 2, result.Z)
	if result.Problem then
		notify(player, def.Id, result.Problem, origin)
		return
	end
	if #PlacementGrid.GetDependents(self.Index, old.Uid) > 0 then
		notify(player, def.Id, "Quita primero lo que está encima o colgado", origin)
		return
	end

	self:_take(record)
	piece.BaseY = PlacementRules.ComputeBaseY(self.Domain, self.Index, piece, result.GroundY)
	self:_add(def, piece, result.GroundY)
	self:_settle(old.Level)
	if piece.Level ~= old.Level then
		self:_settle(piece.Level)
	end
	self:_commit(player)
	notify(player, def.Id, `Movido: {def.DisplayName}`, origin, "Repair")
end

-- Reconstruye las piezas guardadas. Lo que ya no quepa se reembolsa en vez de perderse.
function PlacementHandler.Load(self: Handler, player: Player, saved: { [string]: any })
	local pending: { { Uid: string, Def: PlacementRules.ItemDef, Entry: Entry, Order: number } } =
		{}
	for uid, raw in pairs(saved) do
		local entry = self.Options.FromSaved(raw)
		local def = self.Domain.GetItem(entry.ItemId)
		self.NextUid = math.max(self.NextUid, tonumber(uid) or 0)
		if def then
			local probe = PlacementRules.MakePiece(self.Domain, def, uid, 0, 0, 0, 1)
			table.insert(pending, {
				Uid = uid,
				Def = def,
				Entry = entry,
				Order = LOAD_ORDER[probe.Size.Layer],
			})
		else
			warn(`[MyLittleFarm][PlacementHandler] Pieza desconocida guardada: {entry.ItemId}`)
			self.Unknown[uid] = raw
		end
	end
	table.sort(pending, function(a, b)
		if a.Order ~= b.Order then
			return a.Order < b.Order
		end
		if a.Entry.Level ~= b.Entry.Level then
			return a.Entry.Level < b.Entry.Level -- los cuartos de arriba se apoyan en los de abajo
		end
		return (tonumber(a.Uid) or 0) < (tonumber(b.Uid) or 0)
	end)

	local profile = Knit.GetService("DataService"):GetProfile(player)
	local returned = 0
	local floorsLoaded = false
	local function finishFloors()
		if not floorsLoaded and self.Options.OnFloorsLoaded then
			self.Options.OnFloorsLoaded()
		end
		floorsLoaded = true
	end
	for _, item in ipairs(pending) do
		if item.Order > LOAD_ORDER.Floor then
			finishFloors()
		end
		local uid = item.Uid
		local e = item.Entry
		local piece =
			PlacementRules.MakePiece(self.Domain, item.Def, uid, e.Gx, e.Gz, e.RotDeg, e.Level)
		piece.Finish = e.Finish
		piece.Free = e.Free
		if PlacementRules.FindProblem(self.Index, piece) then
			returned += 1
			if profile then
				self:_refund(profile, item.Def, e.Free)
			end
		else
			local x, z = PlacementGrid.Center(
				piece.Size,
				piece.Gx,
				piece.Gz,
				piece.RotDeg,
				self.Domain.OriginX,
				self.Domain.OriginZ
			)
			local groundY = PlacementRules.GetGroundY(self.Domain, x, z)
			piece.BaseY = PlacementRules.ComputeBaseY(self.Domain, self.Index, piece, groundY)
			self:_add(item.Def, piece, groundY)
		end
	end
	finishFloors()
	if returned > 0 then
		warn(`[MyLittleFarm][PlacementHandler] {self.Domain.Id}: {returned} piezas reembolsadas`)
		notify(
			player,
			"Placement",
			`{returned} piezas ya no cabían: te devolvimos su costo`,
			Vector3.zero
		)
	end
	self:Sync(player)
end

return PlacementHandler

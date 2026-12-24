--!strict
-- Lógica pura de la casa por cuartos. El jugador solo coloca cuartos y terrazas; los muros y barandas
-- salen de su contorno, así dos cuartos vecinos comparten siempre una sola pared.
--
-- Un tramo de pared mide 8 studs (2 módulos). Su clave es "{planta}:{V|H}:{gx},{gz}" y su estilo se guarda
-- solo si no es el normal (Lisa en muros, Baranda en terrazas).

local MeasureConfig = require("../Config/MeasureConfig")
local PlacementGrid = require("./PlacementGrid")

type Piece = PlacementGrid.Piece
type Index = PlacementGrid.Index

export type Styles = { [string]: string }

export type Wall = {
	Key: string,
	Level: number,
	Vertical: boolean,
	Gx: number,
	Gz: number,
	Kind: string, -- "Muro" | "Baranda"
	Style: string,
	Void: boolean, -- al otro lado no hay cuarto ni terraza
	OutX: number, -- hacia fuera del cuarto; 0,0 si es un muro interior
	OutZ: number,
}

type Section = {
	Key: string,
	Vertical: boolean,
	Gx: number,
	Gz: number,
	OutX: number,
	OutZ: number,
	Side: number, -- 1 norte, 2 sur, 3 oeste, 4 este
	Position: number, -- 0..Count-1 a lo largo del lado
	Count: number,
	Other: Piece?, -- cuarto o terraza al otro lado
}

export type Problem =
	PlacementGrid.Problem
	| "NeedsRoomBelow"
	| "HasRoomAbove"
	| "HasStairs"
	| "ContentsBlocked"
	| "HasDecoration"
	| "OpensToVoid"

export type Target = { Gx: number, Gz: number, RotDeg: number, Level: number }

export type MovePlan = {
	Pieces: { Piece }, -- el cuarto primero y después su contenido, en orden de carga
	Styles: Styles,
}

local SECTION = 2
local WALL_ID = "Muro"

-- Primero lo que sostiene, después lo sostenido
local LAYER_ORDER = {
	Path = 1,
	Floor = 2,
	Rug = 3,
	Wall = 4,
	Object = 5,
	Roof = 6,
	Ceiling = 7,
	WallDeco = 8,
	Surface = 9,
}

local HouseLayout = {
	LayerOrder = LAYER_ORDER,
	WallStyles = { "Lisa", "Ventana", "Puerta", "Arco" },
	RailStyles = { "Baranda", "Abierto" },
	Finishes = { "Tablones", "Piedra" },
	DefaultFinish = "Tablones",
}

local PASSABLE = { Puerta = true, Arco = true, Abierto = true }

function HouseLayout.WallKey(level: number, vertical: boolean, gx: number, gz: number): string
	return `{level}:{if vertical then "V" else "H"}:{gx},{gz}`
end

local function isClosed(piece: Piece?): boolean
	return piece ~= nil and piece.Size.Room == "Cuarto"
end

local function isOrnamentOnWall(piece: Piece): boolean
	return piece.Size.Mount == "Wall"
end

function HouseLayout.GetRooms(index: Index): { Piece }
	local rooms: { Piece } = {}
	for _, piece in pairs(index.ByUid) do
		if piece.Size.Room then
			table.insert(rooms, piece)
		end
	end
	table.sort(rooms, function(a, b)
		return (tonumber(a.Uid) or 0) < (tonumber(b.Uid) or 0)
	end)
	return rooms
end

-- Tramos del contorno de un cuarto, con lo que haya al otro lado.
function HouseLayout.GetSections(index: Index, room: Piece): { Section }
	local out: { Section } = {}
	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	local function side(id: number, vertical: boolean, line: number, outX: number, outZ: number)
		local count = (if vertical then d else w) / SECTION
		for i = 0, count - 1 do
			local gx = if vertical then line else room.Gx + i * SECTION
			local gz = if vertical then room.Gz + i * SECTION else line
			-- Casilla vecina: la rejilla nombra cada casilla por su esquina mínima
			local cellX = if outX < 0 then gx - 1 else gx
			local cellZ = if outZ < 0 then gz - 1 else gz
			table.insert(out, {
				Key = HouseLayout.WallKey(room.Level, vertical, gx, gz),
				Vertical = vertical,
				Gx = gx,
				Gz = gz,
				OutX = outX,
				OutZ = outZ,
				Side = id,
				Position = i,
				Count = count,
				Other = PlacementGrid.GetCell(index, room.Level, "Floor", cellX, cellZ),
			})
		end
	end
	side(1, false, room.Gz, 0, -1)
	side(2, false, room.Gz + d, 0, 1)
	side(3, true, room.Gx, -1, 0)
	side(4, true, room.Gx + w, 1, 0)
	return out
end

----------------------------------------------------------------
-- Muros y estilos
----------------------------------------------------------------

function HouseLayout.GetAllowedStyles(kind: string, level: number, void: boolean): { string }
	if kind == "Baranda" then
		return if level == 1 then { "Baranda", "Abierto" } else { "Baranda" }
	end
	-- En pisos altos una puerta exterior daría al vacío
	return if level > 1 and void then { "Lisa", "Ventana" } else HouseLayout.WallStyles
end

function HouseLayout.ResolveStyle(
	kind: string,
	level: number,
	void: boolean,
	saved: string?
): string
	local allowed = HouseLayout.GetAllowedStyles(kind, level, void)
	if saved and table.find(allowed, saved) then
		return saved
	end
	if kind == "Muro" and saved and PASSABLE[saved] then
		return "Ventana"
	end
	return allowed[1]
end

function HouseLayout.ComputeWalls(index: Index, styles: Styles): { [string]: Wall }
	local walls: { [string]: Wall } = {}
	for _, room in ipairs(HouseLayout.GetRooms(index)) do
		local closed = isClosed(room)
		for _, s in ipairs(HouseLayout.GetSections(index, room)) do
			local otherClosed = isClosed(s.Other)
			if walls[s.Key] or (not closed and s.Other and not otherClosed) then
				continue
			end
			local kind = if closed or otherClosed then "Muro" else "Baranda"
			local sign = if closed and otherClosed then 0 elseif otherClosed then -1 else 1
			walls[s.Key] = {
				Key = s.Key,
				Level = room.Level,
				Vertical = s.Vertical,
				Gx = s.Gx,
				Gz = s.Gz,
				Kind = kind,
				Style = HouseLayout.ResolveStyle(kind, room.Level, s.Other == nil, styles[s.Key]),
				Void = s.Other == nil,
				OutX = s.OutX * sign,
				OutZ = s.OutZ * sign,
			}
		end
	end
	return walls
end

function HouseLayout.WallPiece(wall: Wall): Piece
	return {
		Uid = `{WALL_ID}:{wall.Key}`,
		ItemId = WALL_ID,
		Size = MeasureConfig.Get(wall.Kind),
		Gx = wall.Gx,
		Gz = wall.Gz,
		RotDeg = if wall.Vertical then 90 else 0,
		Level = wall.Level,
		BaseY = 0,
		Hang = wall.Style == "Lisa",
	}
end

-- Vuelve a calcular los muros del índice. Se llama tras cualquier cambio de cuartos o estilos.
function HouseLayout.RebuildWalls(index: Index, styles: Styles): { [string]: Wall }
	local old: { string } = {}
	for uid, piece in pairs(index.ByUid) do
		if piece.ItemId == WALL_ID then
			table.insert(old, uid)
		end
	end
	for _, uid in ipairs(old) do
		PlacementGrid.Remove(index, uid)
	end
	local walls = HouseLayout.ComputeWalls(index, styles)
	for _, wall in pairs(walls) do
		PlacementGrid.Add(index, HouseLayout.WallPiece(wall))
	end
	return walls
end

-- Olvida los estilos de tramos que ya no existen o que son los normales.
function HouseLayout.PruneStyles(walls: { [string]: Wall }, styles: Styles): Styles
	local out: Styles = {}
	for key in pairs(styles) do
		local wall = walls[key]
		if
			wall
			and wall.Style ~= HouseLayout.GetAllowedStyles(wall.Kind, wall.Level, wall.Void)[1]
		then
			out[key] = wall.Style
		end
	end
	return out
end

----------------------------------------------------------------
-- Adornos colgados
----------------------------------------------------------------
local function snapSection(value: number, offset: number): number
	return math.floor((value - offset) / SECTION) * SECTION + offset
end

local function getOrnamentKeys(piece: Piece): { string }
	local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
	local vertical = fz > fx
	local offset = if vertical then 0 else 1 -- la retícula de los cuartos está desfasada en X
	local from = if vertical then piece.Gz else piece.Gx
	local to = from + math.max(fx, fz) - 0.5
	local keys: { string } = {}
	for at = snapSection(from, offset), snapSection(to, offset), SECTION do
		table.insert(
			keys,
			HouseLayout.WallKey(
				piece.Level,
				vertical,
				if vertical then piece.Gx else at,
				if vertical then at else piece.Gz
			)
		)
	end
	return keys
end
HouseLayout.GetOrnamentKeys = getOrnamentKeys

local function getDecoratedKeys(pieces: { [any]: Piece }): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, piece in pairs(pieces) do
		if isOrnamentOnWall(piece) then
			for _, key in ipairs(getOrnamentKeys(piece)) do
				out[key] = true
			end
		end
	end
	return out
end

function HouseLayout.CheckStyle(index: Index, wall: Wall, style: string): Problem?
	if not table.find(HouseLayout.GetAllowedStyles(wall.Kind, wall.Level, wall.Void), style) then
		return "OpensToVoid"
	end
	if style ~= "Lisa" and getDecoratedKeys(index.ByUid)[wall.Key] then
		return "HasDecoration"
	end
	return nil
end

----------------------------------------------------------------
-- Puertas, ventanas y pasos por defecto
----------------------------------------------------------------
local FRONT_SIDE = { [0] = 1, [180] = 2, [90] = 3, [270] = 4 }

local function doorPosition(count: number): number
	return math.ceil(count / 2) - 1
end

-- Estilo con el que nace cada tramo exterior. front = la fachada con la entrada.
function HouseLayout.DefaultStyle(
	room: string,
	front: boolean,
	position: number,
	count: number
): string
	if room == "Terraza" then
		return if position == doorPosition(count) then "Abierto" else "Baranda"
	elseif front then
		local gap = math.abs(position - doorPosition(count))
		return if gap == 0 then "Puerta" elseif gap == 1 then "Ventana" else "Lisa"
	elseif count == 2 then
		return "Ventana"
	elseif count == 3 then
		return if position == 1 then "Ventana" else "Lisa"
	end
	return if position == 1 or position == count - 2 then "Ventana" else "Lisa"
end

-- Tramo libre más cercano al centro; evita cuadros y, si puede, muebles pegados a la pared.
local function pickPassage(
	index: Index,
	level: number,
	list: { Section },
	decorated: { [string]: boolean }
): Section?
	local best: Section?, bestScore = nil, math.huge
	for i, s in ipairs(list) do
		if not decorated[s.Key] then
			local score = math.abs(i - (#list + 1) / 2)
			for along = 0, SECTION - 1 do
				local x = if s.Vertical then s.Gx else s.Gx + along
				local z = if s.Vertical then s.Gz + along else s.Gz
				if
					PlacementGrid.GetCell(index, level, "Object", x, z)
					or PlacementGrid.GetCell(
						index,
						level,
						"Object",
						if s.Vertical then x - 1 else x,
						if s.Vertical then z else z - 1
					)
				then
					score += 10
				end
			end
			if score < bestScore then
				best, bestScore = s, score
			end
		end
	end
	return best
end

-- Une el cuarto con sus vecinos y garantiza una entrada. Modifica styles.
-- fresh = cuarto recién comprado: además pone sus ventanas, puerta o salidas de baranda.
function HouseLayout.Connect(
	index: Index,
	styles: Styles,
	room: Piece,
	fresh: boolean,
	extraOrnaments: { Piece }?
)
	local closed = isClosed(room)
	local decorated = getDecoratedKeys(index.ByUid)
	for key in pairs(getDecoratedKeys(extraOrnaments or {})) do
		decorated[key] = true
	end
	local sections = HouseLayout.GetSections(index, room)
	local front = FRONT_SIDE[PlacementGrid.NormalizeRotation(room.RotDeg)]
	local byNeighbour: { [string]: { Section } } = {}
	local neighbours: { string } = {}

	for _, s in ipairs(sections) do
		local other = s.Other
		local otherClosed = isClosed(other)
		if other and (closed or otherClosed) then
			if not byNeighbour[other.Uid] then
				byNeighbour[other.Uid] = {}
				table.insert(neighbours, other.Uid)
			end
			table.insert(byNeighbour[other.Uid], s)
		end
		if closed and otherClosed then
			if styles[s.Key] == "Ventana" then
				styles[s.Key] = nil -- una ventana entre dos cuartos no tiene sentido por defecto
			end
		elseif fresh and closed and not decorated[s.Key] then
			styles[s.Key] = HouseLayout.DefaultStyle("Cuarto", false, s.Position, s.Count)
		elseif fresh and not closed and not other and room.Level == 1 then
			styles[s.Key] = HouseLayout.DefaultStyle("Terraza", false, s.Position, s.Count)
		end
	end

	local hasEntrance = false
	for _, uid in ipairs(neighbours) do
		local list = byNeighbour[uid]
		local open = false
		for _, s in ipairs(list) do
			open = open or PASSABLE[styles[s.Key] or ""] == true
		end
		if not open then
			local s = pickPassage(index, room.Level, list, decorated)
			if s then
				styles[s.Key] = if closed and isClosed(s.Other) then "Arco" else "Puerta"
				open = true
			end
		end
		hasEntrance = hasEntrance or open
	end

	if not closed or room.Level > 1 or hasEntrance then
		return
	end
	for _, s in ipairs(sections) do
		if not s.Other and PASSABLE[styles[s.Key] or ""] then
			return
		end
	end
	local frontList: { Section } = {}
	local anyList: { Section } = {}
	for _, s in ipairs(sections) do
		if not s.Other then
			table.insert(anyList, s)
			if s.Side == front then
				table.insert(frontList, s)
				if fresh and not decorated[s.Key] then
					styles[s.Key] = HouseLayout.DefaultStyle("Cuarto", true, s.Position, s.Count)
				end
			end
		end
	end
	for _, s in ipairs(frontList) do
		if styles[s.Key] == "Puerta" then
			return
		end
	end
	local s = pickPassage(index, room.Level, frontList, decorated)
		or pickPassage(index, room.Level, anyList, decorated)
	if s then
		styles[s.Key] = "Puerta"
	end
end

----------------------------------------------------------------
-- Reglas de los cuartos
----------------------------------------------------------------
local function forEachRoomCell(room: Piece, fn: (number, number) -> ())
	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	for x = room.Gx, room.Gx + w - 1 do
		for z = room.Gz, room.Gz + d - 1 do
			fn(x, z)
		end
	end
end

local function hasRoomAbove(index: Index, room: Piece): boolean
	local found = false
	forEachRoomCell(room, function(x, z)
		if PlacementGrid.GetCell(index, room.Level + 1, "Floor", x, z) then
			found = true
		end
	end)
	return found
end

function HouseLayout.FindRoomProblem(index: Index, room: Piece, ignoreUid: string?): Problem?
	local problem: Problem? = nil
	forEachRoomCell(room, function(x, z)
		local here = PlacementGrid.GetCell(index, room.Level, "Floor", x, z)
		if here and here.Uid ~= ignoreUid then
			problem = "Occupied"
		elseif room.Level > 1 and not problem then
			local below = PlacementGrid.GetCell(index, room.Level - 1, "Floor", x, z)
			if not isClosed(below) or (below :: Piece).Uid == ignoreUid then
				problem = "NeedsRoomBelow"
			end
		end
	end)
	if problem then
		return problem
	end

	-- El contorno no puede atravesar lo que ya haya puesto en el patio
	for _, s in ipairs(HouseLayout.GetSections(index, room)) do
		for along = 0, SECTION - 1 do
			local x = if s.Vertical then s.Gx else s.Gx + along
			local z = if s.Vertical then s.Gz + along else s.Gz
			local a = PlacementGrid.GetCell(index, room.Level, "Object", x, z)
			local b = PlacementGrid.GetCell(
				index,
				room.Level,
				"Object",
				if s.Vertical then x - 1 else x,
				if s.Vertical then z else z - 1
			)
			if a and a == b then
				return "CrossesObject"
			end
		end
	end
	return nil
end

-- Acerca el cuarto a la casa: si se encima un poco o queda a un tramo de distancia, lo pega.
function HouseLayout.Magnet(index: Index, room: Piece, ignoreUid: string?): (number, number)
	local function touches(candidate: Piece): boolean
		for _, s in ipairs(HouseLayout.GetSections(index, candidate)) do
			if s.Other and s.Other.Uid ~= ignoreUid then
				return true
			end
		end
		return false
	end
	local function fits(candidate: Piece): boolean
		return HouseLayout.FindRoomProblem(index, candidate, ignoreUid) == nil
			and (candidate.Level > 1 or touches(candidate))
	end
	if fits(room) then
		return room.Gx, room.Gz
	end
	for _, o in ipairs({
		{ 1, 0 },
		{ -1, 0 },
		{ 0, 1 },
		{ 0, -1 },
		{ 1, 1 },
		{ 1, -1 },
		{ -1, 1 },
		{ -1, -1 },
	}) do
		local candidate = table.clone(room)
		candidate.Gx += o[1] * SECTION
		candidate.Gz += o[2] * SECTION
		if fits(candidate) then
			return candidate.Gx, candidate.Gz
		end
	end
	return room.Gx, room.Gz
end

-- Todo lo que pertenece al cuarto: muebles dentro y adornos de sus muros.
function HouseLayout.GetContents(index: Index, room: Piece): { Piece }
	local out: { Piece } = {}
	local ownWalls: { [string]: boolean } = {}
	if isClosed(room) then
		for _, s in ipairs(HouseLayout.GetSections(index, room)) do
			ownWalls[s.Key] = not isClosed(s.Other)
		end
	end
	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	local function inside(x: number, z: number): boolean
		return x >= room.Gx and x < room.Gx + w and z >= room.Gz and z < room.Gz + d
	end
	for _, piece in pairs(index.ByUid) do
		if piece.Level ~= room.Level or piece.Size.Room or piece.ItemId == WALL_ID then
			continue
		end
		local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
		if isOrnamentOnWall(piece) then
			local key = getOrnamentKeys(piece)[1]
			if ownWalls[key] ~= nil then
				local dx, dz = PlacementGrid.Facing(piece.RotDeg)
				local x = if dx < 0 then piece.Gx - 0.5 else piece.Gx
				local z = if dz < 0 then piece.Gz - 0.5 else piece.Gz
				if ownWalls[key] or inside(x, z) then
					table.insert(out, piece)
				end
			end
		elseif inside(piece.Gx, piece.Gz) and inside(piece.Gx + fx - 0.5, piece.Gz + fz - 0.5) then
			table.insert(out, piece)
		end
	end
	HouseLayout.SortByLayer(out)
	return out
end

function HouseLayout.SortByLayer(pieces: { Piece })
	table.sort(pieces, function(a, b)
		local la, lb = LAYER_ORDER[a.Size.Layer], LAYER_ORDER[b.Size.Layer]
		if la ~= lb then
			return la < lb
		end
		return (tonumber(a.Uid) or 0) < (tonumber(b.Uid) or 0)
	end)
end

-- Qué se retira junto con el cuarto (sin contarlo a él), o el motivo por el que no se puede.
function HouseLayout.PlanRemove(index: Index, styles: Styles, room: Piece): ({ Piece }?, Problem?)
	if hasRoomAbove(index, room) then
		return nil, "HasRoomAbove"
	end
	local taken = HouseLayout.GetContents(index, room)
	local after = PlacementGrid.Clone(index)
	PlacementGrid.Remove(after, room.Uid)
	for _, piece in ipairs(taken) do
		PlacementGrid.Remove(after, piece.Uid)
	end
	HouseLayout.RebuildWalls(after, styles)
	-- Escaleras que llegaban aquí o piezas a medias entre dos terrazas altas
	repeat
		local lost: { Piece } = {}
		for _, piece in pairs(after.ByUid) do
			if not piece.Size.Room and PlacementGrid.FindSupportProblem(after, piece) then
				table.insert(lost, piece)
			end
		end
		for _, piece in ipairs(lost) do
			PlacementGrid.Remove(after, piece.Uid)
			table.insert(taken, piece)
		end
	until #lost == 0
	return taken, nil
end

-- Gira 90° (sentido de CFrame.Angles en Y) un rectángulo dentro de un cuarto de ancho w.
local function turn(
	u: number,
	v: number,
	fx: number,
	fz: number,
	w: number
): (number, number, number, number)
	return v, w - u - fx, fz, fx
end

-- Calcula cómo queda la casa al mover un cuarto con todo su contenido.
function HouseLayout.PlanMove(
	index: Index,
	styles: Styles,
	room: Piece,
	target: Target
): (MovePlan?, Problem?)
	if hasRoomAbove(index, room) then
		return nil, "HasRoomAbove"
	end
	local stairsBelow = false
	forEachRoomCell(room, function(x, z)
		local object = PlacementGrid.GetCell(index, room.Level, "Object", x, z)
		if object and object.Level < room.Level then
			stairsBelow = true
		end
	end)
	if stairsBelow then
		return nil, "HasStairs"
	end

	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	local turns = (PlacementGrid.NormalizeRotation(target.RotDeg - room.RotDeg)) / 90
	local function relocate(gx: number, gz: number, fx: number, fz: number)
		local u, v = gx - room.Gx, gz - room.Gz
		local cw, cd = w, d
		for _ = 1, turns do
			u, v, fx, fz = turn(u, v, fx, fz, cw)
			cw, cd = cd, cw
		end
		return target.Gx + u, target.Gz + v, fx, fz
	end

	local contents = HouseLayout.GetContents(index, room)
	local newRoom = table.clone(room)
	newRoom.Gx, newRoom.Gz = target.Gx, target.Gz
	newRoom.RotDeg = PlacementGrid.NormalizeRotation(target.RotDeg)
	newRoom.Level = target.Level

	-- Los estilos de los muros propios viajan con el cuarto; los compartidos se quedan con el vecino
	local newStyles = table.clone(styles)
	local travelling: Styles = {}
	for _, s in ipairs(HouseLayout.GetSections(index, room)) do
		if not isClosed(s.Other) or not isClosed(room) then
			local gx, gz, fx, fz = relocate(
				s.Gx,
				s.Gz,
				if s.Vertical then 0 else SECTION,
				if s.Vertical then SECTION else 0
			)
			travelling[HouseLayout.WallKey(target.Level, fz > fx, gx, gz)] = styles[s.Key]
			if not s.Other then
				newStyles[s.Key] = nil
			end
		end
	end

	local after = PlacementGrid.Clone(index)
	PlacementGrid.Remove(after, room.Uid)
	for _, piece in ipairs(contents) do
		PlacementGrid.Remove(after, piece.Uid)
	end
	HouseLayout.RebuildWalls(after, newStyles)
	local problem = HouseLayout.FindRoomProblem(after, newRoom)
	if problem then
		return nil, problem
	end

	local moved: { Piece } = {}
	for _, piece in ipairs(contents) do
		local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
		local copy = table.clone(piece)
		copy.Gx, copy.Gz = relocate(piece.Gx, piece.Gz, fx, fz)
		copy.RotDeg = PlacementGrid.NormalizeRotation(piece.RotDeg + turns * 90)
		copy.Level = target.Level
		table.insert(moved, copy)
	end

	PlacementGrid.Add(after, newRoom)
	for _, s in ipairs(HouseLayout.GetSections(after, newRoom)) do
		-- En un muro compartido manda el estilo que ya tenía el vecino
		if not s.Other or (isClosed(newRoom) and not isClosed(s.Other)) then
			newStyles[s.Key] = travelling[s.Key]
		end
	end
	HouseLayout.Connect(after, newStyles, newRoom, false, moved)
	HouseLayout.RebuildWalls(after, newStyles)

	for _, piece in pairs(after.ByUid) do
		if not piece.Size.Room and PlacementGrid.FindSupportProblem(after, piece) then
			return nil, "ContentsBlocked"
		end
	end
	for _, piece in ipairs(moved) do
		if PlacementGrid.FindProblem(after, piece) then
			return nil, "ContentsBlocked"
		end
		PlacementGrid.Add(after, piece)
	end

	table.insert(moved, 1, newRoom)
	return { Pieces = moved, Styles = newStyles }, nil
end

----------------------------------------------------------------
-- Casillas para pisos, cielos y techo
----------------------------------------------------------------
export type CellSet = { [string]: { X: number, Z: number } }

-- Casillas de cuartos cerrados de una planta sin cuarto ni terraza encima: ahí va el techo.
function HouseLayout.GetRoofCells(index: Index, level: number): CellSet
	local out: CellSet = {}
	for _, room in ipairs(HouseLayout.GetRooms(index)) do
		if room.Level == level and isClosed(room) then
			forEachRoomCell(room, function(x, z)
				if not PlacementGrid.GetCell(index, level + 1, "Floor", x, z) then
					out[`{x},{z}`] = { X = x, Z = z }
				end
			end)
		end
	end
	return out
end

-- Piso del cuarto sin los huecos de las escaleras que llegan desde abajo.
function HouseLayout.GetFloorCells(index: Index, room: Piece): CellSet
	local out: CellSet = {}
	forEachRoomCell(room, function(x, z)
		local object = PlacementGrid.GetCell(index, room.Level, "Object", x, z)
		if not object or object.Level == room.Level then
			out[`{x},{z}`] = { X = x, Z = z }
		end
	end)
	return out
end

return HouseLayout

--!strict
-- Lógica pura (sin APIs de Roblox) de encaje, ocupación y soportes para granja y casa.
-- Cliente y servidor usan las mismas funciones, así la vista previa nunca contradice al servidor.
--
-- Las posiciones (Gx, Gz) son la esquina mínima de la pieza en módulos de 4 studs.
-- Una pieza de borde o de pared tiene fondo 0: su posición es una línea, no una casilla.

local PlacementGrid = {}

export type Size = {
	X: number,
	Z: number,
	Y: number,
	Mount: string,
	Layer: string,
	OnPath: boolean,
	Snap: number,
	OffsetX: number?, -- desfase del encaje en X (retícula de los cuartos)
	Room: string?, -- "Cuarto" | "Terraza"
	OpensAbove: boolean?, -- ocupa también el hueco del piso de arriba (escaleras)
}

export type Piece = {
	Uid: string,
	ItemId: string,
	Size: Size,
	Gx: number,
	Gz: number,
	RotDeg: number,
	Level: number,
	BaseY: number,
	SurfaceY: number?, -- altura de la superficie si admite adornos encima
	Hang: boolean?, -- pared lisa que admite adornos colgados
	Finish: string?, -- acabado del piso (solo cuartos y terrazas)
	Free: boolean?, -- regalada con la cabaña plantilla: no se reembolsa
}

export type Index = {
	Keys: { [string]: Piece },
	ByUid: { [string]: Piece },
}

export type Problem =
	"Occupied"
	| "CrossesWall"
	| "CrossesObject"
	| "OnPath"
	| "NeedsWall"
	| "NeedsSurface"
	| "NeedsCeiling"
	| "NeedsFloor"
	| "NeedsRoomAbove"

local MODULE = 4
local WALL_HALF = 0.5
local CEILING_CLEARANCE = 8 -- un mueble más alto que esto choca con una lámpara colgante
local MAX_COORD = 100000

function PlacementGrid.NormalizeRotation(rotDeg: number): number
	return (math.floor(rotDeg / 90 + 0.5) * 90) % 360
end

function PlacementGrid.IsValidNumber(value: unknown): boolean
	return typeof(value) == "number" and value == value and math.abs(value) < MAX_COORD
end

-- Huella en módulos ya girada. El fondo de las piezas de borde/pared es 0.
function PlacementGrid.Footprint(size: Size, rotDeg: number): (number, number)
	local w = size.X / MODULE
	local d = if size.Mount == "Edge" or size.Mount == "Wall" then 0 else size.Z / MODULE
	local rot = PlacementGrid.NormalizeRotation(rotDeg)
	if rot == 90 or rot == 270 then
		return d, w
	end
	return w, d
end

local function roundTo(value: number, step: number): number
	return math.floor(value / step + 0.5) * step
end

-- Encaja la pieza dejando su centro lo más cerca posible del punto (x, z).
function PlacementGrid.SnapToPoint(
	size: Size,
	rotDeg: number,
	x: number,
	z: number,
	originX: number,
	originZ: number
): (number, number)
	local fx, fz = PlacementGrid.Footprint(size, rotDeg)
	-- Sobre el eje sin fondo (bordes y paredes) solo existen líneas enteras
	local stepX = if fx == 0 then 1 else size.Snap
	local stepZ = if fz == 0 then 1 else size.Snap
	local offsetX = size.OffsetX or 0
	return roundTo((x - originX) / MODULE - fx * 0.5 - offsetX, stepX) + offsetX,
		roundTo((z - originZ) / MODULE - fz * 0.5, stepZ)
end

-- ¿Comparten alguna zona del suelo dos piezas del mismo nivel?
function PlacementGrid.Overlaps(a: Piece, b: Piece): boolean
	local ax, az = PlacementGrid.Footprint(a.Size, a.RotDeg)
	local bx, bz = PlacementGrid.Footprint(b.Size, b.RotDeg)
	return a.Level == b.Level
		and a.Gx < b.Gx + bx
		and b.Gx < a.Gx + ax
		and a.Gz < b.Gz + bz
		and b.Gz < a.Gz + az
end

-- Ajusta coordenadas recibidas de fuera al encaje de la pieza.
function PlacementGrid.NormalizePosition(size: Size, gx: number, gz: number): (number, number)
	local offsetX = size.OffsetX or 0
	return roundTo(gx - offsetX, size.Snap) + offsetX, roundTo(gz, size.Snap)
end

-- Dirección a la que mira el frente de la pieza (el frente local es -Z).
function PlacementGrid.Facing(rotDeg: number): (number, number)
	local rot = PlacementGrid.NormalizeRotation(rotDeg)
	if rot == 90 then
		return -1, 0
	elseif rot == 180 then
		return 0, 1
	elseif rot == 270 then
		return 1, 0
	end
	return 0, -1
end

-- Giro que hace mirar la pieza hacia la dirección dada (la dominante).
function PlacementGrid.RotationFacing(dirX: number, dirZ: number): number
	if math.abs(dirX) > math.abs(dirZ) then
		return if dirX < 0 then 90 else 270
	end
	return if dirZ > 0 then 180 else 0
end

-- Centro de la pieza en el mundo. Las de pared se apoyan en la cara, no en el eje.
function PlacementGrid.Center(
	size: Size,
	gx: number,
	gz: number,
	rotDeg: number,
	originX: number,
	originZ: number
): (number, number)
	local fx, fz = PlacementGrid.Footprint(size, rotDeg)
	local cx = originX + (gx + fx * 0.5) * MODULE
	local cz = originZ + (gz + fz * 0.5) * MODULE
	if size.Mount == "Wall" then
		local dx, dz = PlacementGrid.Facing(rotDeg)
		local offset = WALL_HALF + size.Z * 0.5
		return cx + dx * offset, cz + dz * offset
	end
	return cx, cz
end

-- Medidas en studs ya giradas; las de borde y pared incluyen su grosor.
function PlacementGrid.WorldSpan(size: Size, rotDeg: number): (number, number)
	local rot = PlacementGrid.NormalizeRotation(rotDeg)
	if rot == 90 or rot == 270 then
		return size.Z, size.X
	end
	return size.X, size.Z
end

----------------------------------------------------------------
-- Claves de ocupación
----------------------------------------------------------------
local function cellKey(level: number, layer: string, gx: number, gz: number): string
	return `{level}:{layer}:{gx},{gz}`
end

local function edgeKey(level: number, vertical: boolean, gx: number, gz: number): string
	return `{level}:Edge:{if vertical then "V" else "H"}:{gx},{gz}`
end

local function forEachCell(
	gx: number,
	gz: number,
	fx: number,
	fz: number,
	step: number,
	fn: (number, number) -> ()
)
	for ix = 0, math.floor(fx / step + 0.5) - 1 do
		for iz = 0, math.floor(fz / step + 0.5) - 1 do
			fn(gx + ix * step, gz + iz * step)
		end
	end
end

local function forEachEdge(
	gx: number,
	gz: number,
	fx: number,
	fz: number,
	step: number,
	fn: (boolean, number, number) -> ()
)
	local vertical = fz > fx
	local length = math.max(fx, fz)
	for i = 0, math.floor(length / step + 0.5) - 1 do
		if vertical then
			fn(true, gx, gz + i * step)
		else
			fn(false, gx + i * step, gz)
		end
	end
end

function PlacementGrid.ClaimKeys(piece: Piece): { string }
	local size = piece.Size
	local fx, fz = PlacementGrid.Footprint(size, piece.RotDeg)
	local keys: { string } = {}
	if size.Mount == "Edge" then
		forEachEdge(piece.Gx, piece.Gz, fx, fz, 1, function(vertical, x, z)
			table.insert(keys, edgeKey(piece.Level, vertical, x, z))
		end)
	elseif size.Mount == "Wall" then
		local rot = PlacementGrid.NormalizeRotation(piece.RotDeg)
		forEachEdge(piece.Gx, piece.Gz, fx, fz, 0.5, function(_vertical, x, z)
			table.insert(keys, `{piece.Level}:WallDeco:{rot}:{x},{z}`)
		end)
	else
		local step = if size.Mount == "Surface" then 0.5 else 1
		forEachCell(piece.Gx, piece.Gz, fx, fz, step, function(x, z)
			table.insert(keys, cellKey(piece.Level, size.Layer, x, z))
			if size.OpensAbove then
				table.insert(keys, cellKey(piece.Level + 1, "Object", x, z))
				table.insert(keys, cellKey(piece.Level + 1, "Rug", x, z))
			end
		end)
	end
	return keys
end

----------------------------------------------------------------
-- Índice de piezas colocadas
----------------------------------------------------------------
function PlacementGrid.NewIndex(): Index
	return { Keys = {}, ByUid = {} }
end

function PlacementGrid.Add(index: Index, piece: Piece)
	index.ByUid[piece.Uid] = piece
	for _, key in ipairs(PlacementGrid.ClaimKeys(piece)) do
		index.Keys[key] = piece
	end
end

function PlacementGrid.Remove(index: Index, uid: string)
	local piece = index.ByUid[uid]
	if not piece then
		return
	end
	index.ByUid[uid] = nil
	for _, key in ipairs(PlacementGrid.ClaimKeys(piece)) do
		if index.Keys[key] == piece then
			index.Keys[key] = nil
		end
	end
end

function PlacementGrid.GetCell(
	index: Index,
	level: number,
	layer: string,
	gx: number,
	gz: number
): Piece?
	return index.Keys[cellKey(level, layer, math.floor(gx), math.floor(gz))]
end

function PlacementGrid.GetEdge(
	index: Index,
	level: number,
	vertical: boolean,
	gx: number,
	gz: number
): Piece?
	return index.Keys[edgeKey(level, vertical, gx, gz)]
end

-- ¿Alguna casilla de la pieza (o contigua, si va en el borde) tiene algo en esa capa?
function PlacementGrid.TouchesLayer(index: Index, piece: Piece, layer: string): boolean
	local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
	local found = false
	if fx == 0 or fz == 0 then
		forEachEdge(piece.Gx, piece.Gz, fx, fz, 1, function(vertical, x, z)
			local ox = if vertical then x - 1 else x
			local oz = if vertical then z else z - 1
			if
				PlacementGrid.GetCell(index, piece.Level, layer, x, z)
				or PlacementGrid.GetCell(index, piece.Level, layer, ox, oz)
			then
				found = true
			end
		end)
	else
		forEachCell(piece.Gx, piece.Gz, math.max(1, fx), math.max(1, fz), 1, function(x, z)
			if PlacementGrid.GetCell(index, piece.Level, layer, x, z) then
				found = true
			end
		end)
	end
	return found
end

----------------------------------------------------------------
-- Reglas
----------------------------------------------------------------

-- Mueble que sostiene un adorno de mesa: el mismo bajo toda su base y con superficie.
function PlacementGrid.FindSurface(index: Index, piece: Piece): Piece?
	local fx, fz = PlacementGrid.Footprint(piece.Size, piece.RotDeg)
	local support: Piece? = nil
	local valid = true
	forEachCell(piece.Gx, piece.Gz, fx, fz, 0.5, function(x, z)
		local below = PlacementGrid.GetCell(index, piece.Level, "Object", x, z)
		if not below or below.SurfaceY == nil or (support ~= nil and support ~= below) then
			valid = false
		else
			support = below
		end
	end)
	return if valid then support else nil
end

-- ¿Qué le falta a la pieza para sostenerse? (mesa, pared, cielo, piso o cuarto de arriba)
function PlacementGrid.FindSupportProblem(index: Index, piece: Piece): Problem?
	local size = piece.Size
	local fx, fz = PlacementGrid.Footprint(size, piece.RotDeg)
	if size.Mount == "Surface" then
		return if PlacementGrid.FindSurface(index, piece) then nil else "NeedsSurface"
	elseif size.Mount == "Wall" then
		local ok = true
		forEachEdge(piece.Gx, piece.Gz, fx, fz, 0.5, function(vertical, x, z)
			local ex = if vertical then x else math.floor(x)
			local ez = if vertical then math.floor(z) else z
			local wall = PlacementGrid.GetEdge(index, piece.Level, vertical, ex, ez)
			if not wall or wall.Hang ~= true then
				ok = false
			end
		end)
		return if ok then nil else "NeedsWall"
	elseif size.Mount == "Ceiling" then
		local ok = true
		forEachCell(piece.Gx, piece.Gz, fx, fz, 1, function(x, z)
			local floor = PlacementGrid.GetCell(index, piece.Level, "Floor", x, z)
			if not floor or floor.Size.Room ~= "Cuarto" then
				ok = false
			end
		end)
		return if ok then nil else "NeedsCeiling"
	elseif size.Layer == "Object" or size.Layer == "Rug" then
		local problem: Problem? = nil
		forEachCell(piece.Gx, piece.Gz, fx, fz, 1, function(x, z)
			if piece.Level > 1 and not PlacementGrid.GetCell(index, piece.Level, "Floor", x, z) then
				problem = "NeedsFloor"
			elseif
				size.OpensAbove and not PlacementGrid.GetCell(index, piece.Level + 1, "Floor", x, z)
			then
				problem = problem or "NeedsRoomAbove"
			end
		end)
		return problem
	end
	return nil
end

-- Copia independiente del índice, para probar cambios sin tocar el original.
function PlacementGrid.Clone(index: Index): Index
	return { Keys = table.clone(index.Keys), ByUid = table.clone(index.ByUid) }
end

-- Devuelve el motivo por el que la pieza no cabe, o nil si cabe.
-- ignoreUid permite mover una pieza sin que choque consigo misma.
function PlacementGrid.FindProblem(index: Index, piece: Piece, ignoreUid: string?): Problem?
	local size = piece.Size
	local level = piece.Level
	local fx, fz = PlacementGrid.Footprint(size, piece.RotDeg)

	local function other(found: Piece?): Piece?
		return if found and found.Uid ~= ignoreUid then found else nil
	end

	for _, key in ipairs(PlacementGrid.ClaimKeys(piece)) do
		if other(index.Keys[key]) then
			return "Occupied"
		end
	end

	local problem: Problem? = nil

	if size.Mount == "Edge" then
		-- Una pared o cerca no puede atravesar un objeto
		forEachEdge(piece.Gx, piece.Gz, fx, fz, 1, function(vertical, x, z)
			local a = other(PlacementGrid.GetCell(index, level, "Object", x, z))
			local bx = if vertical then x - 1 else x
			local bz = if vertical then z else z - 1
			local b = PlacementGrid.GetCell(index, level, "Object", bx, bz)
			if a and a == b then
				problem = "CrossesObject"
			end
		end)
	elseif size.Layer == "Object" then
		local function crossesEdge(atLevel: number, x: number, z: number): boolean
			return (
				x > piece.Gx and other(PlacementGrid.GetEdge(index, atLevel, true, x, z)) ~= nil
			)
				or (
					z > piece.Gz
					and other(PlacementGrid.GetEdge(index, atLevel, false, x, z)) ~= nil
				)
		end
		forEachCell(piece.Gx, piece.Gz, fx, fz, 1, function(x, z)
			if crossesEdge(level, x, z) or (size.OpensAbove and crossesEdge(level + 1, x, z)) then
				problem = "CrossesWall"
			elseif not size.OnPath and PlacementGrid.GetCell(index, level, "Path", x, z) then
				problem = "OnPath"
			elseif
				size.Y > CEILING_CLEARANCE
				and other(PlacementGrid.GetCell(index, level, "Ceiling", x, z))
			then
				problem = "Occupied"
			end
		end)
	elseif size.Layer == "Path" then
		forEachCell(piece.Gx, piece.Gz, fx, fz, 1, function(x, z)
			local object = PlacementGrid.GetCell(index, level, "Object", x, z)
			if object and not object.Size.OnPath then
				problem = "Occupied"
			end
		end)
	elseif size.Mount == "Ceiling" then
		forEachCell(piece.Gx, piece.Gz, fx, fz, 1, function(x, z)
			local object = PlacementGrid.GetCell(index, level, "Object", x, z)
			-- El hueco de una escalera de la planta de abajo no estorba
			if object and object.Level == level and object.Size.Y > CEILING_CLEARANCE then
				problem = "Occupied"
			end
		end)
	end

	return problem or PlacementGrid.FindSupportProblem(index, piece)
end

-- Piezas que se quedarían sin apoyo al retirar uid (adornos de mesa, cuadros, lámparas colgantes).
function PlacementGrid.GetDependents(index: Index, uid: string): { Piece }
	local out: { Piece } = {}
	local piece = index.ByUid[uid]
	if not piece then
		return out
	end
	PlacementGrid.Remove(index, uid)
	for _, candidate in pairs(index.ByUid) do
		if PlacementGrid.FindSupportProblem(index, candidate) then
			table.insert(out, candidate)
		end
	end
	PlacementGrid.Add(index, piece)
	return out
end

return PlacementGrid

--!strict
-- Conversión pura de partidas guardadas con el sistema antiguo (versión 1) a la rejilla común de 4 studs.
-- Granja: las casillas de 8 studs pasan a módulos de 4. Cercas y edificios conservan su sitio exacto.
-- Casa v3: los pisos y paredes sueltos se agrupan en cuartos enteros; lo que sobra se devuelve en monedas.
-- Casa v2: las paredes pasan del centro de su casilla al borde exterior, y se tapan las esquinas que quedan abiertas.

local BuildConfig = require("../Config/BuildConfig")
local HouseCatalogConfig = require("../Config/HouseCatalogConfig")
local MeasureConfig = require("../Config/MeasureConfig")
local HouseLayout = require("./HouseLayout")
local PlacementGrid = require("./PlacementGrid")

local LayoutMigration = {}

export type Structure = { BuildId: string, Gx: number, Gz: number, RotDeg: number }
export type HouseItem = {
	ItemId: string,
	Gx: number,
	Gz: number,
	RotDeg: number,
	Level: number,
	Finish: string?,
}

local OLD_WALLS = { ParedMadera = true, ParedVentana = true, ParedPuerta = true }
local OLD_FLOORS = { PisoTablones = true, PisoPiedra = true }
local CORNER_FILLER = "ParedMaderaMedia"

local function normalizeRotation(rotDeg: number): number
	return (math.floor(rotDeg / 90 + 0.5) * 90) % 360
end

function LayoutMigration.ConvertStructures(old: { [string]: Structure }): { [string]: Structure }
	local out: { [string]: Structure } = {}
	for uid, entry in pairs(old) do
		local rot = normalizeRotation(entry.RotDeg)
		local gx, gz = entry.Gx * 2, entry.Gz * 2
		local def = BuildConfig.GetById(entry.BuildId)
		if def and MeasureConfig.Get(def.SizeId).Mount == "Edge" then
			-- El centro de una casilla de 8 studs ya es una línea de la rejilla de 4
			if rot == 90 or rot == 270 then
				gx += 1
			else
				gz += 1
			end
		end
		out[uid] = { BuildId = entry.BuildId, Gx = gx, Gz = gz, RotDeg = rot }
	end
	return out
end

local function sortedUids(items: { [string]: HouseItem }): { string }
	local uids: { string } = {}
	for uid in pairs(items) do
		table.insert(uids, uid)
	end
	table.sort(uids, function(a, b)
		local na, nb = tonumber(a) or math.huge, tonumber(b) or math.huge
		return if na == nb then a < b else na < nb
	end)
	return uids
end

function LayoutMigration.ConvertHouse(old: { [string]: HouseItem }): { [string]: HouseItem }
	local out: { [string]: HouseItem } = {}
	local floors: { [string]: boolean } = {}
	local edges: { [string]: boolean } = {}
	local maxUid = 0

	local function floorKey(level: number, x: number, z: number): string
		return `{level}:{x},{z}`
	end
	local function edgeKey(level: number, vertical: boolean, x: number, z: number): string
		return `{level}:{if vertical then "V" else "H"}:{x},{z}`
	end

	local uids = sortedUids(old)
	for _, uid in ipairs(uids) do
		local item = old[uid]
		maxUid = math.max(maxUid, tonumber(uid) or 0)
		if OLD_FLOORS[item.ItemId] then
			for dx = 0, 1 do
				for dz = 0, 1 do
					floors[floorKey(item.Level, item.Gx + dx, item.Gz + dz)] = true
				end
			end
		end
	end

	-- 1. Cada pared va al lado de su casilla que da al exterior (sin piso); si no está claro, al lado que mira.
	local walls: { { Vertical: boolean, Line: number, From: number, Level: number } } = {}
	for _, uid in ipairs(uids) do
		local item = old[uid]
		local rot = normalizeRotation(item.RotDeg)
		if not OLD_WALLS[item.ItemId] then
			local copy = table.clone(item)
			copy.RotDeg = rot
			out[uid] = copy
			continue
		end

		local vertical = rot == 90 or rot == 270
		local line = if vertical then item.Gx else item.Gz
		local from = if vertical then item.Gz else item.Gx

		local function hasFloor(atLine: number): boolean
			for i = 0, 1 do
				local x = if vertical then atLine else from + i
				local z = if vertical then from + i else atLine
				if floors[floorKey(item.Level, x, z)] then
					return true
				end
			end
			return false
		end
		local function isFree(atLine: number): boolean
			for i = 0, 1 do
				local x = if vertical then atLine else from + i
				local z = if vertical then from + i else atLine
				if edges[edgeKey(item.Level, vertical, x, z)] then
					return false
				end
			end
			return true
		end

		local before, after = hasFloor(line - 1), hasFloor(line + 1)
		local preferLow = rot == 0 or rot == 90
		if before ~= after then
			preferLow = after
		end
		local target = if preferLow then line else line + 1
		if not isFree(target) then
			target = if preferLow then line + 1 else line
		end
		-- Si ambos bordes están ocupados la pieza se conserva: HouseService la reembolsa al cargar.
		for i = 0, 1 do
			local x = if vertical then target else from + i
			local z = if vertical then from + i else target
			edges[edgeKey(item.Level, vertical, x, z)] = true
		end
		out[uid] = {
			ItemId = item.ItemId,
			Gx = if vertical then target else from,
			Gz = if vertical then from else target,
			RotDeg = rot,
			Level = item.Level,
		}
		table.insert(walls, { Vertical = vertical, Line = target, From = from, Level = item.Level })
	end

	-- 2. Media pared donde dos paredes perpendiculares que antes se tocaban quedaron a una casilla.
	local function touchesNode(level: number, perpendicular: boolean, x: number, z: number): boolean
		if perpendicular then
			return edges[edgeKey(level, true, x, z)]
				or edges[edgeKey(level, true, x, z - 1)]
				or false
		end
		return edges[edgeKey(level, false, x, z)] or edges[edgeKey(level, false, x - 1, z)] or false
	end
	for _, wall in ipairs(walls) do
		for _, dir in ipairs({ -1, 1 }) do
			local tip = if dir < 0 then wall.From else wall.From + 2
			local far = tip + dir
			local gap = math.min(tip, far)
			local x = if wall.Vertical then wall.Line else gap
			local z = if wall.Vertical then gap else wall.Line
			local tipX = if wall.Vertical then wall.Line else tip
			local tipZ = if wall.Vertical then tip else wall.Line
			local farX = if wall.Vertical then wall.Line else far
			local farZ = if wall.Vertical then far else wall.Line
			local key = edgeKey(wall.Level, wall.Vertical, x, z)
			if
				not edges[key]
				and not touchesNode(wall.Level, not wall.Vertical, tipX, tipZ)
				and touchesNode(wall.Level, not wall.Vertical, farX, farZ)
			then
				edges[key] = true
				maxUid += 1
				out[tostring(maxUid)] = {
					ItemId = CORNER_FILLER,
					Gx = x,
					Gz = z,
					RotDeg = if wall.Vertical then 90 else 0,
					Level = wall.Level,
				}
			end
		end
	end

	return out
end

----------------------------------------------------------------
-- Versión 3: de piezas sueltas a cuartos enteros
----------------------------------------------------------------
type LegacyPiece = { Kind: string, Cost: number, Size: number, Style: string?, Finish: string? }

-- Piezas retiradas del catálogo. Size = lado o largo en módulos de 4 studs.
local LEGACY: { [string]: LegacyPiece } = {
	PisoTablones = { Kind = "Floor", Cost = 15, Size = 2, Finish = "Tablones" },
	PisoPiedra = { Kind = "Floor", Cost = 20, Size = 2, Finish = "Piedra" },
	PisoTablonesMedio = { Kind = "Floor", Cost = 4, Size = 1, Finish = "Tablones" },
	PisoPiedraMedio = { Kind = "Floor", Cost = 5, Size = 1, Finish = "Piedra" },
	ParedMadera = { Kind = "Wall", Cost = 20, Size = 2 },
	ParedVentana = { Kind = "Wall", Cost = 35, Size = 2, Style = "Ventana" },
	ParedPuerta = { Kind = "Wall", Cost = 30, Size = 2, Style = "Puerta" },
	ParedMaderaMedia = { Kind = "Wall", Cost = 10, Size = 1 },
	ParedVentanaMedia = { Kind = "Wall", Cost = 18, Size = 1, Style = "Ventana" },
	Baranda = { Kind = "Rail", Cost = 14, Size = 2 },
	BarandaMedia = { Kind = "Rail", Cost = 7, Size = 1 },
	TechoTeja = { Kind = "Roof", Cost = 20, Size = 2 },
	TechoTejaMedio = { Kind = "Roof", Cost = 5, Size = 1 },
}

local ROOM_SHAPES = { "G_Largo", "G_Cuadrado", "M_Largo", "M_Cuadrado", "P_Largo", "P_Cuadrado" }

local function cellId(level: number, x: number, z: number): string
	return `{level}:{x},{z}`
end

function LayoutMigration.ConvertRooms(
	old: { [string]: HouseItem }
): ({ [string]: HouseItem }, { [string]: string }, number)
	local out: { [string]: HouseItem } = {}
	local styles: { [string]: string } = {}
	local refund = 0
	local maxUid = 0
	local index = PlacementGrid.NewIndex()

	-- 1. Pisos y paredes sueltos, por casilla y por línea
	local floors: { [string]: string } = {} -- casilla -> acabado
	local walled: { [string]: boolean } = {}
	local loose: { { Item: HouseItem, Def: LegacyPiece, Cells: { string } } } = {}
	local cells: { { Level: number, X: number, Z: number } } = {}
	local function edgeId(level: number, vertical: boolean, x: number, z: number): string
		return HouseLayout.WallKey(level, vertical, x, z)
	end
	for _, uid in ipairs(sortedUids(old)) do
		local item = old[uid]
		maxUid = math.max(maxUid, tonumber(uid) or 0)
		local def = LEGACY[item.ItemId]
		if not def then
			out[uid] = table.clone(item)
			continue
		end
		local ids: { string } = {}
		if def.Kind == "Floor" or def.Kind == "Roof" then
			for dx = 0, def.Size - 1 do
				for dz = 0, def.Size - 1 do
					local x, z = item.Gx + dx, item.Gz + dz
					table.insert(ids, cellId(item.Level, x, z))
					if def.Kind == "Floor" then
						floors[cellId(item.Level, x, z)] = def.Finish :: string
						table.insert(cells, { Level = item.Level, X = x, Z = z })
					end
				end
			end
		else
			local vertical = normalizeRotation(item.RotDeg) % 180 == 90
			for i = 0, def.Size - 1 do
				local id = edgeId(
					item.Level,
					vertical,
					if vertical then item.Gx else item.Gx + i,
					if vertical then item.Gz + i else item.Gz
				)
				table.insert(ids, id)
				if def.Kind == "Wall" then
					walled[id] = true
				end
			end
		end
		table.insert(loose, { Item = item, Def = def, Cells = ids })
	end
	table.sort(cells, function(a, b)
		if a.Level ~= b.Level then
			return a.Level < b.Level
		end
		return if a.Z == b.Z then a.X < b.X else a.Z < b.Z
	end)

	-- 2. Cuartos: el más grande que quepa entero sobre piso libre. Primero sin paredes en medio.
	local kept: { [string]: boolean } = {} -- casillas y líneas que ya representa un cuarto
	local rooms: { PlacementGrid.Piece } = {}
	local function makeRoom(id: string, level: number, x: number, z: number, rot: number)
		local def = assert(HouseCatalogConfig.GetById(id))
		return {
			Uid = tostring(maxUid + 1),
			ItemId = id,
			Size = MeasureConfig.Get(def.SizeId),
			Gx = x,
			Gz = z,
			RotDeg = rot,
			Level = level,
			BaseY = 0,
		} :: PlacementGrid.Piece
	end
	local function tryRoom(
		shape: string,
		level: number,
		x: number,
		z: number,
		rot: number,
		strict: boolean
	)
		local probe = makeRoom(`Cuarto_{shape}`, level, x, z, rot)
		local w, d = PlacementGrid.Footprint(probe.Size, rot)
		local walls, perimeter, stone = 0, 0, 0
		for dx = 0, w - 1 do
			for dz = 0, d - 1 do
				local cx, cz = x + dx, z + dz
				local finish = floors[cellId(level, cx, cz)]
				if not finish or kept[cellId(level, cx, cz)] then
					return
				end
				stone += if finish == "Piedra" then 1 else 0
				if
					strict
					and (
						(dx > 0 and walled[edgeId(level, true, cx, cz)])
						or (dz > 0 and walled[edgeId(level, false, cx, cz)])
					)
				then
					return
				end
			end
		end
		if HouseLayout.FindRoomProblem(index, probe) then
			return
		end
		local border: { string } = {}
		for i = 0, w - 1 do
			table.insert(border, edgeId(level, false, x + i, z))
			table.insert(border, edgeId(level, false, x + i, z + d))
		end
		for i = 0, d - 1 do
			table.insert(border, edgeId(level, true, x, z + i))
			table.insert(border, edgeId(level, true, x + w, z + i))
		end
		for _, id in ipairs(border) do
			perimeter += 1
			walls += if walled[id] then 1 else 0
		end
		-- Con menos de la mitad del contorno cerrado era un patio: pasa a terraza
		if walls * 2 < perimeter then
			probe = makeRoom(`Terraza_{shape}`, level, x, z, rot)
		else
			for _, id in ipairs(border) do
				kept[id] = true
			end
		end
		if stone * 2 > w * d then
			probe.Finish = "Piedra"
		end
		maxUid += 1
		for dx = 0, w - 1 do
			for dz = 0, d - 1 do
				kept[cellId(level, x + dx, z + dz)] = true
			end
		end
		PlacementGrid.Add(index, probe)
		table.insert(rooms, probe)
		out[probe.Uid] = {
			ItemId = probe.ItemId,
			Gx = x,
			Gz = z,
			RotDeg = rot,
			Level = level,
			Finish = probe.Finish,
		}
	end
	for level = 1, HouseCatalogConfig.MaxFloorLevel do
		for _, strict in ipairs({ true, false }) do
			for _, shape in ipairs(ROOM_SHAPES) do
				for _, cell in ipairs(cells) do
					if cell.Level == level and cell.X % 2 == 1 and cell.Z % 2 == 0 then
						tryRoom(shape, level, cell.X, cell.Z, 0, strict)
						tryRoom(shape, level, cell.X, cell.Z, 90, strict)
					end
				end
			end
		end
	end

	-- 3. Puertas y ventanas: cada una pasa al tramo que más ocupa y que siga libre
	local sections: { [string]: boolean } = {}
	for _, room in ipairs(rooms) do
		if room.Size.Room == "Cuarto" then
			for _, s in ipairs(HouseLayout.GetSections(index, room)) do
				sections[s.Key] = true
				local open = true
				for i = 0, 1 do
					local x = if s.Vertical then s.Gx else s.Gx + i
					local z = if s.Vertical then s.Gz + i else s.Gz
					open = open and not walled[edgeId(room.Level, s.Vertical, x, z)]
				end
				if open then
					styles[s.Key] = "Arco"
				end
			end
		end
	end
	for _, entry in ipairs(loose) do
		local item, def = entry.Item, entry.Def
		if def.Kind == "Wall" and def.Style then
			local vertical = normalizeRotation(item.RotDeg) % 180 == 90
			local from = if vertical then item.Gz else item.Gx
			local offset = if vertical then 0 else 1
			local first = math.floor((from - offset) / 2) * 2 + offset
			for _, at in ipairs({ first, first + 2 }) do
				local key = edgeId(
					item.Level,
					vertical,
					if vertical then item.Gx else at,
					if vertical then at else item.Gz
				)
				if at < from + def.Size and sections[key] and not styles[key] then
					styles[key] = def.Style
					break
				end
			end
		end
	end

	-- 4. Lo que ningún cuarto representa se devuelve al costo pagado
	for _, entry in ipairs(loose) do
		local covered = entry.Def.Kind ~= "Rail"
		for _, id in ipairs(entry.Cells) do
			covered = covered and kept[id] == true
		end
		if not covered then
			refund += entry.Def.Cost
		end
	end

	for _, room in ipairs(rooms) do
		HouseLayout.Connect(index, styles, room, false)
	end
	styles = HouseLayout.PruneStyles(HouseLayout.ComputeWalls(index, styles), styles)
	return out, styles, refund
end

return LayoutMigration

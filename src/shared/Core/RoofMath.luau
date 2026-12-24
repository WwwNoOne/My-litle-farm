--!strict
-- Techo automático a cuatro aguas para cualquier forma de casa. Lógica pura en módulos de 4 studs.
--
-- La altura de cada punto es su distancia al borde: con eso salen solas las aguas, las esquinas y los
-- encuentros de las casas en L o T. Los cuartos van en retícula de 2 módulos, así que cada casilla es
-- siempre una rampa, una esquina saliente o una esquina entrante (dos rampas cruzadas).

local RoofMath = {}

export type CellSet = { [string]: { X: number, Z: number } }
export type Rect = { X: number, Z: number, W: number, D: number }
-- Rampa de 1 módulo de fondo que sube hacia (RiseX, RiseZ); X, Z es su esquina mínima.
export type Slope = {
	X: number,
	Z: number,
	W: number,
	D: number,
	RiseX: number,
	RiseZ: number,
	Step: number,
}
-- Esquina saliente: solo su vértice hacia (HighX, HighZ) está alto.
export type Hip = { X: number, Z: number, HighX: number, HighZ: number, Step: number }
export type Eave = { X: number, Z: number, Length: number, Vertical: boolean }
export type Roof = { Slopes: { Slope }, Hips: { Hip }, Eaves: { Eave }, Height: number }

local function key(x: number, z: number): string
	return `{x},{z}`
end

local function sorted(cells: CellSet): { { X: number, Z: number } }
	local list: { { X: number, Z: number } } = {}
	for _, cell in pairs(cells) do
		table.insert(list, cell)
	end
	table.sort(list, function(a, b)
		return if a.Z == b.Z then a.X < b.X else a.Z < b.Z
	end)
	return list
end

-- Une casillas en pocos rectángulos (para pisos y cielos).
function RoofMath.MergeRects(cells: CellSet): { Rect }
	local used: { [string]: boolean } = {}
	local out: { Rect } = {}
	local function free(x: number, z: number): boolean
		return cells[key(x, z)] ~= nil and not used[key(x, z)]
	end
	for _, cell in ipairs(sorted(cells)) do
		if used[key(cell.X, cell.Z)] then
			continue
		end
		local w, d = 1, 1
		while free(cell.X + w, cell.Z) do
			w += 1
		end
		local grow = true
		while grow do
			for x = cell.X, cell.X + w - 1 do
				if not free(x, cell.Z + d) then
					grow = false
					break
				end
			end
			if grow then
				d += 1
			end
		end
		for x = cell.X, cell.X + w - 1 do
			for z = cell.Z, cell.Z + d - 1 do
				used[key(x, z)] = true
			end
		end
		table.insert(out, { X = cell.X, Z = cell.Z, W = w, D = d })
	end
	return out
end

-- Distancia de cada vértice al borde, contando diagonales como 1.
function RoofMath.GetHeights(cells: CellSet): { [string]: number }
	local heights: { [string]: number } = {}
	local queue: { { X: number, Z: number } } = {}
	local vertices: CellSet = {}
	for _, cell in pairs(cells) do
		for dx = 0, 1 do
			for dz = 0, 1 do
				vertices[key(cell.X + dx, cell.Z + dz)] = { X = cell.X + dx, Z = cell.Z + dz }
			end
		end
	end
	for k, v in pairs(vertices) do
		if
			not (
				cells[k]
				and cells[key(v.X - 1, v.Z)]
				and cells[key(v.X, v.Z - 1)]
				and cells[key(v.X - 1, v.Z - 1)]
			)
		then
			heights[k] = 0
			table.insert(queue, v)
		end
	end
	local head = 1
	while head <= #queue do
		local v = queue[head]
		head += 1
		for dx = -1, 1 do
			for dz = -1, 1 do
				local k = key(v.X + dx, v.Z + dz)
				if vertices[k] and not heights[k] then
					heights[k] = heights[key(v.X, v.Z)] + 1
					table.insert(queue, vertices[k])
				end
			end
		end
	end
	return heights
end

-- isHigher(x, z): hay un cuarto o terraza de la planta superior en esa casilla (ahí no cabe alero).
function RoofMath.Build(cells: CellSet, isHigher: (number, number) -> boolean): Roof
	local heights = RoofMath.GetHeights(cells)
	local roof: Roof = { Slopes = {}, Hips = {}, Eaves = {}, Height = 0 }
	-- Rampas sueltas agrupadas por dirección y altura, para unirlas en tiras
	local ramps: { [string]: { Cells: CellSet, RiseX: number, RiseZ: number, Step: number } } = {}

	local function addRamp(x: number, z: number, riseX: number, riseZ: number, step: number)
		local id = `{riseX},{riseZ},{step}`
		if not ramps[id] then
			ramps[id] = { Cells = {}, RiseX = riseX, RiseZ = riseZ, Step = step }
		end
		ramps[id].Cells[key(x, z)] = { X = x, Z = z }
	end

	for _, cell in ipairs(sorted(cells)) do
		local x, z = cell.X, cell.Z
		local h00, h10 = heights[key(x, z)], heights[key(x + 1, z)]
		local h01, h11 = heights[key(x, z + 1)], heights[key(x + 1, z + 1)]
		local low = math.min(h00, h10, h01, h11)
		local a, b, c, d = h00 > low, h10 > low, h01 > low, h11 > low
		roof.Height = math.max(roof.Height, h00, h10, h01, h11)
		local count = (if a then 1 else 0)
			+ (if b then 1 else 0)
			+ (if c then 1 else 0)
			+ (if d then 1 else 0)
		if count == 1 then
			table.insert(roof.Hips, {
				X = x,
				Z = z,
				HighX = if b or d then 1 else -1,
				HighZ = if c or d then 1 else -1,
				Step = low,
			})
		else
			if b and d then
				addRamp(x, z, 1, 0, low)
			end
			if a and c then
				addRamp(x, z, -1, 0, low)
			end
			if c and d then
				addRamp(x, z, 0, 1, low)
			end
			if a and b then
				addRamp(x, z, 0, -1, low)
			end
		end
	end

	for _, ramp in pairs(ramps) do
		local along = ramp.RiseX == 0 -- las que suben en Z se alargan en X
		for _, cell in ipairs(sorted(ramp.Cells)) do
			local bx = if along then cell.X - 1 else cell.X
			local bz = if along then cell.Z else cell.Z - 1
			if ramp.Cells[key(bx, bz)] then
				continue -- no es el comienzo de la tira
			end
			local length = 1
			while
				ramp.Cells[key(
					cell.X + (if along then length else 0),
					cell.Z + (if along then 0 else length)
				)]
			do
				length += 1
			end
			table.insert(roof.Slopes, {
				X = cell.X,
				Z = cell.Z,
				W = if along then length else 1,
				D = if along then 1 else length,
				RiseX = ramp.RiseX,
				RiseZ = ramp.RiseZ,
				Step = ramp.Step,
			})
		end
	end

	for _, side in ipairs({
		{ Vertical = false, Shift = 0, Dx = 0, Dz = -1 },
		{ Vertical = false, Shift = 1, Dx = 0, Dz = 1 },
		{ Vertical = true, Shift = 0, Dx = -1, Dz = 0 },
		{ Vertical = true, Shift = 1, Dx = 1, Dz = 0 },
	}) do
		local function isEdge(x: number, z: number): boolean
			return cells[key(x, z)] ~= nil
				and cells[key(x + side.Dx, z + side.Dz)] == nil
				and not isHigher(x + side.Dx, z + side.Dz)
		end
		local stepX, stepZ = if side.Vertical then 0 else 1, if side.Vertical then 1 else 0
		for _, cell in ipairs(sorted(cells)) do
			if isEdge(cell.X, cell.Z) and not isEdge(cell.X - stepX, cell.Z - stepZ) then
				local length = 1
				while isEdge(cell.X + stepX * length, cell.Z + stepZ * length) do
					length += 1
				end
				table.insert(roof.Eaves, {
					X = cell.X + (if side.Vertical then side.Shift else 0),
					Z = cell.Z + (if side.Vertical then 0 else side.Shift),
					Length = length,
					Vertical = side.Vertical,
				})
			end
		end
	end
	return roof
end

return RoofMath

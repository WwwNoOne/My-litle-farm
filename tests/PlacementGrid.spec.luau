--!strict

local MeasureConfig = require("../src/shared/Config/MeasureConfig")
local PlacementGrid = require("../src/shared/Core/PlacementGrid")

local counter = 0
local function piece(
	sizeId: string,
	gx: number,
	gz: number,
	rot: number?,
	extra: { [string]: any }?
): PlacementGrid.Piece
	counter += 1
	local e: { [string]: any } = extra or {}
	return {
		Uid = tostring(counter),
		ItemId = sizeId,
		Size = MeasureConfig.Get(sizeId),
		Gx = gx,
		Gz = gz,
		RotDeg = rot or 0,
		Level = e.Level or 1,
		BaseY = 0,
		SurfaceY = e.SurfaceY,
		Hang = e.Hang,
	}
end

local function indexOf(...: PlacementGrid.Piece): PlacementGrid.Index
	local index = PlacementGrid.NewIndex()
	for _, p in ipairs({ ... }) do
		PlacementGrid.Add(index, p)
	end
	return index
end

local function expect(index: PlacementGrid.Index, p: PlacementGrid.Piece, wanted: string?)
	local got = PlacementGrid.FindProblem(index, p)
	assert(got == wanted, `esperado {tostring(wanted)}, obtenido {tostring(got)}`)
end

return {
	["SnapToPoint centers the piece on the cursor"] = function()
		for _, id in ipairs({ "Lampara_Alta", "Mueble_G", "Estructura_G_Largo", "Vehiculo_G" }) do
			local size = MeasureConfig.Get(id)
			for _, rot in ipairs({ 0, 90 }) do
				local gx, gz = PlacementGrid.SnapToPoint(size, rot, 101, 203, 0, 0)
				local cx, cz = PlacementGrid.Center(size, gx, gz, rot, 0, 0)
				assert(math.abs(cx - 101) <= 2 and math.abs(cz - 203) <= 2, id)
			end
		end
	end,

	["Paths keep the 8 stud grid shared with crops"] = function()
		local gx, gz = PlacementGrid.SnapToPoint(MeasureConfig.Get("Camino"), 0, 21, 45, 0, 0)
		assert(gx == 4 and gz == 10, `{gx},{gz}`)
	end,

	["Edge pieces sit on the line between cells and rotate around it"] = function()
		local wall = MeasureConfig.Get("Muro")
		local cx, cz = PlacementGrid.Center(wall, 2, 3, 0, 0, 0)
		assert(cx == 12 and cz == 12)
		cx, cz = PlacementGrid.Center(wall, 2, 3, 90, 0, 0)
		assert(cx == 8 and cz == 16)
	end,

	["Facing and RotationFacing are inverse"] = function()
		for _, rot in ipairs({ 0, 90, 180, 270 }) do
			local dx, dz = PlacementGrid.Facing(rot)
			assert(PlacementGrid.RotationFacing(dx, dz) == rot, tostring(rot))
		end
	end,

	["Same layer overlaps are rejected and neighbours are allowed"] = function()
		local index = indexOf(piece("Mueble_G", 0, 0))
		expect(index, piece("Mueble_P", 1, 1), "Occupied")
		expect(index, piece("Mueble_P", 2, 0), nil)
		expect(index, piece("Mueble_P", 0, 0, 0, { Level = 2 }), "NeedsFloor")
	end,

	["Furniture touches a wall but never crosses it"] = function()
		local index = indexOf(piece("Muro", 0, 2))
		expect(index, piece("Mueble_G", 0, 0), nil)
		expect(index, piece("Mueble_G", 0, 2), nil)
		expect(index, piece("Mueble_G", 0, 1), "CrossesWall")
		index = indexOf(piece("Mueble_G", 0, 0))
		expect(index, piece("Muro", 0, 1), "CrossesObject")
		expect(index, piece("Muro", 0, 2), nil)
		expect(index, piece("Muro", 1, 0, 90), "CrossesObject")
	end,

	["Perpendicular walls meet at a corner; overlapping walls do not"] = function()
		local index = indexOf(piece("Muro", 0, 0))
		expect(index, piece("Muro", 0, 0, 90), nil)
		expect(index, piece("Muro", 1, 0), "Occupied")
		expect(index, piece("Muro", 0, 0, 180), "Occupied")
	end,

	["Lamps go on top of paths, structures do not"] = function()
		local index = indexOf(piece("Camino", 0, 0))
		expect(index, piece("Lampara_Alta", 1, 1), nil)
		expect(index, piece("Estructura_P_Cubo", 0, 0), "OnPath")
		expect(indexOf(piece("Lampara_Alta", 0, 0)), piece("Camino", 0, 0), nil)
		expect(indexOf(piece("Estructura_P_Cubo", 0, 0)), piece("Camino", 2, 2), "Occupied")
	end,

	["Wall ornaments need a plain wall behind the whole piece"] = function()
		local index = indexOf(piece("Muro", 0, 0, 0, { Hang = true }))
		expect(index, piece("Adorno_Pared", 0.5, 0), nil)
		expect(index, piece("Adorno_Pared", 1.5, 0), "NeedsWall")
		expect(index, piece("Adorno_Pared", 0, 0, 90), "NeedsWall")
		expect(indexOf(piece("Muro", 0, 0)), piece("Adorno_Pared", 0, 0), "NeedsWall")
		-- Las dos caras de la misma pared son independientes
		PlacementGrid.Add(index, piece("Adorno_Pared", 0, 0, 0))
		expect(index, piece("Adorno_Pared", 0, 0, 180), nil)
		expect(index, piece("Lampara_Pared", 0.5, 0, 0), "Occupied")
	end,

	["Table ornaments need one table under them"] = function()
		local index =
			indexOf(piece("Mueble_G", 0, 0, 0, { SurfaceY = 3.2 }), piece("Mueble_G", 2, 0))
		expect(index, piece("Adorno_Mesa", 0.5, 1.5), nil)
		expect(index, piece("Adorno_Mesa", 2, 0), "NeedsSurface")
		expect(index, piece("Adorno_Mesa", 5, 5), "NeedsSurface")
		PlacementGrid.Add(index, piece("Adorno_Mesa", 0.5, 1.5))
		expect(index, piece("Adorno_Mesa", 0.5, 1.5), "Occupied")
		expect(index, piece("Adorno_Mesa", 1, 1.5), nil)
	end,

	["Ceiling lamps need a closed room and clear headroom"] = function()
		expect(indexOf(), piece("Lampara_Techo", 1, 0), "NeedsCeiling")
		expect(
			indexOf(piece("Terraza_P_Cuadrado", 1, 0)),
			piece("Lampara_Techo", 1, 0),
			"NeedsCeiling"
		)
		local room = piece("Cuarto_P_Cuadrado", 1, 0)
		expect(indexOf(room), piece("Lampara_Techo", 1, 0), nil)
		expect(
			indexOf(room, piece("Mueble_M_Alto", 1, 0)),
			piece("Lampara_Techo", 1, 0),
			"Occupied"
		)
		expect(
			indexOf(room, piece("Lampara_Techo", 1, 0)),
			piece("Mueble_M_Alto", 1, 0),
			"Occupied"
		)
		expect(indexOf(room, piece("Lampara_Techo", 1, 0)), piece("Mueble_G", 1, 0), nil)
	end,

	["Rooms share one 8 stud lattice"] = function()
		for _, id in ipairs({ "Cuarto_P_Largo", "Cuarto_M_Cuadrado", "Terraza_G_Largo" }) do
			for _, rot in ipairs({ 0, 90 }) do
				for x = 100, 108 do
					local gx, gz = PlacementGrid.SnapToPoint(MeasureConfig.Get(id), rot, x, x, 0, 0)
					assert(gx % 2 == 1 and gz % 2 == 0, `{id}: {gx},{gz}`)
				end
			end
		end
		local gx, gz = PlacementGrid.NormalizePosition(MeasureConfig.Get("Cuarto_P_Largo"), 19, 16)
		assert(gx == 19 and gz == 16)
	end,

	["Stairs need a room above and keep its hole free"] = function()
		local lower = piece("Cuarto_M_Cuadrado", 1, 0)
		local upper = piece("Cuarto_M_Cuadrado", 1, 0, 0, { Level = 2 })
		expect(indexOf(lower), piece("Escalera", 2, 1), "NeedsRoomAbove")
		expect(indexOf(lower, upper), piece("Escalera", 2, 1), nil)
		local index = indexOf(lower, upper, piece("Escalera", 2, 1))
		expect(index, piece("Mueble_P", 2, 2, 0, { Level = 2 }), "Occupied")
		expect(index, piece("Alfombra_M", 1, 0, 0, { Level = 2 }), "Occupied")
		expect(index, piece("Mueble_P", 3, 2, 0, { Level = 2 }), nil)
		-- Una lámpara sobre el hueco sigue siendo válida al recargar la partida
		expect(index, piece("Lampara_Techo", 2, 1, 0, { Level = 2 }), nil)
		index = indexOf(lower, upper, piece("Mueble_P", 2, 2, 0, { Level = 2 }))
		expect(index, piece("Escalera", 2, 1), "Occupied")
		index = indexOf(lower, upper, piece("Muro", 1, 2, 0, { Level = 2 }))
		expect(index, piece("Escalera", 2, 1), "CrossesWall")
	end,

	["Wall ornaments snap to the wall line even when the cursor hits their front"] = function()
		local size = MeasureConfig.Get("Adorno_Pared")
		local _, gz = PlacementGrid.SnapToPoint(size, 0, 10, 23, 0, 0)
		assert(gz == 6, tostring(gz))
		local gx = PlacementGrid.SnapToPoint(size, 90, 23, 10, 0, 0)
		assert(gx == 6, tostring(gx))
	end,

	["Overlaps ignores neighbours that only touch"] = function()
		assert(PlacementGrid.Overlaps(piece("Camino", 0, 0), piece("Lampara_Alta", 1, 1)))
		assert(not PlacementGrid.Overlaps(piece("Camino", 0, 0), piece("Lampara_Alta", 2, 1)))
	end,

	["Moving ignores the piece itself"] = function()
		local sofa = piece("Mueble_M", 0, 0)
		local index = indexOf(sofa)
		local moved = table.clone(sofa)
		moved.Gx = 1
		assert(PlacementGrid.FindProblem(index, moved, sofa.Uid) == nil)
		assert(PlacementGrid.FindProblem(index, moved) == "Occupied")
	end,

	["Removing a support reports everything it holds and keeps the index intact"] = function()
		local dining = piece("Mueble_G", 0, 0, 0, { SurfaceY = 3.2 })
		local vase = piece("Adorno_Mesa", 0, 0)
		local plate = piece("Adorno_Mesa", 1, 1)
		local index = indexOf(dining, vase, plate, piece("Mueble_P", 4, 4))
		assert(#PlacementGrid.GetDependents(index, dining.Uid) == 2)
		assert(#PlacementGrid.GetDependents(index, vase.Uid) == 0)
		assert(PlacementGrid.GetCell(index, 1, "Object", 1, 1) == dining)
		PlacementGrid.Remove(index, dining.Uid)
		assert(PlacementGrid.GetCell(index, 1, "Object", 1, 1) == nil)
	end,

	["Invalid coordinates are detected"] = function()
		assert(PlacementGrid.IsValidNumber(12))
		assert(not PlacementGrid.IsValidNumber(0 / 0))
		assert(not PlacementGrid.IsValidNumber(math.huge))
		assert(not PlacementGrid.IsValidNumber("12"))
		assert(not PlacementGrid.IsValidNumber(nil))
	end,
}

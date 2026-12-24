--!strict

local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local HouseLayout = require("../src/shared/Core/HouseLayout")
local MeasureConfig = require("../src/shared/Config/MeasureConfig")
local PlacementGrid = require("../src/shared/Core/PlacementGrid")

type Piece = PlacementGrid.Piece

local counter = 0
local function piece(itemId: string, gx: number, gz: number, level: number?, rot: number?): Piece
	counter += 1
	local def = assert(HouseCatalogConfig.GetById(itemId), itemId)
	return {
		Uid = tostring(counter),
		ItemId = itemId,
		Size = MeasureConfig.Get(def.SizeId),
		Gx = gx,
		Gz = gz,
		RotDeg = rot or 0,
		Level = level or 1,
		BaseY = 0,
		SurfaceY = def.SurfaceY,
	}
end

type House = { Index: PlacementGrid.Index, Styles: { [string]: string }, Walls: { [string]: any } }

local function newHouse(): House
	return { Index = PlacementGrid.NewIndex(), Styles = {}, Walls = {} }
end

local function put(h: House, p: Piece): Piece
	local problem = if p.Size.Room
		then HouseLayout.FindRoomProblem(h.Index, p)
		else PlacementGrid.FindProblem(h.Index, p)
	assert(problem == nil, `{p.ItemId} en {p.Gx},{p.Gz}: {tostring(problem)}`)
	PlacementGrid.Add(h.Index, p)
	if p.Size.Room then
		HouseLayout.Connect(h.Index, h.Styles, p, true)
		h.Walls = HouseLayout.RebuildWalls(h.Index, h.Styles)
	end
	return p
end

local function count(list: { [any]: any }, match: ((any) -> boolean)?): number
	local n = 0
	for _, v in pairs(list) do
		if not match or match(v) then
			n += 1
		end
	end
	return n
end

local function style(name: string): (any) -> boolean
	return function(wall)
		return wall.Style == name
	end
end

return {
	["A new room is closed on every side, with one door at the front and windows"] = function()
		for _, rot in ipairs({ 0, 90, 180, 270 }) do
			local h = newHouse()
			put(h, piece("Cuarto_M_Largo", 1, 0, 1, rot))
			assert(count(h.Walls) == 14, `{count(h.Walls)} tramos`)
			assert(count(h.Walls, style("Puerta")) == 1)
			assert(count(h.Walls, style("Ventana")) >= 4)
			local dx, dz = PlacementGrid.Facing(rot)
			for _, wall in pairs(h.Walls) do
				if wall.Style == "Puerta" then
					assert(wall.OutX == dx and wall.OutZ == dz, `puerta mal orientada con {rot}`)
				end
			end
		end
	end,

	["Neighbour rooms share one wall with one open passage"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		put(h, piece("Cuarto_M_Cuadrado", 7, 0))
		-- 12 + 12 tramos menos los 3 compartidos
		assert(count(h.Walls) == 21, tostring(count(h.Walls)))
		assert(count(h.Walls, style("Arco")) == 1 and h.Walls["1:V:7,2"].Style == "Arco")
		assert(h.Walls["1:V:7,0"].Style == "Lisa" and h.Walls["1:V:7,0"].OutX == 0)
		-- El segundo no necesita otra puerta a la calle
		assert(count(h.Walls, style("Puerta")) == 1)
	end,

	["Terraces have railings, a way in and a door to the room, never a wall between them"] = function()
		local h = newHouse()
		put(h, piece("Terraza_P_Cuadrado", 1, 0))
		assert(count(h.Walls, function(w)
			return w.Kind == "Baranda"
		end) == 8)
		assert(count(h.Walls, style("Abierto")) == 4)
		put(h, piece("Terraza_P_Cuadrado", 5, 0))
		assert(h.Walls["1:V:5,0"] == nil and h.Walls["1:V:5,2"] == nil)
		put(h, piece("Cuarto_P_Cuadrado", 1, 4))
		local shared = h.Walls["1:H:1,4"]
		assert(shared.Kind == "Muro" and shared.OutZ == -1 and not shared.Void)
		assert(shared.Style == "Puerta" or h.Walls["1:H:3,4"].Style == "Puerta")
	end,

	["Upper rooms need closed rooms below and never open to the void"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		put(h, piece("Terraza_M_Cuadrado", 7, 0))
		local index = h.Index
		assert(
			HouseLayout.FindRoomProblem(index, piece("Cuarto_M_Cuadrado", 3, 0, 2))
				== "NeedsRoomBelow"
		)
		assert(
			HouseLayout.FindRoomProblem(index, piece("Cuarto_P_Cuadrado", 7, 0, 2))
				== "NeedsRoomBelow"
		)
		put(h, piece("Cuarto_P_Cuadrado", 1, 0, 2))
		for _, wall in pairs(h.Walls) do
			if wall.Level == 2 then
				assert(wall.Style == "Lisa" or wall.Style == "Ventana", wall.Style)
				assert(HouseLayout.CheckStyle(index, wall, "Puerta") == "OpensToVoid")
			end
		end
		assert(HouseLayout.ResolveStyle("Muro", 2, true, "Arco") == "Ventana")
		assert(HouseLayout.ResolveStyle("Baranda", 2, true, "Abierto") == "Baranda")
	end,

	["Rooms never overlap nor cut through outdoor furniture"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_P_Cuadrado", 1, 0))
		put(h, piece("SofaMadera", 8, 1))
		assert(HouseLayout.FindRoomProblem(h.Index, piece("Cuarto_P_Largo", 3, 0)) == "Occupied")
		assert(
			HouseLayout.FindRoomProblem(h.Index, piece("Cuarto_P_Cuadrado", 5, 0))
				== "CrossesObject"
		)
		assert(HouseLayout.FindRoomProblem(h.Index, piece("Cuarto_P_Largo", 5, 0)) == nil)
	end,

	["Magnet joins a room left slightly off, and leaves distant ones alone"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_P_Cuadrado", 11, 10))
		local gx, gz = HouseLayout.Magnet(h.Index, piece("Cuarto_P_Cuadrado", 17, 10))
		assert(gx == 15 and gz == 10, `{gx},{gz}`)
		gx, gz = HouseLayout.Magnet(h.Index, piece("Cuarto_P_Cuadrado", 13, 10))
		assert(gx == 15 and gz == 10, `{gx},{gz}`)
		gx, gz = HouseLayout.Magnet(h.Index, piece("Cuarto_P_Cuadrado", 31, 10))
		assert(gx == 31 and gz == 10)
	end,

	["A decorated wall cannot be opened and passages avoid it"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		h.Styles["1:V:7,2"] = nil
		h.Walls = HouseLayout.RebuildWalls(h.Index, h.Styles)
		put(h, piece("CuadroPaisaje", 7, 2.5, 1, 90))
		assert(HouseLayout.CheckStyle(h.Index, h.Walls["1:V:7,2"], "Ventana") == "HasDecoration")
		assert(HouseLayout.CheckStyle(h.Index, h.Walls["1:V:7,0"], "Ventana") == nil)
		put(h, piece("Cuarto_M_Cuadrado", 7, 0))
		assert(h.Walls["1:V:7,2"].Style == "Lisa")
		assert(count(h.Walls, style("Arco")) == 1)
	end,

	["Contents include furniture and own pictures but not the neighbour's"] = function()
		local h = newHouse()
		local a = put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		put(h, piece("Cuarto_M_Cuadrado", 7, 0))
		local bed = put(h, piece("CamaCozy", 1, 0))
		local mine = put(h, piece("CuadroPaisaje", 7, 0.5, 1, 90))
		put(h, piece("CuadroPaisaje", 7, 0.5, 1, 270))
		put(h, piece("CamaCozy", 9, 2))
		local contents = HouseLayout.GetContents(h.Index, a)
		assert(#contents == 2, `{#contents}`)
		assert(contents[1] == bed and contents[2] == mine)
	end,

	["Moving a room carries its contents, keeps its windows and frees the old site"] = function()
		for _, rot in ipairs({ 0, 90, 180, 270 }) do
			local h = newHouse()
			local room = put(h, piece("Cuarto_M_Largo", 11, 10))
			put(h, piece("MesaRustica", 12, 12))
			put(h, piece("Jarron", 12.5, 12.5))
			put(h, piece("CuadroPaisaje", 18, 10, 1, 180))
			local before = count(h.Walls, style("Ventana"))
			local plan, problem = HouseLayout.PlanMove(
				h.Index,
				h.Styles,
				room,
				{ Gx = 13, Gz = 12, RotDeg = rot, Level = 1 }
			)
			assert(plan, `giro {rot}: {tostring(problem)}`)
			assert(#plan.Pieces == 4 and plan.Pieces[1].Uid == room.Uid)

			local after = newHouse()
			after.Styles = plan.Styles
			for i, p in ipairs(plan.Pieces) do
				local issue = if i == 1
					then HouseLayout.FindRoomProblem(after.Index, p)
					else PlacementGrid.FindProblem(after.Index, p)
				assert(issue == nil, `giro {rot}: {p.ItemId} {tostring(issue)}`)
				PlacementGrid.Add(after.Index, p)
				if i == 1 then
					after.Walls = HouseLayout.RebuildWalls(after.Index, after.Styles)
				end
			end
			assert(count(after.Walls) == 14 and count(after.Walls, style("Puerta")) == 1)
			assert(count(after.Walls, style("Ventana")) == before, `giro {rot}`)
			-- El original no cambia: es solo un plan
			assert(h.Index.ByUid[room.Uid].Gx == 11 and count(h.Walls) == 14)
		end
	end,

	["Moving is refused over another room, outdoor furniture or with a floor above"] = function()
		local h = newHouse()
		local a = put(h, piece("Cuarto_P_Cuadrado", 1, 0))
		local b = put(h, piece("Cuarto_P_Cuadrado", 11, 0))
		put(h, piece("CamaCozy", 1, 0))
		put(h, piece("SofaMadera", 21, 0))
		local function try(room: Piece, gx: number, gz: number, level: number?): string?
			local _, problem = HouseLayout.PlanMove(
				h.Index,
				h.Styles,
				room,
				{ Gx = gx, Gz = gz, RotDeg = 0, Level = level or 1 }
			)
			return problem
		end
		assert(try(a, 9, 0) == "Occupied")
		assert(try(a, 21, 0) == "ContentsBlocked")
		assert(try(a, 11, 0, 2) == nil)
		assert(try(b, 11, 0, 2) == "NeedsRoomBelow")
		put(h, piece("Terraza_P_Cuadrado", 1, 0, 2))
		assert(try(a, 1, 10) == "HasRoomAbove")
		local _, problem = HouseLayout.PlanRemove(h.Index, h.Styles, a)
		assert(problem == "HasRoomAbove")
	end,

	["Removing an upper room also takes the stairs that reached it"] = function()
		local h = newHouse()
		local lower = put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		local upper = put(h, piece("Cuarto_M_Cuadrado", 1, 0, 2))
		local stairs = put(h, piece("EscaleraInterior", 2, 1))
		put(h, piece("SillonCozy", 4, 4, 2))
		put(h, piece("SillonCozy", 4, 4, 1))
		local cells = HouseLayout.GetFloorCells(h.Index, upper)
		assert(count(cells) == 36 - 3 and cells["2,1"] == nil and cells["2,3"] == nil)
		assert(count(HouseLayout.GetFloorCells(h.Index, lower)) == 36)
		local taken = assert(HouseLayout.PlanRemove(h.Index, h.Styles, upper))
		assert(#taken == 2 and (taken[1] == stairs or taken[2] == stairs))
		local _, problem = HouseLayout.PlanMove(
			h.Index,
			h.Styles,
			upper,
			{ Gx = 1, Gz = 0, RotDeg = 90, Level = 2 }
		)
		assert(problem == "HasStairs")
	end,

	["The roof covers only rooms with nothing above"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_M_Cuadrado", 1, 0))
		put(h, piece("Terraza_P_Cuadrado", 7, 0))
		put(h, piece("Terraza_P_Cuadrado", 1, 0, 2))
		assert(count(HouseLayout.GetRoofCells(h.Index, 1)) == 36 - 16)
		assert(count(HouseLayout.GetRoofCells(h.Index, 2)) == 0)
	end,

	["PruneStyles forgets walls that no longer exist"] = function()
		local h = newHouse()
		put(h, piece("Cuarto_P_Cuadrado", 1, 0))
		h.Styles["3:V:9,9"] = "Ventana"
		h.Styles["1:H:1,0"] = "Lisa"
		local pruned = HouseLayout.PruneStyles(h.Walls, h.Styles)
		assert(pruned["3:V:9,9"] == nil and count(pruned) > 0)
	end,

	["The starter cabin loads without conflicts and has a door"] = function()
		local h = newHouse()
		local list = {}
		for uid, item in pairs(HouseCatalogConfig.CreateStarterHouseItems()) do
			table.insert(list, { Uid = uid, Item = item })
		end
		table.sort(list, function(a, b)
			return a.Uid < b.Uid
		end)
		for _, entry in ipairs(list) do
			put(h, piece(entry.Item.ItemId, entry.Item.Gx, entry.Item.Gz))
		end
		assert(count(h.Walls, style("Puerta")) == 1 and count(h.Walls) == 14)
	end,
}

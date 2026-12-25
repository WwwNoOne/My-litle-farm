--!strict

local HouseCabin = require("../src/shared/Core/HouseCabin")
local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local HouseLayout = require("../src/shared/Core/HouseLayout")
local MeasureConfig = require("../src/shared/Config/MeasureConfig")
local PlacementGrid = require("../src/shared/Core/PlacementGrid")

type Piece = PlacementGrid.Piece
type Entry = HouseCatalogConfig.SavedPlacement

local TEMPLATE: { Entry } = HouseCatalogConfig.CabinTemplate

local counter = 0
local function piece(itemId: string, gx: number, gz: number, rot: number?): Piece
	counter += 1
	local def = assert(HouseCatalogConfig.GetById(itemId), itemId)
	return {
		Uid = tostring(counter),
		ItemId = itemId,
		Size = MeasureConfig.Get(def.SizeId),
		Gx = gx,
		Gz = gz,
		RotDeg = rot or 0,
		Level = 1,
		BaseY = 0,
		SurfaceY = def.SurfaceY,
	}
end

local function anywhere(_room: Piece): boolean
	return true
end

-- Coloca el plan como lo hace HouseService y comprueba que nada choque.
local function build(index: PlacementGrid.Index, plan: { Entry }): { [string]: any }
	local styles: { [string]: string } = {}
	local walls: { [string]: any } = {}
	for _, entry in ipairs(plan) do
		local p = piece(entry.ItemId, entry.Gx, entry.Gz, entry.RotDeg)
		local problem = if p.Size.Room
			then HouseLayout.FindRoomProblem(index, p)
			else PlacementGrid.FindProblem(index, p)
		assert(problem == nil, `{p.ItemId} en {p.Gx},{p.Gz}: {tostring(problem)}`)
		PlacementGrid.Add(index, p)
		if p.Size.Room then
			HouseLayout.Connect(index, styles, p, true)
			walls = HouseLayout.RebuildWalls(index, styles)
		end
	end
	return walls
end

local function countStyle(walls: { [string]: any }, style: string): number
	local n = 0
	for _, wall in pairs(walls) do
		if wall.Style == style then
			n += 1
		end
	end
	return n
end

return {
	["An empty yard gets the whole template in its usual place"] = function()
		local index = PlacementGrid.NewIndex()
		local plan = assert(HouseCabin.Plan(index, anywhere))
		assert(#plan == #TEMPLATE)
		for i, entry in ipairs(plan) do
			local wanted = TEMPLATE[i]
			assert(entry.ItemId == wanted.ItemId and entry.RotDeg == wanted.RotDeg)
			assert(entry.Gx == wanted.Gx and entry.Gz == wanted.Gz, entry.ItemId)
		end
		assert(next(index.ByUid) == nil, "planear no coloca nada")
	end,

	["The cabin has what the story needs"] = function()
		local index = PlacementGrid.NewIndex()
		local walls = build(index, assert(HouseCabin.Plan(index, anywhere)))
		assert(countStyle(walls, "Puerta") == 1 and countStyle(walls, "Ventana") >= 1)
		local stations: { [string]: boolean } = {}
		for _, p in pairs(index.ByUid) do
			local def = HouseCatalogConfig.GetById(p.ItemId)
			if def and def.HouseStation then
				stations[def.HouseStation] = true
			end
		end
		for _, station in ipairs({ "Bed", "DiningTable", "Kitchen", "TaskBoard" }) do
			assert(stations[station], station)
		end
		-- Se puede entrar: nada tapa la puerta por dentro
		for _, wall in pairs(walls) do
			if wall.Style == "Puerta" then
				for along = 0, 1 do
					local x = if wall.Vertical then wall.Gx else wall.Gx + along
					local z = if wall.Vertical then wall.Gz + along else wall.Gz
					if wall.OutX > 0 then
						x -= 1
					elseif wall.OutZ > 0 then
						z -= 1
					end
					assert(not PlacementGrid.GetCell(index, 1, "Object", x, z), "puerta tapada")
				end
			end
		end
	end,

	["It moves next to a terrace and stays on the room grid"] = function()
		local index = PlacementGrid.NewIndex()
		PlacementGrid.Add(index, piece("Terraza_P_Cuadrado", 19, 16))
		assert(not HouseCabin.HasRoom(index), "una terraza no es una casa")
		local plan = assert(HouseCabin.Plan(index, anywhere))
		local dx, dz = plan[1].Gx - TEMPLATE[1].Gx, plan[1].Gz - TEMPLATE[1].Gz
		assert(dx ~= 0 or dz ~= 0)
		assert(dx % 2 == 0 and dz % 2 == 0, "fuera de la retícula")
		assert(#plan == #TEMPLATE)
		build(index, plan)
		assert(HouseCabin.HasRoom(index))
	end,

	["It leaves the yard alone and never repeats a gifted piece"] = function()
		local index = PlacementGrid.NewIndex()
		local bed = piece(TEMPLATE[2].ItemId, TEMPLATE[2].Gx, TEMPLATE[2].Gz)
		bed.Free = true
		PlacementGrid.Add(index, bed)
		local plan = assert(HouseCabin.Plan(index, anywhere))
		assert(plan[1].Gx ~= TEMPLATE[1].Gx or plan[1].Gz ~= TEMPLATE[1].Gz, "encima de la cama")
		assert(#plan == #TEMPLATE - 1)
		for _, entry in ipairs(plan) do
			assert(entry.ItemId ~= bed.ItemId, "cama duplicada")
		end
		build(index, plan)
		bed.Free = nil -- comprada: la cabaña trae la suya
		local other = PlacementGrid.NewIndex()
		PlacementGrid.Add(other, bed)
		assert(#assert(HouseCabin.Plan(other, anywhere)) == #TEMPLATE)
	end,

	["It respects the terrain and gives up when nothing fits"] = function()
		local index = PlacementGrid.NewIndex()
		local plan = assert(HouseCabin.Plan(index, function(room)
			return room.Gx >= 25
		end))
		assert(plan[1].Gx == 25 and plan[1].Gz == TEMPLATE[1].Gz, "el hueco más cercano")
		assert(HouseCabin.Plan(index, function()
			return false
		end) == nil)
	end,

	["It never leaves the house zone"] = function()
		local index = PlacementGrid.NewIndex()
		local bounds = HouseCatalogConfig.ZoneBounds
		HouseCabin.Plan(index, function(room)
			local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
			assert(room.Gx >= 0 and room.Gz >= 0)
			assert(bounds.MinX + (room.Gx + w) * MeasureConfig.Module <= bounds.MaxX)
			assert(bounds.MinZ + (room.Gz + d) * MeasureConfig.Module <= bounds.MaxZ)
			return false
		end)
	end,
}

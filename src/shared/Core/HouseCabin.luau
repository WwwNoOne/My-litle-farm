--!strict
-- Lógica pura de la cabaña plantilla (HouseCatalogConfig.CabinTemplate): cuándo hace falta y en qué
-- hueco de la zona de la casa cabe sin tocar lo que el jugador haya dejado en el patio.

local HouseCatalogConfig = require("../Config/HouseCatalogConfig")
local MeasureConfig = require("../Config/MeasureConfig")
local PlacementGrid = require("./PlacementGrid")

type Piece = PlacementGrid.Piece
type Index = PlacementGrid.Index

local STEP = 2 -- los cuartos encajan cada 8 studs

local HouseCabin = {}

-- Una terraza sola no cuenta: hace falta un cuarto cerrado en la planta baja.
function HouseCabin.HasRoom(index: Index): boolean
	for _, piece in pairs(index.ByUid) do
		if piece.Size.Room == "Cuarto" and piece.Level == 1 then
			return true
		end
	end
	return false
end

local function isClear(index: Index, room: Piece): boolean
	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	for x = room.Gx, room.Gx + w - 1 do
		for z = room.Gz, room.Gz + d - 1 do
			for _, layer in ipairs({ "Floor", "Object", "Rug" }) do
				if PlacementGrid.GetCell(index, 1, layer, x, z) then
					return false
				end
			end
		end
	end
	return true
end

-- Piezas de la plantilla en el hueco libre más cercano a su sitio, con el cuarto primero. Los muebles
-- regalados que el jugador ya sacó al patio no se repiten. nil si no queda hueco.
function HouseCabin.Plan(
	index: Index,
	canUse: ((Piece) -> boolean)?
): { HouseCatalogConfig.SavedPlacement }?
	local template = HouseCatalogConfig.CabinTemplate
	local home = template[1]
	local size = MeasureConfig.Get((HouseCatalogConfig.GetById(home.ItemId) :: any).SizeId)
	local w, d = PlacementGrid.Footprint(size, home.RotDeg)
	local zone = HouseCatalogConfig.ZoneBounds
	local maxX = (zone.MaxX - zone.MinX) / MeasureConfig.Module - w
	local maxZ = (zone.MaxZ - zone.MinZ) / MeasureConfig.Module - d

	local spots: { { X: number, Z: number, Distance: number } } = {}
	for x = home.Gx % STEP, maxX, STEP do
		for z = home.Gz % STEP, maxZ, STEP do
			table.insert(spots, {
				X = x,
				Z = z,
				Distance = (x - home.Gx) ^ 2 + (z - home.Gz) ^ 2,
			})
		end
	end
	table.sort(spots, function(a, b)
		if a.Distance ~= b.Distance then
			return a.Distance < b.Distance
		elseif a.X ~= b.X then
			return a.X < b.X
		end
		return a.Z < b.Z
	end)

	local kept: { [string]: boolean } = {}
	for _, piece in pairs(index.ByUid) do
		if piece.Free then
			kept[piece.ItemId] = true
		end
	end

	for _, spot in ipairs(spots) do
		local room: Piece = {
			Uid = "Cabaña",
			ItemId = home.ItemId,
			Size = size,
			Gx = spot.X,
			Gz = spot.Z,
			RotDeg = home.RotDeg,
			Level = 1,
			BaseY = 0,
		}
		if isClear(index, room) and (not canUse or canUse(room)) then
			local out: { HouseCatalogConfig.SavedPlacement } = {}
			for i, entry in ipairs(template) do
				if i == 1 or not kept[entry.ItemId] then
					local copy = table.clone(entry)
					copy.Gx += spot.X - home.Gx
					copy.Gz += spot.Z - home.Gz
					table.insert(out, copy)
				end
			end
			return out
		end
	end
	return nil
end

return HouseCabin

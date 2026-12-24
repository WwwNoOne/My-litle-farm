--!strict

local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local LayoutMigration = require("../src/shared/Core/LayoutMigration")
local MeasureConfig = require("../src/shared/Config/MeasureConfig")
local PlacementGrid = require("../src/shared/Core/PlacementGrid")
local SaveSchema = require("../src/shared/Core/SaveSchema")

type Item = { ItemId: string, Gx: number, Gz: number, RotDeg: number, Level: number }

-- Cabaña inicial tal como la guardaba la versión 1 (paredes centradas en su casilla).
local function oldStarterHouse(): { [string]: Item }
	local out: { [string]: Item } = {}
	local n = 0
	local function add(id: string, gx: number, gz: number, rot: number)
		n += 1
		out[tostring(n)] = { ItemId = id, Gx = gx, Gz = gz, RotDeg = rot, Level = 1 }
	end
	for gx = 19, 25, 2 do
		for gz = 16, 20, 2 do
			add("PisoTablones", gx, gz, 0)
			add("TechoTeja", gx, gz, 0)
		end
	end
	for i, id in ipairs({ "ParedVentana", "ParedPuerta", "ParedVentana", "ParedMadera" }) do
		add(id, 17 + i * 2, 16, 0)
	end
	for i, id in ipairs({ "ParedMadera", "ParedVentana", "ParedVentana", "ParedMadera" }) do
		add(id, 17 + i * 2, 21, 180)
	end
	add("ParedMadera", 19, 17, 90)
	add("ParedVentana", 19, 19, 90)
	add("ParedMadera", 26, 17, 270)
	add("ParedVentana", 26, 19, 270)
	add("CamaCozy", 24, 19, 0)
	add("MesaRustica", 20, 18, 0)
	add("LamparaMesa", 23, 19, 0)
	return out
end

-- Índice con las piezas sueltas de la versión 2, que ya no están en el catálogo.
local OLD_SIZES: { [string]: any } = {
	PisoTablones = {
		X = 8,
		Z = 8,
		Y = 0.4,
		Mount = "Cell",
		Layer = "Floor",
		OnPath = false,
		Snap = 1,
	},
	TechoTeja = { X = 8, Z = 8, Y = 1.4, Mount = "Cell", Layer = "Roof", OnPath = false, Snap = 1 },
	ParedMadera = { X = 8, Z = 1, Y = 12, Mount = "Edge", Layer = "Wall", OnPath = false, Snap = 1 },
	ParedMaderaMedia = {
		X = 4,
		Z = 1,
		Y = 12,
		Mount = "Edge",
		Layer = "Wall",
		OnPath = false,
		Snap = 1,
	},
}
OLD_SIZES.ParedVentana = OLD_SIZES.ParedMadera
OLD_SIZES.ParedPuerta = OLD_SIZES.ParedMadera

local function indexHouse(items: { [string]: Item }): (PlacementGrid.Index, number)
	local index = PlacementGrid.NewIndex()
	local problems = 0
	for uid, item in pairs(items) do
		local def = HouseCatalogConfig.GetById(item.ItemId)
		local p: PlacementGrid.Piece = {
			Uid = uid,
			ItemId = item.ItemId,
			Size = if def then MeasureConfig.Get(def.SizeId) else OLD_SIZES[item.ItemId],
			Gx = item.Gx,
			Gz = item.Gz,
			RotDeg = item.RotDeg,
			Level = item.Level,
			BaseY = 0,
		}
		if PlacementGrid.FindProblem(index, p) then
			problems += 1
		end
		PlacementGrid.Add(index, p)
	end
	return index, problems
end

local function assertClosedCabin(index: PlacementGrid.Index)
	for x = 19, 26 do
		assert(PlacementGrid.GetEdge(index, 1, false, x, 16), `norte abierto en {x}`)
		assert(PlacementGrid.GetEdge(index, 1, false, x, 22), `sur abierto en {x}`)
	end
	for z = 16, 21 do
		assert(PlacementGrid.GetEdge(index, 1, true, 19, z), `oeste abierto en {z}`)
		assert(PlacementGrid.GetEdge(index, 1, true, 27, z), `este abierto en {z}`)
	end
end

return {
	["Farm structures keep their world position"] = function()
		local out = LayoutMigration.ConvertStructures({
			["1"] = { BuildId = "Granero", Gx = 30, Gz = 40, RotDeg = 90 },
			["2"] = { BuildId = "CercaMadera", Gx = 10, Gz = 12, RotDeg = 0 },
			["3"] = { BuildId = "CercaMadera", Gx = 10, Gz = 12, RotDeg = 90 },
			["4"] = { BuildId = "CaminoTierra", Gx = 5, Gz = 6, RotDeg = 0 },
		})
		local function center(uid: string, id: string): (number, number)
			local e = out[uid]
			return PlacementGrid.Center(MeasureConfig.Get(id), e.Gx, e.Gz, e.RotDeg, 0, 0)
		end
		local x, z = center("1", "Estructura_G_Largo") -- 5 × 4 casillas giradas: 4 × 5
		assert(x == (30 + 2) * 8 and z == (40 + 2.5) * 8)
		for _, uid in ipairs({ "2", "3" }) do
			x, z = center(uid, "Cerca_Tramo")
			assert(x == 84 and z == 100, `cerca {uid} en {x},{z}`)
		end
		x, z = center("4", "Camino")
		assert(x == 44 and z == 52)
	end,

	["Small farm pieces stay inside their old cell"] = function()
		local out = LayoutMigration.ConvertStructures({
			["1"] = { BuildId = "FarolJardin", Gx = 3, Gz = 4, RotDeg = 0 },
			["2"] = { BuildId = "BancoMadera", Gx = 5, Gz = 4, RotDeg = 90 },
		})
		assert(out["1"].Gx == 6 and out["1"].Gz == 8)
		assert(out["2"].Gx == 10 and out["2"].Gz == 8 and out["2"].RotDeg == 90)
	end,

	["The old starter cabin keeps every piece and its corners get closed"] = function()
		local old = oldStarterHouse()
		local out = LayoutMigration.ConvertHouse(old)
		for uid, item in pairs(old) do
			assert(out[uid] and out[uid].ItemId == item.ItemId, `se perdió {uid}`)
		end
		local index, problems = indexHouse(out)
		assert(problems == 0, `{problems} choques`)
		assertClosedCabin(index)
	end,

	["The old cabin becomes one medium rectangular room with its door and windows"] = function()
		local items, styles, refund =
			LayoutMigration.ConvertRooms(LayoutMigration.ConvertHouse(oldStarterHouse()))
		local rooms, others = {}, {}
		for _, item in pairs(items) do
			table.insert(if string.match(item.ItemId, "^Cuarto") then rooms else others, item)
		end
		assert(#rooms == 1 and #others == 3, `{#rooms} cuartos, {#others} muebles`)
		local room = rooms[1]
		assert(room.ItemId == "Cuarto_M_Largo" and room.Gx == 19 and room.Gz == 16)
		assert(refund == 0, `reembolso {refund}`)
		local wanted = {
			["1:H:19,16"] = "Ventana",
			["1:H:21,16"] = "Puerta",
			["1:H:23,16"] = "Ventana",
			["1:H:21,22"] = "Ventana",
			["1:H:23,22"] = "Ventana",
			["1:V:19,18"] = "Ventana",
			["1:V:27,18"] = "Ventana",
		}
		for key, style in pairs(wanted) do
			assert(styles[key] == style, `{key}: {tostring(styles[key])}`)
		end
		for key in pairs(styles) do
			assert(wanted[key], `estilo de más en {key}`)
		end
	end,

	["Loose pieces that form no room are paid back in full"] = function()
		local items, styles, refund = LayoutMigration.ConvertRooms({
			["1"] = { ItemId = "PisoPiedra", Gx = 3, Gz = 2, RotDeg = 0, Level = 1 },
			["2"] = { ItemId = "ParedVentana", Gx = 3, Gz = 2, RotDeg = 0, Level = 1 },
			["3"] = { ItemId = "BarandaMedia", Gx = 9, Gz = 2, RotDeg = 90, Level = 2 },
			["4"] = { ItemId = "SofaMadera", Gx = 3, Gz = 2, RotDeg = 0, Level = 1 },
		})
		assert(refund == 20 + 35 + 7, tostring(refund))
		assert(next(styles) == nil and items["4"] and items["1"] == nil)
	end,

	["Open patios become terraces and upper floors need a room below"] = function()
		local old: { [string]: Item } = {}
		local n = 0
		for _, level in ipairs({ 1, 2 }) do
			for gx = 1, 3, 2 do
				for gz = 0, 2, 2 do
					n += 1
					old[tostring(n)] =
						{ ItemId = "PisoPiedra", Gx = gx, Gz = gz, RotDeg = 0, Level = level }
				end
			end
		end
		local items, _, refund = LayoutMigration.ConvertRooms(old)
		local count = 0
		for _, item in pairs(items) do
			count += 1
			assert(
				item.ItemId == "Terraza_P_Cuadrado" and item.Finish == "Piedra" and item.Level == 1
			)
		end
		assert(count == 1 and refund == 4 * 20, `{count} / {refund}`)
	end,

	["Back to back walls never collapse into the same edge"] = function()
		local out = LayoutMigration.ConvertHouse({
			["1"] = { ItemId = "ParedMadera", Gx = 4, Gz = 4, RotDeg = 180, Level = 1 },
			["2"] = { ItemId = "ParedMadera", Gx = 4, Gz = 5, RotDeg = 0, Level = 1 },
			["3"] = { ItemId = "ParedMadera", Gx = 4, Gz = 6, RotDeg = 0, Level = 1 },
		})
		local _, problems = indexHouse(out)
		assert(problems == 0 and out["1"] and out["2"] and out["3"])
	end,

	["Isolated walls do not get extra pieces"] = function()
		local out = LayoutMigration.ConvertHouse({
			["1"] = { ItemId = "ParedMadera", Gx = 4, Gz = 4, RotDeg = 0, Level = 1 },
			["2"] = { ItemId = "ParedMadera", Gx = 20, Gz = 4, RotDeg = 90, Level = 2 },
		})
		local count = 0
		for _ in pairs(out) do
			count += 1
		end
		assert(count == 2)
	end,

	["SanitizeProfile converts old versions once and leaves the current one untouched"] = function()
		local raw = {
			SchemaVersion = 1,
			Coins = 10,
			HouseInitialized = true,
			PlacedStructures = { ["7"] = { BuildId = "Silo", Gx = 3, Gz = 4, RotDeg = 0 } },
			HouseItems = oldStarterHouse(),
		}
		local clean = SaveSchema.SanitizeProfile(raw, { Coins = 25 })
		assert(clean.SchemaVersion == 3 and clean.Coins == 10)
		assert(clean.PlacedStructures["7"].Gx == 6 and clean.PlacedStructures["7"].Gz == 8)
		local again = SaveSchema.SanitizeProfile(clean, { Coins = 25 })
		assert(again.PlacedStructures["7"].Gx == 6)
		for uid, item in pairs(clean.HouseItems) do
			local b = again.HouseItems[uid]
			assert(b and b.Gx == item.Gx and b.Gz == item.Gz, uid)
		end
		for key, style in pairs(clean.HouseWalls) do
			assert(again.HouseWalls[key] == style, key)
		end
		assert(again.Coins == 10 and next(clean.HouseWalls) ~= nil)
	end,

	["SanitizeProfile drops invalid wall styles and finishes"] = function()
		local clean = SaveSchema.SanitizeProfile({
			SchemaVersion = 3,
			HouseItems = {
				["1"] = { ItemId = "Cuarto_P_Cuadrado", Gx = 1, Gz = 0, Level = 1, Finish = "Oro" },
				["2"] = {
					ItemId = "Cuarto_P_Cuadrado",
					Gx = 5,
					Gz = 0,
					Level = 1,
					Finish = "Piedra",
				},
			},
			HouseWalls = {
				["1:H:1,0"] = "Puerta",
				["1:H:3,0"] = "Oro",
				mala = "Lisa",
				[3] = "Lisa",
			},
		}, { Coins = 25 })
		assert(clean.HouseItems["1"].Finish == nil and clean.HouseItems["2"].Finish == "Piedra")
		local count = 0
		for _ in pairs(clean.HouseWalls) do
			count += 1
		end
		assert(count == 1 and clean.HouseWalls["1:H:1,0"] == "Puerta")
	end,

	["SanitizeProfile keeps half steps used by ornaments"] = function()
		local clean = SaveSchema.SanitizeProfile({
			SchemaVersion = 2,
			HouseItems = {
				["1"] = { ItemId = "Jarron", Gx = 20.5, Gz = 18.5, RotDeg = 0, Level = 1 },
				["2"] = { ItemId = "Jarron", Gx = 0 / 0, Gz = 1, RotDeg = 0, Level = 1 },
			},
		}, { Coins = 25 })
		assert(clean.HouseItems["1"].Gx == 20.5 and clean.HouseItems["1"].Gz == 18.5)
		assert(clean.HouseItems["2"] == nil)
	end,
}

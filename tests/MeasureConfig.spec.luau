--!strict
-- Garantiza que toda pieza del catálogo use una medida de la lista maestra y quepa en ella.

local BuildConfig = require("../src/shared/Config/BuildConfig")
local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local HouseLayout = require("../src/shared/Core/HouseLayout")
local MeasureConfig = require("../src/shared/Config/MeasureConfig")
local PieceRecipes = require("../src/shared/Config/PieceRecipes")

local EDGE_POST = 0.6 -- los postes de los extremos sobresalen medio poste para cerrar esquinas
local EPS = 0.06

local allItems: { { Id: string, SizeId: string, Domain: string } } = {}
for _, item in ipairs(BuildConfig.Items) do
	table.insert(allItems, { Id = item.Id, SizeId = item.SizeId, Domain = "Farm" })
end
for _, item in ipairs(HouseCatalogConfig.Items) do
	table.insert(allItems, { Id = item.Id, SizeId = item.SizeId, Domain = "House" })
end
for _, style in ipairs(HouseLayout.WallStyles) do
	table.insert(allItems, { Id = `Muro_{style}`, SizeId = "Muro", Domain = "House" })
end
for _, style in ipairs(HouseLayout.RailStyles) do
	table.insert(allItems, { Id = `Baranda_{style}`, SizeId = "Baranda", Domain = "House" })
end

-- Semiejes de la caja alineada al mundo tras girar (Yaw · Pitch · Roll).
local function halfExtents(p: PieceRecipes.PartSpec): (number, number, number)
	local hx, hy, hz = p.Size[1] / 2, p.Size[2] / 2, p.Size[3] / 2
	if p.Shape == "Ball" then
		return hx, hy, hz
	end
	local cr, sr = math.cos(math.rad(p.Roll)), math.sin(math.rad(p.Roll))
	hx, hy = math.abs(cr) * hx + math.abs(sr) * hy, math.abs(sr) * hx + math.abs(cr) * hy
	local cp, sp = math.cos(math.rad(p.Pitch)), math.sin(math.rad(p.Pitch))
	hy, hz = math.abs(cp) * hy + math.abs(sp) * hz, math.abs(sp) * hy + math.abs(cp) * hz
	local cy, sy = math.cos(math.rad(p.Yaw)), math.sin(math.rad(p.Yaw))
	hx, hz = math.abs(cy) * hx + math.abs(sy) * hz, math.abs(sy) * hx + math.abs(cy) * hz
	return hx, hy, hz
end

return {
	["Every catalog piece uses a master size from its own domain"] = function()
		local seen: { [string]: boolean } = {}
		for _, item in ipairs(allItems) do
			local size = MeasureConfig.Sizes[item.SizeId]
			assert(size, `{item.Id}: medida desconocida {item.SizeId}`)
			assert(size.Domain == item.Domain, `{item.Id}: medida de otro catálogo`)
			assert(not seen[item.Id], `{item.Id}: Id repetido`)
			seen[item.Id] = true
		end
	end,

	["Every piece has a recipe that fits inside its master size"] = function()
		local errors: { string } = {}
		for _, item in ipairs(allItems) do
			local size = MeasureConfig.Get(item.SizeId)
			local recipe = PieceRecipes.Recipes[item.Id]
			assert(recipe and #recipe > 0, `{item.Id}: sin receta`)
			-- Los muros de un cuarto van centrados en su contorno, como cualquier pieza de borde
			local extraX = if size.Mount == "Edge" or size.Room then EDGE_POST else 0
			local extraZ = if size.Room then EDGE_POST elseif size.Mount == "Edge" then 0.15 else 0
			for _, p in ipairs(recipe) do
				assert(PieceRecipes.Colors[p.Color], `{item.Id}/{p.Name}: color {p.Color}`)
				local hx, hy, hz = halfExtents(p)
				local cy = p.At[2] + p.Size[2] / 2
				if not p.Overhang then
					if math.abs(p.At[1]) + hx > size.X / 2 + extraX + EPS then
						table.insert(errors, `{item.Id}/{p.Name}: ancho {math.abs(p.At[1]) + hx}`)
					end
					if math.abs(p.At[3]) + hz > size.Z / 2 + extraZ + EPS then
						table.insert(errors, `{item.Id}/{p.Name}: fondo {math.abs(p.At[3]) + hz}`)
					end
				end
				if cy + hy > size.Y + EPS or cy - hy < -EPS then
					table.insert(errors, `{item.Id}/{p.Name}: alto {cy - hy}..{cy + hy}`)
				end
			end
		end
		assert(#errors == 0, table.concat(errors, "\n"))
	end,

	["Table surfaces match the declared SurfaceY"] = function()
		for _, item in ipairs(HouseCatalogConfig.Items) do
			if item.SurfaceY then
				local found = false
				for _, p in ipairs(PieceRecipes.Recipes[item.Id]) do
					if math.abs(p.At[2] + p.Size[2] - item.SurfaceY) < 0.02 then
						found = true
					end
				end
				assert(found, `{item.Id}: SurfaceY no coincide con ninguna parte`)
			end
		end
	end,

	["Lying shapes double the cube length, except the large structure"] = function()
		for _, pair in ipairs({
			{ "Deco_P_Cubo", "Deco_P_Largo" },
			{ "Deco_M_Cubo", "Deco_M_Largo" },
			{ "Deco_G_Cubo", "Deco_G_Largo" },
			{ "Maquina_P_Cubo", "Maquina_P_Largo" },
			{ "Maquina_M_Cubo", "Maquina_M_Largo" },
			{ "Maquina_G_Cubo", "Maquina_G_Largo" },
			{ "Estructura_P_Cubo", "Estructura_P_Largo" },
			{ "Estructura_M_Cubo", "Estructura_M_Largo" },
		}) do
			local cube, long = MeasureConfig.Get(pair[1]), MeasureConfig.Get(pair[2])
			assert(long.X == cube.X * 2 and long.Z == cube.Z and long.Y == cube.Y, pair[2])
		end
		local barn = MeasureConfig.Get("Estructura_G_Largo")
		assert(barn.X == 40 and barn.Z == 32)
	end,

	["Rooms and terraces come in the six approved footprints"] = function()
		for _, kind in ipairs({ "Cuarto", "Terraza" }) do
			for name, wanted in pairs({
				P_Cuadrado = { 16, 16 },
				M_Cuadrado = { 24, 24 },
				G_Cuadrado = { 32, 32 },
				P_Largo = { 24, 16 },
				M_Largo = { 32, 24 },
				G_Largo = { 48, 32 },
			}) do
				local size = MeasureConfig.Get(`{kind}_{name}`)
				assert(size.X == wanted[1] and size.Z == wanted[2] and size.Room == kind, size.Id)
				assert(HouseCatalogConfig.GetById(size.Id), `{size.Id}: falta en el catálogo`)
			end
		end
	end,

	["Only Corral stays without pieces until V2"] = function()
		for _, cat in ipairs(MeasureConfig.FarmCategories) do
			local count = #BuildConfig.GetByCategory(cat.Id)
			assert((count == 0) == (cat.Id == "Corral"), `{cat.Id}: {count} piezas`)
		end
		for _, cat in ipairs(MeasureConfig.HouseCategories) do
			assert(#HouseCatalogConfig.GetByCategory(cat.Id) > 0, `{cat.Id}: vacía`)
		end
	end,
}

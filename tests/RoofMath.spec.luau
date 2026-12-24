--!strict

local RoofMath = require("../src/shared/Core/RoofMath")

local function rects(...: { number }): RoofMath.CellSet
	local out: RoofMath.CellSet = {}
	for _, r in ipairs({ ... }) do
		for x = r[1], r[1] + r[3] - 1 do
			for z = r[2], r[2] + r[4] - 1 do
				out[`{x},{z}`] = { X = x, Z = z }
			end
		end
	end
	return out
end

local function never(): boolean
	return false
end

-- Altura del techo en el centro de una casilla, según las piezas generadas.
local function heightAt(roof: RoofMath.Roof, x: number, z: number): number
	local best = -1
	for _, s in ipairs(roof.Slopes) do
		if x >= s.X and x <= s.X + s.W and z >= s.Z and z <= s.Z + s.D then
			local t = if s.RiseX > 0
				then x - s.X
				elseif s.RiseX < 0 then s.X + 1 - x
				elseif s.RiseZ > 0 then z - s.Z
				else s.Z + 1 - z
			best = math.max(best, s.Step + t)
		end
	end
	for _, h in ipairs(roof.Hips) do
		if x >= h.X and x <= h.X + 1 and z >= h.Z and z <= h.Z + 1 then
			local tx = if h.HighX > 0 then x - h.X else h.X + 1 - x
			local tz = if h.HighZ > 0 then z - h.Z else h.Z + 1 - z
			best = math.max(best, h.Step + math.min(tx, tz))
		end
	end
	return best
end

local function expectedHeight(cells: RoofMath.CellSet, px: number, pz: number): number
	-- Distancia (máximo de ejes) del punto a la casilla vacía más cercana
	local best = math.huge
	for x = -4, 24 do
		for z = -4, 24 do
			if not cells[`{x},{z}`] then
				local dx = math.max(x - px, 0, px - (x + 1))
				local dz = math.max(z - pz, 0, pz - (z + 1))
				best = math.min(best, math.max(dx, dz))
			end
		end
	end
	return best
end

local SHAPES = {
	Cabana = rects({ 1, 0, 8, 6 }),
	Pequeno = rects({ 1, 0, 4, 4 }),
	FormaL = rects({ 1, 0, 8, 6 }, { 1, 6, 4, 6 }),
	FormaT = rects({ 1, 0, 12, 6 }, { 5, 6, 4, 8 }),
	Escalonada = rects({ 1, 0, 6, 6 }, { 7, 2, 6, 6 }, { 11, 8, 4, 4 }),
	Diagonal = rects({ 1, 0, 4, 4 }, { 5, 4, 4, 4 }),
	Anillo = rects({ 1, 0, 12, 4 }, { 1, 4, 4, 4 }, { 9, 4, 4, 4 }, { 1, 8, 12, 4 }),
}

return {
	["The roof has no gaps and rises with the distance to the border in any shape"] = function()
		for name, cells in pairs(SHAPES) do
			local roof = RoofMath.Build(cells, never)
			for _, cell in pairs(cells) do
				for _, o in ipairs({ { 0.5, 0.5 }, { 0.25, 0.6 }, { 0.8, 0.1 } }) do
					local x, z = cell.X + o[1], cell.Z + o[2]
					local got, wanted = heightAt(roof, x, z), expectedHeight(cells, x, z)
					assert(
						math.abs(got - wanted) < 1e-6,
						`{name} en {x},{z}: {got} en vez de {wanted}`
					)
				end
			end
		end
	end,

	["Straight stretches are merged into few pieces"] = function()
		local roof = RoofMath.Build(SHAPES.Cabana, never)
		assert(#roof.Slopes <= 12 and #roof.Hips == 12, `{#roof.Slopes} / {#roof.Hips}`)
		assert(roof.Height == 3 and #roof.Eaves == 4)
	end,

	["No eave is built against a higher floor"] = function()
		local roof = RoofMath.Build(rects({ 1, 0, 4, 4 }), function(x: number)
			return x >= 5
		end)
		assert(#roof.Eaves == 3)
	end,

	["MergeRects covers every cell exactly once, holes excluded"] = function()
		local cells = rects({ 0, 0, 6, 6 })
		for z = 1, 3 do
			cells[`2,{z}`] = nil
		end
		local seen: { [string]: boolean } = {}
		local merged = RoofMath.MergeRects(cells)
		for _, r in ipairs(merged) do
			for x = r.X, r.X + r.W - 1 do
				for z = r.Z, r.Z + r.D - 1 do
					local k = `{x},{z}`
					assert(cells[k] and not seen[k], k)
					seen[k] = true
				end
			end
		end
		for k in pairs(cells) do
			assert(seen[k], k)
		end
		assert(#merged <= 5, tostring(#merged))
	end,
}

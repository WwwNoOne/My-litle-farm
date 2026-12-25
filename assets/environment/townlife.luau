-- Después de repetirlo hay que ejecutar road, que abre y pinta el camino a la granja.
-- Edit. Ejecutar después de village y arboles. Caminos, plaza, jardines y vida del pueblo.
-- Si existe ServerStorage.ArbolesArte usa cerezos, abedules y sauces. Si no, frondosos.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR = "MLF_VidaPueblo1"
local store = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local terrain = workspace.Terrain
local town = workspace.Pueblo_Central
local aldea, valle = store.AldeaArte, store.ValleArte
local nuevos = store:FindFirstChild("ArbolesArte")
local rng = Random.new(2024)
local function yaw(a)
	return CFrame.Angles(0, a, 0)
end
hist:SetWaypoint("Antes de la vida del pueblo")
local old = town:FindFirstChild("VidaPueblo")
assert(not old or old:GetAttribute("Autor") == AUTHOR)
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "VidaPueblo"
root:SetAttribute("Autor", AUTHOR)
root.Parent = town

-- El suelo original se guarda una vez y se restaura en cada pasada.
local corner = Vector3int16.new(-1120 / 4, 16 / 4, 80 / 4)
local archive = store:FindFirstChild("PuebloSueloOriginal")
if archive then
	terrain:PasteRegion(archive, corner, true)
else
	archive = terrain:CopyRegion(
		Region3int16.new(corner, Vector3int16.new(-480 / 4 - 1, 32 / 4 - 1, 720 / 4 - 1))
	)
	archive.Name = "PuebloSueloOriginal"
	archive.Parent = store
end
task.wait()

-- 1. Red de caminos. Cada edificio se une al tramo más cercano desde su puerta.
local net = {}
local function road(...)
	local pts = { ... }
	for i = 2, #pts do
		table.insert(net, {
			V(pts[i - 1][1], 0, pts[i - 1][2]),
			V(pts[i][1], 0, pts[i][2]),
			6,
		})
	end
end
local function ends(name)
	local c, s = town.PuentesPueblo[name]:GetBoundingBox()
	local a = c * V(s.X / 2 + 2, 0, 0)
	local b = c * V(-s.X / 2 - 2, 0, 0)
	if a.X > b.X then
		a, b = b, a
	end
	return { a.X, a.Z }, { b.X, b.Z }
end
local w1, e1 = ends("PuentePueblo_1")
local w2, e2 = ends("PuentePueblo_2")
local w3, e3 = ends("PuentePueblo_3")
road({ -1098, 410 }, { -862, 410 })
road({ -870, 342 }, { -730, 342 }, { -730, 478 }, { -870, 478 }, { -870, 342 })
road({ -870, 342 }, { -874, 296 }, { -780, 286 }, { -731, 302 }, { -730, 342 })
road({ -874, 296 }, { -936, 310 }, { -985, 372 }, { -1000, 410 })
road({ -870, 478 }, { -876, 540 }, { -935, 534 }, { -965, 486 }, { -960, 410 })
road({ -730, 400 }, w1)
road({ -730, 466 }, w2)
road({ -790, 478 }, { -800, 540 }, w3)
road({ -876, 540 }, { -870, 610 }, { -800, 540 })
road(e1, { -612, 430 }, e2)
road(e1, { -590, 366 })
road(e2, { -588, 530 }, { -590, 590 }, { -650, 610 }, e3)
local function nearest(p)
	local best, dist, width = nil, math.huge, 0
	for _, s in net do
		local d = s[2] - s[1]
		local t = math.clamp((p - s[1]):Dot(d) / d:Dot(d), 0, 1)
		local q = s[1] + d * t
		if (q - p).Magnitude < dist then
			best, dist, width = q, (q - p).Magnitude, s[3]
		end
	end
	return best, dist, width
end
local bodies, spurs = {}, {}
for _, group in { town.Tiendas, town.EdificiosSociales } do
	for _, m in group:GetChildren() do
		local body = m:FindFirstChild("BuildingBody") or m:FindFirstChild("Body")
		if body then
			table.insert(bodies, { m.Name, body })
			local door = body.CFrame * V(0, 0, -body.Size.Z / 2 - 3)
			local flat = V(door.X, 0, door.Z)
			local q, d = nearest(flat)
			if d < 75 and body.Position.Y - body.Size.Y / 2 < 30 then
				table.insert(spurs, { flat, q, 3.6 })
			end
		end
	end
end
for _, s in spurs do
	table.insert(net, s)
end
local M = Enum.Material
for cx = -1120, -544, 64 do
	local box = Region3.new(V(cx, 16, 80), V(cx + 64, 32, 720))
	local mats, occs = terrain:ReadVoxels(box, 4)
	for i = 1, 16 do
		for k = 1, 160 do
			local p = V(cx + i * 4 - 2, 0, 80 + k * 4 - 2)
			local _, d, width = nearest(p)
			if d > width + math.noise(p.X / 9, p.Z / 9, 4) * 2.4 then
				continue
			end
			for j = 4, 1, -1 do
				if occs[i][j][k] > 0 then
					local m = mats[i][j][k]
					if m == M.Grass or m == M.LeafyGrass then
						mats[i][j][k] = M.Ground
					end
				end
			end
		end
	end
	terrain:WriteVoxels(box, 4, mats, occs)
	task.wait()
end

-- 2. Colocación con comprobación de espacio.
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
down.FilterDescendantsInstances = { terrain }
local over = OverlapParams.new()
over.FilterType = Enum.RaycastFilterType.Include
over.FilterDescendantsInstances = { town }
over.MaxParts = 1
local function ground(x, z)
	local r = workspace:Raycast(V(x, 145, z), V(0, -180, 0), down)
	return r and r.Position, r and r.Material
end
local function free(x, z, radius, height, pathGap)
	local g, m = ground(x, z)
	if not g or (m ~= M.Grass and m ~= M.LeafyGrass) then
		return nil
	end
	local _, d, width = nearest(V(x, 0, z))
	if d < width + radius + (pathGap or 0.5) then
		return nil
	end
	for a = 0, 7 do
		local e, em =
			ground(x + math.cos(a * math.pi / 4) * radius, z + math.sin(a * math.pi / 4) * radius)
		if not e or math.abs(e.Y - g.Y) > 0.9 or (em ~= M.Grass and em ~= M.LeafyGrass) then
			return nil
		end
	end
	local size = V(radius * 2, height, radius * 2)
	if #workspace:GetPartBoundsInBox(cf(g + V(0, height / 2 + 0.6, 0)), size, over) > 0 then
		return nil
	end
	return g
end
local count = {}
local SOLID = {
	BancoExterior_1 = true,
	FarolExterior_1 = true,
	MesaPicnic_1 = true,
	SetoJardin_1 = true,
	Molino_1 = true,
	Mercancia = true,
	Carreta_1 = true,
	CarritoExterior_1 = true,
	BarrilExterior_1 = true,
	Invernadero_1 = true,
	Caja = true,
}
-- Versiones ligeras del lote Arboles para lo que más se repite.
local LIGHT = {
	Frondoso = "FrondosoLigero",
	MacizoFlores_1 = "MacizoLigero",
	JardineraExterior_1 = "JardineraLigera",
	Flores = "FloresLigeras",
}
for _, crop in { "Tomate", "Fresa", "Calabaza", "Zanahoria", "Nabo", "Arandano" } do
	LIGHT["Hoja" .. crop] = "MataLigera"
end
local function put(kit, key, base, scale, parent)
	if nuevos and key:match("^Fruto") then
		return nil -- MataLigera ya incluye el fruto
	end
	local src = if nuevos and LIGHT[key] then nuevos[LIGHT[key]] else kit[key]
	local p = src:Clone()
	p.Size = src.Size * (scale or 1)
	p.CFrame = base * cf(0, p.Size.Y / 2 - 0.06, 0) * src.CFrame.Rotation
	p.Anchored = true
	p.CanCollide = SOLID[key] == true
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = p.Size.Y > 3.4
	p.Parent = parent or root
	count[key] = (count[key] or 0) + 1
	return p
end
local TREES = {
	Cerezo = { "Cerezo", 1.05, "Frondoso", 0.86 },
	Abedul = { "Abedul", 0.95, "Frondoso", 1 },
	Sauce = { "Sauce", 1.1, "Frondoso", 1.08 },
	Frondoso = { "Frondoso", 1, "Frondoso", 1 },
}
local function tree(kind, x, z, radius)
	local g = free(x, z, radius or 5, 12, 1.5)
	local size = rng:NextNumber(0.86, 1.18)
	local turn = rng:NextNumber(-math.pi, math.pi)
	if not g then
		return false
	end
	local t = TREES[kind]
	local own = nuevos and nuevos:FindFirstChild(t[1])
	local p = put(
		if own then nuevos else valle,
		if own then t[1] else t[3],
		cf(g) * yaw(turn),
		(if own then t[2] else t[4]) * size
	)
	if p then
		p:SetAttribute("Especie", kind)
	end
	return true
end
local function box(parent, size, frame, color)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = frame
	p.Color = Color3.fromHex(color)
	p.Material = M.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

-- 3. Plaza: puestos de mercado, flores, faroles en las esquinas y banderines.
local plaza = town.PlazaCentral.PlazaCentral_1
local floorY = 22.1
for _, p in plaza:GetChildren() do
	if p:IsA("BasePart") and p.Size.X > 90 and p.Size.Z > 90 then
		floorY = math.max(floorY, p.Position.Y + p.Size.Y / 2)
	end
end
local C = V(-800, floorY, 410)
local function stall(offset, angle, awning)
	local m = Instance.new("Model")
	m.Name = "PuestoMercado"
	m.Parent = root
	local base = cf(C + offset) * yaw(angle)
	put(aldea, "Mercancia", base, 1, m)
	local cover = put(aldea, "Toldo" .. awning, base * cf(0, 7, 0.4), 0.76, m)
	cover.CastShadow = true
	for _, x in { -6.6, 6.6 } do
		for _, z in { -1.7, 2.5 } do
			box(m, V(0.45, 8.2, 0.45), base * cf(x, 4.1, z), "8a5537")
		end
	end
	put(aldea, "BarrilExterior_1", base * cf(9, 0, 1.4), 0.9, m)
	put(aldea, "Caja", base * cf(-9, 0, 1) * yaw(0.4), 1.1, m)
end
stall(V(-52, 0, -24), -math.pi / 2, "Red")
stall(V(-52, 0, 24), -math.pi / 2, "Yellow")
stall(V(52, 0, -24), math.pi / 2, "Teal")
stall(V(52, 0, 24), math.pi / 2, "Blue")
for i = 0, 7 do
	local a = i * math.pi / 4 + math.pi / 8
	local at = cf(C + V(math.cos(a) * 17.5, 0, math.sin(a) * 17.5)) * yaw(-a + math.pi / 2)
	put(aldea, if i % 2 == 0 then "MacizoFlores_1" else "BancoExterior_1", at, 0.95)
end
local posts = {}
for i, c in { V(-57, 0, -57), V(57, 0, -57), V(57, 0, 57), V(-57, 0, 57) } do
	put(aldea, "FarolExterior_1", cf(C + c), 1.15)
	posts[i] = C + c + V(0, 13, 0)
	for _, s in { V(1, 0, 0), V(0, 0, 1) } do
		local inward = V(-math.sign(c.X) * s.X, 0, -math.sign(c.Z) * s.Z)
		put(
			aldea,
			"JardineraExterior_1",
			cf(C + c + inward * 8) * yaw(if s.X == 1 then 0 else math.pi / 2)
		)
	end
end
-- Cada cuerda cae con una curva y alterna los colores de los toldos.
local FLAGS = { "e25848", "ffc956", "2e9f9c", "fff5d9", "4870a5" }
local bunting = Instance.new("Model")
bunting.Name = "Banderines"
bunting.Parent = root
local mast = C + V(0, 19, 0)
for i = 1, 4 do
	local n, last = 13, posts[i]
	for k = 1, n do
		local t = k / n
		local q = posts[i]:Lerp(mast, t) - V(0, math.sin(t * math.pi) * 5, 0)
		local d = q - last
		box(bunting, V(0.14, 0.14, d.Magnitude), CFrame.lookAt((q + last) / 2, q), "74402f")
		if k < n then
			local flag = CFrame.lookAt(q, q + V(d.X, 0, d.Z)) * cf(0, -0.9, 0)
			box(bunting, V(0.12, 1.7, 1.5), flag, FLAGS[(k + i) % #FLAGS + 1])
		end
		last = q
	end
end

-- 4. Patios: cada casa y tienda recibe seto, flores y un rincón propio.
local CROPS = { "Tomate", "Fresa", "Calabaza", "Zanahoria", "Nabo", "Arandano" }
for i, entry in bodies do
	local name, body = entry[1], entry[2]
	local w, d = body.Size.X, body.Size.Z
	local base = body.CFrame * cf(0, -body.Size.Y / 2, 0)
	local function yard(kit, key, x, z, turn, scale, radius)
		local q = base * V(x, 0, z)
		local g = free(q.X, q.Z, radius, 3, 0)
		if g then
			put(kit, key, cf(g) * body.CFrame.Rotation * yaw(turn), scale)
		end
		return g
	end
	for _, side in { -1, 1 } do
		yard(aldea, "SetoJardin_1", side * (w / 2 + 6), -d * 0.22, math.pi / 2, 1, 1.6)
		yard(aldea, "SetoJardin_1", side * (w / 2 + 6), d * 0.22, math.pi / 2, 1, 1.6)
		yard(aldea, "MacizoFlores_1", side * (w * 0.36), -d / 2 - 9, 0, 0.8, 2.6)
	end
	if name:match("^CasaPueblo") then
		if i % 3 == 0 then
			yard(aldea, "MesaPicnic_1", -w * 0.1, d / 2 + 11, 0.3, 1, 4)
			yard(aldea, "BarrilExterior_1", w * 0.38, d / 2 + 5, 0, 1, 1.4)
		else
			local crop = CROPS[i % #CROPS + 1]
			for a = -1, 1 do
				for b = 0, 1 do
					local g = yard(aldea, "Hoja" .. crop, a * 6.4, d / 2 + 9 + b * 6.4, a, 1, 2)
					if g then
						put(aldea, "Fruto" .. crop, cf(g) * yaw(a), 1)
					end
				end
			end
			yard(aldea, "Canasta", w * 0.44, d / 2 + 5, 0.4, 1, 1.2)
		end
	elseif i % 2 == 0 then
		yard(aldea, "BarrilExterior_1", w / 2 + 3.4, d * 0.4, 0, 1, 1.4)
		yard(aldea, "Caja", w / 2 + 3.4, d * 0.4 - 3.4, 0.3, 1.2, 1.2)
	else
		yard(aldea, "BancoExterior_1", -w * 0.1, -d / 2 - 11, math.pi, 1, 3)
	end
	if i % 8 == 0 then
		task.wait()
	end
end

-- 5. Faroles y árboles que acompañan los caminos.
for _, s in net do
	if s[3] < 5 then
		continue
	end
	local d = s[2] - s[1]
	local side = V(-d.Unit.Z, 0, d.Unit.X)
	local n = math.floor(d.Magnitude / 26)
	for k = 1, n do
		local at = s[1] + d * ((k - 0.5) / n)
		local flip = if k % 2 == 0 then 1 else -1
		local lamp = at + side * flip * 8.4
		local g = free(lamp.X, lamp.Z, 1.2, 8, 0)
		if g then
			put(aldea, "FarolExterior_1", cf(g), 0.95)
		end
		local spot = at - side * flip * 14
		tree(if (k + #net) % 3 == 0 then "Abedul" else "Cerezo", spot.X, spot.Z, 4.4)
	end
end

-- 6. Rincones para los vacíos grandes: molino, parque, huerto y mirador.
local function set(key, x, z, turn, scale, radius)
	local g = free(x, z, radius, 5, 0)
	if g then
		put(aldea, key, cf(g) * yaw(turn), scale)
	end
	return g ~= nil
end
local report = {}
report.molino = set("Molino_1", -1052, 640, -0.8, 1.5, 9)
for a = 0, 3 do
	for b = 0, 4 do
		set("MacizoFlores_1", -1030 + a * 13, 592 + b * 12, 0, 1.05, 4)
	end
end
report.carreta = set("Carreta_1", -1012, 662, 0.5, 1, 8)
report.estanque = set("EstanqueGrande_1", -842, 652, 0, 1.15, 17)
for i = 0, 5 do
	local a = i * math.pi / 3
	local x, z = -842 + math.cos(a) * 30, 652 + math.sin(a) * 25
	if i % 2 == 0 then
		set("BancoExterior_1", x, z, math.pi / 2 - a, 1, 3)
	else
		tree("Sauce", x, z, 5)
	end
end
report.pergola = set("PergolaExterior_1", -888, 640, math.pi / 2, 1.4, 5)
report.picnic = set("MesaPicnic_1", -905, 660, 0.4, 1.1, 4)
set("MesaPicnic_1", -902, 622, -0.3, 1.1, 4)
report.vivero = set("Invernadero_1", -545, 660, 0, 1.1, 14)
for a = 0, 4 do
	for b = 0, 3 do
		local x, z = -640 + a * 9, 650 + b * 9
		local g = free(x, z, 2.4, 3, 0)
		if g then
			local crop = CROPS[b + 1]
			put(aldea, "Hoja" .. crop, cf(g) * yaw(a), 1.15)
			put(aldea, "Fruto" .. crop, cf(g) * yaw(a), 1.15)
		end
	end
end
put(aldea, "Velero", cf(-738, 17.4, 200) * yaw(0.7), 1)

-- 7. Arboledas en las orillas, las terrazas y los bordes del pueblo.
local planted, tries = 0, 0
while planted < 95 and tries < 2600 do
	tries += 1
	local x, z = rng:NextNumber(-1096, -504), rng:NextNumber(104, 698)
	local g = ground(x, z)
	if not g then
		continue
	end
	local shore = false
	for a = 0, 7 do
		local e = ground(x + math.cos(a * 0.785) * 22, z + math.sin(a * 0.785) * 22)
		shore = shore or (e ~= nil and e.Y < 19)
	end
	local kind = if shore
		then "Sauce"
		elseif g.Y > 38 then (if rng:NextNumber() < 0.65 then "Abedul" else "Frondoso")
		else ({ "Cerezo", "Abedul", "Frondoso" })[rng:NextInteger(1, 3)]
	if tree(kind, x, z, if shore then 6.5 else 7) then
		planted += 1
	end
	if tries % 200 == 0 then
		task.wait()
	end
end
local low = 0
for _ = 1, 700 do
	local x, z = rng:NextNumber(-1096, -504), rng:NextNumber(104, 698)
	local g = free(x, z, 1.9, 3, 0.4)
	if g and low < 170 then
		low += 1
		local key = ({ "Flores", "Flores", "Hierba", "Arbusto", "Rocas" })[rng:NextInteger(1, 5)]
		put(valle, key, cf(g) * yaw(rng:NextNumber(-3, 3)), rng:NextNumber(0.9, 1.4))
	end
end
-- 8. Avenida de entrada: su suelo ya era de tierra, así que se coloca sin buscar césped.
for i = 0, 6 do
	for _, side in { -1, 1 } do
		local x, z = -1022 + i * 23, 410 + side * 21
		local g = ground(x, z)
		local clear = g
			and math.abs(g.Y - 22) < 1
			and #workspace:GetPartBoundsInBox(cf(x, 27, z), V(7, 8, 7), over) == 0
		if clear then
			local key = if i % 2 == 0 then "FarolExterior_1" else "MacizoFlores_1"
			put(aldea, key, cf(g), 1)
			if i % 2 == 0 then
				for _, dx in { -5.5, 5.5 } do
					put(aldea, "JardineraExterior_1", cf(g + V(dx, 0, 0)), 0.9)
				end
			end
		end
	end
end
hist:SetWaypoint("Vida del pueblo")
report.arboles, report.bajas, report.piezas, report.caminos =
	planted, low, #root:GetDescendants(), #net
for k, v in count do
	report["n_" .. k] = v
end
return report

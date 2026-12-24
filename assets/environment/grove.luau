-- Edit. Ejecutar después de dress y mountains. Aumenta la densidad y variedad de la granja.
-- Clona los modelos decorativos del juego: el jugador puede retirarlos con hacha o pala.
-- La partida guarda los retirados por nombre: conservar semilla y numeración (desde 101).
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR = "MLF_Arboleda1"
local store = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local valle = store.ValleArte
local nuevos = store:FindFirstChild("ArbolesArte")
local veg = workspace.Parcela_Capa3_Vegetacion
local rng = Random.new(905)
local old = veg:FindFirstChild("ArboledaNueva")
assert(not old or old:GetAttribute("Autor") == AUTHOR)
hist:SetWaypoint("Antes de la arboleda")
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "ArboledaNueva"
root:SetAttribute("Autor", AUTHOR)
root.Parent = veg

-- Zonas libres: x, z, ancho y fondo. Cultivos previstos, casa, carga, cantera y claro mágico.
local keep = {
	{ 158, 640, 80, 64 },
	{ 12, 300, 112, 96 },
	{ 136, 300, 112, 96 },
	{ 12, 412, 112, 96 },
	{ 136, 412, 112, 96 },
	{ 324, 460, 112, 96 },
	{ 448, 460, 60, 96 },
	{ 470, 30, 180, 144 },
	{ 460, 270, 96, 56 },
	{ 612, 270, 128, 112 },
	{ 328, 612, 208, 112 },
	{ 0, 351, 116, 127 },
	{ 88, 478, 196, 156 },
	{ 0, 680, 170, 200 },
	{ 1225, 225, 140, 90 },
	{ 700, 180, 772, 62 },
	{ 230, 455, 40, 40 },
}
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
down.FilterDescendantsInstances = { workspace.Terrain }
local over = OverlapParams.new()
over.FilterType = Enum.RaycastFilterType.Include
over.FilterDescendantsInstances =
	{ veg, workspace.Parcela_Capa2_Estructuras, workspace.Parcela_Capa4_Escombros }
over.MaxParts = 1
local function ground(x, z)
	local r = workspace:Raycast(V(x, 200, z), V(0, -260, 0), down)
	return r and r.Position, r and r.Material
end
local function free(x, z, radius, gap)
	for _, k in keep do
		if
			x > k[1] - radius
			and x < k[1] + k[3] + radius
			and z > k[2] - radius
			and z < k[2] + k[4] + radius
		then
			return nil
		end
	end
	local g, m = ground(x, z)
	if not g or g.Y > 50 or g.Y < 1 then
		return nil
	end
	if m ~= Enum.Material.Grass and m ~= Enum.Material.LeafyGrass then
		return nil
	end
	for a = 0, 7 do
		local e =
			ground(x + math.cos(a * math.pi / 4) * radius, z + math.sin(a * math.pi / 4) * radius)
		if not e or math.abs(e.Y - g.Y) > 0.9 then
			return nil
		end
	end
	if #workspace:GetPartBoundsInBox(cf(g + V(0, 6, 0)), V(gap * 2, 11, gap * 2), over) > 0 then
		return nil
	end
	return g
end
local trunk = veg:FindFirstChild("ArbolDecorativo_8", true).Trunk
local SPECIES = {
	Cerezo = { V(16.6, 16.5, 15.8), 2.6 },
	Abedul = { V(11.5, 23.5, 6.7), 2.4 },
	Sauce = { V(18.6, 18.7, 18.7), 3.6 },
}
local serial = { ArbolDecorativo = 100, ArbustoDecorativo = 100, FlorDecorativa = 100 }
local count = {}
local function model(kind, species)
	serial[kind] += 1
	local m = Instance.new("Model")
	m.Name = kind .. "_" .. serial[kind]
	m:SetAttribute("ResourceType", "Decorative")
	m:SetAttribute("Protected", true)
	m:SetAttribute("Especie", species)
	count[species] = (count[species] or 0) + 1
	return m
end
local function visual(src, size, name, m, g, turn, sink)
	local p = src:Clone()
	p.Name = name
	p.Size = size
	p.CFrame = cf(g + V(0, size.Y / 2 - sink, 0)) * CFrame.Angles(0, turn, 0)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true
	p.CastShadow = size.Y > 3.5
	p.Parent = m
	return p
end
local function tree(species, g)
	local s = SPECIES[species]
	local scale, turn = rng:NextNumber(0.84, 1.2), rng:NextNumber(-math.pi, math.pi)
	local own = nuevos and nuevos:FindFirstChild(species)
	local size = if own then s[1] * scale else V(13, 18.5, 12.6) * scale
	local m = model("ArbolDecorativo", species)
	local t = trunk:Clone()
	t.Size = V(10, s[2], s[2])
	t.CFrame = cf(g + V(0, 4.9, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	t.Transparency = 1
	t.CastShadow = false
	t.Parent = m
	m.PrimaryPart = t
	visual(own or valle.Frondoso, size, "Copa", m, g, turn, 0.15)
	m.Parent = root
end
local function plant(key, g)
	local turn, scale = rng:NextNumber(-math.pi, math.pi), rng:NextNumber(0.85, 1.25)
	local bush = key == "Arbusto"
	local m = model(if bush then "ArbustoDecorativo" else "FlorDecorativa", key)
	local src = if nuevos and key == "Flores" then nuevos.FloresLigeras else valle[key]
	local size = src.Size * scale
	m.PrimaryPart = visual(src, size, if bush then "Bush" else "Flor", m, g, turn, 0.1)
	m.Parent = root
end

-- Sauces: césped llano con el cauce a menos de 32 studs.
local willows = 0
for try = 1, 4000 do
	if willows >= 16 then
		break
	end
	if try % 150 == 0 then
		task.wait()
	end
	local x, z = rng:NextNumber(20, 1452), rng:NextNumber(196, 860)
	local g = free(x, z, 5, 14)
	local shore = false
	if g then
		for a = 0, 11 do
			local e, m =
				ground(x + math.cos(a * math.pi / 6) * 32, z + math.sin(a * math.pi / 6) * 32)
			shore = shore or (e ~= nil and m == Enum.Material.Sand and g.Y - e.Y > 5)
		end
	end
	if g and shore then
		tree("Sauce", g)
		willows += 1
	end
end

-- Bosquetes: un centro, varios árboles de la misma especie y sotobosque alrededor.
local groves, trees = 0, 0
for try = 1, 3000 do
	if groves >= 30 then
		break
	end
	if try % 150 == 0 then
		task.wait()
	end
	local x, z = rng:NextNumber(20, 1452), rng:NextNumber(196, 860)
	local g = free(x, z, 6, 8)
	if not g then
		continue
	end
	local species = if groves % 2 == 0 then "Cerezo" else "Abedul"
	tree(species, g)
	groves += 1
	trees += 1
	local want = rng:NextInteger(1, 3)
	for k = 1, 14 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(12, 24)
		local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
		if want > 0 then
			local h = free(px, pz, 5, 6)
			if h then
				tree(species, h)
				want -= 1
				trees += 1
			end
		elseif k > 4 then
			local h = free(px, pz, 2.5, 2.4)
			if h then
				plant(({ "Arbusto", "Flores", "Flores", "Hierba" })[rng:NextInteger(1, 4)], h)
			end
		end
	end
end
local low = 0
for try = 1, 900 do
	if low >= 60 then
		break
	end
	local x, z = rng:NextNumber(12, 1460), rng:NextNumber(196, 868)
	local h = free(x, z, 2.5, 3)
	if h then
		plant(({ "Arbusto", "Flores", "Hierba" })[rng:NextInteger(1, 3)], h)
		low += 1
	end
	if try % 200 == 0 then
		task.wait()
	end
end
hist:SetWaypoint("Arboleda de la granja")
count.bosquetes, count.arboles = groves, trees
return count

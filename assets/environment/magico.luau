-- Edit. Insertar rbxassetid://117771038573175 (Magico.glb) en ServerStorage.Magico.
-- Ejecutar después de grove y antes de optimize. Claro del Árbol Mágico según
-- docs/references/arbol_magico.jpeg. El terreno original se guarda en ServerStorage.ClaroOriginal.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf, hex = Vector3.new, CFrame.new, Color3.fromHex
local AUTHOR = "MLF_Magico1"
local store = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local terrain = workspace.Terrain
local M = Enum.Material
local zone = workspace.Parcela_Capa3_Vegetacion.ArbolMagicoYHongos
local rng = Random.new(1224)
local TREE = V(-38.5, 9, 798.2)
local POND = V(-3, 7.4, 802)

-- 1. Kit. Los centros salen de assets/exports/Magico.json (x, alto, -y).
local FIX = CFrame.Angles(0, math.pi, 0) -- El importador de Roblox gira las mallas media vuelta.
local CENTER = {
	TroncoMagico = V(0, 14.929, 0),
	CopaMagica = V(0.417, 40.966, -0.474),
	CalizOrbe = V(0.106, 2.264, 0),
	GemaOrbe = V(0.05, 0, 0),
	HongoTallo = V(0.191, 3.554, 0),
	HongoSombrero = V(0, 8.35, 0),
	HongoLaminas = V(0, 7.14, 0),
	HongoMotas = V(0.222, 8.797, -0.579),
	RocaMusgo = V(-0.409, 2.025, -0.157),
	TroncoCaido = V(-0.346, 1.795, 0.123),
	Nenufar = V(1.163, 0.07, 0.601),
	NenufarFlor = V(0.002, 0.668, 0.036),
	Helecho = V(0.015, 1.717, -0.021),
	Juncos = V(0.293, 3.232, 0.793),
	ArbolAntiguo = V(0.424, 19.859, -0.045),
}
local source = assert(store:FindFirstChild("Magico"), "Falta el paquete Magico")
local oldKit = store:FindFirstChild("MagicoArte")
assert(not oldKit or oldKit:GetAttribute("Autor") == AUTHOR)
local kit = Instance.new("Folder")
kit.Name = "MagicoArte"
kit:SetAttribute("Autor", AUTHOR)
kit:SetAttribute("Modelo", "rbxassetid://117771038573175")
for _, p in source:GetDescendants() do
	assert(not p:IsA("LuaSourceContainer"))
	if p:IsA("MeshPart") then
		assert(CENTER[p.Name] and not kit:FindFirstChild(p.Name), p.Name)
		local m = p:Clone()
		m:ClearAllChildren()
		m.Size = p.MeshSize / 0.28
		m.CFrame = CFrame.identity
		m.PivotOffset = CFrame.identity
		m.Color = Color3.new(1, 1, 1)
		m.Material = M.Plastic
		m.Anchored = true
		m.CanCollide = false
		m.CanQuery = false
		m.CanTouch = false
		m.CastShadow = false
		m.Parent = kit
	end
end
assert(#kit:GetChildren() == 15 and math.abs(kit.TroncoMagico.Size.Y - 42.859) < 0.05)
hist:SetWaypoint("Antes del claro mágico")
if oldKit then
	oldKit:Destroy()
end
kit.Parent = store

-- 2. Terreno: estanque, montículo del árbol, sendero y rampa de entrada.
local X0, X1, Y0, Y1, Z0, Z1 = -68, 140, -24, 36, 724, 908
local corner = Vector3int16.new(X0 / 4, Y0 / 4, Z0 / 4)
local archive = store:FindFirstChild("ClaroOriginal")
assert(not archive or archive:GetAttribute("Autor") == AUTHOR)
if archive then
	terrain:PasteRegion(archive.Terreno, corner, true)
	task.wait()
else
	archive = Instance.new("Folder")
	archive.Name = "ClaroOriginal"
	archive:SetAttribute("Autor", AUTHOR)
	local region = terrain:CopyRegion(
		Region3int16.new(corner, Vector3int16.new(X1 / 4 - 1, Y1 / 4 - 1, Z1 / 4 - 1))
	)
	region.Name = "Terreno"
	region.Parent = archive
	archive.Parent = store
end
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
down.FilterDescendantsInstances = { terrain }
local function ground(x, z)
	local r = workspace:Raycast(V(x, 200, z), V(0, -260, 0), down)
	return if r then r.Position.Y else -20
end
local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local function shore(x, z)
	return math.sqrt(((x - POND.X) / 21) ^ 2 + ((z - POND.Z) / 28) ^ 2)
		+ math.noise(x / 17, z / 17, 5.3) * 0.16
end
local function height(x, z)
	local h = 9.4 + math.noise(x / 24, z / 24, 2.2) * 1.1
	local d = math.sqrt((x - TREE.X) ^ 2 + (z - TREE.Z) ^ 2)
	h += (9.3 - h) * smooth((34 - d) / 14)
	h += (3.9 - h) * (1 - smooth((shore(x, z) - 0.66) / 0.42))
	return h + (22 - h) * math.clamp((x - 98) / 34, 0, 1)
end
local PATH = {
	{ V(140, 0, 796), V(98, 0, 796) },
	{ V(98, 0, 796), V(64, 0, 800) },
	{ V(64, 0, 800), V(33, 0, 795) },
	{ V(33, 0, 795), V(39, 0, 781) },
	{ V(39, 0, 781), V(26, 0, 762) },
	{ V(26, 0, 762), V(-4, 0, 757) },
	{ V(-4, 0, 757), V(-28, 0, 768) },
}
local function toPath(x, z)
	local best = 999
	for _, s in PATH do
		local a, d, p = s[1], s[2] - s[1], V(x, 0, z)
		local t = math.clamp((p - a):Dot(d) / d:Dot(d), 0, 1)
		best = math.min(best, (a + d * t - p).Magnitude)
	end
	return best
end
local box = Region3.new(V(X0, Y0, Z0), V(X1, Y1, Z1))
local mats, occs = terrain:ReadVoxels(box, 4)
-- La superficie se lee de los vóxeles: el rayo tarda en ver el terreno recién restaurado.
local function surface(i, k)
	for j = #mats[1], 1, -1 do
		if occs[i][j][k] > 0 and mats[i][j][k] ~= M.Air then
			return Y0 + (j - 1 + occs[i][j][k]) * 4
		end
	end
	return Y0
end
local cells = 0
for i = 1, #mats do
	for k = 1, #mats[1][1] do
		local x, z = X0 + i * 4 - 2, Z0 + k * 4 - 2
		local ramp = x > 98 and z > 784 and z < 807
		if not ramp and (x > 112 or surface(i, k) > 12) then
			continue
		end
		cells += 1
		local h, e = height(x, z), shore(x, z)
		local top = if e < 0.86
			then M.Mud
			elseif toPath(x, z) < 4.4 + math.noise(x / 9, z / 9) then M.Ground
			elseif math.noise(x / 15, z / 15, 9.1) > 0.12 then M.Grass
			else M.LeafyGrass
		for j = 1, #mats[1] do
			local y = Y0 + (j - 1) * 4
			-- La superficie visible queda unos 2 studs por encima de la ocupación.
			local occ = math.clamp((h - 1.9 - y) / 4, 0, 1)
			occs[i][j][k] = occ
			mats[i][j][k] = if occ == 0 then M.Air elseif y + 4 > h - 5 then top else M.Ground
		end
	end
end
terrain:WriteVoxels(box, 4, mats, occs)
task.wait(0.5)

-- 3. Utilidades de montaje.
local old = zone:FindFirstChild("ClaroMagico")
assert(not old or old:GetAttribute("Autor") == AUTHOR)
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "ClaroMagico"
root:SetAttribute("Autor", AUTHOR)
root.Parent = zone
local function mesh(key, frame, scale, parent, color, neon)
	local p = kit[key]:Clone()
	local s = if typeof(scale) == "number" then V(scale, scale, scale) else scale
	p.Size *= s
	p.CFrame = frame * cf(CENTER[key] * s) * FIX
	if color then
		p.Color = hex(color)
	end
	if neon then
		p.Material = M.Neon
	end
	p.Parent = parent
	return p
end
local function block(name, frame, size, parent, collide, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = frame
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = collide
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end
local function light(parent, color, brightness, range)
	local l = Instance.new("PointLight")
	l.Color = hex(color)
	l.Brightness = brightness
	l.Range = range
	l.Parent = parent
	return l
end
local function on(x, z, sink)
	return cf(x, ground(x, z) - (sink or 0), z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
end

-- 4. Árbol Mágico: conserva el modelo, sus atributos y la zona táctil.
local tree = zone.ArbolMagico_1
for _, p in tree:GetChildren() do
	if p.Name ~= "Trunk" and p.Name ~= "TapHitbox" then
		p:Destroy()
	end
end
local base = cf(TREE)
local upright = CFrame.Angles(0, 0, math.pi / 2)
tree.Trunk.Shape = Enum.PartType.Cylinder
tree.Trunk.Size = V(30, 14.5, 14.5)
tree.Trunk.CFrame = base * cf(0, 12, 0) * upright
tree.Trunk.Transparency = 1
tree.Trunk.CanQuery = false
tree.Trunk.CastShadow = false
tree.TapHitbox.Size = V(21, 30, 21)
tree.TapHitbox.CFrame = base * cf(0, 13, 0)
tree.PrimaryPart = tree.Trunk
mesh("TroncoMagico", base, 1, tree).CastShadow = true
mesh("CopaMagica", base, 1, tree).CastShadow = true
local glow = tree.Trunk:FindFirstChildOfClass("PointLight")
glow.Color = hex("ffdf9a")
glow.Brightness = 0.45
local spot = tree.Trunk:FindFirstChild("PuntoMejoras") or Instance.new("Attachment")
spot.Name = "PuntoMejoras"
spot.Parent = tree.Trunk
spot.WorldPosition = TREE + V(0, 5, -10)
local prompt = spot:FindFirstChild("VerMejoras") or Instance.new("ProximityPrompt")
prompt.Name = "VerMejoras"
prompt.ObjectText = "Árbol Mágico"
prompt.ActionText = "Ver Mejoras"
prompt.MaxActivationDistance = 16
prompt.RequiresLineOfSight = false
prompt.Parent = spot
-- Raíces: ángulo, inicio, fin y altura. Solo colisión.
for _, r in
	{
		{ 1.12, 8, 20, 6 },
		{ 0.42, 8, 20, 6 },
		{ -0.3, 8, 20, 6 },
		{ -1.02, 8, 20, 6 },
		{ -1.72, 7, 19, 3 },
		{ -2.35, 7, 19, 3 },
		{ -2.95, 7, 19, 3 },
		{ -3.6, 7, 19, 3 },
		{ -4.15, 7, 19, 3 },
		{ -4.62, 7, 19, 3 },
	}
do
	local f = base * CFrame.Angles(0, -r[1], 0) * cf((r[2] + r[3]) / 2, r[4] / 2, 0)
	block("Raiz", f, V(r[3] - r[2], r[4], 3.4), tree, true)
end
-- Frutos de luz. Puntos _colgantes de Magico.json: x, alto y z desde el pie del árbol.
local HANG = {
	{ 20, 30.7, -6.1 },
	{ 26.9, 32.2, -6.5 },
	{ 24.3, 30.9, -0.3 },
	{ 21.7, 32.1, -12.2 },
	{ 12.5, 33.1, -16.8 },
	{ 15.2, 35, -23.1 },
	{ 18.8, 33.4, -16.2 },
	{ 8.5, 34.6, -22.8 },
	{ -6.1, 30.7, -20 },
	{ -6.5, 32.2, -26.9 },
	{ -0.3, 30.9, -24.3 },
	{ -12.2, 32.1, -21.7 },
	{ -16.8, 33.1, -12.5 },
	{ -23.1, 35, -15.2 },
	{ -16.2, 33.4, -18.8 },
	{ -22.8, 34.6, -8.5 },
	{ -20, 30.7, 6.1 },
	{ -26.9, 32.2, 6.5 },
	{ -24.3, 30.9, 0.3 },
	{ -21.7, 32.1, 12.2 },
	{ -12.5, 33.1, 16.8 },
	{ -15.2, 35, 23.1 },
	{ -18.8, 33.4, 16.2 },
	{ -8.5, 34.6, 22.8 },
	{ 6.1, 30.7, 20 },
	{ 6.5, 32.2, 26.9 },
	{ 0.3, 30.9, 24.3 },
	{ 12.2, 32.1, 21.7 },
	{ 16.8, 33.1, 12.5 },
	{ 23.1, 35, 15.2 },
	{ 16.2, 33.4, 18.8 },
	{ 22.8, 34.6, 8.5 },
}
local BRANCH = {
	{ "Cultivos", "6cd25c" },
	{ "Restauracion", "ffb03c" },
	{ "Animales", "ff7fa6" },
	{ "Exploracion", "4fb8ff" },
}
local HERO = { [3] = 1, [7] = 2, [29] = 3, [32] = 4 } -- Un fruto mayor por rama, hacia el estanque.
local serial = { 0, 0, 0, 0 }
for i, h in HANG do
	local hero = HERO[i]
	local b = hero or (i + (i - 1) // 4) % 4 + 1
	local size = if hero then 2.6 else ({ 1.9, 1.35, 1.6 })[i % 3 + 1]
	local drop = if hero then 9 else ({ 4, 7, 5.5, 3.5, 8 })[i % 5 + 1]
	local top = base * cf(h[1], h[2], h[3])
	local s = size * 0.55
	mesh("CalizOrbe", top * cf(0, -drop, 0), V(s, drop / 5, s), tree)
	local orb = kit.GemaOrbe:Clone()
	orb.Size = V(size, size, size)
	orb.CFrame = top * cf(0, -drop - size * 0.42, 0)
	orb.Material = M.Neon
	orb.Color = hex(BRANCH[b][2])
	if hero then
		orb.Name = "MagicNode_" .. BRANCH[b][1]
		light(orb, BRANCH[b][2], 1.4, 20):SetAttribute("Fija", true)
	else
		serial[b] += 1
		orb.Name = "OrbeRama"
		orb:SetAttribute("Rama", BRANCH[b][1])
		orb:SetAttribute("Orden", serial[b])
	end
	orb.Parent = tree
end

-- 5. Hongos: gigantes, luminosos (se recogen) y decorativos.
local CAPS = {
	{ "1f8f86", "8ff5e4", "b8ffe9" },
	{ "4c4fb8", "9fd0ff", "d4dcff" },
	{ "b8325f", "ffd9a0", "ffe4ec" },
	{ "d9703a", "ffe0a6", "fff0d8" },
	{ "8351c4", "f3c9ff", "f0defe" },
}
local function mushroom(frame, s, c, parent, bright)
	mesh("HongoTallo", frame, s, parent)
	mesh("HongoSombrero", frame, s, parent, CAPS[c][1])
	mesh("HongoLaminas", frame, s, parent, CAPS[c][2], bright)
	mesh("HongoMotas", frame, s, parent, CAPS[c][3])
end
for i, g in
	{
		{ 34, 830, 1.75, 1 },
		{ 42, 768, 1.65, 2 },
		{ 46, 838, 1.05, 3 },
		{ 53, 762, 1.1, 3 },
		{ 24, 842, 1.15, 5 },
		{ 34, 755, 1.2, 4 },
	}
do
	local m = zone["HongoGigante_" .. i]
	m:ClearAllChildren()
	local s = g[3]
	local f = on(g[1], g[2], 0.3)
	mushroom(f, s, g[4], m, true)
	m.HongoSombrero.CastShadow = true
	local stem = block("Stem", f * cf(0.1, 4 * s, 0) * upright, V(8 * s, 2 * s, 2 * s), m, true)
	stem.Shape = Enum.PartType.Cylinder
	m.PrimaryPart = stem
	light(m.HongoLaminas, CAPS[g[4]][2], 1.3, 13 * s)
end
for i, g in
	{
		{ -20, 762 },
		{ 23, 818 },
		{ -58, 782 },
		{ 70, 822 },
		{ -50, 836 },
		{ 62, 776 },
		{ 8, 846 },
		{ 84, 788 },
	}
do
	local m = zone["HongoLuminoso_" .. i]
	for _, p in m:GetChildren() do
		if p.Name ~= "TapHitbox" then
			p:Destroy()
		end
	end
	local f = on(g[1], g[2], 0.1)
	for k, o in { V(0, 0, 0), V(1.3, 0, 0.5), V(-0.7, 0, 1.1) } do
		mesh("HongoTallo", f * cf(o), ({ 0.34, 0.2, 0.24 })[k], m)
		mesh("HongoSombrero", f * cf(o), ({ 0.34, 0.2, 0.24 })[k], m, "35bdf0", true)
	end
	m.TapHitbox.CFrame = f * cf(0, 2.4, 0)
	light(m.HongoSombrero, "7ae0ff", 1, 9)
end
local spots = {}
local function clear(x, z, gap)
	if shore(x, z) < 1.12 or toPath(x, z) < 5.5 + gap * 0.3 then
		return false
	end
	if (V(x, 0, z) - V(TREE.X, 0, TREE.Z)).Magnitude < 21 + gap * 0.4 then
		return false
	end
	local y = ground(x, z)
	if y < 8 or y > 13.5 then
		return false
	end
	for a = 0, 5 do
		local r = math.min(gap, 5)
		if math.abs(ground(x + math.cos(a * 1.047) * r, z + math.sin(a * 1.047) * r) - y) > 1.3 then
			return false
		end
	end
	for _, s in spots do
		if (V(s.X, 0, s.Y) - V(x, 0, z)).Magnitude < (gap + s.Z) then
			return false
		end
	end
	return true
end
for _, name in { "HongoGigante_", "HongoLuminoso_" } do
	for _, m in zone:GetChildren() do
		if m.Name:sub(1, #name) == name then
			local p = m:FindFirstChild("Stem") or m.TapHitbox
			table.insert(
				spots,
				V(p.Position.X, p.Position.Z, if name == "HongoGigante_" then 6 else 3)
			)
		end
	end
end

-- 6. Roca de Flora, troncos y estanque.
local rock = cf(25, 9, 784) * CFrame.Angles(0, 2.2, 0)
mesh("RocaMusgo", rock, 0.85, root).CastShadow = true
block("RocaColision", rock * cf(0, 2.3, 0), V(11, 5.6, 8), root, true)
table.insert(spots, V(25, 784, 8))
local seat = Instance.new("Attachment")
seat.Name = "AsientoFlora"
seat.Parent = root.RocaColision
seat.WorldCFrame = CFrame.lookAt(rock * V(0, 5.2, 0), V(TREE.X, (rock * V(0, 5.2, 0)).Y, TREE.Z))
for _, t in { { 22, 817, 0.8, 1.1 }, { 74, 846, 1.1, 0.4 } } do
	local f = cf(t[1], ground(t[1], t[2]) - 0.1, t[2]) * CFrame.Angles(0, t[4], 0)
	mesh("TroncoCaido", f, t[3], root).CastShadow = true
	block(
		"TroncoColision",
		f * cf(0, 1.4 * t[3], 0),
		V(16 * t[3], 3 * t[3], 2.6 * t[3]),
		root,
		true
	)
	table.insert(spots, V(t[1], t[2], 9 * t[3]))
end
local water = block("AguaEstanque_1", cf(POND), V(60, 0.05, 74), root, false)
water.Material = M.SmoothPlastic
water.Color = hex("2aa7a5")
water.Transparency = 0.28
water.Reflectance = 0.06
light(water, "5fe8df", 0.8, 26)
for _, n in { { 4, 792 }, { 9, 808 }, { -6, 818 }, { 1, 785 }, { -12, 812 }, { 11, 799 } } do
	mesh(
		"Nenufar",
		cf(n[1], POND.Y + 0.02, n[2]) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0),
		1,
		root
	)
end
for _, n in { { 7, 797 }, { 2, 813 }, { -8, 789 } } do
	mesh("NenufarFlor", cf(n[1], POND.Y + 0.03, n[2]), 1.1, root)
end
local reeds = 0
for i = 0, 40 do
	local a = i * 2.4
	for r = 0.8, 1.4, 0.03 do
		local x, z = POND.X + math.cos(a) * 21 * r, POND.Z + math.sin(a) * 28 * r
		if math.abs(shore(x, z) - 0.96) < 0.04 then
			if reeds < 11 and toPath(x, z) > 6 and x > -20 then
				mesh("Juncos", on(x, z, 0.3), rng:NextNumber(0.75, 1.1), root)
				reeds += 1
			elseif i % 2 == 0 and x > -16 then
				local p = store.ValleArte.Rocas:Clone()
				p.Size *= rng:NextNumber(0.35, 0.6)
				p.CFrame = on(x, z) * cf(0, p.Size.Y * 0.25, 0)
				p.Parent = root
			end
			break
		end
	end
end

-- 7. Bosque antiguo alrededor y sotobosque.
local count = { Juncos = reeds }
local function scatter(key, goal, gap, tries, build)
	count[key] = 0
	for _ = 1, tries do
		if count[key] >= goal then
			break
		end
		local x, z = rng:NextNumber(-62, 106), rng:NextNumber(728, 900)
		if clear(x, z, gap) and build(x, z) ~= false then
			table.insert(spots, V(x, z, gap))
			count[key] += 1
		end
	end
end
scatter("ArbolAntiguo", 15, 9, 1500, function(x, z)
	local d = (V(x, 0, z) - V(8, 0, 800)).Magnitude
	-- La franja de la entrada queda abierta para ver el árbol al llegar.
	if
		d < 54
		or (V(x, 0, z) - V(TREE.X, 0, TREE.Z)).Magnitude < 42
		or (x > 20 and math.abs(z - 798) < 26)
	then
		return false
	end
	local s = rng:NextNumber(0.85, 1.2)
	local f = on(x, z, 0.3)
	mesh("ArbolAntiguo", f, s, root).CastShadow = true
	block("TroncoArbol", f * cf(0, 8 * s, 0) * upright, V(16 * s, 4 * s, 4 * s), root, true).Shape =
		Enum.PartType.Cylinder
	return true
end)
scatter("Setas", 13, 4, 900, function(x, z)
	-- Sin setas en la línea de vista entre la entrada y el árbol.
	if x > 10 and math.abs(z - 799) < 15 then
		return false
	end
	local c = rng:NextInteger(1, 5)
	local f = on(x, z, 0.2)
	for k = 1, rng:NextInteger(2, 3) do
		local s = ({ 0.62, 0.36, 0.25 })[k] * rng:NextNumber(0.8, 1.2)
		local o = ({ V(0, 0, 0), V(3, 0, 1), V(-1.4, 0, 2.4) })[k]
		mesh("HongoTallo", f * cf(o), s, root)
		mesh("HongoSombrero", f * cf(o), s, root, CAPS[(c + k) % 5 + 1][1])
		if k == 1 then
			mesh("HongoLaminas", f * cf(o), s, root, CAPS[(c + k) % 5 + 1][2], true)
			mesh("HongoMotas", f * cf(o), s, root, CAPS[(c + k) % 5 + 1][3])
		end
	end
	return true
end)
scatter("Helecho", 18, 3, 900, function(x, z)
	mesh("Helecho", on(x, z, 0.2), rng:NextNumber(0.9, 1.4), root)
end)
scatter("Flores", 20, 2.5, 900, function(x, z)
	local p = store.ArbolesArte.FloresLigeras:Clone()
	p.Size *= rng:NextNumber(1, 1.6)
	p.CFrame = on(x, z, 0.1) * cf(0, p.Size.Y / 2, 0)
	p.Parent = root
end)

-- 8. Luciérnagas y rayos de luz.
local air = block("Luciernagas", cf(6, 20, 800), V(110, 22, 96), root, false)
local e = Instance.new("ParticleEmitter")
e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
e.Color = ColorSequence.new(hex("fff0a0"), hex("9ff5c8"))
e.LightEmission = 1
e.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.3, 0.42),
	NumberSequenceKeypoint.new(1, 0),
})
e.Lifetime = NumberRange.new(5, 9)
e.Speed = NumberRange.new(0.4, 1.3)
e.SpreadAngle = Vector2.new(180, 180)
e.Rate = 16
e.Parent = air
for i, r in { { -14, 772, 9 }, { 16, 826, 11 }, { -20, 834, 8 }, { 40, 784, 7 } } do
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Name, b.Name = "RayoAlto_" .. i, "RayoBajo_" .. i
	a.Parent, b.Parent = air, air
	a.WorldPosition = V(r[1] - 16, 52, r[2] - 10)
	b.WorldPosition = V(r[1], 9, r[2])
	local ray = Instance.new("Beam")
	ray.Name = "RayoLuz"
	ray.Attachment0, ray.Attachment1 = a, b
	ray.Width0, ray.Width1 = r[3] * 0.5, r[3]
	ray.FaceCamera = true
	ray.Segments = 1
	ray.LightEmission = 0.8
	ray.LightInfluence = 0
	ray.Color = ColorSequence.new(hex("fff3c4"))
	ray.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.93),
		NumberSequenceKeypoint.new(1, 1),
	})
	ray.Parent = air
end

-- 9. Flora junto a su roca. Sentarse y conversar llegan con el sistema de NPC.
local previous = zone:FindFirstChild("NPC_Flora_1")
if previous then
	previous:Destroy()
end
local gallery = workspace:FindFirstChild("NPC_Modelos")
local flora = gallery and gallery:FindFirstChild("NPC_Flora_A", true)
if flora then
	local actor = flora:Clone()
	actor.Name = "NPC_Flora_1"
	for _, p in actor:GetDescendants() do
		if p:IsA("LuaSourceContainer") then
			p:Destroy()
		elseif p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Anchored = true
		elseif p:IsA("Humanoid") then
			p.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	local x, z = 31, 793
	actor:PivotTo(CFrame.lookAt(V(x, 20, z), V(60, 20, 797)))
	local bb, sz = actor:GetBoundingBox()
	actor:PivotTo(actor:GetPivot() + V(0, ground(x, z) - bb.Position.Y + sz.Y / 2, 0))
	actor.Parent = zone
end
hist:SetWaypoint("Claro del Árbol Mágico")
count.celdas = cells
count.piezas = #root:GetDescendants()
count.frutos = serial
return count

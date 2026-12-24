-- Edit. Ejecutar después de import. Agua por planos: sin agua voxel ni cambios en el terreno.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR, CELL, SHEET = "MLF_Agua1", 8, 0.05
local HIGH, RIVER, SEA = "2a9db4", "2494b0", "1c84ae"
local hist = game:GetService("ChangeHistoryService")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
local old = workspace:FindFirstChild("AguaValle")
assert(not old or old:GetAttribute("Autor") == AUTHOR)
local root = Instance.new("Folder")
root.Name = "AguaValle"
root:SetAttribute("Autor", AUTHOR)

local function prepare(p, parent)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end
local function part(parent, name, frame, size, color, transparency, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromHex(color)
	p.Transparency = transparency or 0
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = frame
	return prepare(p, parent)
end
local function sheet(parent, frame, w, d, color)
	return part(parent, "Agua", frame, V(w, SHEET, d), color, 0.2)
end
local function bed(x, z)
	local low = nil
	for _, o in { { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } } do
		local r = workspace:Raycast(V(x + o[1], 140, z + o[2]), V(0, -220, 0), params)
		if r then
			low = math.min(low or 999, r.Position.Y)
		end
	end
	return low
end

-- Boxes = { x0, x1, z0, z1 }. El relleno parte de cada semilla y sigue el cauce.
local bodies = {
	{
		Name = "AguaLagoSuperior_1",
		Y = 38,
		Color = HIGH,
		Seeds = { { 350, 220 }, { 346, 60 } },
		Boxes = { { 296, 472, 0, 288 } },
	},
	{
		Name = "AguaEstanqueNorte_1",
		Y = 38,
		Color = HIGH,
		Seeds = { { 528, 212 } },
		Boxes = { { 480, 600, 176, 256 } },
	},
	{
		Name = "AguaRioOeste_1",
		Y = 18,
		Color = RIVER,
		Seeds = { { 440, 316 }, { 520, 480 } },
		Boxes = { { 400, 704, 288, 616 } },
	},
	{
		Name = "AguaRioEsteAlto_1",
		Y = 38,
		Color = HIGH,
		Seeds = { { 1036, 160 } },
		Boxes = { { 1008, 1072, 112, 208 } },
	},
	{
		Name = "AguaRioEste_1",
		Y = 18,
		Color = RIVER,
		Seeds = { { 1036, 280 } },
		Boxes = { { 960, 1080, 208, 568 }, { 960, 1024, 568, 592 } },
	},
	{
		Name = "AguaPueblo_1",
		Y = 18,
		Color = RIVER,
		Seeds = { { -740, 200 }, { -664, 400 } },
		Boxes = { { -896, -600, 120, 728 } },
	},
	{
		Name = "AguaOceano_1",
		Y = 0,
		Color = SEA,
		Seeds = { { 1000, 800 } },
		Boxes = { { 592, 1472, 616, 880 } },
	},
}
local report = {}
for _, b in bodies do
	local f = Instance.new("Folder")
	f.Name = b.Name
	f.Parent = root
	local cells, bank, queue = {}, {}, {}
	local function push(i, j)
		local key = `{i},{j}`
		if cells[key] or bank[key] then
			return
		end
		local x, z = (i + 0.5) * CELL, (j + 0.5) * CELL
		local inside = false
		for _, q in b.Boxes do
			inside = inside or (x > q[1] and x < q[2] and z > q[3] and z < q[4])
		end
		local y = if inside then bed(x, z) else nil
		if not y then
			return
		end
		-- La orilla se amplía una celda bajo el terreno para ocultar el borde recto.
		if y < b.Y - 0.3 then
			cells[key] = { i, j }
			table.insert(queue, { i, j })
		else
			bank[key] = { i, j }
		end
	end
	for _, s in b.Seeds do
		push(s[1] // CELL, s[2] // CELL)
	end
	local head = 1
	while queue[head] do
		local c = queue[head]
		head += 1
		for dx = -1, 1 do
			for dz = -1, 1 do
				push(c[1] + dx, c[2] + dz)
			end
		end
		if head % 1500 == 0 then
			task.wait()
		end
	end
	assert(head > 1, "Semilla fuera del agua en " .. b.Name)
	for key, c in bank do
		cells[key] = c
	end
	local list = {}
	for _, c in cells do
		table.insert(list, c)
	end
	table.sort(list, function(a, c)
		return a[2] < c[2] or (a[2] == c[2] and a[1] < c[1])
	end)
	for _, c in list do
		local i, j = c[1], c[2]
		if not cells[`{i},{j}`] then
			continue
		end
		local w, d = 1, 1
		while cells[`{i + w},{j}`] do
			w += 1
		end
		local full = true
		while full do
			for a = 0, w - 1 do
				full = full and cells[`{i + a},{j + d}`] ~= nil
			end
			if full then
				d += 1
			end
		end
		for a = 0, w - 1 do
			for e = 0, d - 1 do
				cells[`{i + a},{j + e}`] = nil
			end
		end
		local center = cf((i + w / 2) * CELL, b.Y - 0.1, (j + d / 2) * CELL)
		sheet(f, center, w * CELL, d * CELL, b.Color)
	end
	report[b.Name] = #f:GetChildren()
	task.wait()
end

-- Horizonte marino fuera del terreno.
sheet(root.AguaOceano_1, cf(1140, -0.1, 1000), 1160, 240, SEA)
sheet(root.AguaOceano_1, cf(1596, -0.1, 736), 248, 288, SEA)

-- Desembocaduras: rápidos al oeste y arroyo de playa al este.
local function slope(parent, x, w, z0, y0, z1, y1)
	local a, b = V(x, y0, z0), V(x, y1, z1)
	sheet(parent, CFrame.lookAt((a + b) / 2, b), w, (b - a).Magnitude, RIVER)
end
slope(root.AguaRioOeste_1, 634, 52, 616, 17.9, 668, -0.1)
slope(root.AguaRioEste_1, 1008, 38, 604, 3, 626, 2.35)
slope(root.AguaRioEste_1, 1008, 38, 626, 2.35, 641, -0.1)

-- Cascadas: x, z del labio, cota alta, cota baja, ancho y avance hacia +Z.
local falls = Instance.new("Folder")
falls.Name = "Cascadas"
falls.Parent = root
local rng = Random.new(7)
local STEPS = 6
for _, c in
	{
		{ "AguaCascada_1", 346, 0, 58, 38, 46, 7 },
		{ "AguaCascada_2", 432, 288, 38, 18, 44, 7 },
		{ "AguaCascada_3", 1035, 208, 38, 18, 42, 7 },
		{ "AguaCascadaPlaya_1", 1005, 592, 18, 1.5, 37, 19 },
	}
do
	local name, x, z, top, low, width, run = table.unpack(c)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = falls
	local function at(t)
		return V(x, top - (top - low) * t * t, z + run * t)
	end
	local function strip(offset, w, color, lift, thickness, first)
		for s = first, STEPS - 1 do
			local a, b = at(s / STEPS), at((s + 1) / STEPS)
			local side = V(offset, 0, 0)
			local frame = CFrame.lookAt((a + b) / 2 + side, b + side) * cf(0, lift, 0)
			part(m, "Caida", frame, V(w, thickness, (b - a).Magnitude + 0.5), color)
		end
	end
	strip(0, width, "2f9fba", -0.6, 1.2, 0)
	local streaks = math.floor(width / 6.5)
	for i = 1, streaks do
		local offset = (i - 0.5) / streaks * width - width / 2 + rng:NextNumber(-1.2, 1.2)
		local color = if i % 2 == 0 then "9fe3ea" else "5fc6d6"
		strip(offset, rng:NextNumber(1.1, 2.6), color, 0.08, 0.25, rng:NextInteger(0, 1))
	end
	part(m, "Labio", cf(x, top + 0.05, z + 0.2), V(width, 0.5, 1.6), "c9f3f2")
	for i = 1, math.floor(width / 3.4) do
		local s = rng:NextNumber(3, 5.6)
		local place = V(
			x - width / 2 + (i - 0.5) * 3.4 + rng:NextNumber(-0.6, 0.6),
			low + rng:NextNumber(-0.9, 0.2),
			z + run + rng:NextNumber(0.2, 2.4)
		)
		local color = if i % 3 == 0 then "d5f4f3" else "f4fffd"
		part(m, "Espuma", cf(place), V(s, s, s), color, 0, Enum.PartType.Ball)
	end
	local mist = part(m, "Bruma", cf(x, low + 0.6, z + run + 1), V(width * 0.8, 1, 5), "ffffff", 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(Color3.fromHex("f2fffd"))
	e.Size = NumberSequence.new(4, 9)
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(1.8, 2.8)
	e.Speed = NumberRange.new(1.5, 3)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Rate = 9
	e.LightInfluence = 1
	e.Parent = mist
end

-- Piedras que cierran los bordes del arroyo de la playa.
local rocks = Instance.new("Folder")
rocks.Name = "Piedras"
rocks.Parent = falls
local source = game.ServerStorage.ValleArte.Rocas
for _, z in { 609, 616, 623, 630, 637 } do
	for _, side in { -1, 1 } do
		local x = 1008 + side * (19.5 + rng:NextNumber(-1, 1))
		local r = workspace:Raycast(V(x, 20, z), V(0, -40, 0), params)
		if r then
			local p = source:Clone()
			p.Size = source.Size * rng:NextNumber(0.75, 1.15)
			p.CFrame = cf(r.Position + V(0, p.Size.Y * 0.32, 0))
				* CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			prepare(p, rocks)
			p.CastShadow = true
		end
	end
end
hist:SetWaypoint("Antes del agua")
if old then
	old:Destroy()
end
root.Parent = workspace
hist:SetWaypoint("Agua del valle y el pueblo")
return report

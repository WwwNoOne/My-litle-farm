-- Plantillas locales de baja geometría para trabajar sin depender de la importación.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local geo = game:GetService("GeometryService")
local opts = {
	SplitApart = false,
	CollisionFidelity = Enum.CollisionFidelity.Box,
	RenderFidelity = Enum.RenderFidelity.Automatic,
}
local function block(size, frame, color, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = frame
	p.Color = Color3.fromHex(color)
	p.Material = Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	return p
end
local function cone()
	local center = block(Vector3.new(16, 16, 16), CFrame.new(), "639849")
	local cuts = {}
	for i = 1, 10 do
		local a = i * math.pi / 5
		local tilt = math.atan(0.45)
		local cf = CFrame.Angles(0, a, 0)
			* CFrame.new(4, 0, 0)
			* CFrame.Angles(0, 0, tilt)
			* CFrame.new(12, 0, 0)
		table.insert(cuts, block(Vector3.new(24, 42, 32), cf, "639849"))
	end
	local c = geo:SubtractAsync(center, cuts, opts)[1]
	c.SmoothingAngle = 42
	c.UsePartColor = true
	return c
end
local function unite(parts)
	local a = table.remove(parts, 1)
	local b = geo:UnionAsync(a, parts, opts)[1]
	b.SmoothingAngle = 55
	b.UsePartColor = false
	b.Anchored = true
	b.CanCollide = false
	b.CanTouch = false
	b.CanQuery = false
	b.CastShadow = false
	return b
end
local function tiered(c, place, height, w)
	local list = {}
	for j, color in { "265948", "397658", "609548" } do
		local m = c:Clone()
		m.Size = Vector3.new(w * (1.18 - 0.18 * j), height * 0.44, w * (1.18 - 0.18 * j))
		m.CFrame = place
			* CFrame.new(0, height * (0.24 + j * 0.18), 0)
			* CFrame.Angles(0, 0.24 * j, 0)
		m.Color = Color3.fromHex(color)
		table.insert(list, m)
	end
	return list
end

local templates = Instance.new("Folder")
templates.Name = "ValleNativo"
templates:SetAttribute("Autor", "MLF_Valle1")
local old = game.ServerStorage:FindFirstChild(templates.Name)
assert(not old or old:GetAttribute("Autor") == "MLF_Valle1")
local V = Vector3.new
local cf = CFrame.new
local c = cone()
local function save(name, items)
	local u = unite(items)
	u.Name = name
	u.Parent = templates
	return u
end
-- Volumen de hoja facetado y suavizado. Se corta una vez y se reutiliza en todo el lote.
local function round()
	local cuts = {}
	for _, lat in { -0.86, 0, 0.86 } do
		for j = 1, 6 do
			local frame = CFrame.Angles(0, j * math.pi / 3 + lat * 0.48, 0)
				* CFrame.Angles(0, 0, lat)
				* cf(14, 0, 0)
			table.insert(cuts, block(V(20, 26, 26), frame, "598b40"))
		end
	end
	local u = geo:SubtractAsync(block(V(10, 7.84, 10), cf(), "598b40"), cuts, opts)[1]
	u.UsePartColor = true
	u.SmoothingAngle = 65
	return u
end
local base = round()
local function lobe(size, frame, col)
	local p = base:Clone()
	p.Size = size
	p.CFrame = frame
	p.Color = Color3.fromHex(col)
	return p
end
-- Prisma octogonal reutilizable para tallos y madera.
local cuts = {}
for i = 0, 3 do
	local frame = CFrame.Angles(math.pi * (0.25 + i * 0.5), 0, 0) * cf(0, 8, 0)
	table.insert(cuts, block(V(16, 8, 14), frame, "945832"))
end
local prism = geo:SubtractAsync(block(V(8, 8, 8), cf(), "945832"), cuts, opts)[1]
prism.UsePartColor = true
local function rod(a, b, w, col)
	local p = prism:Clone()
	p.Size = V((b - a).Magnitude, w, w)
	p.CFrame = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(0, math.pi / 2, 0)
	p.Color = Color3.fromHex(col)
	return p
end
local function tuft(r, h, count, col, col2)
	local pieces = { lobe(V(r * 1.4, h, r * 1.4), cf(0, h * 0.48, 0), col) }
	for i = 1, count do
		local a = i * math.pi * 2 / count
		table.insert(
			pieces,
			lobe(
				V(r * 0.93, h * 0.72, r * 0.97),
				cf(r * 0.58 * math.cos(a), h * 0.34, r * 0.58 * math.sin(a)),
				if i % 2 == 0 then col2 else col
			)
		)
	end
	return pieces
end
local bush = save("Arbusto", tuft(2.6, 4, 5, "75a342", "508343"))
local function oak(name, apple)
	local pieces = { lobe(V(8.4, 7.6, 8.4), cf(0, 12.8, 0), if apple then "91b944" else "72a04b") }
	table.insert(pieces, rod(V(0, 0, 0), V(0.26, 10, 0), 2.18, "915435"))
	for i = 1, 6 do
		local a = i * math.pi / 3
		local dir = V(math.cos(a), 0, math.sin(a))
		table.insert(
			pieces,
			lobe(
				V(6.4, 6.5, 6.2),
				cf(dir * 3.1 + V(0, 10.45 + math.sin(a * 2) * 0.66, 0)),
				if apple
					then (if i % 2 == 0 then "70a43d" else "85ad45")
					else (if i % 2 == 0 then "3c7851" else "589144")
			)
		)
		if i % 2 == 0 then
			table.insert(pieces, rod(V(0, 4.5, 0), dir * 3.7 + V(0, 9, 0), 1.16, "945937"))
		end
		table.insert(pieces, rod(V(0, 1.1, 0), dir * 1.96 + V(0, 0.22, 0), 0.64, "925437"))
		if apple then
			table.insert(
				pieces,
				lobe(
					V(1.73, 2.9, 0.93),
					cf(dir * 5.78 + V(0, 11.5 + math.sin(a * 2) * 0.66, 0))
						* CFrame.Angles(0, -a + math.pi * 0.5, 0)
						* CFrame.Angles(-0.6, 0, 0),
					"94be43"
				)
			)
		end
	end
	return save(name, pieces)
end
oak("Manzano", true)
oak("Frondoso", false)
save("Manzana", {
	lobe(V(1.65, 1.52, 1.66), cf(), "ef3935"),
	rod(V(0, 0.52, 0), V(0.13, 1.16, 0), 0.125, "6b4032"),
	lobe(V(0.92, 0.21, 0.54), cf(-0.29, 0.98, 0) * CFrame.Angles(0, 0.11, -0.32), "84af35"),
})
save("Rocas", {
	lobe(V(3.9, 3.58, 3.4), cf(-0.5, 1.32, 0), "848491"),
	lobe(V(2.5, 2.22, 2.68), cf(1.5, 0.78, 0.77), "a6a2a0"),
	lobe(V(2, 1.4, 1.77), cf(1.56, 0.45, -1.02), "bbb6ad"),
})
local daisies = {}
for i = 1, 3 do
	local x = i * 1.21 - 2.42
	local y = if i == 2 then 2.36 else 1.52
	local p = V(x, y, if i == 2 then -0.44 else 0.36)
	table.insert(daisies, block(V(0.13, y, 0.14), cf(p - V(0, y * 0.5, 0)), "53933a"))
	table.insert(daisies, lobe(V(1.3, 0.51, 1.3), cf(p.X, 0.27, p.Z), "75ac40"))
	local frame = cf(p) * CFrame.Angles(-0.93, 0, 0)
	for j = 1, 5 do
		local a = math.pi * 0.4 * j
		table.insert(
			daisies,
			lobe(
				V(0.51, 0.86, 0.25),
				frame * CFrame.Angles(0, 0, a) * cf(0, 0.44, 0),
				if i == 1 then "ffb330" else "fff5d9"
			)
		)
	end
	table.insert(daisies, lobe(V(0.59, 0.59, 0.36), frame * cf(0, 0, 0.12), "ffac1d"))
end
save("Flores", daisies)

local pine = save("PinoCopa", tiered(c, cf(), 22, 11))
local group = {}
for i, h in { 32, 40, 29, 36, 41, 34, 46, 40 } do
	local x = ((i - 1) % 4 - 1.5) * 14 + (if i > 4 then 3 else 0)
	local z = if i > 4 then -6 else 4
	local p = pine:Clone()
	p.Size = V(20, h * 0.82, 20)
	p.CFrame = cf(x, h * 0.59, z) * CFrame.Angles(0, math.rad((i - 1) * 23), 0)
	p.CFrame += p.Position - p.ExtentsCFrame.Position
	table.insert(group, p)
	table.insert(group, block(V(3.5, h * 0.42, 3.5), cf(x, h * 0.19, z), "754734"))
end
for i = 1, 8 do
	local p = base:Clone()
	p.Color = Color3.fromHex(if i % 2 == 0 then "659846" else "427344")
	p.Size = V(14, 11 + math.sin(i * 4) * 4, 12)
	p.CFrame = cf((i - 4.5) * 7.75, 2.8, 8)
	p.CFrame += p.Position - p.ExtentsCFrame.Position
	table.insert(group, p)
end
save("Pinar", group)
local function fan(n, w, h, color, spread)
	local blades = { block(V(0.25, 0.28, 0.25), cf(0, 0.12, 0), color[1]) }
	for i = 0, n - 1 do
		local a = math.pi * 2 * i / n
		local r = CFrame.Angles(0, a, 0)
			* CFrame.Angles(0, 0, spread * (if i % 2 == 0 then 1 else 0.56))
		table.insert(
			blades,
			lobe(
				V(w, h * (1 + math.sin(i) * 0.18), w * 0.43),
				r * cf(0, h * 0.46, 0),
				color[i % #color + 1]
			)
		)
	end
	return blades
end
save("Maleza", fan(8, 0.89, 3, { "708535", "95a934", "7a9d2f" }, 0.96))
save("Hojas", fan(9, 1.6, 2.8, { "ba6327", "e5aa35", "c78733" }, 1.34))
local herb = fan(6, 0.76, 1.84, { "70a333", "99bc50" }, 0.95)
table.insert(herb, block(V(0.17, 2.37, 0.17), cf(0, 1.15, 0), "47842a"))
for i = 1, 6 do
	table.insert(
		herb,
		lobe(
			V(0.64, 1.2, 0.32),
			cf(0, 2.31, 0)
				* CFrame.Angles(-0.68, 0, 0)
				* CFrame.Angles(0, 0, math.pi * i / 3)
				* cf(0, 0.54, 0),
			"ffbe32"
		)
	)
end
table.insert(herb, lobe(V(0.86, 0.67, 0.8), cf(0, 2.43, 0.16), "e97e26"))
save("Hierba", herb)
local branches = { block(V(0.24, 0.22, 0.22), cf(0, 0.41, 0), "875134") }
for i = -1, 1 do
	local b = V(0, 0.44 + i * 0.23, i * 0.38)
	local dir = V(2.2, 0, i * 1.29)
	table.insert(branches, rod(b - dir, b + dir, 0.32, "945832"))
	table.insert(branches, rod(b + dir * 0.5, b + dir * 0.91 + V(0, 0.22, -0.72), 0.21, "b97b45"))
end
save("Ramas", branches)
local log = { rod(V(-4, 0, 0), V(4, 0, 0), 2.46, "834930") }
for i, col in { "f1be72", "bd7b3a", "ecc181", "c98b49" } do
	local d = 2.45 - 0.47 * i
	local r = 4 + i * 0.0225
	table.insert(log, rod(V(-r, 0, 0), V(r, 0, 0), d, col))
end
for i = -2, 2 do
	table.insert(
		log,
		lobe(
			V(2, 0.58, 1.42),
			cf(i * 1.17, 1.18, math.sin(i) * 0.32),
			if i % 2 == 0 then "6a9235" else "8aab39"
		)
	)
end
table.insert(log, rod(V(1, 0.9, 0), V(2, 2.07, 0.14), 0.67, "97552e"))
save("Tronco", log)
local palm = { block(V(2, 4, 2), cf(0.13, 2, 0), "9b5b35") }
table.insert(palm, rod(V(0.1, 3, 0), V(2, 13, 0), 1.61, "b87742"))
for j = 1, 7 do
	local a = math.pi * j * 2 / 7
	for i = 1, 3 do
		local r = cf(1.9, 13, 0) * CFrame.Angles(0, a, 0)
		table.insert(
			palm,
			lobe(
				V(3.55, 0.62, 2.25),
				r
					* cf(2 * i - 0.28, 2.15 - (i - 1.6) ^ 2 + 0.48 * (j % 2), 0)
					* CFrame.Angles(0, 0, 1.05 - i * 0.57),
				if j % 2 == 0 then "54923a" else "7bb339"
			)
		)
	end
end
save("Palmera", palm)

save("Fondo", {
	lobe(V(14, 13, 14), cf(0, 10, 0), "5f934d"),
	lobe(V(10, 10, 10), cf(-4, 8, 1), "477e43"),
	lobe(V(9, 9, 9), cf(4, 7, 1), "3a7148"),
	block(V(2, 10, 2), cf(0, 5, 0), "804d33"),
})
local t = {}
for _, a in templates:GetChildren() do
	table.insert(
		t,
		a.Name
			.. " "
			.. tostring(a.Size)
			.. " "
			.. a.TriangleCount
			.. " "
			.. tostring(a.Orientation)
	)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Antes de las plantillas del valle")
if old then
	old:Destroy()
end
templates.Parent = game.ServerStorage
game:GetService("ChangeHistoryService"):SetWaypoint("Plantillas locales del valle")
return table.concat(t, "\n")

-- Edit. Recibe el contenido de assets/exports/Aldea.json como argumento.
local catalog = ...
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local storage, rep = game.ServerStorage, game.ReplicatedStorage
-- En Edit require() puede conservar una versión anterior al último sync de Rojo.
local shared = rep.Shared:Clone()
local builder = require(shared.Placement.PieceBuilder)
local house = require(shared.Core.HouseLayout)
local config = shared.Config
local kit = Instance.new("Folder")
kit.Name = "AldeaArte"
local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local temp = Instance.new("Folder")
local V, cf = Vector3.new, CFrame.new
local function draft(kind, name)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = CFrame.identity
	m.Parent = folder(temp, kind)
	return m
end
for _, d in storage.Aldea:GetDescendants() do
	assert(not d:IsA("LuaSourceContainer"))
	if not d:IsA("MeshPart") then
		continue
	end
	local entry = assert(catalog[d.Name], d.Name)
	local p = d:Clone()
	local size = V(unpack(entry.size))
	assert(
		(size - p.MeshSize / 0.28).Magnitude < 0.015
			and p.TextureID == "rbxassetid://121334944622668",
		d.Name
	)
	p.PivotOffset = CFrame.identity
	p.Size = size
	-- El importador gira cada malla 180 grados. Aquí recupera el frente (-Z) de aldea.py.
	p.CFrame = cf(V(unpack(entry.center))) * CFrame.Angles(0, math.pi, 0)
	p.Anchored = true
	p.CanTouch = false
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = size.Y > 1.2
	p.Color = Color3.new(1, 1, 1)
	p.Parent = kit
end
assert(#kit:GetChildren() == 100)
local function piece(name, id, kind)
	local m = draft(kind, name)
	local visual = kit[name]:Clone()
	visual.CanQuery = true
	visual.Parent = m
	-- Las recetas sirven de colisión y conservan lámparas y cristales.
	local physics = builder.Build("__Physics", id, name, CFrame.identity)
	for _, p in physics:GetChildren() do
		if
			p.CanCollide
			or p:FindFirstChildWhichIsA("Light")
			or (name == "Muro_Ventana" and p.Name == "Glass")
		then
			if p.Name ~= "Glass" or name ~= "Muro_Ventana" then
				p.Transparency = 1
			end
			p.CanTouch = false
			p.CastShadow = false
			p.Parent = m
		end
	end
	physics:Destroy()
end
for _, name in
	{
		"Muro_Lisa",
		"Muro_Arco",
		"Muro_Puerta",
		"Muro_Ventana",
		"Baranda_Baranda",
		"Baranda_Abierto",
	}
do
	piece(name, name, "House")
end
for _, category in { "BuildConfig", "HouseCatalogConfig" } do
	for _, item in require(config[category]).Items do
		local room = item.Id:match("^(Cuarto)_") or item.Id:match("^(Terraza)_")
		if not room then
			piece(
				item.ModelName,
				item.Id,
				if category == "BuildConfig" then "Buildings" else "House"
			)
			continue
		end
		-- Solo para la vista previa. HouseShell genera el piso final con sus huecos de escalera.
		local m = draft("House", item.ModelName)
		local recipe = builder.Build("__Physics", item.Id, item.ModelName, CFrame.identity)
		local floor = recipe.Floor
		floor.Parent = m
		recipe:Destroy()
		local w, d = floor.Size.X, floor.Size.Z
		for i = 0, 3 do
			local count = (if i % 2 == 0 then w else d) / 8
			for j = 0, count - 1 do
				local style = house.DefaultStyle(room, i == 0, j, count)
				local key = (if room == "Cuarto" then "Muro_" else "Baranda_") .. style
				local side = temp.House[key]:Clone()
				side:PivotTo(
					CFrame.Angles(0, i * math.pi / 2, 0)
						* cf((j + 0.5 - count / 2) * 8, 0, -(if i % 2 == 0 then d else w) / 2)
				)
				side.Parent = m
			end
		end
	end
end
local valle = storage.ValleArte
local function add(m, src, offset, size, solid)
	local a = src:Clone()
	a.CFrame = cf(offset) * src.CFrame.Rotation
	a.Size = size or src.Size
	a.CanCollide = solid == true
	a.CanQuery = solid == true
	a.Parent = m
end
for _, def in require(config.CropConfig).Crops do
	local name = def.ModelPrefix
	for stage = 1, def.Stages do
		local m = draft("Crops", name .. "_" .. stage)
		local last = stage == def.Stages
		local scale = 0.26 + 0.74 * (stage - 1) / (def.Stages - 1)
		if name == "Manzano" then
			add(m, valle.Manzano, V(0, 7.95, 0), V(12, 16, 12))
			if last then
				for j = 1, 5 do
					local a = j * math.pi * 0.4
					add(m, valle.Manzana, V(5.36 * math.cos(a), 8.94, 5.36 * math.sin(a)))
				end
			end
			if stage >= 3 then
				local p = Instance.new("Part")
				p.Name = "Trunk"
				p.Size = V(2.5, 8, 2.5)
				p.Transparency = 1
				p.Anchored = true
				p.CanTouch = false
				p.CastShadow = false
				p.CFrame = cf(0, 4, 0)
				p.Parent = m
			end
		elseif name == "ArbolTalable" then
			local p = Instance.new("Part")
			p.Name = "Trunk"
			p.Size = V(10.5, 2.6, 2.6)
			p.Shape = Enum.PartType.Cylinder
			p.Color = Color3.fromHex("884d30")
			p.Anchored = true
			p.CanCollide = stage > 1
			p.CanQuery = stage > 1
			p.CanTouch = false
			p.CFrame = cf(0, 5.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
			p.Parent = m
			add(m, valle.PinoCopa, V(0, 13.64, 0))
		else
			local kind = name:gsub("^Cultivo", ""):gsub("^Arbusto", "")
			local leaves = kit["Hoja" .. kind]
			add(m, leaves, leaves.Position)
			if last then
				local fruit = kit["Fruto" .. kind]
				add(m, fruit, fruit.Position)
			end
		end
		m:ScaleTo(scale)
	end
end
local author = "MLF_Aldea1"
local old = storage:FindFirstChild(kit.Name)
assert(not old or old:GetAttribute("Autor") == author)
local assets = folder(rep, "Assets")
for _, kind in temp:GetChildren() do
	local target = folder(assets, kind.Name)
	for _, m in kind:GetChildren() do
		local existing = target:FindFirstChild(m.Name)
		assert(not existing or existing:GetAttribute("Autor") == author, m.Name)
	end
end
local hist = game:GetService("ChangeHistoryService")
hist:SetWaypoint("Antes de Aldea")
if old then
	old:Destroy()
end
kit:SetAttribute("Autor", author)
kit.Parent = storage
local counts = {}
for _, kind in temp:GetChildren() do
	local target = assets[kind.Name]
	counts[kind.Name] = #kind:GetChildren()
	for _, m in kind:GetChildren() do
		local existing = target:FindFirstChild(m.Name)
		if existing then
			existing:Destroy()
		end
		m:SetAttribute("Autor", author)
		m.Parent = target
	end
end
shared:Destroy()
temp:Destroy()
hist:SetWaypoint("Arte de casa, construcciones y cultivos")
return counts

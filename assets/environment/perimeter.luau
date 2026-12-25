-- Después de repetirlo hay que ejecutar road, que abre y pinta el camino a la granja.
-- Herramienta de montaje en Edit. Ejecutar desde disco sobre el Place de Mi pequeña granja.
-- Entrada opcional: ServerStorage.ValleArte.Pinar (malla con ocho pinos).
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local ServerStorage = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local history = game:GetService("ChangeHistoryService")
local templates = ServerStorage:FindFirstChild("ValleArte")
	or ServerStorage:WaitForChild("ValleNativo", 2)
local grove = assert(templates and templates:FindFirstChild("Pinar"), "Falta la plantilla Pinar")
local root = Instance.new("Folder")
root.Name = "BosquePerimetral"
root:SetAttribute("Autor", "MLF_Valle1")
local old = workspace:FindFirstChild(root.Name)
assert(not old or old:GetAttribute("Autor") == "MLF_Valle1")
local rng = Random.new(4107)
local V = Vector3.new
local cf = CFrame.new
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { workspace.Terrain }

local function part(parent, name, size, frame, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = frame
	p.Anchored = true
	p.CanTouch = false
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Color = Color3.fromHex(color)
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

-- Límite exterior siguiendo las prolongaciones del terreno, con ambos TP por dentro.
-- Recorrido horario en XZ. Los segmentos con "mar" conservan el horizonte.
local valley = {
	{ 5, 6 },
	{ 1465, 6 },
	{ 1465, 575, "mar" },
	{ 1465, 873, "mar" },
	{ 648, 873 },
	{ 176, 873 },
	{ 176, 956 },
	{ -118, 956 },
	{ -118, 693 },
	{ -80, 693 },
	{ -80, 642 },
	{ 5, 642 },
	{ 5, 520 },
	{ -129, 520 },
	{ -129, 477, "paso" },
	{ -139, 477, "paso" },
	{ -139, 423, "paso" },
	{ -129, 423 },
	{ -129, 379 },
	{ -57, 379 },
	{ -57, 316 },
	{ 5, 316 },
}
local town = {
	{ -1114, 86 },
	{ -486, 86 },
	{ -486, 714 },
	{ -1114, 714 },
	{ -1114, 458, "paso" },
	{
		-1114,
		362,
	},
}
local bounds = Instance.new("Model")
bounds.Name = "Limites"
bounds.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
bounds.Parent = root

local function height(pos, inside)
	local h = workspace:Raycast(pos + inside * 4 + V(0, 170, 0), V(0, -255, 0), ground)
	return if h then h.Position.Y else 20
end
-- Solo el fondo usa la reducción más agresiva. El arte interactivo sigue en Automatic.
local function plant(p, block)
	if p:IsA("MeshPart") then
		p.RenderFidelity = Enum.RenderFidelity.Performance
	end
	p.CFrame += p.Position - p.ExtentsCFrame.Position
	p.Parent = block
end
local function band(name, path)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = root
	for i, node in ipairs(path) do
		local dst = path[i % #path + 1]
		local start = V(node[1], 0, node[2])
		local delta = V(dst[1], 0, dst[2]) - start
		local along = delta.Unit
		local inside = V(-along.Z, 0, along.X)
		local function basis(pos)
			return CFrame.fromMatrix(pos, along, Vector3.yAxis, inside)
		end
		-- Una sola barrera por tramo, sin huecos en esquinas ni debajo del cauce.
		local wall = part(
			bounds,
			name .. "_" .. i,
			V(delta.Magnitude + 2, 400, 2),
			basis(start + delta / 2 + V(0, 110, 0)),
			"ffffff"
		)
		wall.Transparency = 1
		wall.CanCollide = true
		if node[3] == "mar" or delta.Magnitude < 15 then
			continue
		end
		local n = math.ceil(delta.Magnitude / 57)
		local width = delta.Magnitude / n
		for k = 1, n do
			local mid = start + along * (k - 0.5) * width
			local level = height(mid, inside)
			local gap = node[3] == "paso"
			local depth = if gap then 21 else 10
			local at = basis(mid + V(0, level, 0) - inside * depth)
			local block = Instance.new("Model")
			block.Name = "Pinar_" .. i .. "_" .. k
			block.Parent = f
			-- Basamento fuera de la parcela. Cubre los huecos entre terrazas.
			local h = math.max(62, level + 36)
			part(block, "Talud", V(width + 3, h, 68), at * cf(0, -h / 2 - 0.7, -22), "5c764d")
			local scale = rng:NextNumber(0.92, 1.38)

			local trees = grove:Clone()
			trees.Size = V(width * 1.31, 52.934 * scale, 33.62)
			trees.CFrame = at
				* cf(0, 20.53 * scale, 0)
				* CFrame.Angles(0, rng:NextNumber(-0.055, 0.055), 0)
			trees.Color = Color3.fromRGB(
				rng:NextInteger(212, 255),
				rng:NextInteger(229, 255),
				rng:NextInteger(220, 255)
			)
			trees.Anchored = true
			trees.CanCollide = false
			trees.CanQuery = false
			trees.CanTouch = false
			trees.CastShadow = false
			plant(trees, block)
			-- Masa de fondo y copa irregular que cierran la línea de visión a ras de suelo.
			local bank =
				part(block, "Loma", V(width * 1.72, 56 * scale, 52), at * cf(0, -1, -25), "355947")
			bank.Shape = Enum.PartType.Ball
			local hedge = part(
				block,
				"Matorral",
				V(width * 1.41, 23 * scale, 24),
				at * cf(0, 1, -2),
				"406748"
			)
			hedge.Shape = Enum.PartType.Ball
			local x = rng:NextNumber(-width * 0.31, width * 0.31)
			-- Los pinos y el seto ya cubren todo el tramo. Intercalar frondosos
			-- evita repetir la copa de 1180 triángulos en cada bloque del fondo.
			if gap or (i + k) % 3 == 0 then
				local oak = (templates:FindFirstChild("Fondo") or templates.Frondoso):Clone()
				oak.Size = V(23, 26, 22) * rng:NextNumber(0.84, 1.26)
				oak.CFrame = at
					* cf(x, oak.Size.Y * 0.35, 4)
					* CFrame.Angles(0, rng:NextNumber(-3, 3), 0)
				plant(oak, block)
			end
			-- Los adornos de primer plano no invaden la grilla útil.
			local detail = if k % 3 == 0 then "Rocas" else "Arbusto"
			local sprig = templates[detail]:Clone()
			sprig.Size *= rng:NextNumber(1.55, 2.45)
			sprig.CFrame = at * cf(-x, sprig.Size.Y * 0.34, depth - 1.5) * CFrame.Angles(0, k, 0)
			plant(sprig, block)
		end
	end
end
band("Granja", valley)
band("Pueblo", town)
history:SetWaypoint("Antes del bosque")
if old then
	old:Destroy()
end
root.Parent = workspace
-- La hierba automática es geometría fija. El césped queda en la textura del terreno.
workspace.Terrain.Decoration = false
local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
air.StartDistance = 72
air.Density = 0.41
air.Offset = 0.09
air.Haze = 1.6
air.Glare = 0.08
air.Color = Color3.fromRGB(214, 232, 224)
air.Decay = Color3.fromRGB(157, 190, 182)
air.Parent = Lighting
Lighting.OutdoorAmbient = Color3.fromRGB(128, 134, 143)
Lighting.Ambient = Color3.fromRGB(91, 86, 93)
Lighting.ShadowSoftness = 0.48
history:SetWaypoint("Bosque, límites y neblina del valle")
return {
	#root.Granja:GetChildren(),
	#root.Pueblo:GetChildren(),
	#bounds:GetChildren(),
	#root:GetDescendants(),
	grove ~= nil,
}

-- Edit. Ejecutar al final, después de perimeter, village, townlife y optimize.
-- Une la granja con el pueblo por un camino a pie y retira los portales de teletransporte.
-- Lo retirado se guarda en ServerStorage.CaminoOriginales. Se puede repetir.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR = "MLF_Camino1"
local store = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local terrain = workspace.Terrain
local town = workspace.Pueblo_Central
local signs = workspace.Parcela_Capa2_Estructuras.Senalizacion
local forest = workspace.BosquePerimetral
local valle, nuevos, aldea = store.ValleArte, store.ArbolesArte, store.AldeaArte
local rng = Random.new(1225)
hist:SetWaypoint("Antes del camino")

local old = workspace:FindFirstChild("CaminoPueblo")
assert(not old or old:GetAttribute("Autor") == AUTHOR)
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "CaminoPueblo"
root:SetAttribute("Autor", AUTHOR)
root.Parent = workspace

-- 1. Retirar portales, las dos barreras y los dos pinares que cerraban el paso.
local archive = store:FindFirstChild("CaminoOriginales")
if not archive then
	archive = Instance.new("Folder")
	archive.Name = "CaminoOriginales"
	archive.Parent = store
end
local function retire(parent, name)
	local found = parent:FindFirstChild(name)
	if found then
		found.Parent = archive
	end
end
retire(workspace, "Tp")
retire(town, "PortalTP_Granja_1")
retire(town, "PuebloSpawn_1")
retire(forest.Limites, "Granja_16")
retire(forest.Limites, "Pueblo_2")
retire(forest.Granja, "Pinar_16_1")
retire(forest.Pueblo, "Pinar_2_9")

-- Los taludes vecinos se recortan para que no asomen dentro del camino.
local function trim(block, z0, z1)
	if not archive:FindFirstChild(block.Name) then
		block:Clone().Parent = archive
	end
	local p = block.Talud
	local size, at = p.ExtentsSize, p.Position
	p.CFrame = cf(at.X, at.Y, (z0 + z1) / 2)
	p.Size = V(size.X, size.Y, z1 - z0)
end
trim(forest.Granja.Pinar_14_1, 484, 532)
trim(forest.Granja.Pinar_18_1, 367, 416)
trim(forest.Pueblo.Pinar_2_8, 444, 494)
-- Rocas decorativas que quedaban en medio del paso.
for _, p in town.VidaPueblo:GetDescendants() do
	if p.Name == "Rocas" and (p.Position - V(-561.3, 23.7, 531.7)).Magnitude < 2 then
		p.Parent = archive
	end
end

-- 2. Trazado: una curva suave de la salida de la granja a la calle este del pueblo.
local EAST, WEST = -140, -486
local ROAD, SHOULDER = 9, 27
local function center(x)
	local t = math.clamp((EAST - x) / (EAST - WEST), 0, 1)
	return 447 + 79 * t * t * (3 - 2 * t)
end
local function frame(x)
	local along = (V(x - 1, 0, center(x - 1)) - V(x + 1, 0, center(x + 1))).Unit
	return V(x, 0, center(x)), along, V(-along.Z, 0, along.X)
end
-- Junto al pueblo el margen norte se estrecha: ahí está el escalón de la terraza alta.
local function margin(x, side)
	if side.Z < 0 then
		return SHOULDER - 8 * math.clamp((-386 - x) / 70, 0, 1)
	end
	return SHOULDER
end

local M = Enum.Material
for x0 = -484, -148, 48 do
	local x1 = math.min(x0 + 48, -140)
	local box = Region3.new(V(x0, -8, 392), V(x1, 28, 592))
	local mats, occs = terrain:ReadVoxels(box, 4)
	for i = 1, #mats do
		local x = x0 + i * 4 - 2
		for k = 1, 50 do
			local z = 392 + k * 4 - 2
			local _, along = frame(x)
			local d = math.abs(z - center(x)) * math.abs(along.X)
			if d > 40 then
				continue
			end
			local onRoad = d < ROAD + math.noise(x / 11, z / 11, 2) * 2.2
			for j = 1, 7 do -- cotas -8 a 20: el mismo suelo que la granja y el pueblo
				if occs[i][j][k] < 1 then
					occs[i][j][k] = 1
					mats[i][j][k] = if j == 7 then M.Grass else M.Rock
				end
			end
			if onRoad then
				mats[i][7][k] = M.Ground
			elseif d > 17 and occs[i][8][k] == 0 then
				-- Orillas algo elevadas, sin escalón
				local rise = math.clamp((d - 17) / 14, 0, 1)
				occs[i][8][k] = rise * (0.62 + math.noise(x / 17, z / 17, 7) * 0.3)
				mats[i][8][k] = if occs[i][8][k] > 0 then M.Grass else M.Air
			end
		end
	end
	terrain:WriteVoxels(box, 4, mats, occs)
	task.wait()
end

-- El pasillo de la granja era una lámina hueca y se veía un reborde en la unión: se rellena por debajo.
do
	local box = Region3.new(V(-140, 0, 424), V(100, 20, 480))
	local mats, occs = terrain:ReadVoxels(box, 4)
	for i = 1, #mats do
		for k = 1, #mats[1][1] do
			if occs[i][5][k] > 0.9 then
				for j = 1, 4 do
					if occs[i][j][k] < 1 then
						occs[i][j][k] = 1
						mats[i][j][k] = M.Rock
					end
				end
			end
		end
	end
	terrain:WriteVoxels(box, 4, mats, occs)
end

-- Dentro del pueblo solo se pinta, hasta enlazar con la calle del segundo puente.
do
	local box = Region3.new(V(-600, 16, 508), V(-484, 24, 548))
	local mats, occs = terrain:ReadVoxels(box, 4)
	for i = 1, #mats do
		for k = 1, 10 do
			local x, z = -600 + i * 4 - 2, 508 + k * 4 - 2
			local d = math.abs(z - (526 + 3 * math.clamp((WEST - x) / 100, 0, 1)))
			if d < ROAD - 1 + math.noise(x / 11, z / 11, 2) * 2.2 and x > -592 then
				for j = 1, 2 do
					if occs[i][j][k] > 0 then
						mats[i][j][k] = M.Ground
					end
				end
			end
		end
	end
	terrain:WriteVoxels(box, 4, mats, occs)
end

-- 3. Barreras invisibles a ambos lados y pinares detrás.
local bounds = Instance.new("Model")
bounds.Name = "Limites"
bounds.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
bounds.Parent = root
local trees = Instance.new("Folder")
trees.Name = "Pinares"
trees.Parent = root
local function part(parent, name, size, at, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = at
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Color = Color3.fromHex(color)
	p.Material = M.SmoothPlastic
	p.Parent = parent
	return p
end
local function wall(name, a, b)
	local mid = (a + b) / 2 + V(0, 110, 0)
	local p = part(
		bounds,
		name,
		V(2, 400, (b - a).Magnitude + 2),
		CFrame.lookAt(mid, mid + b - a),
		"ffffff"
	)
	p.Transparency = 1
	p.CanCollide = true
end
local function mesh(src, size, at, parent)
	local p = src:Clone()
	p.Size = size
	p.CFrame = at * src.CFrame.Rotation
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end
local STEPS = 6
for s, name in { "Norte", "Sur" } do
	local flip = if s == 1 then 1 else -1
	local last
	for n = 0, STEPS do
		local x = EAST + 1 + (WEST - EAST - 1) * n / STEPS
		local at, _, normal = frame(x)
		if normal.Z * (if s == 1 then -1 else 1) < 0 then
			normal = -normal
		end
		local edge = at + normal * margin(x, normal)
		-- Los extremos coinciden con los huecos de las barreras vecinas
		if n == 0 then
			edge = V(-139, 0, if s == 1 then 423 else 477)
		elseif n == STEPS then
			edge = V(WEST, 0, if s == 1 then 507 else 553)
		end
		if last then
			wall(`{name}_{n}`, last, edge)
			local along = (edge - last).Unit
			local inside = V(-along.Z, 0, along.X) * -flip
			local width = (edge - last).Magnitude
			-- En la base local, -Z apunta hacia fuera del camino
			local origin = (edge + last) / 2 + V(0, 22, 0) - inside * 10
			local base = CFrame.lookAt(origin, origin - inside)
			local block = Instance.new("Model")
			block.Name = `Pinar_{name}_{n}`
			block.Parent = trees
			local scale = rng:NextNumber(0.86, 1.2)
			part(block, "Talud", V(width + 3, 62, 68), base * cf(0, -31.6, -22), "5c764d")
			local pines = mesh(
				nuevos.PinarLigero,
				V(width * 1.25, 52.9 * scale, 33.6),
				base * cf(0, 20.5 * scale, 0),
				block
			)
			pines.Color = Color3.fromRGB(
				rng:NextInteger(212, 255),
				rng:NextInteger(229, 255),
				rng:NextInteger(220, 255)
			)
			part(block, "Loma", V(width * 1.6, 56 * scale, 52), base * cf(0, -1, -25), "355947").Shape =
				Enum.PartType.Ball
			part(block, "Matorral", V(width * 1.35, 23 * scale, 24), base * cf(0, 1, -2), "406748").Shape =
				Enum.PartType.Ball
		end
		last = edge
	end
end
-- La barrera este del pueblo, partida para dejar el hueco del camino.
wall("Pueblo_Norte", V(WEST, 0, 86), V(WEST, 0, 507))
wall("Pueblo_Sur", V(WEST, 0, 553), V(WEST, 0, 714))

-- 4. Faroles alternos y algo de vegetación en las orillas.
local decor = Instance.new("Folder")
decor.Name = "Orillas"
decor.Parent = root
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Include
down.FilterDescendantsInstances = { terrain }
local function put(src, x, offset, scale, solid)
	local at, _, normal = frame(x)
	local q = at + normal * offset
	local hit = workspace:Raycast(V(q.X, 60, q.Z), V(0, -80, 0), down)
	if not hit then
		return
	end
	local size = src.Size * scale
	local p = mesh(
		src,
		size,
		cf(hit.Position + V(0, size.Y / 2 - 0.1, 0)) * CFrame.Angles(0, rng:NextNumber(-3, 3), 0),
		decor
	)
	p.CanCollide = solid == true
	p.CastShadow = size.Y > 4.6
end
for n = 0, 8 do
	local side = if n % 2 == 0 then 1 else -1
	local x = -160 - n * 40
	put(aldea.FarolExterior_1, x, side * 12.5, 0.95, true)
	put(
		nuevos[if n % 3 == 0 then "Abedul" else "Cerezo"],
		x - 14,
		-side * 18,
		rng:NextNumber(0.85, 1.05)
	)
	put(nuevos.FloresLigeras, x - 6, -side * 14, rng:NextNumber(1, 1.4))
	put(valle.Arbusto, x - 26, side * 17, rng:NextNumber(0.9, 1.3))
	put(valle.Hierba, x - 32, -side * 13, rng:NextNumber(1, 1.3))
end

-- 5. Letreros: indican la dirección, sin interacción.
local function archiveSign(sign)
	if not archive:FindFirstChild(sign.Name) then
		sign:Clone().Parent = archive
	end
end
local farmSign = signs:FindFirstChild("LetreroTP_1")
if farmSign then
	archiveSign(farmSign)
	farmSign.Name = "LetreroPueblo_1"
	farmSign.Board.ProximityPrompt:Destroy()
	farmSign.Board.SurfaceGui.TextLabel.Text = "← PUEBLO"
end
local townSign = town:FindFirstChild("LetreroTP_Granja_1")
if townSign then
	archiveSign(townSign)
	townSign.Name = "LetreroGranja_1"
	townSign.TapHitbox:Destroy()
	local shift = V(-530, 0, 538) - V(townSign.SignPost.Position.X, 0, townSign.SignPost.Position.Z)
	for _, p in townSign:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame += shift
		elseif p:IsA("TextLabel") then
			p.Text = if p.Text:find("Granja") then "Granja →" else "Sigue el camino del este"
		end
	end
end
hist:SetWaypoint("Camino entre la granja y el pueblo")
return { #bounds:GetChildren(), #trees:GetChildren(), #decor:GetChildren(), #archive:GetChildren() }

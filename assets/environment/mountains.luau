-- Edit. Ejecutar después de perimeter y water. Cordillera norte de la granja.
-- El terreno original se guarda en ServerStorage.MontanasOriginales y se restaura en cada pasada.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR = "MLF_Montanas1"
local storage = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local terrain = workspace.Terrain
local kit = storage.ValleArte
local X0, X1, Y0, Y1, Z0, Z1 = 0, 1472, 36, 264, -128, 152
local corner = Vector3int16.new(X0 / 4, Y0 / 4, Z0 / 4)
local archive = storage:FindFirstChild("MontanasOriginales")
assert(not archive or archive:GetAttribute("Autor") == AUTHOR)
hist:SetWaypoint("Antes de las montañas")
if archive then
	terrain:PasteRegion(archive.Terreno, corner, true)
	task.wait()
else
	archive = Instance.new("Folder")
	archive.Name = "MontanasOriginales"
	archive:SetAttribute("Autor", AUTHOR)
	local region = terrain:CopyRegion(
		Region3int16.new(corner, Vector3int16.new(X1 / 4 - 1, Y1 / 4 - 1, Z1 / 4 - 1))
	)
	region.Name = "Terreno"
	region.Parent = archive
	archive.Parent = storage
end

-- Cumbres: x, z, altura y radios. Las dos gargantas dejan pasar las cascadas.
local peaks = {
	{ 70, 15, 152, 120, 125 },
	{ 195, -25, 212, 140, 150 },
	{ 285, 35, 124, 75, 95 },
	{ 352, -120, 196, 130, 80 },
	{ 450, 30, 138, 90, 110 },
	{ 580, -15, 218, 155, 150 },
	{ 715, 20, 166, 120, 118 },
	{ 850, -25, 238, 165, 158 },
	{ 965, 35, 132, 70, 98 },
	{ 1034, -120, 188, 125, 80 },
	{ 1115, 30, 150, 85, 105 },
	{ 1240, -20, 226, 155, 152 },
	{ 1390, 15, 174, 135, 128 },
}
local gorges = { { 346, 46 }, { 1034, 34 } }
local STEP = 22
local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local function height(x, z)
	local wx = x + math.noise(x / 46, z / 46, 3.1) * 20
	local wz = z + math.noise(x / 46, z / 46, 8.7) * 20
	local h = 61
	for _, p in peaks do
		local d = math.sqrt(((wx - p[1]) / p[4]) ^ 2 + ((wz - p[2]) / p[5]) ^ 2)
		if d < 1 then
			h = math.max(h, 61 + (p[3] - 61) * (1 - d) ^ 0.92)
		end
	end
	-- Escalones biselados, como el resto del valle. La cima queda libre.
	local t = (h - 61) / STEP
	local whole = math.floor(t)
	local stepped = 61 + STEP * (whole + smooth((t - whole - 0.42) / 0.5))
	h = stepped + (h - stepped) * 0.22 + math.noise(x / 13, z / 13, 1.7) * 1.6
	local open = smooth((146 - z) / 26)
	for _, g in gorges do
		local side = smooth((math.abs(x - g[1]) - g[2]) / 22)
		open *= math.max(side, smooth((-40 - z) / 30))
	end
	return 61 + (h - 61) * open
end

local M = Enum.Material
local NX, NY, NZ = 16, (Y1 - Y0) / 4, (Z1 - Z0) / 4
for cx = X0, X1 - 64, 64 do
	local box = Region3.new(V(cx, Y0, Z0), V(cx + NX * 4, Y1, Z1))
	local mats, occs = terrain:ReadVoxels(box, 4)
	for i = 1, NX do
		local x = cx + i * 4 - 2
		for k = 1, NZ do
			local z = Z0 + k * 4 - 2
			local h = height(x, z)
			local outside = z < 0
			if outside then
				if math.abs(x - 346) < 25 and z > -56 then
					h = math.min(h, 54)
				elseif math.abs(x - 1034) < 30 and z > -40 then
					h = math.min(h, 43)
				end
			elseif h < 63 then
				continue
			end
			local slope = math.max(
				math.abs(height(x + 4, z) - height(x - 4, z)),
				math.abs(height(x, z + 4) - height(x, z - 4))
			) / 8
			local rock = if h > 122 then M.Slate else M.Rock
			-- El césped empieza lejos del borde para que nunca sea suelo de cultivo.
			local top = if h > 158 and slope < 2.4
				then M.Snow
				elseif slope < 0.75 and h < 158 and z < 128 then M.LeafyGrass
				else rock
			local depth = if top == M.Snow then 9 else 5
			for j = 1, NY do
				local y = Y0 + (j - 1) * 4
				local occ = math.clamp((h - y) / 4, 0, 1)
				if occ > 0 and occ >= occs[i][j][k] then
					occs[i][j][k] = occ
					mats[i][j][k] = if y + 4 > h - depth then top else rock
				end
			end
		end
	end
	terrain:WriteVoxels(box, 4, mats, occs)
	task.wait()
end

-- Arte: los pinares del borde norte quedan bajo la roca, así que se archivan.
local root = Instance.new("Folder")
root.Name = "CordilleraNorte"
root:SetAttribute("Autor", AUTHOR)
local old = workspace:FindFirstChild(root.Name)
assert(not old or old:GetAttribute("Autor") == AUTHOR)
for _, b in workspace.BosquePerimetral.Granja:GetChildren() do
	if b.Name:match("^Pinar_1_%d+$") then
		b.Parent = archive
	end
end
local rng = Random.new(61)
local function put(key, size, x, z, sink)
	local p = kit[key]:Clone()
	p.Size = size
	p.CFrame = cf(x, 0, z) * CFrame.Angles(0, rng:NextNumber(-math.pi, math.pi), 0)
	p.CFrame += V(x, height(x, z) + size.Y / 2 - sink, z) - p.ExtentsCFrame.Position
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.RenderFidelity = Enum.RenderFidelity.Performance
	p.Parent = root
end
local count, spots = {}, {}
for _ = 1, 5000 do
	local x, z = rng:NextNumber(14, 1458), rng:NextNumber(-50, 142)
	local h = height(x, z)
	local rough = 0
	for a = 0, 7 do
		local dx, dz = math.cos(a * math.pi / 4) * 7, math.sin(a * math.pi / 4) * 7
		rough = math.max(rough, math.abs(height(x + dx, z + dz) - h))
	end
	local free = math.abs(x - 346) > 58 and math.abs(x - 1034) > 48 and rough < 5 and h < 150
	for _, s in spots do
		free = free and (s - V(x, 0, z)).Magnitude > 19
	end
	if free and #spots < 120 then
		table.insert(spots, V(x, 0, z))
		local s = rng:NextNumber(0.85, 1.35)
		local key = if rng:NextNumber() < 0.8 then "PinoCopa" else "Arbusto"
		local size = if key == "PinoCopa" then V(13, 23, 12.4) * s else V(8, 5.6, 7.4) * s
		put(key, size, x, z, if key == "PinoCopa" then 0.6 else 0.9)
		count[key] = (count[key] or 0) + 1
	end
end
-- Arroyo que alimenta la cascada del norte.
local stream = Instance.new("Part")
stream.Name = "ArroyoCordillera_1"
stream.Material = M.SmoothPlastic
stream.Color = Color3.fromHex("2a9db4")
stream.Transparency = 0.2
stream.Size = V(52, 0.05, 64)
stream.CFrame = cf(346, 57.9, -31)
stream.Anchored = true
stream.CanCollide = false
stream.CanQuery = false
stream.CanTouch = false
stream.CastShadow = false
stream.Parent = root
if old then
	old:Destroy()
end
root.Parent = workspace
hist:SetWaypoint("Cordillera norte")
return count

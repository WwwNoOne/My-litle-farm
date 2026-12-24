-- Jardines de zona fija. Ejecutar después de crear el kit en Edit.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local kit = storage:FindFirstChild("ValleArte") or storage.ValleNativo
local town = workspace.Pueblo_Central
local plaza = town.PlazaCentral.PlazaCentral_1
local history = game:GetService("ChangeHistoryService")
local garden = Instance.new("Folder")
garden.Name = "JardinesValle"
garden:SetAttribute("Autor", "MLF_Valle1")
local previous = town:FindFirstChild(garden.Name)
assert(not previous or previous:GetAttribute("Autor") == "MLF_Valle1")
local V = Vector3.new
local rng = Random.new(170)
local function place(group, key, size, base, angle)
	local a = kit[key]:Clone()
	a.Size = size
	local pos = base + V(0, size.Y / 2 - 0.15, 0)
	a.CFrame = CFrame.new(pos) * CFrame.Angles(0, angle, 0)
	a.CFrame += pos - a.ExtentsCFrame.Position
	a.CanCollide = false
	a.CanQuery = false
	a.CanTouch = false
	a.CastShadow = size.Y > 5
	a.Anchored = true
	a.Parent = group
end
local function bed(base, main, scale)
	local group = Instance.new("Model")
	group.Name = main .. "_Jardin_" .. (#garden:GetChildren() + 1)
	group.Parent = garden
	local angle = rng:NextNumber(-math.pi, math.pi)
	place(
		group,
		main,
		(if main == "Frondoso" then V(13, 17, 13) else V(7, 3.3, 5)) * scale,
		base,
		angle
	)
	for i, key in { "Arbusto", "Flores", "Hierba" } do
		local dir = angle + i * 1.9
		local offset = V(math.cos(dir), 0, math.sin(dir)) * (3 + i * 0.64) * scale
		local size = ({ V(6, 3.4, 5), V(4.1, 2.7, 3), V(2.9, 2.6, 3) })[i]
		place(group, key, size * scale, base + offset, dir)
	end
end
history:SetWaypoint("Antes de los jardines")
for i = 1, 4 do
	local trunk = plaza["PlazaTreeTrunk_" .. i]
	local crown = plaza["PlazaTreeCrown_" .. i]
	bed(trunk.Position - V(0, 4, 0), "Frondoso", 1)
	for _, p in { trunk, crown } do
		p.Transparency = 1
		p.CastShadow = false
	end
end
local floor = RaycastParams.new()
floor.FilterType = Enum.RaycastFilterType.Include
floor.FilterDescendantsInstances = { workspace.Terrain }
local check = OverlapParams.new()
check.FilterType = Enum.RaycastFilterType.Include
check.FilterDescendantsInstances = { town }
check.MaxParts = 1
local function sample(x, z)
	return workspace:Raycast(V(x, 145, z), V(0, -180, 0), floor)
end
local function tryBed(x, z, main)
	local hit = sample(x, z)
	if not hit or hit.Material ~= Enum.Material.Grass then
		return
	end
	for _, d in { V(7, 0, 0), V(-7, 0, 0), V(0, 0, 7), V(0, 0, -7) } do
		local edge = sample(x + d.X, z + d.Z)
		if
			not edge
			or math.abs(edge.Position.Y - hit.Position.Y) > 1.1
			or edge.Material ~= hit.Material
		then
			return
		end
	end
	if
		#workspace:GetPartBoundsInBox(CFrame.new(hit.Position + V(0, 8, 0)), V(20, 21, 20), check)
		> 0
	then
		return
	end
	bed(hit.Position, main, rng:NextNumber(0.82, 1.32))
end
for _, x in { -1080, -1032, -991, -945 } do
	for _, z in { 363, 457 } do
		tryBed(x, z, "Frondoso")
	end
end
for x = -1070, -520, 94 do
	for z = 123, 685, 78 do
		local px, pz = x + rng:NextInteger(-23, 23), z + rng:NextInteger(-20, 20)
		if math.abs(pz - 410) > 64 and math.abs(px + 800) > 37 then
			tryBed(px, pz, if rng:NextNumber() < 0.70 then "Frondoso" else "Rocas")
		end
	end
end
if previous then
	previous:Destroy()
end
garden.Parent = town
history:SetWaypoint("Jardines y arboleda del pueblo")
return { #garden:GetChildren(), #garden:GetDescendants() }

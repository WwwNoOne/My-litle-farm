-- Montaje de la vegetación y los escombros, exclusivamente en Edit.
-- Conserva los modelos, identificadores, hitboxes y todos los atributos de juego.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local kit = storage:FindFirstChild("ValleArte") or storage.ValleNativo
local history = game:GetService("ChangeHistoryService")
local veg = workspace.Parcela_Capa3_Vegetacion
local debris = workspace.Parcela_Capa4_Escombros
local reserve = workspace.ValleEstrella_Capa1_Referencias.BosqueHongos_1
local V = Vector3.new
local cf = CFrame.new
local rng = Random.new(347)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
local count = {}
local archive = storage:FindFirstChild("ValleOriginales")
assert(not archive or archive:GetAttribute("Autor") == "MLF_Valle1")
history:SetWaypoint("Antes del arte de vegetación")
if not archive then
	archive = Instance.new("Folder")
	archive.Name = "ValleOriginales"
	archive:SetAttribute("Autor", "MLF_Valle1")
	archive.Parent = storage
end
local function keep(obj)
	if not archive:FindFirstChild(obj.Name) then
		obj:Clone().Parent = archive
	end
end
local function onGround(pos)
	local r = workspace:Raycast(pos + V(0, 16, 0), V(0, -52, 0), params)
	if not r then
		return nil
	end
	return r.Position
end
local function place(parent, key, size, frame, name, solid)
	local a = kit[key]:Clone()
	a.Name = name or key
	a.Size = size
	a.CFrame = frame
	a.CFrame += frame.Position - a.ExtentsCFrame.Position
	a.CanCollide = solid == true
	a.CanTouch = false
	a.CanQuery = solid == true or not parent:FindFirstChild("TapHitbox")
	a.Anchored = true
	a.CastShadow = size.Y >= 3.5
	a.Parent = parent
	count[key] = (count[key] or 0) + 1
	return a
end
local function clearArt(model, keepTrunk, keepBerries)
	keep(model)
	for _, a in model:GetChildren() do
		if
			a:IsA("BasePart")
			and a.Name ~= "TapHitbox"
			and not (keepTrunk and a.Name == "Trunk")
			and not (keepBerries and a.Name:match("^Berry_"))
		then
			a:Destroy()
		end
	end
end
local function dress(obj)
	if
		not (obj:IsA("Model") or obj:IsA("BasePart") and obj.Name:match("^ArbustoDecorativo_%d+$"))
	then
		return
	end
	if obj:FindFirstAncestor("ArbolMagicoYHongos") then
		return
	end
	local orig = archive:FindFirstChild(obj.Name) or obj
	local pivot = orig:GetPivot().Position
	local v = reserve.CFrame:PointToObjectSpace(pivot)
	if math.abs(v.X) <= reserve.Size.X / 2 and math.abs(v.Z) <= reserve.Size.Z / 2 then
		return
	end
	local kind = obj.Name:match("^([%a]+)_%d+$")
	local ground = onGround(pivot)
	if not ground then
		return
	end
	local yaw = CFrame.Angles(0, rng:NextNumber(-math.pi, math.pi), 0)
	local base = cf(ground) * yaw
	if kind == "ArbolTalable" then
		local trunk = obj.Trunk
		local scale = trunk.Size.X / 10
		clearArt(obj, true)
		trunk.Color = Color3.fromHex("8b5032")
		place(
			obj,
			"PinoCopa",
			V(11, 16.72, 11) * scale,
			cf(trunk.Position + V(0, 8.64 * scale, 0)) * yaw,
			"Foliage"
		)
	elseif
		kind == "Manzano"
		or kind == "ArbolDecorativo"
		or (kind == "PalmeraPlaya" and kit:FindFirstChild("Palmera"))
	then
		local trunk = obj.Trunk
		local fruit = kind == "Manzano"
		local palm = kind == "PalmeraPlaya"
		local key = if fruit then "Manzano" elseif palm then "Palmera" else "Frondoso"
		local height = if fruit or palm then 16 else 21
		local width = if fruit or palm then 12 else 13
		clearArt(obj, true)
		trunk.Transparency = 1
		trunk.CastShadow = false
		trunk.CanTouch = false
		place(
			obj,
			key,
			V(width, height, width),
			base * cf(if palm then 1.32 else 0, height / 2 - 0.12, 0),
			"Copa"
		)
		if palm and kit.Name == "ValleArte" then
			-- El GLB deja un hueco entre el tronco inclinado y el inicio de las frondas.
			place(obj, "Arbusto", V(2.85, 2.2, 2.85), base * cf(1.1, 13.14, 0), "Corazon")
		elseif fruit then
			for i, offset in { V(-5.4, 8.8, 0.2), V(2.62, 8.55, 4.86), V(2.65, 8.88, -4.85) } do
				place(obj, "Manzana", V(1.8, 2, 1.73), base * cf(offset), "FrutaManzana_" .. i)
			end
		end
	elseif kind == "ArbustoDecorativo" or kind == "ArbustoBayas" then
		if obj:IsA("BasePart") then
			keep(obj)
			local model = Instance.new("Model")
			model.Name = obj.Name
			model:SetAttribute("ResourceType", "Decorative")
			model:SetAttribute("Protected", true)
			model.Parent = obj.Parent
			obj:Destroy()
			obj = model
		end
		local berry = kind == "ArbustoBayas"
		clearArt(obj, false, berry and not kit:FindFirstChild("Bayas"))
		local scale = if berry then 1 else 0.82
		obj.PrimaryPart =
			place(obj, "Arbusto", V(5.3, 4.16, 5.1) * scale, base * cf(0, 1.82 * scale, 0), "Bush")
		if berry and kit:FindFirstChild("Bayas") then
			place(obj, "Bayas", V(5.868, 1.79, 5.884), base * cf(0, 2.23, 0), "Berry_1")
		end
	elseif kind == "FlorDecorativa" or kind == "PlantaSilvestre" then
		local key = if kind == "PlantaSilvestre" and kit:FindFirstChild("Hierba")
			then "Hierba"
			else "Flores"
		clearArt(obj)
		local size = if kind == "PlantaSilvestre" then V(2.92, 3, 2.86) else V(4.4, 2.84, 3.53)
		obj.PrimaryPart = place(obj, key, size, base * cf(0, size.Y * 0.47, 0), "Flor")
	elseif kind == "Escombro" and obj:GetAttribute("ResourceType") == "Debris" then
		-- Mantener los tablones y el volumen de selección del montón mixto.
		keep(obj)
		for _, part in obj:GetChildren() do
			if part.Name:match("^RubbleStone_%d+$") then
				part:Destroy()
			end
		end
		obj.PrimaryPart = place(
			obj,
			"Rocas",
			V(6, 2.8, 5),
			cf(ground) * orig:GetPivot().Rotation * cf(0, 1.14, 0),
			"RubbleStone_1",
			true
		)
	elseif obj:GetAttribute("ResourceType") == "Debris" then
		local key = if kind == "Piedra" then "Rocas" else kind
		local sizes = {
			Rocas = V(5.5, 3.2, 4.5),
			Tronco = V(8.2, 2.6, 2.6),
			Ramas = V(5.2, 1, 4.2),
			Hojas = V(5.4, 0.8, 5),
			Maleza = V(5, 2.8, 5),
		}
		local size = sizes[key]
		if not size or not kit:FindFirstChild(key) then
			return
		end
		clearArt(obj)
		obj.PrimaryPart = place(
			obj,
			key,
			size,
			base * cf(0, size.Y * 0.42, 0),
			"Visual",
			key == "Rocas" or key == "Tronco"
		)
	end
end
for _, layer in { veg, debris } do
	for _, entry in layer:GetDescendants() do
		dress(entry)
	end
end
history:SetWaypoint("Vegetación y piedras del valle")
return count

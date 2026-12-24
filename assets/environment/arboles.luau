-- Edit. Insertar rbxassetid://103119866454383 (Arboles.glb) en ServerStorage.Arboles.
-- Ejecutar después de aldea y mountains, y antes de townlife y grove.
-- Prepara ServerStorage.ArbolesArte y cambia las mallas pesadas por sus versiones ligeras.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local V, cf = Vector3.new, CFrame.new
local AUTHOR = "MLF_Arboles1"
local store = game:GetService("ServerStorage")
local hist = game:GetService("ChangeHistoryService")
local source = assert(store:FindFirstChild("Arboles"), "Falta el paquete Arboles")
local valle, aldea = store.ValleArte, store.AldeaArte
local previous = store:FindFirstChild("ArbolesArte")
assert(not previous or previous:GetAttribute("Autor") == AUTHOR)
local kit = Instance.new("Folder")
kit.Name = "ArbolesArte"
kit:SetAttribute("Autor", AUTHOR)
kit:SetAttribute("Modelo", "rbxassetid://103119866454383")
for _, p in source:GetDescendants() do
	assert(not p:IsA("LuaSourceContainer"))
	if p:IsA("MeshPart") then
		assert(p.TextureID ~= "" and not kit:FindFirstChild(p.Name), p.Name)
		local m = p:Clone()
		m.Size = p.MeshSize / 0.28
		m.CFrame = CFrame.identity
		m.PivotOffset = CFrame.identity
		m.Color = Color3.new(1, 1, 1)
		m.Anchored = true
		m.CanCollide = false
		m.CanQuery = false
		m.CanTouch = false
		m.CastShadow = false
		m.Parent = kit
	end
end
assert(#kit:GetChildren() == 19 and math.abs(kit.Sauce.Size.Y - 16.074) < 0.05, "Revisar el GLB")

-- "caja": ocupa la misma caja. "base": conserva su proporción y apoya en el suelo.
-- Un número es la altura del centro del cultivo ligero, tomada de Arboles.json.
local swaps = {
	{ valle.Frondoso, "FrondosoLigero", "caja" },
	{ valle.Manzano, "ManzanoLigero", "caja" },
	{ valle.Pinar, "PinarLigero", "caja" },
	{ valle.Flores, "FloresLigeras", "base" },
	{ aldea.MacizoFlores_1, "MacizoLigero", "base" },
	{ aldea.JardineraExterior_1, "JardineraLigera", "base" },
	{ aldea.HojaNabo, "HojaNaboLigera", 0.577 },
	{ aldea.HojaZanahoria, "HojaZanahoriaLigera", 0.793 },
	{ aldea.HojaFresa, "HojaFresaLigera", 0.61 },
	{ aldea.HojaTomate, "HojaTomateLigera", 1.885 },
	{ aldea.FrutoFresa, "FrutoFresaLigero", 0.905 },
	{ aldea.FrutoTomate, "FrutoTomateLigero", 2.558 },
	{ aldea.FrutoArandano, "FrutoArandanoLigero", 2.051 },
	{ aldea.FrutoCalabaza, "FrutoCalabazaLigero", 1.65 },
}
-- Las mallas de cultivo Hoja/Fruto pueden compartir MeshId, por eso también se mira el nombre.
local crops = game.ReplicatedStorage.Assets.Crops
local function find(p)
	for _, s in swaps do
		if p.MeshId == s[1].MeshId and (s[1].Parent == valle or type(s[3]) == "string") then
			return s
		elseif type(s[3]) == "number" and p.Name == s[1].Name and p:IsDescendantOf(crops) then
			return s
		end
	end
	if p.MeshId == valle.PinoCopa.MeshId and p:FindFirstAncestor("CordilleraNorte") then
		return { valle.PinoCopa, "PinoLigero", "caja" }
	end
	return nil
end
hist:SetWaypoint("Antes de las versiones ligeras")
if previous then
	previous:Destroy()
end
kit.Parent = store
local count = {}
for _, area in
	{
		workspace.Parcela_Capa3_Vegetacion,
		workspace.BosquePerimetral,
		workspace.CordilleraNorte,
		workspace.Pueblo_Central,
		crops,
		game.ReplicatedStorage.Assets.Buildings,
	}
do
	for i, p in area:GetDescendants() do
		if i % 800 == 0 then
			task.wait()
		end
		local s = p:IsA("MeshPart") and find(p)
		if not s then
			continue
		end
		local n = kit[s[2]]:Clone()
		local ratio = p.Size / s[1].Size
		local tall = ratio.Y
		n.Name = p.Name
		if s[3] == "caja" then
			n.Size = p.Size
			n.CFrame = p.CFrame
		elseif s[3] == "base" then
			n.Size *= ratio
			n.CFrame = p.CFrame + V(0, (n.Size.Y - p.Size.Y) / 2, 0)
		else
			n.Size *= ratio
			n.CFrame = cf(p.Position.X, s[3] * tall, p.Position.Z) * p.CFrame.Rotation
		end
		n.Color = p.Color
		n.CanCollide = p.CanCollide
		n.CanQuery = p.CanQuery
		n.CastShadow = p.CastShadow
		local model = p.Parent
		n.Parent = model
		if model:IsA("Model") and model.PrimaryPart == p then
			model.PrimaryPart = n
		end
		p:Destroy()
		count[s[2]] = (count[s[2]] or 0) + 1
	end
end
hist:SetWaypoint("Versiones ligeras")
return count

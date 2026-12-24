-- Edit. Insertar el modelo de assets/uploads.json (Valle.glb) en ServerStorage.Valle.
-- Conservar el paquete intacto. El montaje usa copias locales por especie.
assert(game.PlaceId == 100504777900720 and not game:GetService("RunService"):IsRunning())
local storage = game:GetService("ServerStorage")
local source = assert(storage:FindFirstChild("Valle"), "Falta el paquete Valle")
local kit = Instance.new("Folder")
kit.Name = "ValleArte"
kit:SetAttribute("Autor", "MLF_Valle1")
kit:SetAttribute("Modelo", "rbxassetid://78668420562387")
local previous = storage:FindFirstChild(kit.Name)
assert(not previous or previous:GetAttribute("Autor") == kit:GetAttribute("Autor"))
local palette = "rbxassetid://112671041095044"
-- En valle.py, cada stud se exportó como 0.28 metros en las coordenadas locales.
local function prepare(p)
	assert(p.MeshId ~= "" and p.TextureID == palette, "Revisar malla y textura de " .. p.Name)
	assert(not kit:FindFirstChild(p.Name), "Nombre duplicado " .. p.Name)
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
for _, p in source:GetDescendants() do
	assert(not p:IsA("LuaSourceContainer"))
	if p:IsA("MeshPart") then
		prepare(p)
	end
end
for _, name in
	{
		"PinoCopa",
		"Pinar",
		"Manzano",
		"Frondoso",
		"Manzana",
		"Arbusto",
		"Bayas",
		"Hierba",
		"Flores",
		"Maleza",
		"Hojas",
		"Rocas",
		"Tronco",
		"Ramas",
		"Palmera",
	}
do
	assert(kit:FindFirstChild(name), "Falta " .. name)
end
assert(
	#kit:GetChildren() == 15 and math.abs(kit.Pinar.Size.Y - 52.934) < 0.01,
	"Revisar escala del GLB"
)
local history = game:GetService("ChangeHistoryService")
history:SetWaypoint("Antes de preparar las mallas del valle")
if previous then
	previous:Destroy()
end
kit.Parent = storage
history:SetWaypoint("Mallas del valle en studs")
return { #kit:GetChildren(), tostring(kit.Pinar.Size), tostring(kit.Manzano.Size), palette }

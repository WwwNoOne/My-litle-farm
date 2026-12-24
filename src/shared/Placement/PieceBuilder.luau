--!strict
-- Crea el modelo de una pieza: clona el arte final si existe en ReplicatedStorage.Assets o, si no,
-- levanta la forma provisional de PieceRecipes. El pivote queda en el centro de la base.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = script.Parent.Parent
local PieceRecipes = require(Shared:WaitForChild("Config"):WaitForChild("PieceRecipes"))

local PieceBuilder = {}

local SHAPES: { [string]: Enum.PartType } = {
	Block = Enum.PartType.Block,
	Cylinder = Enum.PartType.Cylinder,
	Ball = Enum.PartType.Ball,
	Wedge = Enum.PartType.Wedge,
}

local function createPart(spec: PieceRecipes.PartSpec): Part
	local w, h, d = spec.Size[1], spec.Size[2], spec.Size[3]
	local size = Vector3.new(w, h, d)
	local axisTurn = CFrame.identity
	-- Los cilindros de Roblox se extienden sobre su eje X
	if spec.Shape == "Cylinder" and spec.Axis == "Y" then
		size = Vector3.new(h, w, d)
		axisTurn = CFrame.Angles(0, 0, math.rad(90))
	elseif spec.Shape == "Cylinder" and spec.Axis == "Z" then
		size = Vector3.new(d, h, w)
		axisTurn = CFrame.Angles(0, math.rad(90), 0)
	end

	local color = PieceRecipes.Colors[spec.Color]
	local p = Instance.new("Part")
	p.Name = spec.Name
	p.Anchored = true
	p.CanCollide = spec.Solid
	p.Shape = SHAPES[spec.Shape]
	p.Size = size
	p.CFrame = CFrame.new(spec.At[1], spec.At[2] + h / 2, spec.At[3])
		* CFrame.Angles(0, math.rad(spec.Yaw), 0)
		* CFrame.Angles(math.rad(spec.Pitch), 0, 0)
		* CFrame.Angles(0, 0, math.rad(spec.Roll))
		* axisTurn
	p.Color = Color3.fromRGB(color[1], color[2], color[3])
	p.Material = (Enum.Material :: any)[spec.Material]
	p.Transparency = spec.Transparency
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if spec.Light then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 224, 152)
		light.Brightness = 1.6
		light.Range = spec.Light
		light.Parent = p
	end
	return p
end

function PieceBuilder.Build(
	assetFolder: string,
	itemId: string,
	modelName: string,
	cframe: CFrame
): Model
	local model = Instance.new("Model")
	model.Name = modelName
	model.WorldPivot = CFrame.identity

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild(assetFolder) else nil
	local art = if folder then folder:FindFirstChild(modelName) else nil
	if art and art:IsA("Model") then
		local clone = art:Clone()
		clone.Name = "ArtVisual"
		clone:PivotTo(CFrame.identity)
		clone.Parent = model
	else
		for _, spec in ipairs(PieceRecipes.Recipes[itemId] or {}) do
			createPart(spec).Parent = model
		end
	end

	model:PivotTo(cframe)
	return model
end

return PieceBuilder

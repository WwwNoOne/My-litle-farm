--!strict
-- Ambiente local del claro del Árbol Mágico: luz verdosa al entrar y cinta de luz en el tronco.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("MagicForestConfig"))
local MagicForestMath = require(Shared:WaitForChild("Core"):WaitForChild("MagicForestMath"))

local MagicForestController = Knit.CreateController({
	Name = "MagicForestController",
})

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function getGoalWeight(): number
	local char = Players.LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") or root.Position.Y > Config.MaxHeight then
		return 0
	end
	local dx = root.Position.X - Config.CenterX
	local dz = root.Position.Z - Config.CenterZ
	return MagicForestMath.Weight(
		math.sqrt(dx * dx + dz * dz),
		Config.InnerRadius,
		Config.OuterRadius
	)
end

local function createSwirl(): BasePart
	local part = Instance.new("Part")
	part.Name = "CintaMagica_VFX"
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false

	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, 0.3, 0)
	top.Parent = part
	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -0.3, 0)
	bottom.Parent = part

	local trail = Instance.new("Trail")
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Lifetime = Config.SwirlSeconds * 0.6
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 240, 170), Color3.fromRGB(140, 245, 200))
	trail.Transparency = NumberSequence.new(0.25, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Parent = part

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 236, 160))
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.5, 0)
	sparks.Lifetime = NumberRange.new(1.2, 2.2)
	sparks.Speed = NumberRange.new(0.3, 1)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Rate = 12
	sparks.Parent = part
	return part
end

function MagicForestController:KnitStart()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local base = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		Color = if atmosphere then atmosphere.Color else Color3.new(),
		Decay = if atmosphere then atmosphere.Decay else Color3.new(),
		Density = if atmosphere then atmosphere.Density else 0,
	}
	local swirl = createSwirl()
	local center = Vector3.new(Config.SwirlCenter[1], Config.SwirlCenter[2], Config.SwirlCenter[3])
	local weight = 0

	RunService.Heartbeat:Connect(function(dt: number)
		local goal = getGoalWeight()
		if weight == 0 and goal == 0 then
			return
		end

		local nextWeight = MagicForestMath.Approach(weight, goal, Config.BlendPerSecond * dt)
		if nextWeight ~= weight then
			weight = nextWeight
			Lighting.Ambient = base.Ambient:Lerp(rgb(Config.Ambient), weight)
			Lighting.OutdoorAmbient = base.OutdoorAmbient:Lerp(rgb(Config.OutdoorAmbient), weight)
			Lighting.Brightness = base.Brightness + (Config.Brightness - base.Brightness) * weight
			if atmosphere then
				atmosphere.Color = base.Color:Lerp(rgb(Config.AtmosphereColor), weight)
				atmosphere.Decay = base.Decay:Lerp(rgb(Config.AtmosphereDecay), weight)
				atmosphere.Density = base.Density
					+ (Config.AtmosphereDensity - base.Density) * weight
			end
		end

		local parent = if weight > 0 then Workspace else nil
		if swirl.Parent ~= parent then
			swirl.Parent = parent
		end
		local angle = os.clock() / Config.SwirlSeconds * 2 * math.pi
		swirl.Position = center
			+ Vector3.new(
				math.cos(angle) * Config.SwirlRadius,
				math.sin(angle * 2) * Config.SwirlHeight,
				math.sin(angle) * Config.SwirlRadius
			)
	end)
end

return MagicForestController

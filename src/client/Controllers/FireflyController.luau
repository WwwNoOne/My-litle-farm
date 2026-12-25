--!strict
-- Luciérnagas del Lago Superior. La primera vez hay escena: sale una, se hace oscuro, contesta otra,
-- luego cinco y luego toda la orilla. Después vuelven solas cada noche.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local ValleyClock = require(Shared:WaitForChild("ValleyClock"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("FireflyConfig"))
local WorldClock = require(Shared:WaitForChild("Core"):WaitForChild("WorldClock"))

local FireflyController = Knit.CreateController({
	Name = "FireflyController",
})

local GLOW = Color3.fromRGB(226, 255, 130)

local emitters: { ParticleEmitter } = {}
local released: boolean? = nil -- nil hasta conocer la partida
local lit = 0 -- puntos encendidos
local inScene = false

local function toVector(list: { number }): Vector3
	return Vector3.new(list[1], list[2], list[3])
end

local function ghostPart(name: string, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	return part
end

local function createSpots()
	local folder = Instance.new("Folder")
	folder.Name = "Luciernagas_VFX"
	folder.Parent = Workspace
	for index, position in ipairs(Config.Spots) do
		local spot = ghostPart(`Punto_{index}`, toVector(Config.SpotSize))
		spot.Transparency = 1
		spot.Position = toVector(position) + Vector3.new(0, Config.SpotSize[2] / 2, 0)
		spot.Parent = folder

		local emitter = Instance.new("ParticleEmitter")
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(GLOW)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Size = NumberSequence.new(0.7)
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Lifetime = NumberRange.new(3, 5)
		emitter.Speed = NumberRange.new(0.3, 1)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Shape = Enum.ParticleEmitterShape.Box
		emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		emitter.Rate = Config.Rate
		emitter.Enabled = false
		emitter.Parent = spot
		emitters[index] = emitter
	end
end

local function light(count: number)
	if count ~= lit then
		lit = count
		for index, emitter in ipairs(emitters) do
			emitter.Enabled = index <= count
		end
	end
end

local function playRelease()
	inScene = true
	light(0)
	local first = ghostPart("Primera_VFX", Vector3.one * 0.35)
	first.Shape = Enum.PartType.Ball
	first.Material = Enum.Material.Neon
	first.Color = GLOW
	first.Position = toVector(Config.Release)
	local glow = Instance.new("PointLight")
	glow.Color = GLOW
	glow.Range = 12
	glow.Brightness = 1.5
	glow.Parent = first
	first.Parent = Workspace

	local flight = TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(first, flight, { Position = toVector(Config.Answer) }):Play()
	task.wait(5)
	first:Destroy()
	task.wait(1.8) -- un momento a oscuras
	light(1)
	task.wait(2.5)
	light(5)
	task.wait(3)
	inScene = false
end

local function onProfile(profile: any)
	local quests = if typeof(profile) == "table" then profile.Quests else nil
	if typeof(quests) ~= "table" then
		return
	end
	local state = quests[Config.Quest]
	local now = state ~= nil and (state.Done == true or state.Step > Config.AfterStep)
	local before = released
	released = now
	if now and before == false then
		task.spawn(playRelease)
	end
end

function FireflyController:KnitStart()
	createSpots()
	Net.Get("ProfileUpdated").OnClientEvent:Connect(onProfile)
	task.delay(1, function()
		if released == nil then
			onProfile(Knit.GetController("UIController"):GetProfile())
		end
	end)
	task.spawn(function()
		while true do
			if not inScene then
				local isNight =
					WorldClock.IsWithin(ValleyClock.Hour(), Config.Hours[1], Config.Hours[2])
				light(if released and isNight then #emitters else 0)
			end
			task.wait(1)
		end
	end)
end

return FireflyController

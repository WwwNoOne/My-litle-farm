--!strict
-- Única dueña de Lighting en el cliente: cielo según la hora del valle y, encima, la luz del claro mágico.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local ForestConfig = require(Shared:WaitForChild("Config"):WaitForChild("MagicForestConfig"))
local ClockConfig = require(Shared:WaitForChild("Config"):WaitForChild("WorldClockConfig"))
local DayLight = require(Shared:WaitForChild("Core"):WaitForChild("DayLight"))
local WorldClock = require(Shared:WaitForChild("Core"):WaitForChild("WorldClock"))

local ValleyLightController = Knit.CreateController({
	Name = "ValleyLightController",
})

local UPDATE_SECONDS = 0.1

local lamps: { [PointLight]: boolean } = {}
local lampsOn = false

local function rgb(c: { number }): Color3
	return Color3.fromRGB(
		math.clamp(math.round(c[1]), 0, 255),
		math.clamp(math.round(c[2]), 0, 255),
		math.clamp(math.round(c[3]), 0, 255)
	)
end

local function list(c: Color3): { number }
	return { c.R * 255, c.G * 255, c.B * 255 }
end

local function addLamp(inst: Instance)
	if not ClockConfig.LampNames[inst.Name] or not inst:IsA("BasePart") then
		return
	end
	local holder = Instance.new("Attachment")
	holder.Name = "LuzNoche"
	holder.Parent = inst
	holder.WorldPosition = inst.Position + Vector3.new(0, inst.Size.Y * 0.36, 0)
	local light = Instance.new("PointLight")
	light.Color = rgb(ClockConfig.LampColor)
	light.Range = ClockConfig.LampRange
	light.Brightness = ClockConfig.LampBrightness
	light.Shadows = false
	light.Enabled = lampsOn
	light.Parent = holder
	lamps[light] = true
	light.Destroying:Connect(function()
		lamps[light] = nil
	end)
end

function ValleyLightController:KnitStart()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local density = if atmosphere then atmosphere.Density else 0
	local day: DayLight.Look = {
		Ambient = list(Lighting.Ambient),
		OutdoorAmbient = list(Lighting.OutdoorAmbient),
		Brightness = Lighting.Brightness,
		AtmosphereColor = list(if atmosphere then atmosphere.Color else Color3.new()),
		AtmosphereDecay = list(if atmosphere then atmosphere.Decay else Color3.new()),
	}
	local keys: { DayLight.Key } = {
		{ Hour = ClockConfig.NightEnd, Look = ClockConfig.Night },
		{ Hour = ClockConfig.DawnHour, Look = ClockConfig.Dawn },
		{ Hour = ClockConfig.DayStart, Look = day },
		{ Hour = ClockConfig.DayEnd, Look = day },
		{ Hour = ClockConfig.DuskHour, Look = ClockConfig.Dusk },
		{ Hour = ClockConfig.NightStart, Look = ClockConfig.Night },
	}
	local forest: DayLight.Look = {
		Ambient = ForestConfig.Ambient,
		OutdoorAmbient = ForestConfig.OutdoorAmbient,
		Brightness = ForestConfig.Brightness,
		AtmosphereColor = ForestConfig.AtmosphereColor,
		AtmosphereDecay = ForestConfig.AtmosphereDecay,
	}

	for _, inst in ipairs(Workspace:GetDescendants()) do
		addLamp(inst)
	end
	Workspace.DescendantAdded:Connect(addLamp)

	local MagicForestController = Knit.GetController("MagicForestController")
	local elapsed = UPDATE_SECONDS
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < UPDATE_SECONDS then
			return
		end
		elapsed = 0

		-- PruebaHora fija la hora del cielo en Studio, solo para revisar la luz
		local forced = if RunService:IsStudio() then Workspace:GetAttribute("PruebaHora") else nil
		local hour = if typeof(forced) == "number"
			then forced
			else WorldClock.HourAt(Workspace:GetServerTimeNow(), ClockConfig.DayMinutes)
		local look = DayLight.At(keys, hour)
		local weight = MagicForestController:GetWeight()
		if weight > 0 then
			look = DayLight.Lerp(look, forest, weight)
		end

		Lighting.ClockTime = hour
		Lighting.Ambient = rgb(look.Ambient)
		Lighting.OutdoorAmbient = rgb(look.OutdoorAmbient)
		Lighting.Brightness = look.Brightness
		if atmosphere then
			atmosphere.Color = rgb(look.AtmosphereColor)
			atmosphere.Decay = rgb(look.AtmosphereDecay)
			atmosphere.Density = density + (ForestConfig.AtmosphereDensity - density) * weight
		end

		local on = DayLight.LampsOn(hour, ClockConfig.LampsOnHour, ClockConfig.LampsOffHour)
		if on ~= lampsOn then
			lampsOn = on
			for light in pairs(lamps) do
				light.Enabled = on
			end
		end
	end)
end

return ValleyLightController

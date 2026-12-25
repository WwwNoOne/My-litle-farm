--!strict
-- Brillo del claro según la historia: apagado hasta que aparece Flora (Mia 3), una ola de luz al
-- despertar y otra al terminar Flora 1 y Flora 3. Solo cambia lo que ve cada jugador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local ForestStory = require(Shared:WaitForChild("Core"):WaitForChild("ForestStory"))
local WorldClock = require(Shared:WaitForChild("Core"):WaitForChild("WorldClock"))
local ValleyClock = require(Shared:WaitForChild("ValleyClock"))

local MagicGlowController = Knit.CreateController({
	Name = "MagicGlowController",
})

type Glow = { Material: Enum.Material, Color: Color3 }

local SMALL_MUSHROOM = "HongoLuminoso_7" -- el que siempre llegaba tarde
local WAVE_SPEED = 45 -- studs por segundo
local EVENING_BOOST = 1.7 -- tras Flora 3, los hongos brillan más de noche

local group: Instance
local sleeping: { [BasePart]: Glow } = {}
local lights: { [Light]: number } = {} -- brillo original de los hongos
local awake: boolean? = nil
local waves: { [string]: boolean } = {} -- misiones que ya encendieron su ola
local boosted = false

local function dim(inst: Instance)
	if awake ~= false then
		return
	elseif inst:IsA("BasePart") and inst.Material == Enum.Material.Neon then
		sleeping[inst] = { Material = inst.Material, Color = inst.Color }
		inst.Material = Enum.Material.SmoothPlastic
		local h, s, v = inst.Color:ToHSV()
		inst.Color = Color3.fromHSV(h, s * 0.45, v * 0.4)
	elseif inst:IsA("Light") or inst:IsA("ParticleEmitter") then
		(inst :: any).Enabled = false
	end
end

local function undim(inst: Instance)
	if inst:IsA("BasePart") then
		local glow = sleeping[inst]
		if glow then
			sleeping[inst] = nil
			inst.Material = glow.Material
			inst.Color = glow.Color
		end
	elseif inst:IsA("Light") or inst:IsA("ParticleEmitter") then
		(inst :: any).Enabled = true
	end
end

local function flash(light: Light)
	local original = light.Brightness
	light.Brightness = original * 4 + 1
	TweenService:Create(light, TweenInfo.new(1.6), { Brightness = original }):Play()
end

-- Recorre el claro desde el hongo pequeño y ejecuta step en cada pieza cuando la ola la alcanza.
local function runWave(step: (Instance) -> ())
	local small = group:FindFirstChild(SMALL_MUSHROOM)
	local origin = if small and small:IsA("Model") then small:GetPivot().Position else nil
	for _, inst in ipairs(group:GetDescendants()) do
		local holder = if inst:IsA("BasePart")
			then inst
			else inst:FindFirstAncestorWhichIsA("BasePart")
		local wait = 0
		if origin and holder then
			local distance = (holder.Position - origin).Magnitude
			wait = if small and inst:IsDescendantOf(small) then 0 else 0.8 + distance / WAVE_SPEED
		end
		task.delay(wait, step, inst)
	end
end

local function applyBoost(on: boolean)
	if on ~= boosted then
		boosted = on
		for light, brightness in pairs(lights) do
			light.Brightness = if on then brightness * EVENING_BOOST else brightness
		end
	end
end

local function onProfile(profile: any)
	local quests = if typeof(profile) == "table" then profile.Quests else nil
	if typeof(quests) ~= "table" then
		return
	end
	local first = awake == nil
	local now = ForestStory.IsAwake(quests, profile.MagicUpgrades)
	if now ~= awake then
		awake = now
		Knit.GetController("MagicForestController"):SetAwake(now)
		if not now then
			for _, inst in ipairs(group:GetDescendants()) do
				dim(inst)
			end
		elseif not first then
			runWave(undim)
		end
	end
	for _, id in ipairs({ "Flora_1", "Flora_3" }) do
		local done = quests[id] ~= nil and quests[id].Done == true
		if done and not waves[id] and not first then
			runWave(function(inst: Instance)
				if inst:IsA("Light") then
					flash(inst)
				end
			end)
		end
		waves[id] = done
	end
end

function MagicGlowController:KnitStart()
	local vegetation = Workspace:WaitForChild("Parcela_Capa3_Vegetacion", 30)
	local found = if vegetation then vegetation:WaitForChild("ArbolMagicoYHongos", 30) else nil
	if not found then
		warn("[MyLittleFarm][MagicGlowController] Falta ArbolMagicoYHongos")
		return
	end
	group = found
	local function remember(inst: Instance)
		if inst:IsA("Light") and inst:FindFirstAncestor("ArbolMagico_1") == nil then
			lights[inst] = inst.Brightness
		end
	end
	for _, inst in ipairs(group:GetDescendants()) do
		remember(inst)
	end
	group.DescendantAdded:Connect(function(inst: Instance)
		remember(inst)
		dim(inst)
	end)

	Net.Get("ProfileUpdated").OnClientEvent:Connect(onProfile)
	-- El primer envío pudo llegar antes de escuchar
	task.delay(1, function()
		onProfile(Knit.GetController("UIController"):GetProfile())
	end)
	Workspace:GetAttributeChangedSignal("HoraValle"):Connect(function()
		local night = WorldClock.IsWithin(ValleyClock.Hour(), 18, 6)
		applyBoost(night and awake == true and waves.Flora_3 == true)
	end)
end

return MagicGlowController

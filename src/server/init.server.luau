--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local GameConfig = require(Shared:WaitForChild("Config"):WaitForChild("GameConfig"))
local Net = require(Shared:WaitForChild("Net"))

-- La muestra de 44 atuendos es solo para Edit. Conservar las plantillas
-- para los servicios de NPC sin replicar todas las tarimas al teléfono.
local samples = workspace:FindFirstChild("NPC_Modelos")
if samples and samples:FindFirstChild("TarimaMuestra_1", true) then
	local serverStorage = game:GetService("ServerStorage")
	samples.Parent = serverStorage
	local stage = workspace:FindFirstChild("NPC_place")
	if stage then
		stage.Parent = serverStorage
	end
end

Net.InitServer()

local servicesFolder = script:WaitForChild("Services")
Knit.AddServices(servicesFolder)

Knit.Start()
	:andThen(function()
		print(`[MyLittleFarm][Server] Boot v{GameConfig.BuildVersion}`)
	end)
	:catch(function(err)
		warn(`[MyLittleFarm][Server] Knit.Start failed: {tostring(err)}`)
	end)

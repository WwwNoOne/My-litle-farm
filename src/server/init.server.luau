--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local GameConfig = require(Shared:WaitForChild("Config"):WaitForChild("GameConfig"))
local Net = require(Shared:WaitForChild("Net"))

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

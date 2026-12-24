--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local GameConfig = require(Shared:WaitForChild("Config"):WaitForChild("GameConfig"))

local controllersFolder = script:WaitForChild("Controllers")
Knit.AddControllers(controllersFolder)

Knit.Start()
	:andThen(function()
		print(`[MyLittleFarm][Client] Boot v{GameConfig.BuildVersion}`)
	end)
	:catch(function(err)
		warn(`[MyLittleFarm][Client] Knit.Start failed: {tostring(err)}`)
	end)

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Knit = require(Packages:WaitForChild("Knit"))

local IntroComicController = Knit.CreateController({
	Name = "IntroComicController",
})

function IntroComicController:KnitStart()
	-- TODO(MVP): reproducir viñetas de cómic (10-15s) con botón de Saltar para jugadores nuevos.
end

return IntroComicController

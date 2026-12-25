--!strict
-- Hora y día del valle, iguales en el servidor y en el cliente.
-- Pruebas en Studio (servidor, durante Play): workspace:SetAttribute("PruebaAdelanto", 24) adelanta
-- 24 horas del valle. Mueve rutinas, misiones y cielo; el día del jugador sube como mucho uno cada vez.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local WorldClockConfig =
	require(script.Parent:WaitForChild("Config"):WaitForChild("WorldClockConfig"))
local WorldClock = require(script.Parent:WaitForChild("Core"):WaitForChild("WorldClock"))

local ValleyClock = {}

local function now(): number
	local seconds = Workspace:GetServerTimeNow()
	local ahead = if RunService:IsStudio() then Workspace:GetAttribute("PruebaAdelanto") else nil
	if typeof(ahead) == "number" then
		seconds += ahead / 24 * WorldClockConfig.DayMinutes * 60
	end
	return seconds
end

function ValleyClock.Hour(): number
	return WorldClock.HourAt(now(), WorldClockConfig.DayMinutes)
end

function ValleyClock.DayIndex(): number
	return WorldClock.DayIndexAt(now(), WorldClockConfig.DayMinutes, WorldClockConfig.StoryDayStart)
end

return ValleyClock

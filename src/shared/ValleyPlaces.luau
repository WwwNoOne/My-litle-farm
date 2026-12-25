--!strict
-- Posición real de los lugares de NPCConfig y de los objetos de misión, en servidor y cliente.
-- Algunos lugares cambian con la partida (la ventana de la casa): el servidor publica su marco en
-- Workspace, atributo Ancla_<Lugar>, a ras de suelo y mirando hacia fuera.

local Workspace = game:GetService("Workspace")

local Config = script.Parent:WaitForChild("Config")
local NPCConfig = require(Config:WaitForChild("NPCConfig"))
local QuestConfig = require(Config:WaitForChild("QuestConfig"))

local ANCHOR_GAP = 3.4 -- a qué distancia del ancla se pone una persona

local ValleyPlaces = {}

local function getAnchor(placeId: string): CFrame?
	local anchor = Workspace:GetAttribute(`Ancla_{placeId}`)
	return if typeof(anchor) == "CFrame" then anchor else nil
end

-- Dónde se pone una persona (altura aproximada) y hacia dónde mira, en grados.
function ValleyPlaces.Spot(placeId: string): (Vector3, number?)
	local anchor = getAnchor(placeId)
	if anchor then
		local look = -anchor.LookVector -- de cara a la casa
		return anchor.Position - look * ANCHOR_GAP, math.deg(math.atan2(-look.X, -look.Z))
	end
	local place = NPCConfig.Places[placeId]
	return Vector3.new(place.X, place.Y, place.Z), place.Yaw
end

-- Centro de la base de un objeto de misión.
function ValleyPlaces.PropFrame(prop: QuestConfig.Prop): CFrame
	local fixed = prop.Position
	if fixed then
		return CFrame.new(fixed[1], fixed[2], fixed[3])
			* CFrame.Angles(0, math.rad(prop.Yaw or 0), 0)
	end
	local placeId = prop.Anchor or ""
	local offset = prop.Offset or { 0, 0, 0 }
	local anchor = getAnchor(placeId) or CFrame.new((ValleyPlaces.Spot(placeId)))
	return anchor * CFrame.new(offset[1], offset[2], -offset[3])
end

return ValleyPlaces

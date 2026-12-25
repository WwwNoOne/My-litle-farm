--!strict
-- El Árbol Mágico está dormido hasta que Flora aparece en Mia 3 (lógica pura, testeable en Lune).
-- Una partida que ya tenía mejoras del árbol lo conserva despierto.

local QuestMath = require("./QuestMath")

local ForestStory = {
	Quest = "Mia_3",
	WakeStep = 5, -- paso en el que Flora ya está ahí
}

function ForestStory.IsAwake(states: QuestMath.States, upgrades: { [string]: number }?): boolean
	if upgrades and next(upgrades) ~= nil then
		return true
	end
	local state = states[ForestStory.Quest]
	return state ~= nil and (state.Done or state.Step >= ForestStory.WakeStep)
end

return ForestStory

--!strict
-- Reúne las misiones de cada habitante y los objetos del mapa que aparecen con ellas.

local QuestMath = require("../Core/QuestMath")
local Mia = require("./Quests/Mia")

export type Prop = {
	Id: string, -- modelo final opcional en ReplicatedStorage.Assets.Quests/<Id>
	Quest: string,
	AfterStep: number, -- aparece al superar este paso
	Position: { number }, -- centro de la base
	Size: { number },
	Color: { number },
	Label: string?,
}

local QuestConfig = {
	Quests = {} :: { QuestMath.Quest },

	-- Cajas provisionales con la medida del modelo que las sustituirá
	Props = {
		{
			Id = "CajaMercado_3",
			Quest = "Mia_1",
			AfterStep = 5,
			Position = { -821, 22, 331 },
			Size = { 4, 2.4, 3 },
			Color = { 196, 150, 96 },
			Label = "3",
		},
	} :: { Prop },
}

local byId: { [string]: QuestMath.Quest } = {}
for _, list in ipairs({ Mia }) do
	for _, quest in ipairs(list) do
		table.insert(QuestConfig.Quests, quest)
		byId[quest.Id] = quest
	end
end

function QuestConfig.Get(id: string): QuestMath.Quest?
	return byId[id]
end

return table.freeze(QuestConfig)

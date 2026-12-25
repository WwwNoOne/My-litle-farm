--!strict
-- Evita que una anécdota o rutina nueva quede mal escrita.

local DialogueMath = require("../src/shared/Core/DialogueMath")
local NPCConfig = require("../src/shared/Config/NPCConfig")
local NPCDialogueConfig = require("../src/shared/Config/NPCDialogueConfig")
local QuestConfig = require("../src/shared/Config/QuestConfig")
local WorldArea = require("../src/shared/Core/WorldArea")
local WorldAreaConfig = require("../src/shared/Config/WorldAreaConfig")

local PERIODS = { Morning = true, Afternoon = true, Night = true }
local FLAGS = {
	HasCrops = true,
	Carrying = true,
	MagicStarted = true,
	BridgeRepaired = true,
	Following = true,
	Cleared = true,
	Servilleta = true,
}

local function checkRoutine(id: string, routine: any)
	assert(routine and #routine > 0, id)
	for _, block in ipairs(routine) do
		assert(#block.Places > 0 and block.From >= 0 and block.From < 24, id)
		for _, place in ipairs(block.Places) do
			assert(NPCConfig.Places[place], `{id}: {place}`)
		end
	end
end

local function checkPages(id: string, pages: { string })
	assert(#pages > 0, id)
	for _, page in ipairs(pages) do
		assert(
			page ~= "" and (utf8.len(page) or 999) <= 130,
			`{id}: página vacía o larga: {page}`
		)
	end
end

return {
	["Every NPC has valid places, routine and road"] = function()
		assert(#NPCConfig.Order == 22)
		for _, id in ipairs(NPCConfig.Order) do
			local def = NPCConfig.Get(id)
			assert(def and def.Id == id, id)
			assert(def.Idle == nil or NPCConfig.Idles[def.Idle], `{id}: reposo desconocido`)
			if def.Enabled then
				if def.Kind == "Fixed" then
					assert(def.Place and NPCConfig.Places[def.Place], id)
				else
					checkRoutine(id, def.Routine)
				end
				if def.Before then
					assert(QuestConfig.Get(def.Before.Quest), id)
					checkRoutine(id, def.Before.Routine)
				end
			end
		end
		-- El camino se recorre por orden, de la granja (este) al pueblo (oeste)
		local previous = math.huge
		for _, id in ipairs(NPCConfig.Road) do
			local place = NPCConfig.Places[id]
			assert(place and place.X < previous, id)
			assert(place.Area == WorldArea.AreaAt(place.X, WorldAreaConfig.TownEdgeX), id)
			previous = place.X
		end
	end,

	["Every enabled NPC has a complete repertoire"] = function()
		local once: { [string]: boolean } = {}
		local names: { string } = {}
		for _, id in ipairs(NPCConfig.Order) do
			local def = NPCConfig.Get(id)
			if def and def.Enabled then
				table.insert(names, id)
				if def.Before then
					table.insert(names, def.Before.Dialogue)
				end
			end
		end
		for _, id in ipairs(names) do
			do
				local rep = NPCDialogueConfig[id]
				assert(rep, id)
				checkPages(id, rep.First)
				assert(#rep.Hello > 0 and #rep.Bye > 0 and #rep.Talk >= 7, id)
				for _, list in ipairs({ rep.Greetings, rep.Talk }) do
					for _, line in ipairs(list) do
						checkPages(id, line.Pages)
						assert(line.Period == nil or PERIODS[line.Period], id)
						assert(
							line.Flag == nil or FLAGS[line.Flag] or QuestConfig.Get(line.Flag),
							id
						)
						if line.Once then
							assert(not once[line.Once], `Once repetido: {line.Once}`)
							once[line.Once] = true
						end
					end
				end
			end
		end
	end,

	["There is always something to say at any hour"] = function()
		for id, rep in pairs(NPCDialogueConfig) do
			for period in pairs(PERIODS) do
				local ctx = { Period = period, Talks = 0, Flags = {}, Seen = {} }
				assert(DialogueMath.Pick(rep.Greetings, ctx, {}, nil, 0), `{id} {period}`)
				assert(DialogueMath.Pick(rep.Talk, ctx, {}, nil, 0), `{id} {period}`)
			end
		end
	end,
}

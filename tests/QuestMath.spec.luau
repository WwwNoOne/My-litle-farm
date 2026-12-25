--!strict

local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local BuildConfig = require("../src/shared/Config/BuildConfig")
local CropConfig = require("../src/shared/Config/CropConfig")
local Keepsakes = require("../src/shared/Core/Keepsakes")
local NPCConfig = require("../src/shared/Config/NPCConfig")
local QuestConfig = require("../src/shared/Config/QuestConfig")
local QuestMath = require("../src/shared/Core/QuestMath")
local ShopConfig = require("../src/shared/Config/ShopConfig")

local function snapshot(inventory: any?, cargo: any?, cleared: number?): QuestMath.Snapshot
	return { Inventory = inventory or {}, Cargo = cargo or {}, Cleared = cleared or 0 }
end

local function mia(): QuestMath.Quest
	return assert(QuestConfig.Get("Mia_1"))
end

local function checkPages(where: string, pages: { string })
	assert(#pages > 0 and #pages <= 3, `{where}: {#pages} páginas`)
	for _, page in ipairs(pages) do
		assert(page ~= "" and (utf8.len(page) or 999) <= 130, `{where}: página larga: {page}`)
	end
end

local function checkScene(where: string, scene: QuestMath.Scene, known: { [string]: boolean })
	checkPages(where, scene.Pages)
	assert(#scene.Replies >= 2 and #scene.Replies <= 3, `{where}: respuestas`)
	for _, reply in ipairs(scene.Replies) do
		checkPages(where, reply.Pages)
		assert((utf8.len(reply.Label) or 99) <= 48, `{where}: respuesta larga: {reply.Label}`)
	end
	local recall = scene.Recall
	if recall then
		assert(known[recall.Choice], `{where}: recuerda una respuesta que no existe`)
		for _, pages in pairs(recall.Pages) do
			assert(#pages + #scene.Pages <= 3, `{where}: demasiadas páginas con el recuerdo`)
			checkPages(where, pages)
		end
	end
	if scene.Choice then
		known[scene.Choice] = true
	end
end

return {
	["Every quest is well written and can be finished"] = function()
		local seen: { [string]: boolean } = {}
		for _, quest in ipairs(QuestConfig.Quests) do
			assert(not seen[quest.Id], `{quest.Id} repetida`)
			for _, id in ipairs(quest.Requires.Quests or {}) do
				assert(seen[id], `{quest.Id}: requiere {id}, que no va antes`)
			end
			seen[quest.Id] = true
			local giver = NPCConfig.Get(quest.Giver)
			assert(giver and giver.Enabled, `{quest.Id}: {quest.Giver}`)
			local known: { [string]: boolean } = {}
			checkScene(quest.Id, quest.Offer, known)
			for index, step in ipairs(quest.Steps) do
				local where = `{quest.Id} paso {index}`
				local talks = 0
				for _, goal in ipairs(step.Goals) do
					assert(goal.Amount > 0 and goal.Label ~= "", where)
					assert((utf8.len(goal.Label) or 99) <= 36, `{where}: objetivo largo`)
					assert(not goal.Place or NPCConfig.Places[goal.Place], `{where}: lugar`)
					for _, item in ipairs(goal.Items or {}) do
						assert(
							CropConfig.Crops[item] or ShopConfig.ExtraSellPrices[item],
							`{where}: {item}`
						)
					end
					if goal.Kind == "Talk" then
						talks += 1
						local npc = NPCConfig.Get(goal.NPC or "")
						assert(npc and npc.Enabled, where)
					end
				end
				assert(talks == (if step.Scene then 1 else 0), `{where}: escena y Talk van juntos`)
				if step.Scene then
					checkScene(where, step.Scene, known)
				end
				assert(not step.Follow or (NPCConfig.Get(step.Follow) :: any).Kind == "Companion")
				assert(not step.GiftSeed or CropConfig.Crops[step.GiftSeed], where)
			end
			assert(quest.Steps[#quest.Steps].Scene, `{quest.Id}: debe acabar con una conversación`)
			for itemId in pairs(quest.Reward.Keepsakes) do
				local def: any = HouseCatalogConfig.GetById(itemId) or BuildConfig.GetById(itemId)
				assert(def and def.Keepsake and def.CostCoins == 0, `{quest.Id}: {itemId}`)
			end
		end
		for _, prop in ipairs(QuestConfig.Props) do
			local quest = assert(QuestConfig.Get(prop.Quest), prop.Id)
			assert(prop.AfterStep >= 1 and prop.AfterStep <= #quest.Steps, prop.Id)
		end
	end,

	["Mia 1 runs from the harvest to the badge"] = function()
		local quest, state = mia(), QuestMath.NewState()
		assert(#QuestMath.Settle(quest, state, snapshot({ Apple = 3, Turnip = 2 })) == 0)
		QuestMath.Settle(quest, state, snapshot({ Apple = 3, Turnip = 3 }))
		assert(state.Step == 2)
		QuestMath.Settle(quest, state, snapshot({}, { Apple = 3, Turnip = 3 }))
		assert(state.Step == 3)
		assert(QuestMath.TalkTarget(quest, state, snapshot()) == "Mia")
		assert(not QuestMath.CompleteTalk(quest, state, 2))
		assert(state.Step == 4 and state.Choices.Manzana == 2)
		state.Counts.Sell = 5
		QuestMath.Settle(quest, state, snapshot())
		assert(state.Step == 5)
		assert(QuestMath.TalkTarget(quest, state, snapshot()) == "Claudia")
		QuestMath.CompleteTalk(quest, state, 1)
		assert(QuestMath.TalkTarget(quest, state, snapshot()) == nil, "falta la manzana")
		assert(#QuestMath.Settle(quest, state, snapshot({ AppleTree = 1 })) == 0)
		assert(QuestMath.TalkTarget(quest, state, snapshot({ AppleTree = 1 })) == "Mia")
		local scene = assert(quest.Steps[6].Scene)
		assert(#QuestMath.ScenePages(scene, state) == #scene.Pages + 1)
		assert(QuestMath.CompleteTalk(quest, state, 3) and state.Done)
		assert(not QuestMath.CompleteTalk(quest, state, 3), "no se cobra dos veces")
	end,

	["What the player already gathered or sold counts"] = function()
		local quest, state = mia(), QuestMath.NewState()
		QuestMath.Settle(quest, state, snapshot({}, { AppleTree = 3, Carrot = 5 }))
		assert(state.Step == 3)
		state.Counts.Sell = 8
		QuestMath.Settle(quest, state, snapshot())
		assert(state.Step == 5, "vendió antes de hablar: no se queda bloqueado")
	end,

	["Availability needs a cleared obstacle and is offered once"] = function()
		local quest = mia()
		assert(not QuestMath.IsAvailable(quest, {}, snapshot(nil, nil, 0)))
		assert(QuestMath.IsAvailable(quest, {}, snapshot(nil, nil, 1)))
		local states = { Mia_1 = QuestMath.NewState() }
		assert(not QuestMath.IsAvailable(quest, states, snapshot(nil, nil, 1)))
	end,

	["TakeItems uses the inventory first and never goes negative"] = function()
		local inventory: { [string]: number } = { Apple = 1 }
		local cargo: { [string]: number } = { AppleTree = 2 }
		local take = { Items = { "Apple", "AppleTree" }, Amount = 2 }
		assert(QuestMath.TakeItems(take, inventory, cargo) == 2)
		assert(inventory.Apple == nil and cargo.AppleTree == 1)
		assert(QuestMath.TakeItems(take, {}, {}) == 0)
		local own: { [string]: number }, basket: { [string]: number } = { Apple = 5 }, { Apple = 3 }
		local fromBasket = { Items = { "Apple" }, Amount = 1, CargoFirst = true }
		assert(QuestMath.TakeItems(fromBasket, own, basket) == 1)
		assert(own.Apple == 5 and basket.Apple == 2)
	end,

	["Sanitize survives broken saves"] = function()
		assert(next(QuestMath.Sanitize("x")) == nil)
		local clean = QuestMath.Sanitize({
			Mia_1 = { Step = 0 / 0, Done = "sí", Counts = { Sell = -2, Otro = 3 } },
			Futura = { Step = 4, Done = true, Choices = { Nombre = 2 } },
			Mala = 7,
		})
		assert(clean.Mia_1.Step == 1 and clean.Mia_1.Done == false)
		assert(clean.Mia_1.Counts.Sell == nil and clean.Mia_1.Counts.Otro == 3)
		assert(clean.Futura.Step == 4 and clean.Futura.Done and clean.Futura.Choices.Nombre == 2)
		assert(clean.Mala == nil)
	end,

	["Keepsakes can only be placed as many times as earned"] = function()
		local placed =
			{ ["1"] = { ItemId = "InsigniaInspectora" }, ["2"] = { ItemId = "CamaCozy" } }
		assert(Keepsakes.CountPlaced(placed, "InsigniaInspectora") == 1)
		assert(Keepsakes.CountPlaced(nil, "InsigniaInspectora") == 0)
		assert(Keepsakes.FindProblem(nil, 0) ~= nil)
		assert(Keepsakes.FindProblem(1, 0) == nil)
		assert(Keepsakes.FindProblem(1, 1) ~= nil)
	end,
}

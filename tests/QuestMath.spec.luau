--!strict

local ForestStory = require("../src/shared/Core/ForestStory")
local HouseCatalogConfig = require("../src/shared/Config/HouseCatalogConfig")
local BuildConfig = require("../src/shared/Config/BuildConfig")
local CropConfig = require("../src/shared/Config/CropConfig")
local Keepsakes = require("../src/shared/Core/Keepsakes")
local NPCConfig = require("../src/shared/Config/NPCConfig")
local QuestConfig = require("../src/shared/Config/QuestConfig")
local QuestMath = require("../src/shared/Core/QuestMath")
local RepairConfig = require("../src/shared/Config/RepairConfig")
local ShopConfig = require("../src/shared/Config/ShopConfig")

local function snapshot(inventory: any?, cargo: any?, cleared: number?): QuestMath.Snapshot
	local result = QuestMath.SnapshotOf({ Inventory = inventory, Cargo = cargo }, 12)
	result.Cleared = cleared or 0
	return result
end

local function at(day: number, hour: number): QuestMath.Snapshot
	local result = snapshot()
	result.Day, result.Hour = day, hour
	return result
end

local function mia(): QuestMath.Quest
	return assert(QuestConfig.Get("Mia_1"))
end

local function checkPages(where: string, pages: { string })
	assert(#pages > 0 and #pages <= 3, `{where}: {#pages} páginas`)
	for _, raw in ipairs(pages) do
		local speaker, page = QuestMath.SplitPage(raw)
		assert(string.sub(page, 1, 1) ~= "@", `{where}: hablante mal escrito: {raw}`)
		assert(not speaker or NPCConfig.Get(speaker), `{where}: no existe {speaker}`)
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
		local other = if recall.Quest then assert(QuestConfig.Get(recall.Quest), where) else nil
		local exists = known[recall.Choice] == true
		for _, step in ipairs(if other then other.Steps else {}) do
			exists = exists or (step.Scene ~= nil and step.Scene.Choice == recall.Choice)
		end
		assert(exists, `{where}: recuerda una respuesta que no existe`)
		for _, pages in pairs(recall.Pages) do
			assert(#pages + #scene.Pages <= 3, `{where}: demasiadas páginas con el recuerdo`)
			checkPages(where, pages)
		end
	end
	local guest = scene.Guest
	if guest then
		assert(QuestConfig.Get(guest.Quest), where)
		checkPages(where, guest.Pages)
		assert(#guest.Pages + #scene.Pages <= 3, `{where}: demasiadas páginas con el invitado`)
		assert(not recall, `{where}: recuerdo e invitado a la vez`)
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
			assert(quest.Day >= 1, quest.Id)
			if quest.Offer then
				checkScene(quest.Id, quest.Offer, known)
			end
			local events: { [string]: boolean } = {}
			for _, prop in ipairs(QuestConfig.Props) do
				if prop.Quest == quest.Id and prop.Event then
					events[`{prop.Step}:{prop.Event}`] = true
				end
			end
			for index, step in ipairs(quest.Steps) do
				local where = `{quest.Id} paso {index}`
				local talks = 0
				for _, goal in ipairs(step.Goals) do
					assert(goal.Amount > 0 and goal.Label ~= "", where)
					assert((utf8.len(goal.Label) or 99) <= 36, `{where}: objetivo largo`)
					assert(not goal.Place or NPCConfig.Places[goal.Place], `{where}: lugar`)
					for _, item in ipairs(goal.Items or {}) do
						assert(
							goal.Kind == "Clear"
								or item == "Wood"
								or item == "Stone"
								or CropConfig.Crops[item]
								or ShopConfig.ExtraSellPrices[item],
							`{where}: {item}`
						)
					end
					if goal.Kind == "Event" then
						local stage = step.Stage
						assert(
							events[`{index}:{goal.Event}`] or (stage and stage.Event == goal.Event),
							`{where}: nadie anota {goal.Event}`
						)
					elseif goal.Kind == "Visit" then
						assert(goal.Event and goal.Place, where)
					elseif goal.Kind == "Clear" then
						assert(#(goal.Items or {}) >= goal.Amount, where)
					elseif goal.Kind == "Repair" then
						for _, id in ipairs(goal.Structures or { goal.Structure or "" }) do
							assert(RepairConfig.Structures[id], where)
						end
					end
					if goal.Kind == "Talk" then
						talks += 1
						local npc = NPCConfig.Get(goal.NPC or "")
						assert(npc and npc.Enabled, where)
					end
				end
				assert(not step.WaitDays or step.RestHint, `{where}: falta RestHint`)
				for _, hint in ipairs({ step.Hint, step.RestHint or step.Hint }) do
					assert((utf8.len(hint) or 999) <= 100, `{where}: pista larga`)
				end
				local stages = table.clone(step.With or {})
				for _, other in ipairs(stages) do
					assert(other.Kind == "Wait", `{where}: los acompañantes solo esperan`)
				end
				if step.Stage then
					table.insert(stages, step.Stage)
				end
				local onStage: { [string]: boolean } = {}
				for _, stage in ipairs(stages) do
					assert(not onStage[stage.NPC], `{where}: {stage.NPC} dos veces`)
					onStage[stage.NPC] = true
					local npc = NPCConfig.Get(stage.NPC)
					assert(npc and npc.Enabled, where)
					assert(NPCConfig.Places[stage.Place], where)
					assert(not stage.From or NPCConfig.Places[stage.From], where)
					assert(not stage.Needs or QuestConfig.Get(stage.Needs), where)
					for _, beat in ipairs(stage.Beats or {}) do
						assert(not beat.To or NPCConfig.Places[beat.To], where)
					end
				end
				assert(talks == (if step.Scene then 1 else 0), `{where}: escena y Talk van juntos`)
				if step.Scene then
					checkScene(where, step.Scene, known)
				end
				assert(not step.Follow or (NPCConfig.Get(step.Follow) :: any).Kind == "Companion")
				assert(not step.GiftSeed or CropConfig.Crops[step.GiftSeed], where)
				if step.Chain then
					local nextStep = assert(quest.Steps[index + 1], where)
					assert(
						nextStep.Scene
							and not nextStep.WaitDays
							and #nextStep.Goals == 1
							and nextStep.Goals[1].NPC == step.Goals[#step.Goals].NPC,
						`{where}: la escena encadenada es con la misma persona`
					)
				end
			end
			assert(quest.Steps[#quest.Steps].Scene, `{quest.Id}: debe acabar con una conversación`)
			assert(
				string.find(quest.Reward.Text, `{quest.Reward.Gems} gemas`, 1, true),
				`{quest.Id}: el texto no dice sus gemas`
			)
			for itemId in pairs(quest.Reward.Keepsakes) do
				local def: any = HouseCatalogConfig.GetById(itemId) or BuildConfig.GetById(itemId)
				assert(def and def.Keepsake, `{quest.Id}: {itemId}`)
				assert((def.CostGems or def.CostCoins) == 0, `{quest.Id}: {itemId} tiene precio`)
			end
			for seedId in pairs(quest.Reward.Seeds or {}) do
				assert(CropConfig.Crops[seedId], `{quest.Id}: {seedId}`)
			end
			for itemId in pairs(quest.Reward.Items or {}) do
				assert(
					itemId == "Wood" or itemId == "Stone" or ShopConfig.ExtraSellPrices[itemId],
					`{quest.Id}: {itemId}`
				)
			end
		end
		local ids: { [string]: boolean } = {}
		for _, prop in ipairs(QuestConfig.Props) do
			assert(not ids[prop.Id], `{prop.Id}: Id repetido`)
			ids[prop.Id] = true
			local quest = assert(QuestConfig.Get(prop.Quest), prop.Id)
			local choice = prop.Choice
			if choice then
				local found = false
				for _, step in ipairs(quest.Steps) do
					local scene = step.Scene
					if scene and scene.Choice == choice.Name then
						found = scene.Replies[choice.Reply] ~= nil
					end
				end
				assert(found, `{prop.Id}: nadie elige {choice.Name} {choice.Reply}`)
			end
			local step = assert(prop.AfterStep or prop.Step, prop.Id)
			assert(step >= 1 and step <= #quest.Steps, prop.Id)
			assert((prop.Position ~= nil) ~= (prop.Anchor ~= nil), prop.Id)
			if prop.Event then
				checkPages(prop.Id, assert(prop.Note, prop.Id).Pages)
			end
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

	["Claudia 1 needs one full basket and paints the chosen sign"] = function()
		local quest, state = assert(QuestConfig.Get("Claudia_1")), QuestMath.NewState()
		QuestMath.Settle(quest, state, snapshot({ Turnip = 20 }, { Turnip = 9 }))
		assert(state.Step == 1, "cuenta la canasta, no el inventario")
		QuestMath.Settle(quest, state, snapshot({}, { Turnip = 6, Apple = 4 }))
		assert(state.Step == 2)
		state.Counts.Sell = 10
		QuestMath.Settle(quest, state, snapshot())
		assert(QuestMath.TalkTarget(quest, state, snapshot()) == "Claudia")
		QuestMath.CompleteTalk(quest, state, 2)
		local signs: { string } = {}
		for _, prop in ipairs(QuestConfig.Props) do
			if prop.Choice and prop.Quest == quest.Id and QuestConfig.IsPropLeft(prop, state) then
				table.insert(signs, prop.Id)
			end
		end
		assert(#signs == 1 and signs[1] == "CartelGranja_2", table.concat(signs, " "))
	end,

	["Alfred's flower stays in sight between days and then leaves"] = function()
		local quest, state = assert(QuestConfig.Get("Alfred_1")), QuestMath.NewState(9)
		local function left(id: string): boolean
			for _, prop in ipairs(QuestConfig.Props) do
				if prop.Id == id then
					return QuestConfig.IsPropLeft(prop, state)
				end
			end
			error(id)
		end
		state.Step, state.StepDay = 3, 9
		assert(not left("HuecoTierra_2"))
		state.Counts.Plantar = 1
		QuestMath.Settle(quest, state, at(9, 10))
		assert(state.Step == 4 and left("HuecoTierra_2"), "la tierra se ve mientras espera")
		assert(not QuestMath.IsOpen(quest.Steps[4], state, at(9, 20)))
		assert(QuestMath.IsOpen(quest.Steps[4], state, at(10, 7)))
		state.Counts.Regar = 1
		QuestMath.Settle(quest, state, at(10, 7))
		assert(left("BroteValiente_2"))
		state.Counts.Florecer = 1
		QuestMath.Settle(quest, state, at(11, 7))
		assert(state.Step == 6 and not left("HuecoTierra_2") and not left("BroteValiente_2"))
		assert(QuestMath.CompleteTalk(quest, state, 2, 11))
		assert(left("SillaAlfred_1") and left("SillaAlfred_2"), "dos sillas para siempre")
	end,

	["The anniversary remembers your song and only invites Flora if she can come"] = function()
		local quest = assert(QuestConfig.Get("Hermanos_3"))
		local states: any = { Hermanos_3 = QuestMath.NewState(82) }
		local last = quest.Steps[#quest.Steps]
		local toast = assert(last.Scene)
		assert(#QuestMath.ScenePages(toast, states.Hermanos_3, states) == #toast.Pages)
		assert(QuestMath.FindStage(last, "Flora", states) == nil)
		assert(QuestMath.FindStage(last, "ChenBao", states) == last.Stage)
		states.Flora_4 = QuestMath.NewState(66)
		assert(QuestMath.FindStage(last, "Flora", states) == nil, "aún la está haciendo")
		states.Flora_4.Done = true
		assert(QuestMath.FindStage(last, "Flora", states))
		assert(#QuestMath.ScenePages(toast, states.Hermanos_3, states) == #toast.Pages + 1)

		local song = assert(quest.Steps[#quest.Steps - 1].Scene)
		assert(#QuestMath.ScenePages(song, states.Hermanos_3, states) == #song.Pages)
		states.Nicolas_1 = QuestMath.NewState(37)
		states.Nicolas_1.Choices.Cancion = 2
		local pages = QuestMath.ScenePages(song, states.Hermanos_3, states)
		assert(#pages == #song.Pages + 1 and string.find(pages[1], "tostada", 1, true))
		assert(#song.Pages == 2, "no modifica la escena")
	end,

	["The whole town fits at the anniversary, each in a different spot"] = function()
		local quest = assert(QuestConfig.Get("Hermanos_3"))
		local last = quest.Steps[#quest.Steps]
		local spots = table.clone(last.With or {})
		table.insert(spots, assert(last.Stage))
		assert(#spots == 19, `{#spots} vecinos`)
		for i, a in ipairs(spots) do
			for j = i + 1, #spots do
				local p, q = NPCConfig.Places[a.Place], NPCConfig.Places[spots[j].Place]
				local gap = math.sqrt((p.X - q.X) ^ 2 + (p.Z - q.Z) ^ 2)
				assert(gap >= 3, `{a.NPC} y {spots[j].NPC} se pisan`)
			end
		end
	end,

	["Luna 1 spreads her encounters over days and nights"] = function()
		local quest, state = assert(QuestConfig.Get("Luna_1")), QuestMath.NewState(5)
		local step = quest.Steps[1]
		assert(QuestMath.Visibility(step, state, at(5, 19)) == "Hidden")
		assert(QuestMath.Visibility(step, state, at(6, 12)) == "Quiet")
		assert(not QuestMath.IsOpen(step, state, at(5, 12)))
		assert(QuestMath.IsOpen(step, state, at(5, 19)))
		state.Counts.Huida1 = 1
		QuestMath.Settle(quest, state, at(5, 19))
		assert(state.Step == 2 and state.StepDay == 5)
		state.Counts.Servilleta = 1
		QuestMath.Settle(quest, state, at(5, 19))
		assert(state.Step == 3)
		assert(not QuestMath.IsOpen(quest.Steps[3], state, at(7, 21)), "descansa 3 días")
		assert(QuestMath.IsOpen(quest.Steps[3], state, at(8, 2)), "la madrugada también es noche")
		state.Counts.Huida2 = 1
		state.Counts.Huella = 1
		QuestMath.Settle(quest, state, at(8, 21))
		assert(state.Step == 5)
		assert(QuestMath.Visibility(quest.Steps[5], state, at(12, 21)) == "Quiet")
		assert(QuestMath.Visibility(quest.Steps[5], state, at(13, 12)) == "Active")
		state.Counts.Cortina = 1
		QuestMath.Settle(quest, state, at(13, 21))
		assert(QuestMath.TalkTarget(quest, state, at(13, 12)) == nil, "de día no está")
		assert(QuestMath.TalkTarget(quest, state, at(13, 21)) == "Luna")
		QuestMath.CompleteTalk(quest, state, 1, 13)
		assert(state.Step == 7)
		QuestMath.Settle(quest, state, at(13, 21))
		assert(state.Step == 7, "la rampa sigue rota")
		local repaired = at(13, 21)
		repaired.Repaired = { Escalera_6 = true }
		QuestMath.Settle(quest, state, repaired)
		assert(state.Step == 8)
		QuestMath.CompleteTalk(quest, state, 1, 13)
		state.Counts.Orilla = 1
		QuestMath.Settle(quest, state, repaired)
		QuestMath.CompleteTalk(quest, state, 2, 13)
		QuestMath.CompleteTalk(quest, state, 1, 13)
		assert(state.Step == 12 and QuestMath.TalkTarget(quest, state, at(13, 12)) == nil)
		assert(QuestMath.TalkTarget(quest, state, at(14, 12)) == "Luna")
		assert(QuestMath.CompleteTalk(quest, state, 1, 14) and state.DoneDay == 14)
	end,

	["Wood, repairs, clearing and upgrades come from the profile"] = function()
		local world = QuestMath.SnapshotOf({
			Wood = 9,
			Inventory = { Apple = 2 },
			ClearedDebris = { Ramas_3 = true, Piedra_4 = true, Otra = true },
			RepairedStructures = { Puente_2 = true },
			MagicUpgrades = { CropGrowthSpeed = 2 },
			Day = 4,
		}, 9)
		local state = QuestMath.NewState()
		local function progress(goal: any): number
			goal.Label = ""
			return QuestMath.Progress(goal, state, world)
		end
		assert(progress({ Kind = "Own", Amount = 8, Items = { "Wood" } }) == 8)
		assert(progress({ Kind = "Own", Amount = 4, Items = { "Stone" } }) == 0)
		local ids = { "Ramas_3", "Piedra_4", "Hojas_4" }
		assert(progress({ Kind = "Clear", Amount = 3, Items = ids }) == 2)
		assert(
			progress({ Kind = "Repair", Amount = 1, Structures = { "Puente_1", "Puente_2" } }) == 1
		)
		assert(progress({ Kind = "Repair", Amount = 1, Structure = "Puente_3" }) == 0)
		assert(progress({ Kind = "Upgrade", Amount = 1 }) == 1)
	end,

	["The forest wakes exactly when Flora first speaks"] = function()
		local quest = assert(QuestConfig.Get(ForestStory.Quest))
		local step = assert(quest.Steps[ForestStory.WakeStep])
		assert(step.Goals[1].NPC == "Flora")
		for index = 1, ForestStory.WakeStep - 1 do
			for _, goal in ipairs(quest.Steps[index].Goals) do
				assert(goal.NPC ~= "Flora", "Flora habla antes de despertar el claro")
			end
		end
		local state = QuestMath.NewState()
		assert(not ForestStory.IsAwake({}, {}))
		state.Step = ForestStory.WakeStep - 1
		assert(not ForestStory.IsAwake({ Mia_3 = state }, {}))
		state.Step = ForestStory.WakeStep
		assert(ForestStory.IsAwake({ Mia_3 = state }, {}))
		assert(ForestStory.IsAwake({}, { CropGrowthSpeed = 1 }), "partidas con mejoras")
	end,

	["A page can be said by someone else"] = function()
		local speaker, text = QuestMath.SplitPage("@Mia ¡Hola!")
		assert(speaker == "Mia" and text == "¡Hola!")
		speaker, text = QuestMath.SplitPage("Escríbeme a esto@aquello")
		assert(speaker == nil and text == "Escríbeme a esto@aquello")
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
		assert(clean.Mia_1.Opened == 0 and clean.Mia_1.StepDay == 0)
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

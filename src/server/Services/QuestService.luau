--!strict
-- Misiones del jugador: propuestas, escenas con respuestas, avance y recompensas.
-- NPCService lleva la conversación y pregunta aquí qué escena toca. El avance sale del perfil
-- (DataService:RegisterBeforePush), así que ningún servicio tiene que avisar salvo de las ventas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local QuestConfig = require(Shared:WaitForChild("Config"):WaitForChild("QuestConfig"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))
local ForestStory = require(Shared:WaitForChild("Core"):WaitForChild("ForestStory"))
local StoryCalendar = require(Shared:WaitForChild("Core"):WaitForChild("StoryCalendar"))
local ValleyClock = require(Shared:WaitForChild("ValleyClock"))
local ValleyPlaces = require(Shared:WaitForChild("ValleyPlaces"))
local Net = require(Shared:WaitForChild("Net"))

export type Option = { Id: string, Label: string }
export type Dialogue = {
	Pages: { string },
	Replies: { Option }?, -- nil: la conversación vuelve a sus opciones normales
}

-- Actuación pendiente de un habitante en una misión en marcha.
export type Cue = { Key: string, Player: Player, Stage: QuestMath.Stage, CanTalk: boolean }

type OpenScene = { Quest: QuestMath.Quest, Scene: QuestMath.Scene, IsOffer: boolean, Step: number }

local QuestService = Knit.CreateService({
	Name = "QuestService",
	Client = {},
})

local QUEST_PREFIX = "Quest:"
local REPLY_PREFIX = "Reply:"
local INSPECT_DISTANCE = 20
local VISIT_DISTANCE = 20

local open: { [Player]: OpenScene } = {}

local function snapshotOf(profile: any): QuestMath.Snapshot
	return QuestMath.SnapshotOf(profile, ValleyClock.Hour())
end

local function findStage(step: QuestMath.Step, npcId: string): QuestMath.Stage?
	if step.Stage and step.Stage.NPC == npcId then
		return step.Stage
	end
	for _, stage in ipairs(step.With or {}) do
		if stage.NPC == npcId then
			return stage
		end
	end
	return nil
end

-- Escena que toca con ese habitante: la del paso activo o una misión nueva.
local function findScene(profile: any, npcId: string): OpenScene?
	local snapshot = snapshotOf(profile)
	for _, quest in ipairs(QuestConfig.Quests) do
		local state = profile.Quests[quest.Id]
		if state and QuestMath.TalkTarget(quest, state, snapshot) == npcId then
			local step = quest.Steps[state.Step]
			local scene, stage = step.Scene, findStage(step, npcId)
			if
				scene
				and (not stage or Knit.GetService("NPCService"):IsNear(npcId, stage.Place))
			then
				return { Quest = quest, Scene = scene, IsOffer = false, Step = state.Step }
			end
		end
	end
	for _, quest in ipairs(QuestConfig.Quests) do
		local offer = quest.Offer
		if
			offer
			and quest.Giver == npcId
			and profile.QuestOffers[quest.Id]
			and QuestMath.IsAvailable(quest, profile.Quests, snapshot)
		then
			return { Quest = quest, Scene = offer, IsOffer = true, Step = 0 }
		end
	end
	return nil
end

local function enterStep(player: Player, profile: any, quest: QuestMath.Quest, index: number)
	local step = quest.Steps[index]
	local seed = step.GiftSeed
	if
		seed
		and (profile.Seeds[seed] or 0) <= 0
		and (profile.Inventory[seed] or 0) + (profile.Cargo[seed] or 0) <= 0
		and not Knit.GetService("CropService"):HasPlanted(seed)
	then
		profile.Seeds[seed] = 1
	end
	if step.Follow then
		Knit.GetService("NPCService"):Accompany(player, step.Follow)
	end
end

local function settle(player: Player, profile: any)
	local snapshot = snapshotOf(profile)
	for id, state in pairs(profile.Quests) do
		local quest = QuestConfig.Get(id)
		if quest and not state.Done then
			state.Step = math.min(state.Step, #quest.Steps)
			local entered = QuestMath.Settle(quest, state, snapshot)
			if #entered > 0 then
				enterStep(player, profile, quest, state.Step)
			end
		end
	end

	local fresh =
		StoryCalendar.Next(QuestConfig.Quests, profile.Quests, profile.QuestOffers, snapshot)
	if fresh then
		if fresh.Offer then
			profile.QuestOffers[fresh.Id] = profile.Day
		else
			profile.Quests[fresh.Id] = QuestMath.NewState(profile.Day)
			enterStep(player, profile, fresh, 1)
		end
	end
end

local function openDialogue(player: Player, profile: any, scene: OpenScene): Dialogue
	open[player] = scene
	local replies: { Option } = {}
	for index, reply in ipairs(scene.Scene.Replies) do
		table.insert(replies, { Id = REPLY_PREFIX .. index, Label = reply.Label })
	end
	return {
		Pages = QuestMath.ScenePages(scene.Scene, profile.Quests[scene.Quest.Id]),
		Replies = replies,
	}
end

-- Lo que se entrega sale del inventario o la canasta; madera y piedra, de sus contadores.
local function pay(profile: any, take: QuestMath.Take)
	local item = take.Items[1]
	if item == "Wood" or item == "Stone" then
		profile[item] = math.max(0, profile[item] - take.Amount)
	else
		QuestMath.TakeItems(take, profile.Inventory, profile.Cargo)
	end
end

local function giveReward(profile: any, reward: QuestMath.Reward)
	profile.Coins += reward.Coins
	profile.Gems += reward.Gems
	for itemId, amount in pairs(reward.Items or {}) do
		if itemId == "Wood" or itemId == "Stone" then
			profile[itemId] += amount
		else
			profile.Inventory[itemId] = (profile.Inventory[itemId] or 0) + amount
		end
	end
	for seedId, amount in pairs(reward.Seeds or {}) do
		profile.Seeds[seedId] = (profile.Seeds[seedId] or 0) + amount
	end
	for itemId, amount in pairs(reward.Keepsakes) do
		profile.Keepsakes[itemId] = (profile.Keepsakes[itemId] or 0) + amount
	end
end

-- Opción para la lista normal de la conversación.
function QuestService:GetOption(player: Player, npcId: string): Option?
	local profile = Knit.GetService("DataService"):GetProfile(player)
	local scene = if profile then findScene(profile, npcId) else nil
	return if scene
		then { Id = QUEST_PREFIX .. scene.Quest.Id, Label = `Misión: {scene.Quest.Title}` }
		else nil
end

-- Al empezar a hablar: si una misión activa espera a este habitante, su escena va primero.
function QuestService:OpenPending(player: Player, npcId: string): Dialogue?
	local profile = Knit.GetService("DataService"):GetProfile(player)
	local scene = if profile then findScene(profile, npcId) else nil
	return if scene and not scene.IsOffer then openDialogue(player, profile, scene) else nil
end

function QuestService:Close(player: Player)
	open[player] = nil
end

-- Respuesta a una opción de misión; nil si la opción no es de misiones.
function QuestService:Choose(player: Player, npcId: string, optionId: string): Dialogue?
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return nil
	end
	if string.sub(optionId, 1, #QUEST_PREFIX) == QUEST_PREFIX then
		local found = findScene(profile, npcId)
		return if found then openDialogue(player, profile, found) else nil
	end
	if string.sub(optionId, 1, #REPLY_PREFIX) ~= REPLY_PREFIX then
		return nil
	end

	local scene = open[player]
	local index = tonumber(string.sub(optionId, #REPLY_PREFIX + 1)) or 0
	local reply = if scene then scene.Scene.Replies[index] else nil
	open[player] = nil
	-- La escena pudo dejar de valer mientras estaba abierta (por ejemplo, ya no tiene la manzana)
	local current = findScene(profile, npcId)
	if not scene or not reply or not current or current.Scene ~= scene.Scene then
		return { Pages = { "…" } }
	end
	if reply.Decline then
		return { Pages = reply.Pages }
	end

	local quest = scene.Quest
	for _, take in ipairs({ scene.Scene.Take or false, reply.Take or false } :: { any }) do
		if take then
			pay(profile, take)
		end
	end
	local chained = false
	if scene.IsOffer then
		profile.Quests[quest.Id] = QuestMath.NewState(profile.Day, profile.QuestOffers[quest.Id])
		profile.QuestOffers[quest.Id] = nil
		enterStep(player, profile, quest, 1)
	elseif QuestMath.CompleteTalk(quest, profile.Quests[quest.Id], index, profile.Day) then
		giveReward(profile, quest.Reward)
	else
		chained = quest.Steps[scene.Step].Chain == true
		enterStep(player, profile, quest, profile.Quests[quest.Id].Step)
	end
	if profile.CarryingCargo then
		DataService:SyncCarriedBasketVisual(player)
	else
		Knit.GetService("EconomyService"):RefreshTable(player)
	end
	DataService:PushProfile(player)
	local following = if chained then findScene(profile, npcId) else nil
	if following and not following.IsOffer and following.Quest == quest then
		local dialogue = openDialogue(player, profile, following)
		local pages = table.clone(reply.Pages)
		table.move(dialogue.Pages, 1, #dialogue.Pages, #pages + 1, pages)
		return { Pages = pages, Replies = dialogue.Replies }
	end
	return { Pages = reply.Pages }
end

-- Lo llama EconomyService justo antes de enviar el perfil con la venta hecha.
function QuestService:RecordSale(player: Player, amount: number)
	local profile = Knit.GetService("DataService"):GetProfile(player)
	if not profile then
		return
	end
	for _, state in pairs(profile.Quests) do
		if not state.Done then
			state.Counts.Sell = (state.Counts.Sell or 0) + amount
		end
	end
end

function QuestService:IsDone(player: Player, questId: string): boolean
	local profile = Knit.GetService("DataService"):GetProfile(player)
	local state = if profile then profile.Quests[questId] else nil
	return state ~= nil and state.Done
end

-- Si el Árbol Mágico ya despertó: para un jugador o, sin él, para cualquiera de la partida.
function QuestService:IsForestAwake(player: Player?): boolean
	local DataService = Knit.GetService("DataService")
	for _, other in ipairs(if player then { player } else Players:GetPlayers()) do
		local profile = DataService:GetProfile(other)
		if profile and ForestStory.IsAwake(profile.Quests, profile.MagicUpgrades) then
			return true
		end
	end
	return false
end

-- Lo que ese habitante debe hacer ahora por una misión; nil si puede seguir con su rutina.
function QuestService:GetCue(npcId: string): Cue?
	local DataService = Knit.GetService("DataService")
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService:GetProfile(player)
		if profile then
			local snapshot = snapshotOf(profile)
			for _, quest in ipairs(QuestConfig.Quests) do
				local state = profile.Quests[quest.Id]
				local step = if state and not state.Done then quest.Steps[state.Step] else nil
				local stage = if step then findStage(step, npcId) else nil
				if stage and QuestMath.IsOpen(step :: QuestMath.Step, state, snapshot) then
					return {
						Key = `{player.UserId}:{quest.Id}:{state.Step}`,
						Player = player,
						Stage = stage,
						CanTalk = QuestMath.TalkTarget(quest, state, snapshot) == npcId,
					}
				end
			end
		end
	end
	return nil
end

-- Anota algo que pasó en el mundo si el paso actual de una misión lo espera.
function QuestService:RecordEvent(player: Player, event: string): boolean
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return false
	end
	local snapshot = snapshotOf(profile)
	for _, quest in ipairs(QuestConfig.Quests) do
		local state = profile.Quests[quest.Id]
		local step = if state and not state.Done then quest.Steps[state.Step] else nil
		if step and QuestMath.IsOpen(step, state, snapshot) then
			for _, goal in ipairs(step.Goals) do
				if goal.Event == event and not QuestMath.IsMet(goal, state, snapshot) then
					state.Counts[event] = (state.Counts[event] or 0) + 1
					DataService:PushProfile(player)
					return true
				end
			end
		end
	end
	return false
end

-- El jugador miró un objeto del mapa que solo existe en su pantalla.
local function onInspect(player: Player, propId: unknown)
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if typeof(propId) ~= "string" or not root or not root:IsA("BasePart") then
		return
	end
	local profile = Knit.GetService("DataService"):GetProfile(player)
	for _, prop in ipairs(QuestConfig.Props) do
		if prop.Id == propId and prop.Event and profile then
			local state = profile.Quests[prop.Quest]
			local position = ValleyPlaces.PropFrame(prop).Position
			if
				state
				and QuestConfig.IsPropStep(prop, state)
				and (root.Position - position).Magnitude <= INSPECT_DISTANCE
			then
				QuestService:RecordEvent(player, prop.Event)
			end
			return
		end
	end
end

-- Objetivos de llegar a un sitio.
local function checkVisits()
	local DataService = Knit.GetService("DataService")
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService:GetProfile(player)
		local char = player.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if profile and root and root:IsA("BasePart") then
			for id, state in pairs(profile.Quests) do
				local quest = QuestConfig.Get(id)
				local step = if quest and not state.Done then quest.Steps[state.Step] else nil
				for _, goal in ipairs(if step then step.Goals else {}) do
					if
						goal.Kind == "Visit"
						and goal.Place
						and (state.Counts[goal.Event or ""] or 0) < goal.Amount
						and (root.Position - ValleyPlaces.Spot(goal.Place)).Magnitude
							<= VISIT_DISTANCE
					then
						QuestService:RecordEvent(player, goal.Event or "")
						return -- el perfil acaba de cambiar: el resto, en el siguiente repaso
					end
				end
			end
		end
	end
end

-- El día del jugador sube al amanecer mientras juega. Cada hora en punto se repasan las misiones con
-- horario, aunque el jugador esté quieto.
local lastHour = -1
local function countDays()
	local DataService = Knit.GetService("DataService")
	local hour = math.floor(ValleyClock.Hour())
	local newHour = hour ~= lastHour
	lastHour = hour
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService:GetProfile(player)
		if profile then
			local before = profile.Day
			profile.Day, profile.DayStamp =
				StoryCalendar.Advance(before, profile.DayStamp, ValleyClock.DayIndex())
			if profile.Day ~= before or newHour then
				DataService:PushProfile(player)
			end
		end
	end
end

-- Solo en Studio, durante Play y en el servidor. Protegen la partida guardada por sí solas:
--   workspace:SetAttribute("PruebaDia", 5)             pone el día del jugador
--   workspace:SetAttribute("PruebaMision", "Luna_1:3") salta a ese paso, ya sin espera
--   workspace:SetAttribute("PruebaMision", "Luna_1:0") borra la misión
--   workspace:SetAttribute("PruebaHecha", "Luna_1")    la da por terminada, sin recompensa
--   workspace:SetAttribute("PruebaMateriales", true)   llena los bolsillos con lo que piden las misiones
local function setupStudioTests()
	local DataService = Knit.GetService("DataService")
	local function forEachProfile(change: (any) -> ())
		Workspace:SetAttribute("PruebaSinGuardar", true)
		for _, player in ipairs(Players:GetPlayers()) do
			local profile = DataService:GetProfile(player)
			if profile then
				change(profile)
				DataService:PushProfile(player)
			end
		end
	end
	-- Las mismas órdenes desde el jugador automático (Shared/Dev/QuestBot)
	Net.Get("NPCChoice").OnServerEvent:Connect(function(_player: Player, message: unknown)
		local text = if typeof(message) == "string" then message else ""
		local name, value = string.match(text, "^(Prueba%a+)=(.+)$")
		if name == "PruebaHora" then
			local current = Workspace:GetAttribute("PruebaAdelanto")
			local ahead = if typeof(current) == "number" then current else 0
			local wait = ((tonumber(value) or 0) - ValleyClock.Hour()) % 24
			Workspace:SetAttribute("PruebaAdelanto", ahead + wait)
		elseif name and value then
			Workspace:SetAttribute(name, nil)
			task.wait() -- repetir el mismo valor también cuenta
			Workspace:SetAttribute(name, if value == "true" then true else tonumber(value) or value)
		end
	end)
	Workspace:GetAttributeChangedSignal("PruebaDia"):Connect(function()
		local day = Workspace:GetAttribute("PruebaDia")
		if typeof(day) == "number" then
			forEachProfile(function(profile)
				profile.Day = math.max(1, math.floor(day))
			end)
		end
	end)
	Workspace:GetAttributeChangedSignal("PruebaHecha"):Connect(function()
		local quest = QuestConfig.Get(tostring(Workspace:GetAttribute("PruebaHecha")))
		if quest then
			forEachProfile(function(profile)
				local state = QuestMath.NewState(1)
				state.Step, state.Done, state.DoneDay = #quest.Steps, true, 1
				profile.Quests[quest.Id] = state
			end)
		end
	end)
	Workspace:GetAttributeChangedSignal("PruebaMateriales"):Connect(function()
		if Workspace:GetAttribute("PruebaMateriales") then
			forEachProfile(function(profile)
				profile.Coins, profile.Wood, profile.Stone = 5000, 200, 200
				profile.Gems = 500
				profile.Inventory.Apple = 30
				for _, id in ipairs({ "AppleTree", "Turnip", "Carrot", "Strawberry", "Tomato" }) do
					profile.Inventory[id] = 9
				end
				profile.Inventory.MagicEssence = 10
			end)
			Workspace:SetAttribute("PruebaMateriales", nil)
		end
	end)
	Workspace:GetAttributeChangedSignal("PruebaMision"):Connect(function()
		local text = Workspace:GetAttribute("PruebaMision")
		local id, index =
			string.match(if typeof(text) == "string" then text else "", "^(.-):(%d+)$")
		local quest = if id then QuestConfig.Get(id) else nil
		if not quest then
			return
		end
		forEachProfile(function(profile)
			local step = quest.Steps[tonumber(index) or 0]
			profile.QuestOffers[quest.Id] = nil
			if not step then
				profile.Quests[quest.Id] = nil
				return
			end
			local state = QuestMath.NewState(profile.Day)
			state.Step = tonumber(index) or 1
			state.StepDay = profile.Day - (step.WaitDays or 0)
			for i = 1, state.Step - 1 do
				for _, goal in ipairs(quest.Steps[i].Goals) do
					if goal.Event then
						state.Counts[goal.Event] = goal.Amount
					elseif goal.Kind == "Repair" then
						local id = goal.Structure or (goal.Structures or {})[1]
						profile.RepairedStructures[id] = true
					end
				end
			end
			profile.Quests[quest.Id] = state
			Knit.GetService("PlotService"):ShowRepaired(profile)
		end)
		Workspace:SetAttribute("PruebaMision", nil) -- así se puede repetir el mismo salto
	end)
end

function QuestService:KnitStart()
	if RunService:IsStudio() then
		setupStudioTests()
	end
	Net.Get("QuestInspect").OnServerEvent:Connect(onInspect)
	task.spawn(function()
		while true do
			countDays()
			checkVisits()
			task.wait(1)
		end
	end)
	Knit.GetService("DataService"):RegisterBeforePush(settle)
	Players.PlayerRemoving:Connect(function(player: Player)
		open[player] = nil
	end)
end

return QuestService

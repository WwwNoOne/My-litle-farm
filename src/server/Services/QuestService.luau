--!strict
-- Misiones del jugador: propuestas, escenas con respuestas, avance y recompensas.
-- NPCService lleva la conversación y pregunta aquí qué escena toca. El avance sale del perfil
-- (DataService:RegisterBeforePush), así que ningún servicio tiene que avisar salvo de las ventas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local QuestConfig = require(Shared:WaitForChild("Config"):WaitForChild("QuestConfig"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))

export type Option = { Id: string, Label: string }
export type Dialogue = {
	Pages: { string },
	Replies: { Option }?, -- nil: la conversación vuelve a sus opciones normales
}

type OpenScene = { Quest: QuestMath.Quest, Scene: QuestMath.Scene, IsOffer: boolean, Step: number }

local QuestService = Knit.CreateService({
	Name = "QuestService",
	Client = {},
})

local QUEST_PREFIX = "Quest:"
local REPLY_PREFIX = "Reply:"

local open: { [Player]: OpenScene } = {}

local function snapshotOf(profile: any): QuestMath.Snapshot
	return {
		Inventory = profile.Inventory,
		Cargo = profile.Cargo,
		Cleared = QuestMath.CountTrue(profile.ClearedDebris),
	}
end

-- Escena que toca con ese habitante: la del paso activo o una misión nueva.
local function findScene(profile: any, npcId: string): OpenScene?
	local snapshot = snapshotOf(profile)
	for _, quest in ipairs(QuestConfig.Quests) do
		local state = profile.Quests[quest.Id]
		if state and QuestMath.TalkTarget(quest, state, snapshot) == npcId then
			local scene = quest.Steps[state.Step].Scene
			if scene then
				return { Quest = quest, Scene = scene, IsOffer = false, Step = state.Step }
			end
		end
	end
	for _, quest in ipairs(QuestConfig.Quests) do
		if quest.Giver == npcId and QuestMath.IsAvailable(quest, profile.Quests, snapshot) then
			return { Quest = quest, Scene = quest.Offer, IsOffer = true, Step = 0 }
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
			QuestMath.TakeItems(take, profile.Inventory, profile.Cargo)
		end
	end
	if scene.IsOffer then
		profile.Quests[quest.Id] = QuestMath.NewState()
		enterStep(player, profile, quest, 1)
	elseif QuestMath.CompleteTalk(quest, profile.Quests[quest.Id], index) then
		profile.Coins += quest.Reward.Coins
		for itemId, amount in pairs(quest.Reward.Keepsakes) do
			profile.Keepsakes[itemId] = (profile.Keepsakes[itemId] or 0) + amount
		end
	else
		enterStep(player, profile, quest, profile.Quests[quest.Id].Step)
	end
	if profile.CarryingCargo then
		DataService:SyncCarriedBasketVisual(player)
	else
		Knit.GetService("EconomyService"):RefreshTable(player)
	end
	DataService:PushProfile(player)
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

function QuestService:KnitStart()
	Knit.GetService("DataService"):RegisterBeforePush(settle)
	Players.PlayerRemoving:Connect(function(player: Player)
		open[player] = nil
	end)
end

return QuestService

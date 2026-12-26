--!nonstrict
-- Jugador automático: recorre las misiones en Studio con los mismos avisos y diálogos que una persona.
-- Va dando saltos de un sitio a otro, así que no prueba caminos ni ritmo. Nunca guarda la partida.
-- Barra de comandos, vista Cliente (docs/DEV_SETUP.md, "Probar misiones sin esperar"):
--   require(game.ReplicatedStorage.Shared.Dev.QuestBot).Run()              todas, según el calendario
--   require(game.ReplicatedStorage.Shared.Dev.QuestBot).Run({ "Mia_2" })   solo esas, con las anteriores hechas
-- El resultado queda en workspace.PruebaRegistro.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent
local Net = require(Shared.Net)
local QuestConfig = require(Shared.Config.QuestConfig)
local QuestMath = require(Shared.Core.QuestMath)
local ValleyPlaces = require(Shared.ValleyPlaces)

local STUCK_SECONDS = 80
local TOOLS = { "Rake", "Axe", "Pickaxe" }
-- Empiezan más adelante: antes piden cultivar y vender, u horas de espera
local START_AT = { Mia_1 = 6, Luna_1 = 12, Claudia_1 = 3 }

local QuestBot = {}

local profile, dialogue = nil, nil
local log
local started = 0
local pick = 0 -- alterna las respuestas

local function say(text: string)
	log.Value ..= string.format("[%d] %s\n", os.clock() - started, text)
end

-- Órdenes de prueba al servidor (QuestService.setupStudioTests)
local function order(name: string, value: any)
	Net.Get("NPCChoice"):FireServer(`Prueba{name}={value}`)
end

local function hour(): number
	return Workspace:GetAttribute("HoraValle")
end

local function root(): BasePart
	return Players.LocalPlayer.Character.HumanoidRootPart
end

local function goTo(position: Vector3)
	Players.LocalPlayer.Character:PivotTo(CFrame.new(position + Vector3.new(0, 3.2, 0)))
	root().AssemblyLinearVelocity = Vector3.zero
end

local function press(prompt: ProximityPrompt)
	prompt:InputHoldBegin()
	task.wait(0.1)
	prompt:InputHoldEnd()
end

local function npcRoot(id: string): (BasePart?, ProximityPrompt?)
	local model = Workspace.HabitantesNPC:FindFirstChild(`NPC_{id}`)
	local part = if model then model:FindFirstChild("HumanoidRootPart") else nil
	return part, if part then part:FindFirstChild("HablarPrompt") else nil
end

local function converse(quest)
	for _ = 1, 14 do
		local current = dialogue
		if not current or current.Close then
			return
		end
		local replies, questOption = {}, nil
		for _, option in ipairs(current.Options) do
			if string.sub(option.Id, 1, 6) == "Reply:" then
				table.insert(replies, option.Id)
			elseif option.Id == `Quest:{quest.Id}` then
				questOption = option.Id
			end
		end
		local choice = questOption or "Bye"
		if #replies > 0 then
			pick += 1
			choice = replies[pick % 2 + 1]
		end
		dialogue = nil
		task.wait(0.25)
		Net.Get("NPCChoice"):FireServer(choice)
		local since = os.clock()
		while not dialogue and os.clock() - since < 4 do
			task.wait(0.1)
		end
		if choice == "Bye" then
			return
		end
	end
end

local function talkTo(id: string, place: string?, quest)
	ProximityPromptService.Enabled = true
	local part, prompt = npcRoot(id)
	if part and prompt and prompt.Enabled then
		if (root().Position - part.Position).Magnitude > 7 then
			goTo(part.Position + part.CFrame.LookVector * 5 - Vector3.new(0, 2, 0))
			task.wait(0.9)
		end
		dialogue = nil
		press(prompt)
		local since = os.clock()
		while not dialogue and os.clock() - since < 2 do
			task.wait(0.1)
		end
		if dialogue then
			converse(quest)
		end
	else
		local spot = if place
			then (ValleyPlaces.Spot(place))
			else Workspace.HabitantesNPC:GetAttribute(`Pos_{id}`)
		if spot and (root().Position - spot).Magnitude > 30 then
			goTo(spot + Vector3.new(5, 0, 0))
		end
	end
	task.wait(0.6)
end

local function inspect(prop)
	local target = ValleyPlaces.PropFrame(prop).Position
	goTo(target + Vector3.new(3, 1, 0))
	task.wait(0.3)
	-- Bajo un tejado la cámara se acerca a la cabeza: si mira al otro lado, el aviso no sale
	local camera = Workspace.CurrentCamera
	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target)
	task.wait(0.7)
	local box = Workspace.Misiones:FindFirstChild(prop.Id)
	local prompt = if box then box:FindFirstChildWhichIsA("ProximityPrompt", true) else nil
	if not prompt then
		say(`  sin aviso en {prop.Id}`)
		return
	end
	press(prompt)
	task.wait(1)
	Players.LocalPlayer.PlayerGui.MyLittleFarmDialogue.Enabled = false
	ProximityPromptService.Enabled = true
	task.wait(0.3)
end

local function clearDebris(goal, isMet: () -> boolean)
	for _, id in ipairs(goal.Items) do
		local model = Workspace.Parcela_Capa4_Escombros:FindFirstChild(id, true)
		if model and not isMet() then
			goTo(model:GetPivot().Position + Vector3.new(6, 0, 0))
			task.wait(0.4)
			for _, tool in ipairs(TOOLS) do
				Net.Get("EquipTool"):FireServer(tool)
				task.wait(0.2)
				for _ = 1, 10 do
					if model.Parent and not profile.ClearedDebris[id] then
						Net.Get("CleanDebris"):FireServer(model)
						task.wait(0.2)
					end
				end
			end
		end
	end
end

local function work(quest, step, goal)
	if goal.Kind == "Own" then
		order("Materiales", true)
		task.wait(1)
	elseif goal.Kind == "Visit" then
		goTo((ValleyPlaces.Spot(goal.Place)))
		task.wait(1.2)
	elseif goal.Kind == "Event" then
		for _, prop in ipairs(QuestConfig.Props) do
			if
				prop.Quest == quest.Id
				and prop.Event == goal.Event
				and QuestConfig.IsPropStep(prop, profile.Quests[quest.Id])
			then
				inspect(prop)
				return
			end
		end
		-- Sin objeto: hay que acompañar a alguien
		local part = npcRoot(goal.NPC or "")
		if part and (root().Position - part.Position).Magnitude > 12 then
			goTo(part.Position - part.CFrame.LookVector * 5 - Vector3.new(0, 2, 0))
		elseif not part and step.Stage and step.Stage.From then
			goTo((ValleyPlaces.Spot(step.Stage.From)) + Vector3.new(6, 0, 0))
		end
		task.wait(1)
	elseif goal.Kind == "Repair" then
		local id = goal.Structure or goal.Structures[1]
		order("Materiales", true)
		task.wait(0.4)
		goTo((ValleyPlaces.Spot(goal.Place)))
		task.wait(0.5)
		Net.Get("RepairStructure")
			:FireServer(Workspace.Parcela_Capa2_Estructuras:FindFirstChild(id, true))
		task.wait(0.8)
	elseif goal.Kind == "Clear" then
		clearDebris(goal, function()
			return QuestMath.IsMet(
				goal,
				profile.Quests[quest.Id],
				QuestMath.SnapshotOf(profile, hour())
			)
		end)
	elseif goal.Kind == "Upgrade" then
		goTo((ValleyPlaces.Spot("ArbolMagico")) + Vector3.new(-6, 0, 3))
		task.wait(0.5)
		Net.Get("PurchaseMagicUpgrade"):FireServer("CropGrowthSpeed")
		task.wait(1)
	else
		say(`  no sé cumplir "{goal.Label}"`)
		task.wait(5)
	end
end

local function accept(quest): boolean
	local startAt = START_AT[quest.Id]
	if startAt then
		order("Materiales", true)
		order("Dia", math.max(quest.Day, profile.Day))
		task.wait(1)
		order("Mision", `{quest.Id}:{startAt}`)
		task.wait(1.5)
		return true
	end
	order("Hora", if quest.Hours then quest.Hours[1] + 0.3 else 9)
	task.wait(0.5)
	local first = math.max(quest.Day, profile.Day)
	for day = first, first + 6 do
		order("Dia", day)
		task.wait(1.5)
		if profile.Quests[quest.Id] then
			return true -- empieza sola, sin propuesta
		elseif profile.QuestOffers[quest.Id] then
			for _ = 1, 10 do
				if profile.Quests[quest.Id] then
					return true
				end
				talkTo(quest.Giver, nil, quest)
			end
			say(`FALLO {quest.Id}: {quest.Giver} no la propone`)
			return false
		end
	end
	say(`FALLO {quest.Id}: el calendario no la ofrece`)
	return false
end

local function play(quest)
	dialogue = nil
	if not accept(quest) then
		return
	end
	say(`{quest.Id}: día {profile.Day}, plan {quest.Day}`)
	local last, since = 0, os.clock()
	while true do
		local state = profile.Quests[quest.Id]
		if state.Done then
			say(`HECHA {quest.Id}`)
			return
		end
		if state.Step ~= last then
			last, since = state.Step, os.clock()
			say(`  paso {last}, {math.floor(hour())} h`)
		elseif os.clock() - since > STUCK_SECONDS then
			say(`FALLO {quest.Id}: atascada en el paso {last}, en {root().Position}`)
			for _, model in ipairs(Workspace.HabitantesNPC:GetChildren()) do
				say(`  {model.Name} en {model:GetPivot().Position}`)
			end
			return
		end
		local step = quest.Steps[state.Step]
		local snapshot = QuestMath.SnapshotOf(profile, hour())
		local talk = QuestMath.TalkTarget(quest, state, snapshot)
		if not QuestMath.IsOpen(step, state, snapshot) then
			local day = state.StepDay + (step.WaitDays or 0)
			if snapshot.Day < day then
				order("Dia", day)
			else
				order("Hora", step.Hours[1] + 0.2)
			end
			task.wait(1.6)
		elseif talk then
			local place = nil
			for _, goal in ipairs(step.Goals) do
				place = if goal.Kind == "Talk" then goal.Place else place
			end
			talkTo(talk, place, quest)
		else
			for _, goal in ipairs(step.Goals) do
				if goal.Kind ~= "Talk" and not QuestMath.IsMet(goal, state, snapshot) then
					work(quest, step, goal)
					break
				end
			end
			task.wait(0.3)
		end
	end
end

function QuestBot.Run(ids: { string }?)
	assert(RunService:IsStudio(), "Solo para pruebas en Studio")
	started = os.clock()
	log = Workspace:FindFirstChild("PruebaRegistro") or Instance.new("StringValue")
	log.Name = "PruebaRegistro"
	log.Value = ""
	log.Parent = Workspace
	Net.Get("ProfileUpdated").OnClientEvent:Connect(function(new)
		profile = new
	end)
	Net.Get("NPCDialogue").OnClientEvent:Connect(function(payload)
		dialogue = payload
	end)
	-- La herramienta que lanza esta prueba puede dejar la cámara fija, y entonces no salen los avisos
	local running = true
	task.spawn(function()
		while running do
			local camera = Workspace.CurrentCamera
			if
				camera.CameraType == Enum.CameraType.Scriptable and (not dialogue or dialogue.Close)
			then
				camera.CameraType = Enum.CameraType.Custom
			end
			task.wait(0.7)
		end
	end)
	task.spawn(function()
		Net.Get("CompleteIntro"):FireServer()
		order("SinGuardar", true)
		order("Materiales", true)
		while not profile do
			task.wait(0.2)
		end
		local list = {}
		for _, quest in ipairs(QuestConfig.Quests) do
			if not ids or table.find(ids, quest.Id) then
				table.insert(list, quest)
				order("Mision", `{quest.Id}:0`)
				task.wait(0.1)
			elseif #list == 0 then
				order("Hecha", quest.Id)
				task.wait(0.1)
			end
		end
		task.wait(1)
		clearDebris({ Items = { "Ramas_1", "Maleza_1" } }, function()
			return QuestMath.SnapshotOf(profile, hour()).Cleared > 0
		end)
		for _, quest in ipairs(list) do
			local ok, message = pcall(play, quest)
			if not ok then
				say(`FALLO {quest.Id}: {message}`)
			end
			task.wait(1)
		end
		running = false
		say("FIN")
	end)
end

return QuestBot

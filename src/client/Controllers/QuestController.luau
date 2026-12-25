--!strict
-- Lado del jugador de las misiones: resumen, diario, marcador del objetivo, avisos de propuesta
-- y los objetos del mapa que aparecen al avanzar. Todo sale del perfil que envía el servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))
local QuestConfig = require(Shared:WaitForChild("Config"):WaitForChild("QuestConfig"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))
local ValleyClock = require(Shared:WaitForChild("ValleyClock"))
local ValleyPlaces = require(Shared:WaitForChild("ValleyPlaces"))
local UI = script.Parent.Parent:WaitForChild("UI")
local QuestPanel = require(UI:WaitForChild("QuestPanel"))
local Theme = require(UI:WaitForChild("Theme"))

local QuestController = Knit.CreateController({
	Name = "QuestController",
})

type Marker = { Part: Part, Gui: BillboardGui, Symbol: TextLabel, Distance: TextLabel }
type Target = { NPC: string?, Place: string? }

local UPDATE_SECONDS = 0.15
local HEAD_HEIGHT = 7.5

local panel: any
local folder: Folder
local states: QuestMath.States = {}
local snapshot: QuestMath.Snapshot = QuestMath.SnapshotOf({}, 12)
local lastProfile: any = nil
local known: { [string]: string }? = nil -- paso conocido de cada misión, para avisar de cambios
local target: Target? = nil
local offers: { [string]: boolean } = {}
local talkTargets: { [string]: boolean } = {} -- con quién toca hablar en alguna misión
local talking = false
local pendingBanner: { Title: string, Text: string }? = nil
local objective: Marker
local offerMarkers: { [string]: Marker } = {}

local function displayName(id: string): string
	local def = NPCConfig.Get(id)
	return if def then def.DisplayName else id
end

local function createMarker(name: string, symbol: string, color: Color3): Marker
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one * 0.2
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = folder

	local gui = Instance.new("BillboardGui")
	gui.Name = "Marcador"
	gui.Size = UDim2.fromOffset(60, 52)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Enabled = false
	gui.Parent = part
	local badge = Theme.Label(gui, symbol, 20, Theme.WoodDark)
	badge.AnchorPoint = Vector2.new(0.5, 0)
	badge.Position = UDim2.fromScale(0.5, 0)
	badge.Size = UDim2.fromOffset(30, 30)
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = color
	Theme.Corner(badge, 15)
	Theme.Stroke(badge, Theme.White, 2)
	local distance = Theme.Label(gui, "", 13, Theme.White)
	distance.Position = UDim2.fromOffset(0, 33)
	distance.Size = UDim2.new(1, 0, 0, 16)
	distance.TextStrokeTransparency = 0.4
	return { Part = part, Gui = gui, Symbol = badge, Distance = distance }
end

-- Posición sobre la cabeza; false si el habitante está dentro de un edificio.
local function npcPosition(id: string): (Vector3?, boolean)
	local people = Workspace:FindFirstChild("HabitantesNPC")
	local model = if people then people:FindFirstChild(`NPC_{id}`) else nil
	local head = if model then model:FindFirstChild("Head") else nil
	if head and head:IsA("BasePart") then
		return head.Position + Vector3.new(0, 3, 0), true
	end
	local shared = if people then people:GetAttribute(`Pos_{id}`) else nil
	if typeof(shared) == "Vector3" then
		return shared + Vector3.new(0, HEAD_HEIGHT, 0), false
	end
	return nil, false
end

----------------------------------------------------------------
-- Datos del panel
----------------------------------------------------------------
local function goalText(goal: QuestMath.Goal, state: QuestMath.State): string
	if goal.Amount == 1 and goal.Kind ~= "Own" then
		return goal.Label
	end
	return `{goal.Label} ({QuestMath.Progress(goal, state, snapshot)}/{goal.Amount})`
end

local function buildEntry(quest: QuestMath.Quest, state: QuestMath.State): any
	local step = quest.Steps[state.Step]
	local lines = {}
	local hint: string? = nil
	local quiet = false
	if not state.Done and step then
		quiet = QuestMath.Visibility(step, state, snapshot) == "Quiet"
		local resting = snapshot.Day < state.StepDay + (step.WaitDays or 0)
		hint = if resting then step.RestHint or step.Hint else step.Hint
		for _, goal in ipairs(if quiet then {} else step.Goals) do
			table.insert(lines, {
				Text = goalText(goal, state),
				Done = QuestMath.IsMet(goal, state, snapshot),
			})
		end
	end
	return {
		Title = quest.Title,
		Giver = displayName(quest.Giver),
		Summary = quest.Summary,
		Hint = hint,
		Lines = lines,
		Reward = quest.Reward.Text,
		Done = state.Done,
		Quiet = quiet,
	}
end

-- Primer objetivo sin cumplir que señala un lugar o a alguien.
local function findTarget(quest: QuestMath.Quest, state: QuestMath.State): Target?
	local talk = QuestMath.TalkTarget(quest, state, snapshot)
	if talk then
		return { NPC = talk }
	end
	for _, goal in ipairs(quest.Steps[state.Step].Goals) do
		if not QuestMath.IsMet(goal, state, snapshot) then
			if goal.Kind ~= "Talk" and goal.NPC then
				return { NPC = goal.NPC, Place = goal.Place }
			elseif goal.Place then
				return { Place = goal.Place }
			end
		end
	end
	return nil
end

local function announceChanges()
	local before = known
	local now: { [string]: string } = {}
	for id, state in pairs(states) do
		now[id] = if state.Done then "Fin" else tostring(state.Step)
	end
	known = now
	if not before then
		return -- primera carga: nada nuevo que contar
	end
	for id, value in pairs(now) do
		local quest = QuestConfig.Get(id)
		local step = if quest then quest.Steps[states[id].Step] else nil
		if quest and step and before[id] ~= value then
			local visibility = QuestMath.Visibility(step, states[id], snapshot)
			if value == "Fin" then
				pendingBanner = { Title = `¡{quest.Title}!`, Text = quest.Reward.Text }
			elseif visibility == "Quiet" then
				pendingBanner = { Title = quest.Title, Text = "Hay una nota nueva en tu diario" }
			elseif visibility == "Active" then
				local goal = step.Goals[1]
				pendingBanner = {
					Title = if before[id] then "Nuevo objetivo" else quest.Title,
					Text = goal.Label,
				}
			end
		end
	end
end

local function isPropVisible(prop: QuestConfig.Prop): boolean
	local quest, state = QuestConfig.Get(prop.Quest), states[prop.Quest]
	if not quest or not state then
		return false
	elseif prop.AfterStep then
		return QuestConfig.IsPropLeft(prop, state)
	end
	return QuestConfig.IsPropStep(prop, state)
		and QuestMath.IsOpen(quest.Steps[state.Step], state, snapshot)
end

local function addInspectPrompt(parent: Instance, prop: QuestConfig.Prop)
	local note = prop.Note
	if not prop.Event or not note then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = prop.Action or "Mirar"
	prompt.ObjectText = note.Title
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	prompt.Triggered:Connect(function()
		prompt.Enabled = false
		Knit.GetController("NPCController"):ShowNote(note.Title, note.Pages)
		Net.Get("QuestInspect"):FireServer(prop.Id)
		task.delay(3, function()
			prompt.Enabled = true -- por si el servidor no lo aceptó
		end)
	end)
end

local function syncProps()
	for _, prop in ipairs(QuestConfig.Props) do
		local existing = folder:FindFirstChild(prop.Id)
		local visible = isPropVisible(prop)
		if existing and not visible then
			existing:Destroy()
		elseif visible and not existing then
			local size = Vector3.new(prop.Size[1], prop.Size[2], prop.Size[3])
			local base = ValleyPlaces.PropFrame(prop)
			local assets = ReplicatedStorage:FindFirstChild("Assets")
			local quests = if assets then assets:FindFirstChild("Quests") else nil
			local art = if quests then quests:FindFirstChild(prop.Id) else nil
			if art and art:IsA("Model") then
				local clone = art:Clone()
				clone:PivotTo(base)
				clone.Parent = folder
				addInspectPrompt(clone.PrimaryPart or clone, prop)
			else
				local box = Instance.new("Part")
				box.Name = prop.Id
				box.Size = size
				box.CFrame = base * CFrame.new(0, size.Y / 2, 0)
				box.Color = Color3.fromRGB(prop.Color[1], prop.Color[2], prop.Color[3])
				box.Material = if prop.Glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
				box.Anchored = true
				box.CanQuery = false -- no tapa el toque sobre el puesto
				box.CanCollide = prop.AfterStep ~= nil and prop.ToStep == nil
				box.Parent = folder
				addInspectPrompt(box, prop)
				if prop.Glow then
					local glow = Instance.new("PointLight")
					glow.Color = box.Color
					glow.Range = 10
					glow.Parent = box
				end
				if prop.Label then
					local surface = Instance.new("SurfaceGui")
					surface.Face = Enum.NormalId.Back
					surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
					surface.PixelsPerStud = 30
					surface.Parent = box
					local label = Theme.Label(surface, prop.Label, 48, Theme.WoodDark)
					label.Size = UDim2.fromScale(1, 1)
					label.TextScaled = true
				end
			end
		end
	end
end

local function onProfile(profile: any)
	lastProfile = profile
	states = if typeof(profile.Quests) == "table" then profile.Quests else {}
	snapshot = QuestMath.SnapshotOf(profile, ValleyClock.Hour())

	local active, quiet, done = {}, {}, {}
	local openOffers = profile.QuestOffers or {}
	target = nil
	offers = {}
	talkTargets = {}
	local idle: string? = nil
	for _, quest in ipairs(QuestConfig.Quests) do
		local state = states[quest.Id]
		if not state then
			if
				openOffers[quest.Id]
				and QuestMath.IsAvailable(quest, states, snapshot)
				and not offers[quest.Giver]
			then
				offers[quest.Giver] = true
				idle = idle or `{displayName(quest.Giver)} quiere contarte algo`
			end
		elseif state.Done then
			table.insert(done, 1, buildEntry(quest, state))
		elseif quest.Steps[state.Step] then
			local visibility = QuestMath.Visibility(quest.Steps[state.Step], state, snapshot)
			if visibility == "Active" then
				table.insert(active, buildEntry(quest, state))
				target = target or findTarget(quest, state)
				local talk = QuestMath.TalkTarget(quest, state, snapshot)
				if talk then
					talkTargets[talk] = true
				end
			elseif visibility == "Quiet" then
				table.insert(quiet, buildEntry(quest, state))
			end
		end
	end
	for _, entry in ipairs(quiet) do
		table.insert(active, entry)
	end
	for _, entry in ipairs(done) do
		table.insert(active, entry)
	end
	panel:SetEntries(active, idle)
	announceChanges()
	syncProps()
end

----------------------------------------------------------------
-- Marcadores
----------------------------------------------------------------
local function placeMarker(marker: Marker, position: Vector3?, showDistance: boolean)
	local char = Players.LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not position or not root or not root:IsA("BasePart") then
		marker.Gui.Enabled = false
		return
	end
	marker.Part.Position = position
	marker.Gui.Enabled = true
	local distance = (root.Position - position).Magnitude
	marker.Distance.Text = if showDistance and distance > 25 then `{math.floor(distance)} m` else ""
end

local function updateMarkers()
	local goal: Vector3? = nil
	if target and not talking then
		if target.NPC then
			goal = npcPosition(target.NPC)
		end
		if not goal and target.Place then
			local spot = ValleyPlaces.Spot(target.Place)
			goal = spot + Vector3.new(0, HEAD_HEIGHT + 2, 0)
		end
	end
	placeMarker(objective, goal, true)

	for id in pairs(offers) do
		if not offerMarkers[id] then
			offerMarkers[id] = createMarker(`Propuesta_{id}`, "!", Theme.Gold)
		end
	end
	for id, marker in pairs(offerMarkers) do
		local position, hasBody = npcPosition(id)
		local show = offers[id] and hasBody and not talking
		placeMarker(marker, if show then position else nil, false)
	end
end

-- ¿Tiene esta persona algo de una misión para el jugador?
function QuestController:IsExpectedBy(npcId: string): boolean
	return talkTargets[npcId] == true or offers[npcId] == true
end

function QuestController:KnitStart()
	folder = Instance.new("Folder")
	folder.Name = "Misiones"
	folder.Parent = Workspace
	panel = QuestPanel.new()
	objective = createMarker("Objetivo", "▼", Theme.Gold)

	Net.Get("ProfileUpdated").OnClientEvent:Connect(function(profile: any)
		if typeof(profile) == "table" then
			onProfile(profile)
		end
	end)
	Net.Get("NPCDialogue").OnClientEvent:Connect(function(payload: any)
		talking = typeof(payload) == "table" and not payload.Close
	end)

	local ui = Knit.GetController("UIController")
	-- El primer envío pudo llegar antes de escuchar: UIController guarda el último
	task.delay(1, function()
		local profile = ui:GetProfile()
		if not known and typeof(profile.Quests) == "table" then
			onProfile(profile)
		end
	end)
	-- Los horarios de las misiones van por horas en punto
	local shownHour = -1
	Workspace:GetAttributeChangedSignal("HoraValle"):Connect(function()
		local whole = math.floor(ValleyClock.Hour())
		if whole ~= shownHour and lastProfile then
			shownHour = whole
			onProfile(lastProfile)
		end
	end)
	local function onHouseChanged()
		for _, prop in ipairs(QuestConfig.Props) do
			local existing = if prop.Anchor then folder:FindFirstChild(prop.Id) else nil
			if existing then
				existing:Destroy()
			end
		end
		syncProps()
	end
	Workspace:GetAttributeChangedSignal("Ancla_VentanaCasa"):Connect(onHouseChanged)
	Workspace:GetAttributeChangedSignal("Ancla_PorcheCasa"):Connect(onHouseChanged)
	local people = Knit.GetController("NPCController")
	task.spawn(function()
		while true do
			-- El catálogo y el editor necesitan la pantalla despejada
			local mode = ui:GetActiveMode()
			local clear = not talking
				and not people:IsNoteOpen()
				and not ui:IsModalOpen()
				and mode ~= "Build"
				and mode ~= "House"
			panel:SetVisible(clear)
			if pendingBanner and clear then
				panel:ShowBanner(pendingBanner.Title, pendingBanner.Text)
				pendingBanner = nil
			end
			updateMarkers()
			task.wait(UPDATE_SECONDS)
		end
	end)
end

return QuestController

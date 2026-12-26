--!strict
-- Habitantes del valle. Tres clases (NPCConfig.Kind): fijos, con rutina y compañeros de granja.
-- Solo existe el modelo de los más cercanos al jugador; los demás siguen su día sin cuerpo.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))
local NPCDialogueConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCDialogueConfig"))
local WorldAreaConfig = require(Shared:WaitForChild("Config"):WaitForChild("WorldAreaConfig"))
local DialogueMath = require(Shared:WaitForChild("Core"):WaitForChild("DialogueMath"))
local NPCRoutine = require(Shared:WaitForChild("Core"):WaitForChild("NPCRoutine"))
local WorldArea = require(Shared:WaitForChild("Core"):WaitForChild("WorldArea"))
local WorldClock = require(Shared:WaitForChild("Core"):WaitForChild("WorldClock"))
local ValleyClock = require(Shared:WaitForChild("ValleyClock"))
local ValleyPlaces = require(Shared:WaitForChild("ValleyPlaces"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))
local NPCRig = require(script.Parent.Parent:WaitForChild("Modules"):WaitForChild("NPCRig"))

type Order = "Routine" | "Follow" | "Water" | "Stage"

type Cue = { Key: string, Player: Player, Stage: QuestMath.Stage, CanTalk: boolean }

type NPC = {
	Def: NPCConfig.NPCDef,
	Rig: NPCRig.Rig?,
	Position: Vector3, -- suelo bajo sus pies, también cuando no tiene cuerpo
	Yaw: number,
	Area: string,
	PlaceId: string?,
	StayUntil: number,
	Hidden: boolean, -- dentro de un edificio
	Order: Order,
	OrderId: number, -- cambia con cada orden y corta lo que estuviera haciendo
	Leader: Player?,
	TalkingTo: Player?,
	UsedLines: { [string]: { [number]: boolean } },
	LastLine: { [string]: number },
	LastHello: number,
	HelloArmed: boolean,
	Cue: Cue?, -- lo que una misión le pide ahora
	Busy: boolean, -- en plena actuación: conserva el cuerpo y no cambia de ropa
	LingerUntil: number, -- tras una escena se queda un momento antes de seguir su día
	RigTemplate: string?,
}

type Option = { Id: string, Label: string }

local NPCService = Knit.CreateService({
	Name = "NPCService",
	Client = {},
})

local STAGE_NEAR = 70 -- más cerca, el jugador vería aparecer a alguien de la nada
local MEET_DISTANCE = 20
local SCENE_DISTANCE = 40 -- una escena con lugar fijo no empieza a medio camino
local LEAD_WAIT, LEAD_RESUME = 24, 13 -- se para si el jugador se aleja y sigue cuando la alcanza
local LINGER_SECONDS = 45

local NPC_GROUP = "Habitantes"
local PLAYER_GROUP = "Jugadores"

local npcs: { [string]: NPC } = {}
local talking: { [Player]: NPC } = {}
local lastChoice: { [Player]: number } = {}
local offered: { [Player]: { Option } } = {} -- opciones que el jugador tiene delante
local folder: Folder
local templates: Instance? = nil
local rng = Random.new()

local function hour(): number
	return ValleyClock.Hour()
end

local function playerRoot(player: Player): BasePart?
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function groundAt(x: number, y: number, z: number): Vector3
	local ignore: { Instance } = { folder }
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	return NPCRig.GroundAt(x, y, z, ignore)
end

local function placeGround(place: NPCConfig.Place): Vector3
	return groundAt(place.X, place.Y, place.Z)
end

local function nearestPlayerDistance(position: Vector3): number
	local best = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local root = playerRoot(player)
		if root then
			best = math.min(best, (root.Position - position).Magnitude)
		end
	end
	return best
end

-- Hasta terminar cierta misión, algunos habitantes tienen otra rutina y otros diálogos.
local function isBefore(npc: NPC, player: Player?): boolean
	local before = npc.Def.Before
	if not before then
		return false
	end
	local QuestService = Knit.GetService("QuestService")
	for _, other in ipairs(if player then { player } else Players:GetPlayers()) do
		if QuestService:IsDone(other, before.Quest) then
			return false
		end
	end
	return true
end

local function isQuestDone(id: string): boolean
	local QuestService = Knit.GetService("QuestService")
	for _, player in ipairs(Players:GetPlayers()) do
		if QuestService:IsDone(player, id) then
			return true
		end
	end
	return false
end

local function repertoireId(npc: NPC, player: Player): string
	local before = npc.Def.Before
	return if before and isBefore(npc, player) then before.Dialogue else npc.Def.Id
end

local function templateName(npc: NPC): string
	local cue = npc.Cue
	if cue and cue.Stage.Template then
		return cue.Stage.Template
	end
	local evening = npc.Def.Evening
	return if evening and WorldClock.IsWithin(hour(), evening.From, evening.To)
		then evening.Template
		else npc.Def.Template
end

-- Solo se sienta en su puesto; en una misión lejos de él, está de pie.
local function isSeated(npc: NPC): boolean
	return npc.Def.Pose == "Sit" and npc.PlaceId ~= nil and npc.PlaceId == npc.Def.Place
end

local function currentPosition(npc: NPC): Vector3
	local rig = npc.Rig
	if rig and NPCRig.IsAlive(rig) then
		if not isSeated(npc) then
			return rig.Root.Position - Vector3.new(0, NPCRig.StandHeight(rig), 0)
		end
	end
	return npc.Position
end

----------------------------------------------------------------
-- Cuerpo
----------------------------------------------------------------
local function poseAtRest(npc: NPC, rig: NPCRig.Rig)
	NPCRig.Place(rig, npc.Position, npc.Yaw)
	rig.Model:SetAttribute("Sentado", nil)
	if isSeated(npc) then
		-- Position es la superficie del asiento
		rig.Root.CFrame += Vector3.new(0, rig.Root.Size.Y / 2 - NPCRig.StandHeight(rig), 0)
		rig.Model:SetAttribute("Sentado", true)
		NPCRig.Play(rig, "sit")
	else
		NPCRig.Play(rig, "idle")
	end
end

local function sleep(npc: NPC)
	local rig = npc.Rig
	if rig then
		npc.Position = currentPosition(npc)
		npc.Rig = nil
		rig.Model:Destroy()
	end
end

local function isNear(npc: NPC, placeId: string): boolean
	local offset = currentPosition(npc) - ValleyPlaces.Spot(placeId)
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= SCENE_DISTANCE
end

-- ¿Se puede hablar ahora con él? En una misión, solo si le toca y ya está donde ocurre la escena.
local function canTalk(npc: NPC): boolean
	local cue = npc.Cue
	if not cue then
		return true
	elseif not cue.CanTalk then
		return false
	end
	return isNear(npc, cue.Stage.Place)
end

local function updatePrompt(npc: NPC)
	local rig = npc.Rig
	if rig then
		rig.Prompt.MaxActivationDistance = if npc.Order == "Follow"
			then NPCConfig.FollowTalkDistance
			else NPCConfig.TalkDistance
		local cue = npc.Cue
		rig.Prompt.Enabled = canTalk(npc)
		NPCRig.Carry(
			rig,
			cue ~= nil and cue.Stage.Net == true,
			cue ~= nil and cue.Stage.Jar == true,
			cue ~= nil and cue.Stage.Hat == true
		)
	end
end

local function wake(self: any, npc: NPC)
	local template = templateName(npc)
	local source = if templates then templates:FindFirstChild(template, true) else nil
	if not source or not source:IsA("Model") then
		return
	end
	local rig = NPCRig.Create(
		source,
		`NPC_{npc.Def.Id}`,
		npc.Def.DisplayName,
		folder,
		NPC_GROUP,
		if npc.Def.Idle then NPCConfig.Idles[npc.Def.Idle] else nil
	)
	if not rig then
		return
	end
	npc.Rig = rig
	npc.RigTemplate = template
	updatePrompt(npc)
	if not isSeated(npc) then
		npc.Position = groundAt(npc.Position.X, npc.Position.Y, npc.Position.Z)
	end
	poseAtRest(npc, rig)
	rig.Prompt.Triggered:Connect(function(player: Player)
		self:_startTalk(player, npc)
	end)
end

local function moveInstantly(npc: NPC, position: Vector3, yaw: number?)
	npc.Position = position
	npc.Yaw = yaw or npc.Yaw
	local rig = npc.Rig
	if rig then
		poseAtRest(npc, rig)
	end
end

local function setOrder(npc: NPC, order: Order, leader: Player?)
	npc.Order = order
	npc.OrderId += 1
	npc.Leader = leader
	npc.PlaceId = nil
	npc.StayUntil = 0
	npc.Busy = false
	updatePrompt(npc)
end

local function speak(player: Player, npc: NPC, text: string)
	local rig = npc.Rig
	if rig then
		Net.Get("NPCSpeak"):FireClient(player, rig.Model, text)
	end
end

local function pickText(list: { string }): string
	return list[rng:NextInteger(1, #list)]
end

----------------------------------------------------------------
-- Conversación
----------------------------------------------------------------
local function buildContext(player: Player, npc: NPC): DialogueMath.Context
	local profile = Knit.GetService("DataService"):GetProfile(player)
	local flags: { [string]: boolean } = { Following = npc.Order == "Follow" }
	if profile then
		flags.HasCrops = next(profile.PlantedCrops) ~= nil
		flags.Carrying = profile.CarryingCargo == true
		flags.MagicStarted = next(profile.MagicUpgrades) ~= nil
		flags.BridgeRepaired = next(profile.RepairedStructures) ~= nil
		flags.Cleared = next(profile.ClearedDebris) ~= nil
		local luna = profile.Quests.Luna_1
		for id, state in pairs(profile.Quests) do
			flags[id] = state.Done
		end
		flags.Servilleta = luna ~= nil and not luna.Done and luna.Counts.Servilleta ~= nil
	end
	return {
		Period = WorldClock.PeriodAt(hour()),
		Talks = if profile then profile.NPCTalks[npc.Def.Id] or 0 else 0,
		Flags = flags,
		Seen = if profile then profile.NPCSeen else {},
	}
end

local function nextPages(player: Player, npc: NPC, kind: "Greetings" | "Talk"): { string }
	local repId = repertoireId(npc, player)
	local rep = NPCDialogueConfig[repId]
	local lines = if kind == "Greetings" then rep.Greetings else rep.Talk
	local key = `{repId}_{kind}`
	local used = npc.UsedLines[key]
	if not used then
		used = {}
		npc.UsedLines[key] = used
	end
	local ctx = buildContext(player, npc)
	local index = DialogueMath.Pick(lines, ctx, used, npc.LastLine[key], rng:NextNumber())
	if not index then
		return { "…" }
	end
	npc.LastLine[key] = index
	local line = lines[index]
	if line.Once then
		local profile = Knit.GetService("DataService"):GetProfile(player)
		if profile then
			profile.NPCSeen[line.Once] = true
		end
	end
	return line.Pages
end

local function buildOptions(player: Player, npc: NPC): { Option }
	local options: { Option } = { { Id = "Talk", Label = "Conversar" } }
	local quest = Knit.GetService("QuestService"):GetOption(player, npc.Def.Id)
	if quest then
		table.insert(options, 1, quest)
	end
	for _, action in ipairs(npc.Def.Actions or {}) do
		table.insert(options, { Id = action.Id, Label = action.Label })
	end
	if npc.Def.Kind == "Companion" then
		if npc.Order == "Follow" then
			table.insert(options, { Id = "Stay", Label = "Vuelve a lo tuyo" })
		else
			table.insert(options, { Id = "Follow", Label = "Acompáñame" })
		end
		if npc.Order == "Water" then
			table.insert(options, { Id = "Stay", Label = "Deja el riego" })
		elseif npc.Area == "Farm" and #Knit.GetService("CropService"):GetThirstyCells(1) > 0 then
			table.insert(options, { Id = "Water", Label = "Riega los cultivos" })
		end
	end
	table.insert(options, { Id = "Bye", Label = "Adiós" })
	return options
end

-- replies: respuestas de una escena de misión; sin ellas, las opciones de siempre.
local function sendDialogue(player: Player, npc: NPC, pages: { string }, replies: { Option }?)
	local options = replies or buildOptions(player, npc)
	offered[player] = options
	Net.Get("NPCDialogue"):FireClient(player, {
		NPCId = npc.Def.Id,
		Name = npc.Def.DisplayName,
		Pages = pages,
		Options = options,
		IsScene = replies ~= nil,
	})
end

function NPCService:IsNear(id: string, placeId: string): boolean
	local npc = npcs[id]
	return npc ~= nil and isNear(npc, placeId)
end

function NPCService:_startTalk(player: Player, npc: NPC)
	local root = playerRoot(player)
	local rig = npc.Rig
	if
		not root
		or not rig
		or npc.TalkingTo
		or talking[player]
		or not canTalk(npc)
		or (root.Position - rig.Root.Position).Magnitude > NPCConfig.TalkDistance + 4
	then
		return
	end
	local DataService = Knit.GetService("DataService")
	local profile = DataService:GetProfile(player)
	if not profile then
		return
	end

	npc.TalkingTo = player
	talking[player] = npc
	npc.LastHello = os.clock()
	if not isSeated(npc) then
		NPCRig.Rest(rig)
		NPCRig.TurnTo(rig, root.Position - rig.Root.Position)
	end

	local id = npc.Def.Id
	local talks = profile.NPCTalks[id] or 0
	profile.NPCTalks[id] = talks + 1
	-- En una cita de misión ya se conocen: la presentación sobra
	if talks == 0 and not npc.Cue then
		sendDialogue(player, npc, NPCDialogueConfig[repertoireId(npc, player)].First)
		return
	end
	local scene = Knit.GetService("QuestService"):OpenPending(player, id)
	if scene then
		sendDialogue(player, npc, scene.Pages, scene.Replies)
	else
		sendDialogue(player, npc, nextPages(player, npc, "Greetings"))
	end
end

function NPCService:_endTalk(player: Player, farewell: string?)
	local npc = talking[player]
	if not npc then
		return
	end
	talking[player] = nil
	offered[player] = nil
	Knit.GetService("QuestService"):Close(player)
	npc.TalkingTo = nil
	npc.LastHello = os.clock()
	npc.StayUntil = math.max(npc.StayUntil, os.clock() + 3)
	Net.Get("NPCDialogue"):FireClient(player, { Close = true })
	if farewell then
		speak(player, npc, farewell)
	end
	local rig = npc.Rig
	if rig and npc.Def.Kind == "Fixed" and not isSeated(npc) then
		task.delay(2, function()
			if npc.Rig == rig and not npc.TalkingTo then
				local look = CFrame.Angles(0, math.rad(npc.Yaw), 0).LookVector
				NPCRig.TurnTo(rig, look)
			end
		end)
	end
end

function NPCService:_handleChoice(player: Player, rawId: unknown)
	local npc = talking[player]
	local now = os.clock()
	if not npc or typeof(rawId) ~= "string" or now - (lastChoice[player] or 0) < 0.15 then
		return
	end
	lastChoice[player] = now
	local valid = false
	for _, option in ipairs(offered[player] or {}) do
		valid = valid or option.Id == rawId
	end
	if not valid then
		return
	end

	local scene = Knit.GetService("QuestService"):Choose(player, npc.Def.Id, rawId)
	if scene then
		sendDialogue(player, npc, scene.Pages, scene.Replies)
		return
	end

	if rawId == "Talk" then
		sendDialogue(player, npc, nextPages(player, npc, "Talk"))
	elseif rawId == "Bye" then
		local farewell: string? = nil -- en una cita de misión la escena sigue: no se despide
		if npc.Order == "Follow" then
			farewell = "¡Vamos!"
		elseif not npc.Cue then
			farewell = pickText(NPCDialogueConfig[repertoireId(npc, player)].Bye)
		end
		self:_endTalk(player, farewell)
	elseif rawId == "Follow" then
		setOrder(npc, "Follow", player)
		self:_endTalk(player, "¡Voy contigo!")
	elseif rawId == "Stay" then
		setOrder(npc, "Routine", nil)
		self:_endTalk(player, "Entendido. Estaré por aquí.")
	elseif rawId == "Water" then
		setOrder(npc, "Water", player)
		self:_endTalk(player, "Yo me encargo del riego.")
	else
		for _, action in ipairs(npc.Def.Actions or {}) do
			if action.Id == rawId then
				self:_endTalk(player, nil)
				if action.ShopId then
					Knit.GetService("EconomyService"):_requestOpenShop(player, action.ShopId)
				elseif action.Id == "MagicTree" then
					Knit.GetService("MagicTreeService"):OpenForPlayer(player)
				end
				return
			end
		end
	end
end

----------------------------------------------------------------
-- Movimiento
----------------------------------------------------------------
-- Devuelve false si la orden cambió o no se pudo llegar. hold lo detiene mientras sea cierto.
local function walk(npc: NPC, target: Vector3, speed: number, hold: (() -> boolean)?): boolean
	local orderId = npc.OrderId
	local rig = npc.Rig
	if not rig then
		-- Sin cuerpo recorre el mismo camino a su paso; si el jugador se acerca, sigue ya con cuerpo
		local previous = npc.Position
		for _, point in ipairs(NPCRig.FindPath(previous, target) or {}) do
			local steps = math.max(1, math.ceil((point.Position - previous).Magnitude / 8))
			for step = 1, steps do
				task.wait((point.Position - previous).Magnitude / steps / speed)
				while hold and not npc.Rig and npc.OrderId == orderId and hold() do
					task.wait(0.3)
				end
				if npc.OrderId ~= orderId then
					return false
				elseif npc.Rig then
					return walk(npc, target, speed)
				end
				npc.Position = previous:Lerp(point.Position, step / steps)
			end
			previous = point.Position
		end
		task.wait(0.2)
		if npc.Rig then
			return walk(npc, target, speed)
		end
		npc.Position = target
		return npc.OrderId == orderId
	end
	local arrived = NPCRig.WalkTo(rig, target, speed, function()
		return npc.OrderId ~= orderId
	end, function()
		return npc.TalkingTo ~= nil or (hold ~= nil and hold())
	end)
	if npc.OrderId ~= orderId then
		return false
	end
	if npc.Rig ~= rig then
		return walk(npc, target, speed)
	end
	npc.Position = currentPosition(npc)
	return arrived
end

local function travelTo(npc: NPC, placeId: string): boolean
	local place = NPCConfig.Places[placeId]
	local speed = npc.Def.WalkSpeed or NPCConfig.DefaultWalkSpeed
	if place.Area ~= npc.Area then
		-- Por tramos: el camino completo es largo para una sola búsqueda de ruta
		local road: { WorldArea.RoadPoint } = {}
		for _, id in ipairs(NPCConfig.Road) do
			table.insert(road, { Id = id, X = NPCConfig.Places[id].X })
		end
		for _, id in ipairs(WorldArea.RoadBetween(road, currentPosition(npc).X, place.X)) do
			local point = NPCConfig.Places[id]
			if not walk(npc, placeGround(point), speed) then
				return false
			end
			npc.Area = point.Area
		end
	end
	return walk(npc, placeGround(place), speed)
end

-- Lugares que se suman a su rutina al terminar una misión.
local function withUnlocks(npc: NPC, block: NPCRoutine.Block): { string }
	local places = block.Places
	for _, unlock in ipairs(npc.Def.Unlocks or {}) do
		if unlock.From == block.From and isQuestDone(unlock.Quest) then
			places = table.clone(places)
			table.insert(places, unlock.Place)
		end
	end
	return places
end

local function routineOf(npc: NPC): { NPCRoutine.Block }
	local before = npc.Def.Before
	return if before and isBefore(npc) then before.Routine else npc.Def.Routine or {}
end

local function routineStep(npc: NPC)
	local block = NPCRoutine.BlockAt(routineOf(npc), hour())
	if not block or npc.TalkingTo or os.clock() < npc.LingerUntil then
		return
	end
	local here = npc.PlaceId
	local places = withUnlocks(npc, block)
	if here and table.find(places, here) and os.clock() < npc.StayUntil then
		return
	end
	local nextId = NPCRoutine.PickPlace(places, here, rng:NextNumber())
	if not nextId then
		return
	end
	local place = NPCConfig.Places[nextId]
	if npc.Hidden and not here then
		-- Se esfumó en una escena: reaparece ya en su sitio
		npc.Area = place.Area
		npc.Position = placeGround(place)
		npc.PlaceId = nextId
		npc.Yaw = place.Yaw or npc.Yaw
		npc.Hidden = place.Inside == true
	elseif nextId ~= here then
		npc.Hidden = false
		npc.PlaceId = nil
		local orderId = npc.OrderId
		if not travelTo(npc, nextId) then
			if npc.OrderId ~= orderId then
				return
			end
			-- Camino cortado (una cerca, un mueble): aparece en su destino solo si nadie mira
			local target = placeGround(place)
			if
				nearestPlayerDistance(currentPosition(npc)) < 60
				or nearestPlayerDistance(target) < 60
			then
				npc.StayUntil = 0
				task.wait(4)
				return
			end
			sleep(npc)
			npc.Area = place.Area
			npc.Position = target
		end
		npc.PlaceId = nextId
		npc.Yaw = place.Yaw or rng:NextInteger(0, 359)
		local rig = npc.Rig
		if rig and not npc.TalkingTo then
			NPCRig.TurnTo(rig, CFrame.Angles(0, math.rad(npc.Yaw), 0).LookVector)
		end
		if place.Inside then
			npc.Hidden = true
			sleep(npc)
		end
	end
	npc.StayUntil = os.clock() + NPCRoutine.StaySeconds(block, rng:NextNumber())
end

local function appearNextTo(npc: NPC, root: BasePart)
	local side = root.CFrame:PointToWorldSpace(Vector3.new(4, 0, 4))
	npc.Area = WorldArea.AreaAt(side.X, WorldAreaConfig.TownEdgeX)
	moveInstantly(npc, groundAt(side.X, root.Position.Y, side.Z), nil)
end

local function followStep(npc: NPC)
	local leader = npc.Leader
	local root = if leader and leader.Parent then playerRoot(leader) else nil
	if not leader or not leader.Parent then
		setOrder(npc, "Routine", nil)
		return
	end
	local rig = npc.Rig
	if not root or npc.TalkingTo then
		return
	end
	if not rig then
		appearNextTo(npc, root) -- el siguiente repaso le da cuerpo
		return
	end

	local orderId = npc.OrderId
	local lastProgress = os.clock()
	local lastPosition = rig.Root.Position
	while npc.OrderId == orderId and npc.Rig == rig and not npc.TalkingTo do
		root = playerRoot(leader)
		if not root then
			break
		end
		local delta = root.Position - rig.Root.Position
		local distance = delta.Magnitude
		if distance > NPCConfig.FollowCatchUpDistance then
			appearNextTo(npc, root)
			lastProgress = os.clock()
		elseif distance <= NPCConfig.FollowNear then
			if not rig.Root.Anchored then
				NPCRig.Rest(rig)
				NPCRig.TurnTo(rig, delta)
			end
			lastProgress = os.clock()
		elseif distance > NPCConfig.FollowNear + 3 or not rig.Root.Anchored then
			if (rig.Root.Position - lastPosition).Magnitude > 1 then
				lastPosition = rig.Root.Position
				lastProgress = os.clock()
			end
			if os.clock() - lastProgress > 1.5 then
				-- Algo estorba en línea recta: rodearlo; si no hay camino, reaparecer al lado
				local goal = root.Position
				local ok = NPCRig.WalkTo(
					rig,
					groundAt(goal.X, goal.Y, goal.Z),
					NPCConfig.FollowSpeed,
					function()
						return npc.OrderId ~= orderId
							or not leader.Parent
							or (root :: BasePart).Parent == nil
							or ((root :: BasePart).Position - goal).Magnitude > 14
					end,
					function()
						return npc.TalkingTo ~= nil
					end
				)
				if
					not ok
					and npc.OrderId == orderId
					and root.Parent
					and (root.Position - goal).Magnitude <= 14
				then
					appearNextTo(npc, root)
				end
				lastProgress = os.clock()
			else
				local speed = if distance > 16
					then NPCConfig.FollowSpeed
					else NPCConfig.DefaultWalkSpeed + 3
				NPCRig.StepTowards(rig, root.Position, speed)
			end
		end
		npc.Position = currentPosition(npc)
		npc.Area = WorldArea.AreaAt(npc.Position.X, WorldAreaConfig.TownEdgeX)
		task.wait(0.15)
	end
	if npc.Rig == rig and not rig.Root.Anchored then
		NPCRig.Rest(rig)
	end
end

local function waterStep(npc: NPC)
	local player = npc.Leader
	if not player or not player.Parent then
		setOrder(npc, "Routine", nil)
		return
	end
	local CropService = Knit.GetService("CropService")
	local orderId = npc.OrderId
	local watered = 0
	local cells = NPCConfig.WaterTaskCells
	if npc.Def.Id == "Lucas" and isQuestDone("Lucas_1") then
		cells = NPCConfig.WaterTaskCellsSettled
	end
	for _, cell in ipairs(CropService:GetThirstyCells(cells)) do
		-- Se acerca por el lado en el que está y riega desde el borde
		local away = currentPosition(npc) - cell.Position
		local flat = Vector3.new(away.X, 0, away.Z)
		local offset = if flat.Magnitude > 0.1 then flat.Unit * 6 else Vector3.new(6, 0, 0)
		local spot = cell.Position + offset
		local arrived = walk(npc, groundAt(spot.X, spot.Y, spot.Z), NPCConfig.DefaultWalkSpeed + 2)
		if npc.OrderId ~= orderId then
			return
		end
		if arrived then
			local rig = npc.Rig
			if rig then
				NPCRig.TurnTo(rig, cell.Position - rig.Root.Position)
			end
			task.wait(NPCConfig.WaterTaskSeconds)
			while npc.TalkingTo do
				task.wait(0.2)
			end
			if npc.OrderId ~= orderId or not player.Parent then
				return
			end
			if CropService:WaterAsCompanion(player, cell.Key, cell.Position) then
				watered += 1
			end
		end
	end
	setOrder(npc, "Routine", nil)
	speak(
		player,
		npc,
		if watered > 0 then "¡Listo! Ya está todo regado." else "No pude llegar a los cultivos."
	)
	npc.StayUntil = os.clock() + 5
end

----------------------------------------------------------------
-- Actuaciones de misión (QuestMath.Stage)
----------------------------------------------------------------
local function refreshCue(npc: NPC)
	local cue: Cue? = Knit.GetService("QuestService"):GetCue(npc.Def.Id)
	local current = npc.Cue
	if (if cue then cue.Key else nil) == (if current then current.Key else nil) then
		if cue and current then
			npc.Cue = cue
			if cue.CanTalk ~= current.CanTalk then
				updatePrompt(npc)
			end
		end
		return
	end
	npc.Cue = cue
	local home = npc.Def.Place
	local isHome = home ~= nil and npc.PlaceId == home
	if cue then
		setOrder(npc, "Stage", cue.Player)
	elseif npc.Order == "Stage" then -- la misión pudo pedirle ya que acompañe al jugador
		setOrder(npc, "Routine", nil)
		npc.LingerUntil = if npc.Hidden then 0 else os.clock() + LINGER_SECONDS
	else
		updatePrompt(npc)
	end
	if isHome and (not cue or cue.Stage.Place == home) then
		npc.PlaceId = home -- la escena es en su puesto: ni se levanta
	end
end

local function stageSpot(placeId: string): (Vector3, number)
	local spot, yaw = ValleyPlaces.Spot(placeId)
	return groundAt(spot.X, spot.Y, spot.Z), yaw or 0
end

local function appearAt(npc: NPC, placeId: string)
	local ground, yaw = stageSpot(placeId)
	npc.Area = NPCConfig.Places[placeId].Area
	npc.PlaceId = if placeId == npc.Def.Place then placeId else nil
	moveInstantly(npc, ground, yaw)
	npc.Hidden = false
end

-- Los que atienden un puesto vuelven a él al terminar una escena en otro sitio.
local function homeStep(npc: NPC)
	local home = npc.Def.Place
	if not home or npc.PlaceId == home or npc.TalkingTo or os.clock() < npc.LingerUntil then
		return
	end
	local target = stageSpot(home)
	local here = currentPosition(npc)
	if nearestPlayerDistance(here) > STAGE_NEAR and nearestPlayerDistance(target) > STAGE_NEAR then
		sleep(npc)
		appearAt(npc, home)
	elseif npc.Def.Pose ~= "Sit" and (here - target).Magnitude < 260 then
		local orderId = npc.OrderId
		local arrived = walk(npc, target, npc.Def.WalkSpeed or NPCConfig.DefaultWalkSpeed)
		if npc.OrderId == orderId and arrived then
			npc.PlaceId = home
			npc.Yaw = NPCConfig.Places[home].Yaw or 0
			local rig = npc.Rig
			if rig then
				NPCRig.TurnTo(rig, CFrame.Angles(0, math.rad(npc.Yaw), 0).LookVector)
			end
		end
	end
end

-- Lleva al habitante a su sitio: andando si alguien puede verlo; si no, aparece allí o cerca.
local function reachStage(npc: NPC, stage: QuestMath.Stage): boolean
	local orderId = npc.OrderId
	local target, yaw = stageSpot(stage.Place)
	local here = currentPosition(npc)
	if not npc.Hidden and (npc.PlaceId == stage.Place or (here - target).Magnitude < 4) then
		return true
	end
	local seenLeaving = not npc.Hidden and nearestPlayerDistance(here) <= STAGE_NEAR
	if not seenLeaving then
		if nearestPlayerDistance(target) > STAGE_NEAR or not stage.From then
			appearAt(npc, stage.Place)
			return true
		end
		if npc.Hidden or (here - target).Magnitude > 110 then
			appearAt(npc, stage.From)
		end
	end
	npc.Area = NPCConfig.Places[stage.Place].Area
	if seenLeaving and (here - target).Magnitude > 110 then
		-- Sale andando, pero en cuanto nadie la vea deja de caminar y aparece en su sitio
		task.spawn(function()
			while npc.OrderId == orderId and (currentPosition(npc) - target).Magnitude > 20 do
				if nearestPlayerDistance(currentPosition(npc)) > STAGE_NEAR then
					npc.OrderId += 1
					return
				end
				task.wait(0.5)
			end
		end)
	end
	local arrived = walk(npc, target, npc.Def.WalkSpeed or NPCConfig.DefaultWalkSpeed)
	if npc.OrderId ~= orderId then
		return false
	end
	npc.Yaw = yaw
	local rig = npc.Rig
	if not arrived then
		moveInstantly(npc, target, yaw)
	elseif rig and not npc.TalkingTo then
		NPCRig.TurnTo(rig, CFrame.Angles(0, math.rad(yaw), 0).LookVector)
	end
	return true
end

local function meetStep(npc: NPC, cue: Cue)
	local rig = npc.Rig
	local root = playerRoot(cue.Player)
	if
		not rig
		or not root
		or (root.Position - rig.Root.Position).Magnitude > MEET_DISTANCE
		or talking[cue.Player]
	then
		return
	end
	local orderId = npc.OrderId
	npc.Busy = true
	NPCRig.TurnTo(rig, root.Position - rig.Root.Position)
	for _, beat in ipairs(cue.Stage.Beats or {}) do
		if beat.To then
			walk(npc, (stageSpot(beat.To)), beat.Speed or NPCConfig.DefaultWalkSpeed)
		end
		if beat.Say then
			speak(cue.Player, npc, beat.Say)
		end
		task.wait(beat.Wait or 0)
		if npc.OrderId ~= orderId then
			return
		end
	end
	npc.Busy = false
	npc.Hidden = true
	sleep(npc)
	Knit.GetService("QuestService"):RecordEvent(cue.Player, cue.Stage.Event or "")
	refreshCue(npc)
end

local function leadStep(npc: NPC, cue: Cue)
	local stage, player = cue.Stage, cue.Player
	local orderId = npc.OrderId
	local target, yaw = stageSpot(stage.Place)
	local function playerDistance(): number
		local root = playerRoot(player)
		return if root then (root.Position - currentPosition(npc)).Magnitude else math.huge
	end

	if (currentPosition(npc) - target).Magnitude < 6 then
		if playerDistance() < LEAD_WAIT then
			Knit.GetService("QuestService"):RecordEvent(player, stage.Event or "")
			refreshCue(npc)
		end
		return
	end
	local from = stage.From
	if from and (npc.Hidden or playerDistance() > STAGE_NEAR) then
		if (currentPosition(npc) - stageSpot(from)).Magnitude > 6 then
			appearAt(npc, from)
		end
		return -- espera al jugador en la salida
	end
	if playerDistance() > LEAD_WAIT then
		return
	end

	if stage.Say and (not from or (currentPosition(npc) - stageSpot(from)).Magnitude < 12) then
		speak(player, npc, stage.Say)
		task.wait(1.5)
	end
	local waiting = false
	local arrived = walk(npc, target, npc.Def.WalkSpeed or NPCConfig.DefaultWalkSpeed, function()
		local distance = playerDistance()
		local wait = distance > (if waiting then LEAD_RESUME else LEAD_WAIT)
		if wait and not waiting then
			local root = playerRoot(player)
			local rig = npc.Rig
			if rig and root then
				NPCRig.Rest(rig)
				NPCRig.TurnTo(rig, root.Position - rig.Root.Position)
			end
			if stage.WaitSay then
				speak(player, npc, stage.WaitSay)
			end
		end
		waiting = wait
		return wait
	end)
	if npc.OrderId ~= orderId then
		return
	end
	if not arrived then
		local root = playerRoot(player)
		if root and (root.Position - target).Magnitude < 40 then
			appearAt(npc, stage.Place) -- el jugador llegó por su cuenta y a ella algo le estorba
		end
		task.wait(1)
	else
		npc.Yaw = yaw
		local rig = npc.Rig
		if rig then
			NPCRig.TurnTo(rig, CFrame.Angles(0, math.rad(yaw), 0).LookVector)
		end
	end
end

local function stageStep(npc: NPC)
	local cue = npc.Cue
	if not cue or npc.TalkingTo or not cue.Player.Parent then
		return
	end
	if cue.Stage.Kind == "Lead" then
		leadStep(npc, cue)
	elseif reachStage(npc, cue.Stage) and cue.Stage.Kind == "Meet" then
		meetStep(npc, cue)
	end
end

local function think(npc: NPC)
	while true do
		local ok, err = pcall(function()
			if npc.Order == "Follow" then
				followStep(npc)
			elseif npc.Order == "Water" then
				waterStep(npc)
			elseif npc.Order == "Stage" then
				stageStep(npc)
			elseif npc.Def.Kind == "Fixed" then
				homeStep(npc)
			else
				routineStep(npc)
			end
		end)
		if not ok then
			warn(`[MyLittleFarm][NPCService] {npc.Def.Id}: {tostring(err)}`)
			task.wait(3)
		end
		task.wait(0.4)
	end
end

-- Una misión pide que el compañero vaya con el jugador.
function NPCService:Accompany(player: Player, id: string)
	local npc = npcs[id]
	if npc and player.Parent and npc.Order ~= "Follow" then
		npc.Hidden = false
		setOrder(npc, "Follow", player)
	end
end

-- El cliente solo ve a los que tienen cuerpo: el marcador de misión usa esta posición.
local function sharePosition(npc: NPC)
	local name = `Pos_{npc.Def.Id}`
	local shared = folder:GetAttribute(name)
	if npc.Hidden then
		if shared then
			folder:SetAttribute(name, nil)
		end
		return
	end
	local position = currentPosition(npc)
	if typeof(shared) ~= "Vector3" or (shared - position).Magnitude > 6 then
		folder:SetAttribute(name, position)
	end
end

----------------------------------------------------------------
-- Repaso general: quién tiene cuerpo, saludos y conversaciones abandonadas
----------------------------------------------------------------
function NPCService:_review()
	local near: { { NPC: NPC, Distance: number } } = {}
	for _, npc in pairs(npcs) do
		if npc.Def.SleepsWithForest then
			npc.Hidden = not Knit.GetService("QuestService"):IsForestAwake()
		end
		refreshCue(npc)
		if npc.Rig then
			npc.Rig.Prompt.Enabled = canTalk(npc)
		end
		sharePosition(npc)
		local distance = nearestPlayerDistance(currentPosition(npc))
		if npc.Order == "Follow" or npc.TalkingTo or npc.Busy then
			distance = 0
		elseif
			npc.Rig
			and npc.RigTemplate ~= templateName(npc)
			and (npc.Cue or distance > STAGE_NEAR)
		then
			sleep(npc) -- vuelve en este mismo repaso con la otra ropa
		end
		local limit = if npc.Rig then NPCConfig.SleepDistance else NPCConfig.WakeDistance
		if not npc.Hidden and distance <= limit then
			table.insert(near, { NPC = npc, Distance = distance })
		else
			sleep(npc)
		end
	end
	-- Quien actúa en una misión va primero, y en una escena con mucha gente caben todos
	local staged = 0
	for _, entry in ipairs(near) do
		staged += if entry.NPC.Cue then 1 else 0
	end
	table.sort(near, function(a, b)
		local aStaged, bStaged = a.NPC.Cue ~= nil, b.NPC.Cue ~= nil
		if aStaged ~= bStaged then
			return aStaged
		end
		return a.Distance < b.Distance
	end)
	local limit = math.max(NPCConfig.MaxAwake, staged)
	for index, entry in ipairs(near) do
		if index > limit then
			sleep(entry.NPC)
		elseif not entry.NPC.Rig then
			wake(self, entry.NPC)
		end
	end

	for player, npc in pairs(talking) do
		local root = playerRoot(player)
		if
			not root
			or (root.Position - currentPosition(npc)).Magnitude > NPCConfig.LeaveDistance
		then
			self:_endTalk(player, nil)
		end
	end

	local now = os.clock()
	for _, player in ipairs(Players:GetPlayers()) do
		local root = playerRoot(player)
		if root and not talking[player] then
			for _, entry in ipairs(near) do
				local npc = entry.NPC
				local rig = npc.Rig
				if rig and npc.Order == "Routine" then
					local distance = (root.Position - rig.Root.Position).Magnitude
					if distance > NPCConfig.GreetDistance * 1.6 then
						npc.HelloArmed = true
					elseif
						distance <= NPCConfig.GreetDistance
						and npc.HelloArmed
						and now - npc.LastHello > NPCConfig.GreetCooldownSeconds
					then
						npc.HelloArmed = false
						npc.LastHello = now
						speak(
							player,
							npc,
							pickText(NPCDialogueConfig[repertoireId(npc, player)].Hello)
						)
						NPCRig.Wave(rig)
						break -- de uno en uno
					end
				end
			end
		end
	end
end

local function setupCollisionGroups()
	PhysicsService:RegisterCollisionGroup(NPC_GROUP)
	PhysicsService:RegisterCollisionGroup(PLAYER_GROUP)
	PhysicsService:CollisionGroupSetCollidable(NPC_GROUP, NPC_GROUP, false)
	PhysicsService:CollisionGroupSetCollidable(NPC_GROUP, PLAYER_GROUP, false)

	local function onCharacter(char: Model)
		local function apply(inst: Instance)
			if inst:IsA("BasePart") then
				inst.CollisionGroup = PLAYER_GROUP
			end
		end
		char.DescendantAdded:Connect(apply)
		for _, desc in ipairs(char:GetDescendants()) do
			apply(desc)
		end
	end
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(onCharacter)
		if player.Character then
			onCharacter(player.Character)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in ipairs(Players:GetPlayers()) do
		onPlayer(player)
	end
end

-- Las figuras inmóviles del mapa solo sirven para ver el pueblo en Edit.
local function removeStaticFigures()
	local town = Workspace:FindFirstChild("Pueblo_Central")
	local merchants = if town then town:FindFirstChild("ComerciantesNPC") else nil
	if merchants then
		merchants:Destroy()
	end
	local vegetation = Workspace:FindFirstChild("Parcela_Capa3_Vegetacion")
	local flora = if vegetation then vegetation:FindFirstChild("NPC_Flora_1", true) else nil
	if flora then
		flora:Destroy()
	end
end

function NPCService:KnitStart()
	templates = ServerStorage:FindFirstChild("NPC_Modelos")
	if not templates then
		warn("[MyLittleFarm][NPCService] Falta NPC_Modelos: los habitantes no aparecerán")
		return
	end

	folder = Instance.new("Folder")
	folder.Name = "HabitantesNPC"
	folder.Parent = Workspace
	setupCollisionGroups()
	removeStaticFigures()

	local now = hour()
	for _, id in ipairs(NPCConfig.Order) do
		local def = NPCConfig.Get(id)
		if def and def.Enabled then
			local routine = if def.Before then def.Before.Routine else def.Routine
			local block = if routine then NPCRoutine.BlockAt(routine, now) else nil
			local placeId = def.Place or (if block then block.Places[1] else nil)
			local place = if placeId then NPCConfig.Places[placeId] else nil
			if place then
				local npc: NPC = {
					Def = def,
					Rig = nil,
					Position = placeGround(place),
					Yaw = place.Yaw or 0,
					Area = place.Area,
					PlaceId = placeId,
					StayUntil = os.clock() + rng:NextInteger(5, 20),
					Hidden = place.Inside == true,
					Order = "Routine",
					OrderId = 0,
					Leader = nil,
					TalkingTo = nil,
					UsedLines = {},
					LastLine = {},
					LastHello = -math.huge,
					HelloArmed = true,
					Cue = nil,
					Busy = false,
					LingerUntil = 0,
					RigTemplate = nil,
				}
				npcs[id] = npc
				task.spawn(think, npc)
			end
		end
	end

	Net.Get("NPCChoice").OnServerEvent:Connect(function(player: Player, id: unknown)
		self:_handleChoice(player, id)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		self:_endTalk(player, nil)
		lastChoice[player] = nil
	end)

	task.spawn(function()
		while true do
			Workspace:SetAttribute("HoraValle", hour())
			local ok, err = pcall(function()
				self:_review()
			end)
			if not ok then
				warn(`[MyLittleFarm][NPCService] Repaso: {tostring(err)}`)
			end
			task.wait(0.4)
		end
	end)
end

return NPCService

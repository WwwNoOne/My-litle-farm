--!strict
-- Avance de las misiones (lógica pura, testeable en Lune). Los textos y objetivos están en QuestConfig.
-- "Own" y "Cargo" miran lo que el jugador tiene ahora, así cuenta lo que ya había reunido.
-- "Sell" suma lo vendido desde que aceptó. "Talk" solo se cumple eligiendo una respuesta.
-- "Event" lo anota el servidor (un encuentro, una pista). "Repair" mira si la estructura ya está reparada.
-- "Visit" se anota al llegar a Place. "Clear" cuenta obstáculos ya retirados. "Upgrade", mejoras del árbol.
-- Una página que empieza por "@Lucas " la dice Lucas, aunque la conversación sea con otra persona.
-- Un paso puede esperar días (WaitDays) y tener horario (Hours): fuera de él, la cita se repite otra noche.

local WorldClock = require("./WorldClock")

export type Goal = {
	Kind: string, -- "Own" | "Cargo" | "Sell" | "Talk" | "Event" | "Repair" | "Visit" | "Clear" | "Upgrade"
	Label: string,
	Amount: number,
	Items: { string }?, -- nil = cualquier producto; en Clear, nombres de obstáculos
	NPC: string?, -- con quién hablar; en los demás, a quién señala el marcador
	Event: string?, -- Event y Visit
	Structure: string?, -- solo Repair
	Structures: { string }?, -- solo Repair: vale cualquiera de estas
	Place: string?, -- lugar de NPCConfig.Places que señala el marcador
}

export type Take = { Items: { string }, Amount: number, CargoFirst: boolean? }

export type Reply = {
	Label: string,
	Pages: { string },
	Take: Take?,
	Decline: boolean?, -- solo en la propuesta: no acepta la misión
}

export type Scene = {
	Pages: { string },
	Choice: string?, -- nombre con el que se guarda la respuesta elegida
	-- Recuerda una respuesta anterior, de esta misión o de otra (Quest)
	Recall: { Choice: string, Quest: string?, Pages: { [number]: { string } } }?,
	Guest: { Quest: string, Pages: { string } }?, -- páginas finales si ya terminó esa misión
	Take: Take?,
	Replies: { Reply },
}

-- Actuación de un habitante durante el paso. Todos los lugares son de NPCConfig.Places.
export type Beat = { Say: string?, Wait: number?, To: string?, Speed: number? }
export type Stage = {
	NPC: string,
	Kind: string, -- "Wait" espera en Place | "Meet" huye al ver al jugador | "Lead" guía hasta Place
	Place: string,
	From: string?, -- de dónde llega si el jugador ya está en Place
	Event: string?, -- lo que se anota al terminar (Meet y Lead)
	Net: boolean?, -- lleva su red a la espalda
	Jar: boolean?, -- lleva el frasco con luz en la mano
	Hat: boolean?, -- lleva un sombrero de paja
	Beats: { Beat }?, -- Meet
	Template: string?, -- otro atuendo durante la actuación
	Needs: string?, -- solo acude si el jugador terminó esa misión
	Say: string?, -- Lead: al salir
	WaitSay: string?, -- Lead: si el jugador se queda atrás
}

export type Step = {
	Hint: string,
	RestHint: string?, -- pista mientras corren los días de espera
	WaitDays: number?, -- días desde el paso anterior
	Hours: { number }?, -- { desde, hasta }; puede cruzar la medianoche
	Secret: number?, -- días en los que el diario no dice nada
	Quiet: boolean?, -- el diario da la pista, sin objetivo ni marcador
	Stage: Stage?,
	With: { Stage }?, -- otros habitantes en la misma escena (solo "Wait")
	Goals: { Goal },
	Scene: Scene?, -- obligatoria si hay un objetivo Talk
	Chain: boolean?, -- al responder sigue la escena del paso siguiente, sin cerrar la conversación
	SkipWhen: Goal?, -- el jugador se adelantó: el paso ya no hace falta
	Follow: string?, -- compañero que se une al empezar el paso
	GiftSeed: string?, -- semilla que se regala si no tiene cómo cumplirlo
}

export type Reward = {
	Coins: number,
	Gems: number, -- para la casa
	Keepsakes: { [string]: number },
	Items: { [string]: number }?, -- también Wood y Stone
	Seeds: { [string]: number }?,
	Text: string,
}

export type Quest = {
	Id: string,
	Title: string,
	Giver: string,
	Summary: string,
	Day: number, -- día más temprano (docs/NPC_TIMELINE.md)
	Hours: { number }?, -- la misión aparece dentro de este horario
	Requires: { Cleared: number?, Quests: { string }? },
	Offer: Scene?, -- sin propuesta, la misión empieza sola con un encuentro
	Steps: { Step },
	Reward: Reward,
}

-- Objeto del mapa que solo ve quien tiene la misión. Están en QuestConfig.Props.
export type Prop = {
	Id: string, -- modelo final opcional en ReplicatedStorage.Assets.Quests/<Id>
	Quest: string,
	AfterStep: number?, -- aparece al superar este paso y se queda (con ToStep, hasta ese paso)
	Step: number?, -- solo se ve durante este paso y en su horario; si se mira, hasta mirarlo
	ToStep: number?, -- con Step: sigue a la vista hasta este paso
	Choice: { Name: string, Reply: number }?, -- solo si el jugador eligió esa respuesta
	Position: { number }?, -- centro de la base
	Yaw: number?, -- con Position: giro en grados
	Anchor: string?, -- en lugar de Position: marco que publica el servidor (Ancla_<Lugar>)
	Offset: { number }?, -- respecto al ancla: derecha, arriba, hacia fuera
	Event: string?, -- se puede mirar: anota esto y muestra Note (con AfterStep, solo la muestra)
	Action: string?,
	Note: { Title: string, Pages: { string } }?,
	Size: { number },
	Color: { number },
	Label: string?,
	Glow: boolean?, -- con luz propia
}

export type State = {
	Step: number,
	Done: boolean,
	Counts: { [string]: number },
	Choices: { [string]: number },
	Opened: number, -- día en que apareció
	StepDay: number, -- día en que empezó el paso actual
	DoneDay: number,
}

export type States = { [string]: State }

export type Snapshot = {
	Inventory: { [string]: number },
	Cargo: { [string]: number },
	Cleared: number,
	ClearedIds: { [string]: boolean },
	Repaired: { [string]: boolean },
	Upgrades: number,
	Day: number,
	Hour: number,
}

local QuestMath = {}

-- Lo que las misiones miran de una partida. Madera y piedra cuentan como un producto más.
function QuestMath.SnapshotOf(profile: any, hour: number): Snapshot
	local inventory = table.clone(profile.Inventory or {})
	inventory.Wood = profile.Wood or 0
	inventory.Stone = profile.Stone or 0
	local upgrades = 0
	for _, level in pairs(profile.MagicUpgrades or {}) do
		upgrades += level
	end
	return {
		Inventory = inventory,
		Cargo = profile.Cargo or {},
		Cleared = QuestMath.CountTrue(profile.ClearedDebris or {}),
		ClearedIds = profile.ClearedDebris or {},
		Repaired = profile.RepairedStructures or {},
		Upgrades = upgrades,
		Day = profile.Day or 1,
		Hour = hour,
	}
end

-- Quién dice la página y su texto.
function QuestMath.SplitPage(page: string): (string?, string)
	local speaker, text = string.match(page, "^@(%a+) (.+)$")
	if speaker and text then
		return speaker, text
	end
	return nil, page
end

function QuestMath.NewState(day: number?, opened: number?): State
	return {
		Step = 1,
		Done = false,
		Counts = {},
		Choices = {},
		Opened = opened or day or 0,
		StepDay = day or 0,
		DoneDay = 0,
	}
end

local function isResting(step: Step, state: State, snapshot: Snapshot): boolean
	return snapshot.Day < state.StepDay + (step.WaitDays or 0)
end

-- Ya pasaron los días de espera y es su hora.
function QuestMath.IsOpen(step: Step, state: State, snapshot: Snapshot): boolean
	local hours = step.Hours
	return not isResting(step, state, snapshot)
		and (not hours or WorldClock.IsWithin(snapshot.Hour, hours[1], hours[2]))
end

-- Qué enseña el diario: "Hidden" nada, "Quiet" solo una pista, "Active" los objetivos.
function QuestMath.Visibility(step: Step, state: State, snapshot: Snapshot): string
	if step.Secret and snapshot.Day < state.StepDay + step.Secret then
		return "Hidden"
	elseif step.Quiet or isResting(step, state, snapshot) then
		return "Quiet"
	end
	return "Active"
end

local function countItems(bag: { [string]: number }, items: { string }?): number
	local total = 0
	if items then
		for _, id in ipairs(items) do
			total += bag[id] or 0
		end
	else
		for _, qty in pairs(bag) do
			total += qty
		end
	end
	return total
end

function QuestMath.Progress(goal: Goal, state: State, snapshot: Snapshot): number
	local value = 0
	if goal.Kind == "Own" then
		value = countItems(snapshot.Inventory, goal.Items) + countItems(snapshot.Cargo, goal.Items)
	elseif goal.Kind == "Cargo" then
		value = countItems(snapshot.Cargo, goal.Items)
	elseif goal.Kind == "Sell" then
		value = state.Counts.Sell or 0
	elseif goal.Kind == "Event" or goal.Kind == "Visit" then
		value = state.Counts[goal.Event or ""] or 0
	elseif goal.Kind == "Repair" then
		for _, id in ipairs(goal.Structures or { goal.Structure or "" }) do
			if snapshot.Repaired[id] then
				value = goal.Amount
			end
		end
	elseif goal.Kind == "Clear" then
		for _, id in ipairs(goal.Items or {}) do
			value += if snapshot.ClearedIds[id] then 1 else 0
		end
	elseif goal.Kind == "Upgrade" then
		value = snapshot.Upgrades
	end
	return math.clamp(value, 0, goal.Amount)
end

function QuestMath.IsMet(goal: Goal, state: State, snapshot: Snapshot): boolean
	return goal.Kind ~= "Talk" and QuestMath.Progress(goal, state, snapshot) >= goal.Amount
end

-- Con quién hay que hablar ahora; nil si antes falta cumplir otro objetivo del paso.
function QuestMath.TalkTarget(quest: Quest, state: State, snapshot: Snapshot): string?
	local step = quest.Steps[state.Step]
	if state.Done or not step or not QuestMath.IsOpen(step, state, snapshot) then
		return nil
	end
	local target: string? = nil
	for _, goal in ipairs(step.Goals) do
		if goal.Kind == "Talk" then
			target = goal.NPC
		elseif not QuestMath.IsMet(goal, state, snapshot) then
			return nil
		end
	end
	return target
end

-- Pasa los pasos ya cumplidos que no terminan en conversación. Devuelve los pasos en los que entra.
function QuestMath.Settle(quest: Quest, state: State, snapshot: Snapshot): { number }
	local entered: { number } = {}
	while not state.Done do
		local step = quest.Steps[state.Step]
		if not step or state.Step >= #quest.Steps then
			break -- el último paso siempre es una conversación
		end
		local complete = true
		for _, goal in ipairs(step.Goals) do
			complete = complete and QuestMath.IsMet(goal, state, snapshot)
		end
		if step.SkipWhen and QuestMath.IsMet(step.SkipWhen, state, snapshot) then
			complete = true
		end
		if not complete then
			break
		end
		state.Step += 1
		state.StepDay = snapshot.Day
		table.insert(entered, state.Step)
	end
	return entered
end

-- El jugador respondió en la escena del paso actual. Devuelve true si la misión termina.
function QuestMath.CompleteTalk(
	quest: Quest,
	state: State,
	replyIndex: number,
	day: number?
): boolean
	local step = quest.Steps[state.Step]
	if state.Done or not step or not step.Scene then
		return false
	end
	if step.Scene.Choice then
		state.Choices[step.Scene.Choice] = replyIndex
	end
	if state.Step >= #quest.Steps then
		state.Done = true
		state.DoneDay = day or 0
	else
		state.Step += 1
		state.StepDay = day or 0
	end
	return state.Done
end

function QuestMath.IsAvailable(quest: Quest, states: States, snapshot: Snapshot): boolean
	if states[quest.Id] then
		return false
	end
	if snapshot.Cleared < (quest.Requires.Cleared or 0) then
		return false
	end
	for _, id in ipairs(quest.Requires.Quests or {}) do
		local state = states[id]
		if not state or not state.Done then
			return false
		end
	end
	return true
end

-- Páginas de una escena, con el recuerdo de lo que el jugador respondió antes y las del invitado.
function QuestMath.ScenePages(scene: Scene, state: State?, states: States?): { string }
	local recall = scene.Recall
	local source = if recall and recall.Quest
		then (if states then states[recall.Quest] else nil)
		else state
	local chosen = if recall and source then source.Choices[recall.Choice] else nil
	local before = if recall and chosen then recall.Pages[chosen] else nil
	local pages = if before then table.clone(before) else {}
	table.move(scene.Pages, 1, #scene.Pages, #pages + 1, pages)
	local guest = scene.Guest
	if guest and QuestMath.IsDone(states, guest.Quest) then
		table.move(guest.Pages, 1, #guest.Pages, #pages + 1, pages)
	end
	return pages
end

function QuestMath.IsDone(states: States?, id: string): boolean
	local state = if states then states[id] else nil
	return state ~= nil and state.Done
end

-- Lo que ese habitante hace en el paso; nil si no actúa o es un invitado que aún no puede venir.
function QuestMath.FindStage(step: Step, npcId: string, states: States): Stage?
	local found = if step.Stage and step.Stage.NPC == npcId then step.Stage else nil
	for _, stage in ipairs(step.With or {}) do
		if not found and stage.NPC == npcId then
			found = stage
		end
	end
	if found and found.Needs and not QuestMath.IsDone(states, found.Needs) then
		return nil
	end
	return found
end

-- Quita productos del inventario y, si no alcanza, de la canasta (o al revés). Devuelve cuántos quitó.
function QuestMath.TakeItems(
	take: Take,
	inventory: { [string]: number },
	cargo: { [string]: number }
): number
	local left = take.Amount
	local bags = if take.CargoFirst then { cargo, inventory } else { inventory, cargo }
	for _, bag in ipairs(bags) do
		for _, id in ipairs(take.Items) do
			local used = math.min(left, bag[id] or 0)
			if used > 0 then
				local rest = bag[id] - used
				bag[id] = if rest > 0 then rest else nil :: any
				left -= used
			end
		end
	end
	return take.Amount - left
end

function QuestMath.CountTrue(map: { [string]: boolean }): number
	local total = 0
	for _, value in pairs(map) do
		if value then
			total += 1
		end
	end
	return total
end

-- Partidas guardadas: descarta lo ilegible. Las misiones desconocidas se conservan.
function QuestMath.Sanitize(raw: unknown): States
	local out: States = {}
	if typeof(raw) ~= "table" then
		return out
	end
	local function counts(source: unknown): { [string]: number }
		local clean: { [string]: number } = {}
		if typeof(source) == "table" then
			for k, v in pairs(source :: { [any]: any }) do
				if typeof(k) == "string" and typeof(v) == "number" and v > 0 and v < 1e9 then
					clean[k] = math.floor(v)
				end
			end
		end
		return clean
	end
	local function days(value: unknown): number
		return if typeof(value) == "number"
				and value > 0
				and value < 1e9
			then math.floor(value)
			else 0
	end
	for id, value in pairs(raw :: { [any]: any }) do
		if typeof(id) == "string" and typeof(value) == "table" then
			local step = value.Step
			if typeof(step) ~= "number" or step ~= step or step < 1 or step > 100 then
				step = 1
			end
			out[id] = {
				Step = math.floor(step),
				Done = value.Done == true,
				Counts = counts(value.Counts),
				Choices = counts(value.Choices),
				Opened = days(value.Opened),
				StepDay = days(value.StepDay),
				DoneDay = days(value.DoneDay),
			}
		end
	end
	return out
end

return QuestMath

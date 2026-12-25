--!strict
-- Avance de las misiones (lógica pura, testeable en Lune). Los textos y objetivos están en QuestConfig.
-- "Own" y "Cargo" miran lo que el jugador tiene ahora, así cuenta lo que ya había reunido.
-- "Sell" suma lo vendido desde que aceptó. "Talk" solo se cumple eligiendo una respuesta.

export type Goal = {
	Kind: string, -- "Own" | "Cargo" | "Sell" | "Talk"
	Label: string,
	Amount: number,
	Items: { string }?, -- nil = cualquier producto
	NPC: string?, -- solo Talk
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
	Recall: { Choice: string, Pages: { [number]: { string } } }?, -- recuerda una respuesta anterior
	Take: Take?,
	Replies: { Reply },
}

export type Step = {
	Hint: string,
	Goals: { Goal },
	Scene: Scene?, -- obligatoria si hay un objetivo Talk
	SkipWhen: Goal?, -- el jugador se adelantó: el paso ya no hace falta
	Follow: string?, -- compañero que se une al empezar el paso
	GiftSeed: string?, -- semilla que se regala si no tiene cómo cumplirlo
}

export type Quest = {
	Id: string,
	Title: string,
	Giver: string,
	Summary: string,
	Requires: { Cleared: number?, Quests: { string }? },
	Offer: Scene,
	Steps: { Step },
	Reward: { Coins: number, Keepsakes: { [string]: number }, Text: string },
}

export type State = {
	Step: number,
	Done: boolean,
	Counts: { [string]: number },
	Choices: { [string]: number },
}

export type States = { [string]: State }

export type Snapshot = {
	Inventory: { [string]: number },
	Cargo: { [string]: number },
	Cleared: number,
}

local QuestMath = {}

function QuestMath.NewState(): State
	return { Step = 1, Done = false, Counts = {}, Choices = {} }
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
	end
	return math.clamp(value, 0, goal.Amount)
end

function QuestMath.IsMet(goal: Goal, state: State, snapshot: Snapshot): boolean
	return goal.Kind ~= "Talk" and QuestMath.Progress(goal, state, snapshot) >= goal.Amount
end

-- Con quién hay que hablar ahora; nil si antes falta cumplir otro objetivo del paso.
function QuestMath.TalkTarget(quest: Quest, state: State, snapshot: Snapshot): string?
	local step = quest.Steps[state.Step]
	if state.Done or not step then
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
		table.insert(entered, state.Step)
	end
	return entered
end

-- El jugador respondió en la escena del paso actual. Devuelve true si la misión termina.
function QuestMath.CompleteTalk(quest: Quest, state: State, replyIndex: number): boolean
	local step = quest.Steps[state.Step]
	if state.Done or not step or not step.Scene then
		return false
	end
	if step.Scene.Choice then
		state.Choices[step.Scene.Choice] = replyIndex
	end
	if state.Step >= #quest.Steps then
		state.Done = true
	else
		state.Step += 1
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

-- Páginas de una escena, con el recuerdo de lo que el jugador respondió antes.
function QuestMath.ScenePages(scene: Scene, state: State?): { string }
	local recall = scene.Recall
	local chosen = if recall and state then state.Choices[recall.Choice] else nil
	local extra = if recall and chosen then recall.Pages[chosen] else nil
	if not extra then
		return scene.Pages
	end
	local pages = table.clone(extra)
	for _, page in ipairs(scene.Pages) do
		table.insert(pages, page)
	end
	return pages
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
			}
		end
	end
	return out
end

return QuestMath

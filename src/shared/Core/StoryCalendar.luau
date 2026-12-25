--!strict
-- Reparte las misiones por días para no saturar (lógica pura, testeable en Lune).
-- Reglas y fechas: docs/NPC_TIMELINE.md. Los días son del jugador, no del reloj.

local QuestMath = require("./QuestMath")
local WorldClock = require("./WorldClock")

export type Offers = { [string]: number } -- misión propuesta y día en que apareció

local StoryCalendar = {
	MaxActive = 2, -- misiones en marcha a la vez, contando propuestas recientes
	OfferHoldDays = 3, -- pasado este tiempo, una propuesta sin aceptar deja de ocupar sitio
	SameGiverDays = 3, -- descanso entre dos misiones del mismo personaje
}

-- El día sube al cambiar el del valle; tras una ausencia sube solo uno.
function StoryCalendar.Advance(day: number, stamp: number, dayIndex: number): (number, number)
	if stamp <= 0 then
		return day, dayIndex
	elseif dayIndex > stamp then
		return day + 1, dayIndex
	elseif dayIndex < stamp - 1 then
		return day, dayIndex -- sello del futuro (una prueba con el reloj adelantado)
	end
	return day, stamp
end

local function hasRoom(
	quests: { QuestMath.Quest },
	states: QuestMath.States,
	offers: Offers,
	snapshot: QuestMath.Snapshot
): boolean
	local today = snapshot.Day
	local busy = 0
	local opened: { [number]: boolean } = {}
	for _, quest in ipairs(quests) do
		local state = states[quest.Id]
		local offeredDay = offers[quest.Id]
		if state then
			opened[state.Opened] = true
			local step = quest.Steps[state.Step]
			if
				not state.Done
				and step
				and QuestMath.Visibility(step, state, snapshot) == "Active"
			then
				busy += 1
			end
		elseif offeredDay then
			opened[offeredDay] = true
			if today - offeredDay < StoryCalendar.OfferHoldDays then
				busy += 1
			end
		end
	end
	if busy >= StoryCalendar.MaxActive or opened[today] then
		return false
	end
	-- Tras dos días seguidos con algo nuevo, uno libre
	return not (opened[today - 1] and opened[today - 2])
end

-- Siguiente misión que debe aparecer hoy, o nil.
function StoryCalendar.Next(
	quests: { QuestMath.Quest },
	states: QuestMath.States,
	offers: Offers,
	snapshot: QuestMath.Snapshot
): QuestMath.Quest?
	if not hasRoom(quests, states, offers, snapshot) then
		return nil
	end
	local lastDone: { [string]: number } = {}
	for _, quest in ipairs(quests) do
		local state = states[quest.Id]
		if state and state.Done then
			lastDone[quest.Giver] = math.max(lastDone[quest.Giver] or 0, state.DoneDay)
		end
	end
	local best: QuestMath.Quest? = nil
	for _, quest in ipairs(quests) do
		local previous = lastDone[quest.Giver]
		local hours = quest.Hours
		if
			not offers[quest.Id]
			and quest.Day <= snapshot.Day
			and (not hours or WorldClock.IsWithin(snapshot.Hour, hours[1], hours[2]))
			and (not best or quest.Day < best.Day)
			and (not previous or snapshot.Day - previous >= StoryCalendar.SameGiverDays)
			and QuestMath.IsAvailable(quest, states, snapshot)
		then
			best = quest
		end
	end
	return best
end

return StoryCalendar

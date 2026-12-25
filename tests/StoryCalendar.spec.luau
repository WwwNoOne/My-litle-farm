--!strict

local QuestConfig = require("../src/shared/Config/QuestConfig")
local QuestMath = require("../src/shared/Core/QuestMath")
local StoryCalendar = require("../src/shared/Core/StoryCalendar")

local function quest(id: string, giver: string, day: number, after: string?): QuestMath.Quest
	return {
		Id = id,
		Title = id,
		Giver = giver,
		Summary = "",
		Day = day,
		Requires = { Quests = if after then { after } else nil },
		Steps = { { Hint = "", Goals = {} } },
		Reward = { Coins = 0, Keepsakes = {}, Text = "" },
	}
end

local function on(day: number): QuestMath.Snapshot
	return QuestMath.SnapshotOf({ Day = day }, 12)
end

local function done(opened: number, day: number): QuestMath.State
	local state = QuestMath.NewState(opened)
	state.Done, state.DoneDay = true, day
	return state
end

local QUESTS = {
	quest("A_1", "A", 1),
	quest("B_1", "B", 3),
	quest("C_1", "C", 5),
	quest("A_2", "A", 5, "A_1"),
	quest("D_1", "D", 6),
}

local function nextId(states: any, offers: any, day: number): string?
	local found = StoryCalendar.Next(QUESTS, states, offers, on(day))
	return if found then found.Id else nil
end

return {
	["Advance adds one day per dawn and only one after an absence"] = function()
		local day, stamp = StoryCalendar.Advance(1, 0, 500)
		assert(day == 1 and stamp == 500, "la primera vez solo toma nota")
		day, stamp = StoryCalendar.Advance(day, stamp, 500)
		assert(day == 1)
		day, stamp = StoryCalendar.Advance(day, stamp, 501)
		assert(day == 2 and stamp == 501)
		day, stamp = StoryCalendar.Advance(day, stamp, 900)
		assert(day == 3 and stamp == 900)
		day, stamp = StoryCalendar.Advance(day, stamp, 899)
		assert(day == 3 and stamp == 900, "el reloj no retrocede")
		day, stamp = StoryCalendar.Advance(day, stamp, 600)
		assert(day == 3 and stamp == 600, "un sello del futuro no congela el día")
	end,

	["Missions wait for their day and come one at a time"] = function()
		assert(nextId({}, {}, 1) == "A_1")
		assert(nextId({}, { A_1 = 1 }, 1) == nil)
		assert(nextId({}, { A_1 = 1 }, 2) == nil, "B es del día 3")
		assert(nextId({}, { A_1 = 1 }, 3) == "B_1")
		assert(nextId({ A_1 = done(3, 3) }, {}, 3) == nil, "ya hubo algo nuevo hoy")
	end,

	["At most two run at once and an ignored offer stops blocking"] = function()
		local active = { A_1 = QuestMath.NewState(1), B_1 = QuestMath.NewState(3) }
		assert(nextId(active, {}, 8) == nil)
		assert(nextId({}, { A_1 = 5, B_1 = 6 }, 7) == nil)
		assert(nextId({}, { A_1 = 1, B_1 = 3 }, 9) == "C_1")
	end,

	["Two busy days earn a rest and givers rest between missions"] = function()
		local states = { A_1 = done(4, 4), B_1 = done(5, 5) }
		assert(nextId(states, {}, 6) == nil, "día libre")
		assert(nextId(states, {}, 7) == "C_1")
		states.C_1 = done(7, 7)
		assert(nextId(states, {}, 8) == "A_2", "A terminó hace 4 días")
		assert(nextId({ A_1 = done(1, 7), B_1 = done(3, 3), C_1 = done(5, 5) }, {}, 9) == "D_1")
	end,

	["A mission can wait for its hour"] = function()
		local evening = quest("E_1", "E", 1)
		evening.Hours = { 16, 20 }
		local snapshot = on(1)
		assert(StoryCalendar.Next({ evening }, {}, {}, snapshot) == nil)
		snapshot.Hour = 17
		assert(StoryCalendar.Next({ evening }, {}, {}, snapshot) == evening)
	end,

	["The real missions follow the planned days"] = function()
		-- Un jugador que termina cada misión el mismo día debe verlas todas, en orden y sin agobios
		local states: any, order, days = {}, {}, {}
		for day = 1, 80 do
			for hour = 6, 23 do
				local snapshot = on(day)
				snapshot.Hour, snapshot.Cleared = hour, 5
				local fresh = StoryCalendar.Next(QuestConfig.Quests, states, {}, snapshot)
				if fresh then
					states[fresh.Id] = done(day, day)
					table.insert(order, fresh.Id)
					days[fresh.Id] = day
				end
			end
		end
		assert(#order == #QuestConfig.Quests, `solo salen {#order}`)
		for _, planned in ipairs(QuestConfig.Quests) do
			assert(
				days[planned.Id] - planned.Day <= 3,
				`{planned.Id} sale el día {days[planned.Id]}`
			)
		end
	end,

	["A waiting mission does not take a place"] = function()
		local waiting = quest("W_1", "W", 1)
		waiting.Steps[1].WaitDays = 9
		local quests = { waiting, QUESTS[1], QUESTS[2] }
		local states = { W_1 = QuestMath.NewState(1), A_1 = QuestMath.NewState(2) }
		local found = StoryCalendar.Next(quests, states, {}, on(4))
		assert(found and found.Id == "B_1")
	end,
}

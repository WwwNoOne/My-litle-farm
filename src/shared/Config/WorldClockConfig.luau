--!strict
-- Reloj del valle: lo usan las rutinas, los diálogos y la luz del cielo.

local WorldClockConfig = {
	DayMinutes = 24, -- minutos reales por día del valle (1 minuto = 1 hora)
	StoryDayStart = 6, -- hora a la que sube el día del jugador

	-- Luz por horas. La del día (8:00 a 16:30) es la que tiene el mapa en Studio.
	DayStart = 8,
	DayEnd = 16.5,
	NightEnd = 4.8,
	NightStart = 19.2,
	DawnHour = 6.3,
	DuskHour = 17.6,
	Night = {
		Ambient = { 82, 92, 134 },
		OutdoorAmbient = { 104, 120, 172 },
		Brightness = 2.2,
		AtmosphereColor = { 92, 112, 176 },
		AtmosphereDecay = { 42, 52, 96 },
	},
	Dawn = {
		Ambient = { 100, 86, 100 },
		OutdoorAmbient = { 142, 126, 138 },
		Brightness = 2.3,
		AtmosphereColor = { 250, 208, 184 },
		AtmosphereDecay = { 228, 156, 130 },
	},
	Dusk = {
		Ambient = { 108, 84, 92 },
		OutdoorAmbient = { 150, 120, 126 },
		Brightness = 2.3,
		AtmosphereColor = { 252, 184, 148 },
		AtmosphereDecay = { 232, 128, 104 },
	},

	LampsOnHour = 17.8,
	LampsOffHour = 6.4,
	LampNames = { FarolExterior_1 = true },
	LampColor = { 255, 206, 134 },
	LampRange = 26,
	LampBrightness = 0.9,
}

return table.freeze(WorldClockConfig)

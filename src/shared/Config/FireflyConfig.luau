--!strict
-- Luciérnagas del Lago Superior: aparecen cada noche tras soltar la primera con Luna.

local FireflyConfig = {
	Quest = "Luna_1",
	AfterStep = 10, -- la suelta ocurre al superar este paso
	Hours = { 19.5, 5 },
	Rate = 1.6, -- luces por segundo en cada punto
	SpotSize = { 14, 4, 14 },
	Release = { 302, 45, 226 }, -- de la mano de Luna…
	Answer = { 324, 46, 212 }, -- …hasta donde se apaga
	-- El primero es el que contesta; los cinco primeros, los siguientes
	Spots = {
		{ 318, 41, 206 },
		{ 296, 44, 200 },
		{ 306, 42, 244 },
		{ 330, 41, 226 },
		{ 288, 44, 252 },
		{ 280, 44, 214 },
		{ 316, 43, 262 },
		{ 338, 41, 196 },
		{ 350, 41, 246 },
		{ 300, 44, 176 },
		{ 322, 43, 180 },
		{ 362, 41, 214 },
	},
}

return FireflyConfig

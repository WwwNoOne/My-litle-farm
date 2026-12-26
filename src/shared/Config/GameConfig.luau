--!strict

local GameConfig = {
	BuildVersion = "0.1.6-aniversario",
	MaxPlotsPerServer = 10,
	PrototypePlotCount = 1,

	StartingCoins = 25,
	StartingWood = 0,

	-- Gemas: solo sirven para la casa. Salen de las misiones y de la primera venta de cada día del
	-- valle, nunca de la cantidad vendida, para que no se puedan farmear.
	StartingGems = 10,
	DailySaleGems = 3,

	IntroComicDurationSeconds = 12,
	IntroSkippable = true,

	MaxInteractionDistance = 16,

	DebrisReward = {
		CoinsMin = 3,
		CoinsMax = 8,
		WoodAmount = 2,
	},
}

return table.freeze(GameConfig)

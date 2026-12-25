--!strict

local GameConfig = {
	BuildVersion = "0.1.1-misiones",
	MaxPlotsPerServer = 10,
	PrototypePlotCount = 1,

	StartingCoins = 25,
	StartingWood = 0,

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

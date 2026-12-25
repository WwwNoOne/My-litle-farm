--!strict

local SaveSchema = require("../src/shared/Core/SaveSchema")

return {
	["CanAcquireLock allows empty lock, same jobId, or stale lock, and rejects fresh foreign lock"] = function()
		assert(SaveSchema.CanAcquireLock(nil, "jobA", 1000, 180) == true)
		assert(
			SaveSchema.CanAcquireLock({ JobId = "jobA", UpdatedAt = 990 }, "jobA", 1000, 180)
				== true
		)
		assert(
			SaveSchema.CanAcquireLock({ JobId = "jobB", UpdatedAt = 950 }, "jobA", 1000, 180)
				== false
		)
		assert(
			SaveSchema.CanAcquireLock({ JobId = "jobB", UpdatedAt = 800 }, "jobA", 1000, 180)
				== true
		)
	end,

	["UnixToClockTime computes offline elapsed time accurately"] = function()
		-- Planted 600s ago; clockNow = 1000 -> plantedAtClock = 400
		local clockT = SaveSchema.UnixToClockTime(1000, 1600, 1000)
		assert(clockT == 400, `Expected 400, got {clockT}`)
		-- Future deadline 50s ahead -> clockNow + 50
		assert(SaveSchema.FutureUnixToClockTime(1650, 1600, 1000) == 1050)
		-- Expired deadline -> nil
		assert(SaveSchema.FutureUnixToClockTime(1500, 1600, 1000) == nil)
	end,

	["SanitizeProfile migrates old/partial saves safely without losing data or allowing negative values"] = function()
		local defaults = {
			Coins = 25,
			Wood = 0,
			Stone = 0,
			Day = 1,
			Level = 1,
			ToolLevels = { Hoe = 1, Axe = 1, Pickaxe = 1 },
			Seeds = { Turnip = 6 },
			TransportTier = "Canasta",
		}
		local raw = {
			Coins = 140.9,
			Wood = -10,
			Stone = 12,
			ToolLevels = { Axe = 3 },
			Inventory = { Apple = 5, Bad = -2 },
			Seeds = { Turnip = 2, Carrot = 4 },
			Cargo = { Apple = 3 },
			CarryingCargo = true,
			ClearedDebris = { Maleza_1 = true, Fake = false },
			RepairedStructures = { Puente_1 = true },
			PlacedStructures = { ["1"] = { BuildId = "Granero", Gx = 30, Gz = 40, RotDeg = 90 } },
			TilledSoils = { ["20,30"] = { Gx = 20, Gz = 30 } },
			PlantedCrops = {
				["20,30"] = {
					Gx = 20,
					Gz = 30,
					CropId = "Turnip",
					PlantedAtUnix = 1500,
					IsRegrowing = false,
				},
			},
		}

		local clean = SaveSchema.SanitizeProfile(raw, defaults)
		assert(clean.SchemaVersion == SaveSchema.CURRENT_VERSION)
		assert(clean.Coins == 140)
		assert(clean.Wood == 0)
		assert(clean.Stone == 12)
		assert(clean.ToolLevels.Axe == 3 and clean.ToolLevels.Hoe == 1)
		assert(clean.Inventory.Apple == 5 and clean.Inventory.Bad == nil)
		assert(clean.Seeds.Turnip == 2 and clean.Seeds.Carrot == 4)
		assert(clean.CarryingCargo == true and clean.Cargo.Apple == 3)
		assert(clean.CurrentLocation == "Farm")
		assert(clean.ClearedDebris.Maleza_1 == true and clean.ClearedDebris.Fake == nil)
		assert(clean.RepairedStructures.Puente_1 == true)
		assert(clean.PlacedStructures["1"].BuildId == "Granero")
		assert(clean.TilledSoils["20,30"].Gx == 20)
		assert(clean.PlantedCrops["20,30"].CropId == "Turnip")
	end,

	["SanitizeProfile disables CarryingCargo if Cargo is empty"] = function()
		local clean = SaveSchema.SanitizeProfile(
			{ Cargo = {}, CarryingCargo = true },
			{ Coins = 25 }
		)
		assert(clean.CarryingCargo == false)
	end,

	["SanitizeProfile clamps HouseItems floor Level between 1 and 4 with default 1"] = function()
		local clean = SaveSchema.SanitizeProfile({
			HouseItems = {
				["1"] = { ItemId = "AlfombraTejida", Gx = 20, Gz = 16, RotDeg = 0 },
				["2"] = { ItemId = "CamaCozy", Gx = 20, Gz = 16, RotDeg = 90, Level = 3 },
				["3"] = { ItemId = "SofaMadera", Gx = 20, Gz = 16, RotDeg = 0, Level = 99 },
				["4"] = { ItemId = "LamparaMesa", Gx = 22, Gz = 18, RotDeg = 0, Level = -2 },
			},
		}, { Coins = 25 })
		assert(clean.HouseItems["1"].Level == 1)
		assert(clean.HouseItems["2"].Level == 3)
		assert(clean.HouseItems["3"].Level == 4)
		assert(clean.HouseItems["4"].Level == 1)
	end,

	["SanitizeProfile keeps gems apart from coins and remembers gifted pieces"] = function()
		local defaults = { Coins = 25, Gems = 10 }
		local old = SaveSchema.SanitizeProfile({ Coins = 1468 }, defaults)
		assert(old.Coins == 1468 and old.Gems == 10 and old.GemDay == 0)
		local clean = SaveSchema.SanitizeProfile({
			SchemaVersion = SaveSchema.CURRENT_VERSION,
			Coins = 7,
			Gems = 42,
			GemDay = 5,
			HouseItems = {
				["1"] = {
					ItemId = "CamaCozy",
					Gx = 20,
					Gz = 16,
					RotDeg = 0,
					Level = 1,
					Free = true,
				},
				["2"] = {
					ItemId = "CamaCozy",
					Gx = 26,
					Gz = 16,
					RotDeg = 0,
					Level = 1,
					Free = "si",
				},
			},
		}, defaults)
		assert(clean.Coins == 7 and clean.Gems == 42 and clean.GemDay == 5)
		assert(clean.HouseItems["1"].Free == true and clean.HouseItems["2"].Free == nil)
		assert(SaveSchema.SanitizeProfile({ Gems = -8 }, defaults).Gems >= 0)
	end,

	["SanitizeProfile preserves valid MagicUpgrades and drops unknown or negative ones"] = function()
		local clean = SaveSchema.SanitizeProfile({
			MagicUpgrades = {
				CropGrowthSpeed = 2,
				ToolHitPower = 10,
				FakeNode = 3,
				MaterialBonus = -1,
			},
		}, { Coins = 25 })
		assert(clean.MagicUpgrades.CropGrowthSpeed == 2)
		assert(clean.MagicUpgrades.ToolHitPower == 3)
		assert(clean.MagicUpgrades.FakeNode == nil)
		assert(clean.MagicUpgrades.MaterialBonus == nil)
	end,

	["SanitizeProfile keeps NPC conversations and tolerates old profiles"] = function()
		local clean = SaveSchema.SanitizeProfile({
			NPCTalks = { Mia = 4, Lucas = -1, Flora = "x" },
			NPCSeen = { Mia_Columpio = true, Otra = 1 },
		}, { Coins = 25 })
		assert(clean.NPCTalks.Mia == 4)
		assert(clean.NPCTalks.Lucas == nil and clean.NPCTalks.Flora == nil)
		assert(clean.NPCSeen.Mia_Columpio == true and clean.NPCSeen.Otra == nil)
		local old = SaveSchema.SanitizeProfile({ Coins = 10 }, { Coins = 25 })
		assert(next(old.NPCTalks) == nil and next(old.NPCSeen) == nil)
	end,

	["SanitizeProfile keeps quests and keepsakes and tolerates old profiles"] = function()
		local clean = SaveSchema.SanitizeProfile({
			Quests = { Mia_1 = { Step = 4, Counts = { Sell = 3 }, Choices = { Manzana = 2 } } },
			Keepsakes = { InsigniaInspectora = 1, Rota = -1 },
			QuestOffers = { Mia_2 = 8 },
			Day = 9,
			DayStamp = 1234,
		}, { Coins = 25 })
		assert(clean.QuestOffers.Mia_2 == 8 and clean.Day == 9 and clean.DayStamp == 1234)
		assert(clean.Quests.Mia_1.Step == 4 and clean.Quests.Mia_1.Choices.Manzana == 2)
		assert(clean.Keepsakes.InsigniaInspectora == 1 and clean.Keepsakes.Rota == nil)
		local old = SaveSchema.SanitizeProfile({ Coins = 10 }, { Coins = 25 })
		assert(next(old.Quests) == nil and next(old.Keepsakes) == nil)
		assert(next(old.QuestOffers) == nil and old.Day == 1 and old.DayStamp == 0)
	end,
}

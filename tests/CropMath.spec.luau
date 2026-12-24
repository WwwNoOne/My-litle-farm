--!strict

local CropMath = require("../src/shared/Core/CropMath")

return {
	["progress clamps between 0 and 1"] = function()
		assert(CropMath.GetProgress(-10, 100) == 0, "negative elapsed should clamp to 0")
		assert(CropMath.GetProgress(50, 100) == 0.5, "halfway elapsed should be 0.5")
		assert(CropMath.GetProgress(250, 100) == 1, "overtime elapsed should clamp to 1")
	end,

	["stage starts at 1 and reaches final stage only at 100%"] = function()
		assert(CropMath.GetStage(0, 120, 4) == 1, "t=0 should be stage 1")
		assert(CropMath.GetStage(119, 120, 4) == 3, "just before harvest should be stage 3")
		assert(CropMath.GetStage(120, 120, 4) == 4, "at growth time should be final stage 4")
	end,

	["harvest readiness boundary"] = function()
		assert(not CropMath.IsReadyToHarvest(119.9, 120), "not ready before growth time")
		assert(CropMath.IsReadyToHarvest(120, 120), "ready exactly at growth time")
	end,

	["sell value applies multiplier and rejects non-positive input"] = function()
		assert(CropMath.CalculateSellValue(22, 3, 1.0) == 66, "market base sell value")
		assert(CropMath.CalculateSellValue(20, 2, 1.35) == 54, "restaurant bonus multiplier")
		assert(CropMath.CalculateSellValue(20, 0, 1.0) == 0, "zero quantity yields 0")
		assert(CropMath.CalculateSellValue(-5, 2, 1.0) == 0, "negative price yields 0")
	end,

	["optional watering boosts effective elapsed growth time"] = function()
		-- 10s elapsed while watered at 1.5x = 15s effective growth
		assert(CropMath.GetEffectiveElapsed(100, 110, 150, 1.5) == 15)
		-- 10s watered + 10s dry = 15 + 10 = 25s
		assert(CropMath.GetEffectiveElapsed(100, 120, 110, 1.5) == 25)
		-- Never watered = normal 20s
		assert(CropMath.GetEffectiveElapsed(100, 120, nil, 1.5) == 20)
	end,

	["perennial crops regrow from mature stage minus 1 back to ready"] = function()
		assert(CropMath.GetRegrowStage(0, 12, 4) == 3, "just harvested stays mature without fruit")
		assert(CropMath.GetRegrowStage(11.9, 12, 4) == 3, "still regrowing before threshold")
		assert(CropMath.GetRegrowStage(12, 12, 4) == 4, "ready again at regrow time")
	end,
}

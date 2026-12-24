--!strict

local ResourceMath = require("../src/shared/Core/ResourceMath")

return {
	["unharvested node is immediately Adult and ready"] = function()
		assert(ResourceMath.GetTreeStage(nil, 100, 1800) == "Adult")
		assert(ResourceMath.IsReady(nil, 100, 1800))
	end,

	["chopped tree transitions through Stump -> Sprout -> Young -> Adult"] = function()
		assert(ResourceMath.GetTreeStage(100, 100, 24) == "Stump", "t=0 must be Stump")
		assert(ResourceMath.GetTreeStage(100, 107.9, 24) == "Stump", "before 1/3 must stay Stump")
		assert(ResourceMath.GetTreeStage(100, 108, 24) == "Sprout", "at 1/3 must be Sprout")
		assert(ResourceMath.GetTreeStage(100, 116, 24) == "Young", "at 2/3 must be Young")
		assert(
			ResourceMath.GetTreeStage(100, 123.9, 24) == "Young",
			"just before full must stay Young"
		)
		assert(ResourceMath.GetTreeStage(100, 124, 24) == "Adult", "at full time must be Adult")
	end,

	["offline elapsed time restores ready state cleanly"] = function()
		assert(not ResourceMath.IsReady(1000, 1500, 1800))
		assert(ResourceMath.IsReady(1000, 2800, 1800))
		assert(ResourceMath.IsReady(1000, 99999, 1800))
	end,

	["chopping hits decrement HP with fist or tool until felled"] = function()
		local hp1, fell1 = ResourceMath.ApplyHit(3, 1)
		assert(hp1 == 2 and not fell1, "fist hit 1 leaves 2 HP")
		local hp2, fell2 = ResourceMath.ApplyHit(hp1, 1)
		assert(hp2 == 1 and not fell2, "fist hit 2 leaves 1 HP")
		local hp3, fell3 = ResourceMath.ApplyHit(hp2, 1)
		assert(hp3 == 0 and fell3, "fist hit 3 fells tree")
		local hpAxe, fellAxe = ResourceMath.ApplyHit(3, 3)
		assert(hpAxe == 0 and fellAxe, "strong axe fells in 1 hit")
	end,
}

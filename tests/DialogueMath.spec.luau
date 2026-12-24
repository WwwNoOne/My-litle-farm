--!strict

local DialogueMath = require("../src/shared/Core/DialogueMath")

local function ctx(): DialogueMath.Context
	return { Period = "Morning", Talks = 0, Flags = {}, Seen = {} }
end

return {
	["Pick tells every line once before repeating and never twice in a row"] = function()
		local lines = { { Pages = { "a" } }, { Pages = { "b" } }, { Pages = { "c" } } }
		local used: { [number]: boolean } = {}
		local last: number? = nil
		for _ = 1, 20 do
			local seen = {}
			for _ = 1, 3 do
				local i = DialogueMath.Pick(lines, ctx(), used, last, math.random())
				assert(i and not seen[i] and i ~= last)
				seen[i] = true
				last = i
			end
		end
	end,

	["Pick respects period, talks and flags"] = function()
		local lines = {
			{ Pages = { "noche" }, Period = "Night" },
			{ Pages = { "amistad" }, MinTalks = 3 },
			{ Pages = { "cosecha" }, Flag = "HasCrops" },
		}
		assert(DialogueMath.Pick(lines, ctx(), {}, nil, 0) == nil)
		local c = ctx()
		c.Talks = 3
		assert(DialogueMath.Pick(lines, c, {}, nil, 0.99) == 2)
		c = ctx()
		c.Flags.HasCrops = true
		assert(DialogueMath.Pick(lines, c, {}, nil, 0) == 3)
	end,

	["Stories have priority and are told only once"] = function()
		local lines = { { Pages = { "a" } }, { Pages = { "historia" }, Once = "H1" } }
		local c = ctx()
		assert(DialogueMath.Pick(lines, c, {}, nil, 0) == 2)
		c.Seen.H1 = true
		assert(DialogueMath.Pick(lines, c, {}, 2, 0.99) == 1)
	end,

	["A single eligible line can repeat"] = function()
		local lines = { { Pages = { "a" } } }
		local used: { [number]: boolean } = {}
		assert(DialogueMath.Pick(lines, ctx(), used, nil, 0) == 1)
		assert(DialogueMath.Pick(lines, ctx(), used, 1, 0) == 1)
	end,
}

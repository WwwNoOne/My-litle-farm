--!strict

local LogisticsMath = require("../src/shared/Core/LogisticsMath")

return {
	["AddCargo loads up to basket capacity (12) and returns overflow cleanly"] = function()
		local cargo: { [string]: number } = {}
		local loaded1, over1 = LogisticsMath.AddCargo(cargo, "Apple", 9, 12)
		assert(loaded1 == 9 and over1 == 0)
		assert(LogisticsMath.GetRemainingSpace(cargo, 12) == 3)

		local loaded2, over2 = LogisticsMath.AddCargo(cargo, "Turnip", 5, 12)
		assert(loaded2 == 3 and over2 == 2)
		assert(LogisticsMath.GetCargoCount(cargo) == 12)
	end,

	["TransferItems moves produce from farm storage into crate respecting capacity"] = function()
		local inv: { [string]: number } = { Apple = 10, Turnip = 20, MagicEssence = 3 }
		local cargo: { [string]: number } = {}
		local allowed = { Apple = true, Turnip = true }
		local moved = LogisticsMath.TransferItems(inv, cargo, 24, allowed)
		assert(moved == 24)
		assert(LogisticsMath.GetCargoCount(cargo) == 24)
		assert(inv.MagicEssence == 3)
	end,

	["ComputeSellTotal computes exact coins and total sold count"] = function()
		local cargo: { [string]: number } = { Apple = 5, Turnip = 4 }
		local prices = { Apple = 8, Turnip = 22 }
		local coins, items = LogisticsMath.ComputeSellTotal(cargo, prices, 1.0)
		assert(coins == 5 * 8 + 4 * 22, `Expected 128, got {coins}`)
		assert(items == 9)
	end,

	["FilterAndSortSellables filters by shop tag and sorts by price ascending or descending"] = function()
		local entries = {
			{
				Id = "Apple",
				Name = "Manzana",
				Quantity = 4,
				UnitPrice = 8,
				Shops = { Market = true, Restaurant = true },
			},
			{
				Id = "Fiber",
				Name = "Fibra",
				Quantity = 6,
				UnitPrice = 2,
				Shops = { Market = true },
			},
			{
				Id = "Pumpkin",
				Name = "Calabaza",
				Quantity = 1,
				UnitPrice = 180,
				Shops = { Market = true, Restaurant = true },
			},
		}

		local descAll = LogisticsMath.FilterAndSortSellables(entries, "All", "PriceDesc")
		assert(#descAll == 3 and descAll[1].Id == "Pumpkin" and descAll[3].Id == "Fiber")

		local restAsc = LogisticsMath.FilterAndSortSellables(entries, "Restaurant", "PriceAsc")
		assert(#restAsc == 2 and restAsc[1].Id == "Apple" and restAsc[2].Id == "Pumpkin")
	end,
}

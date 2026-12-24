--!strict

local InteractionRules = require("../src/shared/Core/InteractionRules")

return {
	["removal is opt-in by species and excluded in fixed zones"] = function()
		for _, name in { "Manzano_1", "PalmeraPlaya_4", "ArbolDecorativo_32" } do
			assert(InteractionRules.ClearTool(name, false) == "Axe")
			assert(InteractionRules.ClearTool(name, true) == nil)
		end
		for _, name in
			{ "FlorDecorativa_1", "PlantaSilvestre_3", "ArbustoBayas_1", "ArbustoDecorativo_10" }
		do
			assert(InteractionRules.ClearTool(name, false) == "Shovel")
			assert(InteractionRules.ClearTool(name, true) == nil)
		end
		for _, name in
			{
				"ArbolMagico_1",
				"HongoLuminoso_1",
				"HongoGigante_1",
				"ArbolTalable_2",
				"Manzano_1_extra",
			}
		do
			assert(InteractionRules.ClearTool(name, false) == nil)
		end
	end,
	["clearing uses only the selected tool even during regrowth"] = function()
		assert(InteractionRules.CanInteract("FruitTree", false, "Axe", nil, "Axe"))
		assert(InteractionRules.CanInteract("Forageable", false, "Shovel", nil, "Shovel"))
		assert(InteractionRules.CanInteract("Decorative", true, "Shovel", nil, "Shovel"))
		assert(not InteractionRules.CanInteract("Decorative", true, "Fist", nil, "Axe"))
		assert(not InteractionRules.CanInteract("Forageable", false, "Shovel", nil, nil))
		assert(InteractionRules.CanInteract("FruitTree", true, "Fist", nil, "Axe"))
		assert(not InteractionRules.CanInteract("FruitTree", false, "Fist", nil, "Axe"))
	end,
	["decorative or unready objects are never interactable"] = function()
		assert(not InteractionRules.CanInteract("Decorative", true, "Fist", nil))
		assert(not InteractionRules.CanInteract(nil, true, "Fist", nil))
		assert(not InteractionRules.CanInteract("ChoppableTree", false, "Fist", nil))
		assert(not InteractionRules.CanInteract("FruitTree", false, "Fist", nil))
	end,

	["choppable trees respond to auto-group tools and block manual tools"] = function()
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Fist", nil))
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Axe", nil))
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Pickaxe", nil))
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Rake", nil))
		-- Fuera del grupo automático (Azada, Regadera, Pala) NO puede talar
		assert(not InteractionRules.CanInteract("ChoppableTree", true, "Hoe", nil))
		assert(not InteractionRules.CanInteract("ChoppableTree", true, "Shovel", nil))
		assert(not InteractionRules.CanInteract("ChoppableTree", true, "WateringCan", nil))
	end,

	["fruit trees and forageables respond inside auto group and block manual farming tools"] = function()
		assert(InteractionRules.CanInteract("FruitTree", true, "Fist", nil))
		assert(InteractionRules.CanInteract("Forageable", true, "Fist", nil))
		assert(InteractionRules.CanInteract("FruitTree", true, "Axe", nil))
		assert(InteractionRules.CanInteract("Forageable", true, "Pickaxe", nil))
		assert(not InteractionRules.CanInteract("FruitTree", true, "Shovel", nil))
		assert(not InteractionRules.CanInteract("Forageable", true, "Hoe", nil))
	end,

	["explicit RequiredTool overrides default rule"] = function()
		assert(not InteractionRules.CanInteract("ChoppableTree", true, "Hoe", "Axe"))
		assert(not InteractionRules.CanInteract("ChoppableTree", true, "Shovel", "Axe"))
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Axe", "Axe"))
		assert(InteractionRules.CanInteract("ChoppableTree", true, "Fist", "Axe"))
	end,

	["planted perennial crop harvests with Fist, waters with WateringCan, removes only with RemoveTool"] = function()
		assert(InteractionRules.CanInteract("PlantedCrop", true, "Fist", "Shovel"))
		assert(not InteractionRules.CanInteract("PlantedCrop", false, "Fist", "Shovel"))
		assert(InteractionRules.CanInteract("PlantedCrop", false, "WateringCan", "Shovel"))
		assert(InteractionRules.CanInteract("PlantedCrop", false, "Shovel", "Shovel"))
		assert(not InteractionRules.CanInteract("PlantedCrop", false, "Axe", "Shovel"))
		assert(InteractionRules.CanInteract("PlantedCrop", false, "Axe", "Axe"))
		-- En modo Mano, un árbol frutal cultivado NO activa hacha automática (protección contra tala accidental)
		assert(not InteractionRules.CanInteract("PlantedCrop", false, "Fist", "Axe"))
	end,

	["auto-tool group (Fist/Axe/Pickaxe/Rake) switches seamlessly, manual tools (Hoe/WateringCan/Shovel) never auto-switch"] = function()
		local t1, a1 = InteractionRules.ResolveEffectiveTool("ChoppableTree", "Fist", nil)
		assert(t1 == "Axe" and a1 == true)
		local t2, a2 = InteractionRules.ResolveEffectiveTool("ChoppableTree", "Pickaxe", nil)
		assert(t2 == "Axe" and a2 == true)
		local t3, a3 = InteractionRules.ResolveEffectiveTool("Debris", "Axe", "Rake")
		assert(t3 == "Rake" and a3 == true)
		local t4, a4 = InteractionRules.ResolveEffectiveTool("Debris", "Rake", "Pickaxe")
		assert(t4 == "Pickaxe" and a4 == true)
		local t5, a5 = InteractionRules.ResolveEffectiveTool("Debris", "Fist", "Rake")
		assert(t5 == "Rake" and a5 == true)
		-- De Pala a Hacha / Pico / Rastrillo NO se puede
		local t6, a6 = InteractionRules.ResolveEffectiveTool("ChoppableTree", "Shovel", nil)
		assert(t6 == "Shovel" and a6 == false)
		local t7, a7 = InteractionRules.ResolveEffectiveTool("Debris", "Hoe", "Pickaxe")
		assert(t7 == "Hoe" and a7 == false)
		local t8, a8 = InteractionRules.ResolveEffectiveTool("Debris", "WateringCan", "Rake")
		assert(t8 == "WateringCan" and a8 == false)
	end,

	["debris respects auto-group switching and blocks manual farming tools"] = function()
		assert(InteractionRules.CanInteract("Debris", true, "Fist", "FistOrRake"))
		assert(InteractionRules.CanInteract("Debris", true, "Rake", "FistOrRake"))
		assert(InteractionRules.CanInteract("Debris", true, "Pickaxe", "FistOrRake"))
		assert(InteractionRules.CanInteract("Debris", true, "Rake", "Rake"))
		assert(InteractionRules.CanInteract("Debris", true, "Fist", "Rake"))
		assert(InteractionRules.CanInteract("Debris", true, "Axe", "Rake"))
		assert(InteractionRules.CanInteract("Debris", true, "Fist", "Axe"))
		assert(InteractionRules.CanInteract("Debris", true, "Fist", "Pickaxe"))
		assert(InteractionRules.CanInteract("Debris", true, "Axe", "Pickaxe"))
		-- Fuera del grupo automático (Pala, Azada, Regadera) bloqueado
		assert(not InteractionRules.CanInteract("Debris", true, "Shovel", "Axe"))
		assert(not InteractionRules.CanInteract("Debris", true, "Shovel", "Pickaxe"))
		assert(not InteractionRules.CanInteract("Debris", true, "Hoe", "Pickaxe"))
		assert(not InteractionRules.CanInteract("Debris", true, "WateringCan", "Rake"))
	end,

	["repairable bridges and ramps accept clicks with any tool while broken"] = function()
		assert(InteractionRules.CanInteract("RepairableStructure", true, "Fist", nil))
		assert(InteractionRules.CanInteract("RepairableStructure", true, "Axe", nil))
		assert(not InteractionRules.CanInteract("RepairableStructure", false, "Fist", nil))
	end,

	["tree stumps can only be dug up deliberately with Shovel"] = function()
		assert(InteractionRules.CanInteract("TreeStump", true, "Shovel", "Shovel"))
		assert(not InteractionRules.CanInteract("TreeStump", true, "Fist", "Shovel"))
		assert(not InteractionRules.CanInteract("TreeStump", true, "Axe", "Shovel"))
		assert(not InteractionRules.CanInteract("TreeStump", false, "Shovel", "Shovel"))
	end,
}

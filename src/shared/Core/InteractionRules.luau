--!strict
-- Reglas puras de qué objetos son interactuables según tipo, estado y herramienta equipada.
-- Usado tanto por el Cliente (para mostrar Highlight solo en objetivos válidos) como por el Servidor.

local InteractionRules = {}

export type ToolKind =
	"Fist"
	| "Axe"
	| "Pickaxe"
	| "Rake"
	| "Hoe"
	| "Shovel"
	| "Scythe"
	| "WateringCan"

-- Grupo de selección automática contextual: Mano <-> Hacha <-> Pico <-> Rastrillo.
-- Fuera de este grupo (Azada, Regadera, Pala) NO ocurre cambio automático (ej. de Pala a Hacha no se puede).
local AUTO_TOOL_GROUP: { [string]: boolean } = {
	Fist = true,
	Axe = true,
	Pickaxe = true,
	Rake = true,
}

function InteractionRules.IsInAutoToolGroup(toolKind: string): boolean
	return AUTO_TOOL_GROUP[toolKind] == true
end

function InteractionRules.ResolveEffectiveTool(
	resourceType: string?,
	equippedTool: string,
	requiredTool: string?
): (string, boolean)
	if not resourceType or not AUTO_TOOL_GROUP[equippedTool] then
		return equippedTool, false
	end

	-- Árbol talable -> Hacha
	if resourceType == "ChoppableTree" then
		return "Axe", equippedTool ~= "Axe"
	end

	-- Depósito mineral -> Pico
	if resourceType == "MineralDeposit" then
		return "Pickaxe", equippedTool ~= "Pickaxe"
	end

	-- Obstáculos de Capa 4 dentro del grupo automático
	if resourceType == "Debris" then
		if requiredTool == "Axe" then
			return "Axe", equippedTool ~= "Axe"
		end
		if requiredTool == "Pickaxe" then
			return "Pickaxe", equippedTool ~= "Pickaxe"
		end
		if requiredTool == "Rake" then
			return "Rake", equippedTool ~= "Rake"
		end
		if requiredTool == "FistOrRake" then
			-- Maleza pequeña: usa Mano o Rastrillo; si vienes desde Hacha/Pico, resuelve a Rastrillo
			if equippedTool == "Fist" or equippedTool == "Rake" then
				return equippedTool, false
			end
			return "Rake", true
		end
		if requiredTool == "FistOrAxe" then
			-- Ramas: se recogen directo con Mano (o Hacha si ya la tienes en mano)
			if equippedTool == "Fist" or equippedTool == "Axe" then
				return equippedTool, false
			end
			return "Fist", true
		end
		return "Fist", equippedTool ~= "Fist"
	end

	-- Recolección directa (frutales silvestres y bayas/hierbas) desde cualquier herramienta del grupo automático
	if resourceType == "FruitTree" or resourceType == "Forageable" then
		return "Fist", equippedTool ~= "Fist"
	end

	return equippedTool, false
end

-- Solo las especies conocidas de la parcela libre admiten retirada permanente.
function InteractionRules.ClearTool(name: string, fixed: boolean): string?
	if fixed then
		return nil
	end
	local kind = string.match(name, "^([%a]+)_%d+$")
	if kind == "ArbolDecorativo" or kind == "PalmeraPlaya" or kind == "Manzano" then
		return "Axe"
	end
	if
		kind == "ArbustoDecorativo"
		or kind == "FlorDecorativa"
		or kind == "ArbustoBayas"
		or kind == "PlantaSilvestre"
	then
		return "Shovel"
	end
	return nil
end

function InteractionRules.CanInteract(
	resourceType: string?,
	isReady: boolean,
	equippedTool: string,
	requiredTool: string?,
	clearTool: string?
): boolean
	if
		clearTool
		and clearTool == equippedTool
		and (
			resourceType == "Decorative"
			or resourceType == "FruitTree"
			or resourceType == "Forageable"
		)
	then
		return true
	end
	if not resourceType or resourceType == "Decorative" then
		return false
	end

	if resourceType == "MagicUpgradeTree" then
		return true
	end

	-- Puentes y rampas dañados, tiendas del pueblo, mesa de carga y letreros de TP natural: clic directo siempre válido
	if
		resourceType == "RepairableStructure"
		or resourceType == "TownShop"
		or resourceType == "TeleportSign"
		or resourceType == "LoadingTableBasket"
	then
		return isReady
	end

	local effectiveTool =
		InteractionRules.ResolveEffectiveTool(resourceType, equippedTool, requiredTool)

	-- Obstáculos iniciales permanentes (Capa 4: Maleza, Hojas, Ramas, Tronco, Piedra, Escombro)
	if resourceType == "Debris" then
		if not isReady then
			return false
		end
		if requiredTool == "FistOrRake" then
			return effectiveTool == "Fist" or effectiveTool == "Rake"
		end
		if requiredTool == "FistOrAxe" then
			return effectiveTool == "Fist" or effectiveTool == "Axe"
		end
		if requiredTool and requiredTool ~= "" then
			return effectiveTool == requiredTool
		end
		return effectiveTool == "Fist"
	end

	-- Depósitos de mina/cantera (futuro/extensible)
	if resourceType == "MineralDeposit" then
		return isReady and effectiveTool == "Pickaxe"
	end

	-- Cultivos sembrados en la grilla (TilledCrop, BushCrop, TreeCrop)
	if resourceType == "PlantedCrop" then
		-- Con herramienta de retiro (Shovel para plantas/arbustos, Axe DELIBERADO para árboles frutales) se puede quitar siempre
		if requiredTool and requiredTool ~= "" and equippedTool == requiredTool then
			return true
		end
		-- Regar cualquier cultivo en crecimiento (o maduro) con WateringCan
		if equippedTool == "WateringCan" then
			return true
		end
		-- Cosechar solo si está maduro con mano vacía o guadaña
		if isReady and (equippedTool == "Fist" or equippedTool == "Scythe") then
			return true
		end
		return false
	end

	-- Casilla de tierra labrada vacía
	if resourceType == "TilledSoil" then
		if equippedTool == "Shovel" or equippedTool == "WateringCan" then
			return true
		end
		return false
	end

	-- Tocón de árbol talable: solo se retira deliberadamente con Pala (libera la celda para siempre)
	if resourceType == "TreeStump" then
		return isReady and equippedTool == "Shovel"
	end

	if not isReady then
		return false
	end

	if requiredTool and requiredTool ~= "" then
		return effectiveTool == requiredTool
	end

	if resourceType == "ChoppableTree" then
		return effectiveTool == "Axe"
	end

	if resourceType == "FruitTree" or resourceType == "Forageable" then
		return effectiveTool == "Fist"
	end

	return false
end

return InteractionRules

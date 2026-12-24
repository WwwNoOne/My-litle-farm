--!strict
-- Lógica pura (sin APIs de Roblox) para carga, descarga, capacidad y venta logística de cosechas V1.

local LogisticsMath = {}

function LogisticsMath.GetCargoCount(cargo: { [string]: number }): number
	local total = 0
	for _, qty in pairs(cargo) do
		if qty > 0 then
			total += math.floor(qty)
		end
	end
	return total
end

function LogisticsMath.GetRemainingSpace(cargo: { [string]: number }, capacity: number): number
	return math.max(0, math.floor(capacity) - LogisticsMath.GetCargoCount(cargo))
end

-- Carga hasta el límite de capacidad y devuelve (cargado, sobrante).
function LogisticsMath.AddCargo(
	cargo: { [string]: number },
	itemId: string,
	amount: number,
	capacity: number
): (number, number)
	local req = math.max(0, math.floor(amount))
	if req == 0 then
		return 0, 0
	end
	local space = LogisticsMath.GetRemainingSpace(cargo, capacity)
	local loaded = math.min(req, space)
	local overflow = req - loaded
	if loaded > 0 then
		cargo[itemId] = (cargo[itemId] or 0) + loaded
	end
	return loaded, overflow
end

-- Transfiere todos los productos elegibles de un mapa a otro respetando la capacidad destino.
function LogisticsMath.TransferItems(
	source: { [string]: number },
	dest: { [string]: number },
	destCapacity: number,
	allowedIds: { [string]: boolean }?
): number
	local movedTotal = 0
	for itemId, qty in pairs(source) do
		if qty > 0 and (not allowedIds or allowedIds[itemId]) then
			local space = LogisticsMath.GetRemainingSpace(dest, destCapacity)
			if space <= 0 then
				break
			end
			local take = math.min(math.floor(qty), space)
			if take > 0 then
				dest[itemId] = (dest[itemId] or 0) + take
				local left = qty - take
				source[itemId] = if left > 0 then left else nil
				movedTotal += take
			end
		end
	end
	return movedTotal
end

-- Calcula el valor total de venta de la carga según tabla de precios y multiplicador de tienda.
function LogisticsMath.ComputeSellTotal(
	cargo: { [string]: number },
	priceById: { [string]: number },
	multiplier: number
): (number, number)
	local mult = math.max(0, multiplier)
	local coins = 0
	local items = 0
	for itemId, qty in pairs(cargo) do
		local price = priceById[itemId]
		if price and price > 0 and qty > 0 then
			local count = math.floor(qty)
			coins += math.floor(price * count * mult + 0.5)
			items += count
		end
	end
	return coins, items
end

export type SellableEntry = {
	Id: string,
	Name: string,
	Quantity: number,
	UnitPrice: number,
	Shops: { [string]: boolean },
}

-- Filtra productos vendibles por tienda ("All" | "Market" | "Restaurant") y ordena por precio ("PriceDesc" | "PriceAsc").
function LogisticsMath.FilterAndSortSellables(
	entries: { SellableEntry },
	shopFilter: string,
	sortOrder: string
): { SellableEntry }
	local out: { SellableEntry } = {}
	for _, entry in ipairs(entries) do
		if entry.Quantity > 0 then
			if shopFilter == "All" or (entry.Shops and entry.Shops[shopFilter] == true) then
				table.insert(out, entry)
			end
		end
	end

	table.sort(out, function(a, b)
		if a.UnitPrice ~= b.UnitPrice then
			if sortOrder == "PriceAsc" then
				return a.UnitPrice < b.UnitPrice
			end
			return a.UnitPrice > b.UnitPrice
		end
		return a.Name < b.Name
	end)

	return out
end

return LogisticsMath

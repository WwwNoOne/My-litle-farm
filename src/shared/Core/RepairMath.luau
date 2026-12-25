--!strict
-- Lógica pura (sin APIs de Roblox) para validación de costos de reparación y golpes a escombros.
-- «Coins» es el dinero de quien cobra: monedas, o gemas si se indica al dar formato al texto.

export type Currency = "Coins" | "Gems"

export type MissingResources = {
	Wood: number,
	Stone: number,
	Coins: number,
}

local RepairMath = {}

local function formatGems(amount: number): string
	return if amount == 1 then "1 gema" else `{amount} gemas`
end

function RepairMath.CanAfford(
	wood: number,
	stone: number,
	coins: number,
	costWood: number,
	costStone: number,
	costCoins: number
): (boolean, MissingResources)
	local missingWood = math.max(0, costWood - wood)
	local missingStone = math.max(0, costStone - stone)
	local missingCoins = math.max(0, costCoins - coins)

	local affordable = missingWood == 0 and missingStone == 0 and missingCoins == 0
	return affordable, {
		Wood = missingWood,
		Stone = missingStone,
		Coins = missingCoins,
	}
end

function RepairMath.DeductCost(
	wood: number,
	stone: number,
	coins: number,
	costWood: number,
	costStone: number,
	costCoins: number
): (number, number, number)
	return math.max(0, wood - costWood),
		math.max(0, stone - costStone),
		math.max(0, coins - costCoins)
end

function RepairMath.FormatCostSummary(
	costWood: number,
	costStone: number,
	costCoins: number,
	currency: Currency?
): string
	local parts: { string } = {}
	if costWood > 0 then
		table.insert(parts, `Madera x{costWood}`)
	end
	if costStone > 0 then
		table.insert(parts, `Piedra x{costStone}`)
	end
	if costCoins > 0 then
		table.insert(parts, if currency == "Gems" then formatGems(costCoins) else `{costCoins} M`)
	end
	return if #parts > 0 then table.concat(parts, " · ") else "Gratis"
end

function RepairMath.FormatMissingSummary(missing: MissingResources, currency: Currency?): string
	local parts: { string } = {}
	if missing.Wood > 0 then
		table.insert(parts, `Madera x{missing.Wood}`)
	end
	if missing.Stone > 0 then
		table.insert(parts, `Piedra x{missing.Stone}`)
	end
	if missing.Coins > 0 then
		table.insert(
			parts,
			if currency == "Gems" then formatGems(missing.Coins) else `{missing.Coins} monedas`
		)
	end
	return table.concat(parts, ", ")
end

function RepairMath.ApplyDebrisHit(currentHp: number, power: number): (number, boolean)
	local dmg = math.max(1, math.floor(power))
	local remaining = math.max(0, currentHp - dmg)
	return remaining, remaining == 0
end

return RepairMath

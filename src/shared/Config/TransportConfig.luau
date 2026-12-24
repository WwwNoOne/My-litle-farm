--!strict
-- Progresión logística de transporte de cosechas (V1: Canasta -> Caja -> Carrito Manual).
-- Referencia: docs/GDD.md#transporte-y-progresión-logística-de-las-cosechas

export type TransportTierDef = {
	Id: string,
	Order: number,
	DisplayName: string,
	Capacity: number,
	CostCoins: number,
	CostWood: number,
	CostStone: number,
	UnlockedByDefault: boolean,
	Description: string,
}

local TransportConfig = {
	DefaultTier = "Canasta",

	Order = {
		"Canasta",
		"Caja",
		"CarritoManual",
	},

	Tiers = {
		Canasta = {
			Id = "Canasta",
			Order = 1,
			DisplayName = "Canasta",
			Capacity = 12,
			CostCoins = 0,
			CostWood = 0,
			CostStone = 0,
			UnlockedByDefault = true,
			Description = "Canasta inicial de mano para llevar hasta 12 productos al Mercado.",
		},
		Caja = {
			Id = "Caja",
			Order = 2,
			DisplayName = "Caja de Cosecha",
			Capacity = 24,
			CostCoins = 80,
			CostWood = 10,
			CostStone = 0,
			UnlockedByDefault = false,
			Description = "Caja reforzada de madera con el doble de capacidad (24 productos).",
		},
		CarritoManual = {
			Id = "CarritoManual",
			Order = 3,
			DisplayName = "Carrito Manual",
			Capacity = 96,
			CostCoins = 220,
			CostWood = 24,
			CostStone = 8,
			UnlockedByDefault = false,
			Description = "Carrito de 4 cajas (96 productos) para grandes viajes al Mercado.",
		},
	} :: { [string]: TransportTierDef },
}

function TransportConfig.GetTier(tierId: string): TransportTierDef
	return TransportConfig.Tiers[tierId] or TransportConfig.Tiers.Canasta
end

function TransportConfig.GetCapacity(tierId: string): number
	return TransportConfig.GetTier(tierId).Capacity
end

return table.freeze(TransportConfig)

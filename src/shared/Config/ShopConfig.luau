--!strict
-- Catálogo oficial de comercios del Pueblo Central (V1 activos: Mercado, Vivero y Ferretería).

export type ShopDefinition = {
	Id: string,
	DisplayName: string,
	MerchantName: string,
	Role: string,
	EnabledInV1: boolean,
	PriceMultiplier: number,
}

export type HardwareOffer = {
	Id: string,
	DisplayName: string,
	Kind: "Material" | "TransportUpgrade",
	TargetId: string,
	GrantAmount: number,
	CostCoins: number,
	CostWood: number,
	CostStone: number,
	Description: string,
}

local ShopConfig = {
	MaxShopInteractionDistance = 36,
	TeleportCooldownSeconds = 2.2,

	Shops = {
		Market = {
			Id = "Market",
			DisplayName = "Mercado de Claudia",
			MerchantName = "Sra. Claudia",
			Role = "SellProduce",
			EnabledInV1 = true,
			PriceMultiplier = 1.0,
		},
		Nursery = {
			Id = "Nursery",
			DisplayName = "Vivero de Alfred",
			MerchantName = "Alfred",
			Role = "BuySeeds",
			EnabledInV1 = true,
			PriceMultiplier = 1.0,
		},
		Hardware = {
			Id = "Hardware",
			DisplayName = "Ferretería de Juan",
			MerchantName = "Juan",
			Role = "BuyMaterials",
			EnabledInV1 = true,
			PriceMultiplier = 1.0,
		},
		Blacksmith = {
			Id = "Blacksmith",
			DisplayName = "Herrería de Sara",
			MerchantName = "Sara",
			Role = "CraftTools",
			EnabledInV1 = false,
			PriceMultiplier = 1.0,
		},
		Restaurant = {
			Id = "Restaurant",
			DisplayName = "Restaurante y Panadería",
			MerchantName = "Mei Wei y Chen Bao",
			Role = "DailyOrders",
			EnabledInV1 = false,
			PriceMultiplier = 1.35,
		},
		AnimalShop = {
			Id = "AnimalShop",
			DisplayName = "Tienda de Animales",
			MerchantName = "Víctor",
			Role = "BuyAnimals",
			EnabledInV1 = false,
			PriceMultiplier = 1.0,
		},
	} :: { [string]: ShopDefinition },

	-- Precios base de productos no definidos en CropConfig (frutas silvestres y recursos)
	ExtraSellPrices = {
		Apple = 8,
		WildBerry = 7,
		WildHerb = 6,
		Fiber = 2,
		MagicEssence = 15,
	} :: { [string]: number },

	ExtraDisplayNames = {
		Apple = "Manzana",
		WildBerry = "Bayas Silvestres",
		WildHerb = "Hierba Silvestre",
		Fiber = "Fibra Vegetal",
		MagicEssence = "Esencia Mágica",
	} :: { [string]: string },

	-- Tiendas que aceptan/demandan cada producto (usado por los filtros de la Zona de Carga)
	ItemShopTags = {
		Turnip = { Market = true, Restaurant = true },
		Carrot = { Market = true, Restaurant = true },
		Pumpkin = { Market = true, Restaurant = true },
		Strawberry = { Market = true, Restaurant = true },
		Tomato = { Market = true, Restaurant = true },
		BlueberryBush = { Market = true, Restaurant = true },
		AppleTree = { Market = true, Restaurant = true },
		Apple = { Market = true, Restaurant = true },
		WildBerry = { Market = true, Restaurant = true },
		WildHerb = { Market = true, Restaurant = true },
		Fiber = { Market = true },
		MagicEssence = { Market = true },
	} :: { [string]: { [string]: boolean } },

	ItemColors = {
		Apple = { 224, 58, 52 },
		WildBerry = { 204, 64, 118 },
		WildHerb = { 132, 198, 92 },
		Fiber = { 156, 186, 86 },
		MagicEssence = { 112, 214, 255 },
	} :: { [string]: { number } },

	-- Catálogo V1 de la Ferretería de Juan (materiales básicos + mejoras de transporte V1)
	HardwareOffers = {
		{
			Id = "WoodPack10",
			DisplayName = "Lote de Madera ×10",
			Kind = "Material",
			TargetId = "Wood",
			GrantAmount = 10,
			CostCoins = 25,
			CostWood = 0,
			CostStone = 0,
			Description = "Tablones listos para reparar puentes o construir estructuras.",
		},
		{
			Id = "StonePack10",
			DisplayName = "Lote de Piedra ×10",
			Kind = "Material",
			TargetId = "Stone",
			GrantAmount = 10,
			CostCoins = 30,
			CostWood = 0,
			CostStone = 0,
			Description = "Piedra de cantera para caminos, escaleras y construcciones.",
		},
		{
			Id = "Upgrade_Caja",
			DisplayName = "Caja de Cosecha (Cap. 24)",
			Kind = "TransportUpgrade",
			TargetId = "Caja",
			GrantAmount = 1,
			CostCoins = 80,
			CostWood = 10,
			CostStone = 0,
			Description = "Duplica tu capacidad de transporte de cosechas al Mercado (12 → 24).",
		},
		{
			Id = "Upgrade_CarritoManual",
			DisplayName = "Carrito Manual (Cap. 96)",
			Kind = "TransportUpgrade",
			TargetId = "CarritoManual",
			GrantAmount = 1,
			CostCoins = 220,
			CostWood = 24,
			CostStone = 8,
			Description = "Transporta hasta 4 cajas (96 productos) en cada viaje al Pueblo.",
		},
	} :: { HardwareOffer },
}

function ShopConfig.GetShop(shopId: string): ShopDefinition?
	return ShopConfig.Shops[shopId]
end

function ShopConfig.GetHardwareOffer(offerId: string): HardwareOffer?
	for _, offer in ipairs(ShopConfig.HardwareOffers) do
		if offer.Id == offerId then
			return offer
		end
	end
	return nil
end

return table.freeze(ShopConfig)

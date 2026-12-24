--!strict
-- Catálogo data-driven del Modo Construcción (prefabricados + decoración exterior en grilla 8x8).
-- Al agregar más elementos a cualquier categoría, la UI crea nuevas páginas automáticamente.

export type BuildCategory = "Edificios" | "Cercas" | "Caminos" | "Maquinaria" | "Decoracion"

export type BuildItemDef = {
	Id: string,
	DisplayName: string,
	Category: BuildCategory,
	FootprintX: number,
	FootprintZ: number,
	CostCoins: number,
	CostWood: number,
	CostStone: number,
	ModelName: string,
	ShortIcon: string,
	IconAsset: string,
	Description: string,
}

local BuildConfig = {
	SlotsPerPage = 4,
	MaxPlacementDistance = 44,
	ActionCooldownSeconds = 0.15,
	BaseWalkSpeed = 16,
	PathWalkSpeedBonus = 0.15, -- +15% de velocidad opcional al caminar sobre caminos colocados

	Categories = {
		{ Id = "Edificios", Label = "Edificios" },
		{ Id = "Cercas", Label = "Cercas" },
		{ Id = "Caminos", Label = "Caminos" },
		{ Id = "Maquinaria", Label = "Maquinaria" },
		{ Id = "Decoracion", Label = "Decoración" },
	},

	Items = {
		-- Edificios
		{
			Id = "Granero",
			DisplayName = "Granero",
			Category = "Edificios",
			FootprintX = 5,
			FootprintZ = 4,
			CostCoins = 250,
			CostWood = 20,
			CostStone = 10,
			ModelName = "Granero_1",
			ShortIcon = "GR",
			IconAsset = "",
			Description = "Refugio amplio para ganado y almacenamiento agrícola.",
		},
		{
			Id = "Gallinero",
			DisplayName = "Gallinero",
			Category = "Edificios",
			FootprintX = 3,
			FootprintZ = 3,
			CostCoins = 120,
			CostWood = 15,
			CostStone = 0,
			ModelName = "Gallinero_1",
			ShortIcon = "GA",
			IconAsset = "",
			Description = "Caseta acogedora para criar gallinas en V2.",
		},
		{
			Id = "Molino",
			DisplayName = "Molino",
			Category = "Edificios",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 180,
			CostWood = 18,
			CostStone = 8,
			ModelName = "Molino_1",
			ShortIcon = "MO",
			IconAsset = "",
			Description = "Molino de viento clásico para tu granja.",
		},
		{
			Id = "Silo",
			DisplayName = "Silo",
			Category = "Edificios",
			FootprintX = 2,
			FootprintZ = 2,
			CostCoins = 140,
			CostWood = 10,
			CostStone = 12,
			ModelName = "Silo_1",
			ShortIcon = "SI",
			IconAsset = "",
			Description = "Almacena grano y forraje junto a tus cultivos.",
		},
		-- Cercas
		{
			Id = "CercaMadera",
			DisplayName = "Cerca de Madera",
			Category = "Cercas",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 0,
			CostWood = 4,
			CostStone = 0,
			ModelName = "CercaGranja_1",
			ShortIcon = "CM",
			IconAsset = "",
			Description = "Tramo de valla rústica para delimitar corrales y huertas.",
		},
		{
			Id = "PuertaCerca",
			DisplayName = "Puerta de Madera",
			Category = "Cercas",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 0,
			CostWood = 6,
			CostStone = 0,
			ModelName = "PuertaCerca_1",
			ShortIcon = "PC",
			IconAsset = "",
			Description = "Acceso abatible para tus cercados.",
		},
		-- Caminos (opcionales con bono de velocidad +15%)
		{
			Id = "CaminoTierra",
			DisplayName = "Sendero Tierra",
			Category = "Caminos",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 5,
			CostWood = 0,
			CostStone = 0,
			ModelName = "CaminoTierra_1",
			ShortIcon = "CT",
			IconAsset = "",
			Description = "Camino opcional. Otorga +15% de velocidad al caminar encima.",
		},
		{
			Id = "CaminoPiedra",
			DisplayName = "Baldosa Piedra",
			Category = "Caminos",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 8,
			CostWood = 0,
			CostStone = 2,
			ModelName = "CaminoPiedra_1",
			ShortIcon = "CP",
			IconAsset = "",
			Description = "Camino empedrado opcional con +15% de velocidad al caminar.",
		},
		-- Maquinaria
		{
			Id = "Compostador",
			DisplayName = "Compostador",
			Category = "Maquinaria",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 80,
			CostWood = 10,
			CostStone = 0,
			ModelName = "Compostador_1",
			ShortIcon = "CO",
			IconAsset = "",
			Description = "Convierte residuos orgánicos en fertilizante (P2).",
		},
		-- Decoración exterior
		{
			Id = "BancoMadera",
			DisplayName = "Banco de Madera",
			Category = "Decoracion",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 30,
			CostWood = 6,
			CostStone = 0,
			ModelName = "BancoExterior_1",
			ShortIcon = "BM",
			IconAsset = "",
			Description = "Banco acogedor para decorar plazas y miradores.",
		},
		{
			Id = "FarolJardin",
			DisplayName = "Farol de Jardín",
			Category = "Decoracion",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 40,
			CostWood = 4,
			CostStone = 2,
			ModelName = "FarolExterior_1",
			ShortIcon = "FJ",
			IconAsset = "",
			Description = "Ilumina suavemente los caminos al atardecer.",
		},
		{
			Id = "MacetaFlores",
			DisplayName = "Maceta Floral",
			Category = "Decoracion",
			FootprintX = 1,
			FootprintZ = 1,
			CostCoins = 25,
			CostWood = 2,
			CostStone = 0,
			ModelName = "MacetaExterior_1",
			ShortIcon = "MF",
			IconAsset = "",
			Description = "Adorno floral para la entrada de tu granja.",
		},
	} :: { BuildItemDef },
}

function BuildConfig.GetByCategory(category: string): { BuildItemDef }
	local out: { BuildItemDef } = {}
	for _, item in ipairs(BuildConfig.Items) do
		if item.Category == category then
			table.insert(out, item)
		end
	end
	return out
end

function BuildConfig.GetById(id: string): BuildItemDef?
	for _, item in ipairs(BuildConfig.Items) do
		if item.Id == id then
			return item
		end
	end
	return nil
end

return table.freeze(BuildConfig)

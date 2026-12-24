--!strict
-- Catálogo oficial de las 6 HERRAMIENTAS FIJAS del jugador.
-- Regla de diseño: nunca habrá más de 6 herramientas; estas 6 suben de nivel/mejora progresivamente.

export type ToolDefinition = {
	Id: string,
	ToolKind: string,
	DisplayName: string,
	ShortIcon: string, -- Símbolo simple temporal (reemplazable por IconAsset en fase de Arte)
	IconAsset: string, -- rbxassetid:// cuando se agregue el arte final
	Color: { number },
	ChopPower: number,
	MinePower: number,
	MaxLevel: number,
	Description: string,
}

local ToolConfig = {
	MaxSlots = 6,

	Order = {
		"Hoe",
		"WateringCan",
		"Shovel",
		"Axe",
		"Pickaxe",
		"Rake",
	},

	Tools = {
		Hoe = {
			Id = "Hoe",
			ToolKind = "Hoe",
			DisplayName = "Azada",
			ShortIcon = "AZ",
			IconAsset = "",
			Color = { 168, 132, 88 },
			ChopPower = 0,
			MinePower = 0,
			MaxLevel = 5,
			Description = "Labra casillas de tierra (8×8) en pasto plano para plantar cultivos.",
		},
		WateringCan = {
			Id = "WateringCan",
			ToolKind = "WateringCan",
			DisplayName = "Regadera",
			ShortIcon = "RG",
			IconAsset = "",
			Color = { 78, 152, 206 },
			ChopPower = 0,
			MinePower = 0,
			MaxLevel = 5,
			Description = "Riega tus cultivos para acelerar su crecimiento (+50% opcional).",
		},
		Shovel = {
			Id = "Shovel",
			ToolKind = "Shovel",
			DisplayName = "Pala",
			ShortIcon = "PA",
			IconAsset = "",
			Color = { 142, 146, 152 },
			ChopPower = 0,
			MinePower = 0,
			MaxLevel = 5,
			Description = "Retira tocones, arbustos, flores, hierbas y cultivos. Devuelve tierra labrada a pasto.",
		},
		Axe = {
			Id = "Axe",
			ToolKind = "Axe",
			DisplayName = "Hacha",
			ShortIcon = "HA",
			IconAsset = "",
			Color = { 196, 86, 68 },
			ChopPower = 1,
			MinePower = 0,
			MaxLevel = 5,
			Description = "Se activa automáticamente desde Mano al talar árboles/troncos, o manualmente para retirar frutales, palmeras y árboles de sombra.",
		},
		Pickaxe = {
			Id = "Pickaxe",
			ToolKind = "Pickaxe",
			DisplayName = "Pico",
			ShortIcon = "PI",
			IconAsset = "",
			Color = { 126, 132, 148 },
			ChopPower = 0,
			MinePower = 1,
			MaxLevel = 5,
			Description = "Se activa automáticamente desde Mano al picar rocas, escombros y minerales.",
		},
		Rake = {
			Id = "Rake",
			ToolKind = "Rake",
			DisplayName = "Rastrillo",
			ShortIcon = "RA",
			IconAsset = "",
			Color = { 184, 142, 76 },
			ChopPower = 0,
			MinePower = 0,
			MaxLevel = 5,
			Description = "Se activa automáticamente en el grupo Mano/Hacha/Pico/Rastrillo para barrer hojas y maleza.",
		},
	} :: { [string]: ToolDefinition },
}

return table.freeze(ToolConfig)

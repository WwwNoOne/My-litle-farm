--!strict
-- Ambiente del claro del Árbol Mágico. Solo afecta a la iluminación local de cada jugador.

local MagicForestConfig = {
	CenterX = -5,
	CenterZ = 802,
	InnerRadius = 62, -- ambiente completo
	OuterRadius = 118, -- fuera de aquí, luz normal del valle
	MaxHeight = 40, -- por encima están los acantilados, con la luz del valle

	BlendPerSecond = 0.9,

	Ambient = { 74, 104, 112 },
	OutdoorAmbient = { 84, 122, 126 },
	Brightness = 1.7,
	AtmosphereColor = { 126, 196, 186 },
	AtmosphereDecay = { 60, 118, 116 },
	AtmosphereDensity = 0.4,

	-- Cinta de luz que gira alrededor del tronco
	SwirlCenter = { -38.5, 24, 798.2 },
	SwirlRadius = 13,
	SwirlHeight = 3.5,
	SwirlSeconds = 7,
}

return table.freeze(MagicForestConfig)

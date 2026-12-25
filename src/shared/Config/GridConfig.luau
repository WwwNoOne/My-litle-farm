--!strict
-- Configuración global de la grilla libre 8x8 studs sobre Valle de la Estrella.

export type NoBuildRect = {
	Name: string,
	MinX: number,
	MaxX: number,
	MinZ: number,
	MaxZ: number,
}

local GridConfig = {
	CellSize = 8,
	OriginX = 0,
	OriginZ = 0,
	MaxSlopeDelta = 0.75,
	MaxInteractionDistance = 24,
	ActionCooldownSeconds = 0.08,

	-- Materiales de Terrain permitidos para labrar/plantar/construir
	-- Ground queda reservado para caminos de tierra del jugador (evita labrar encima de caminos).
	AllowedMaterials = {
		Grass = true,
		LeafyGrass = true,
	},

	-- Zonas protegidas donde no se puede labrar ni plantar cultivos libres
	-- (ZonaCasa_1 queda reservada para su editor custom de casa; puentes/escaleras/Salida/Tren protegidos)
	NoBuildZones = {
		{ Name = "ZonaCasa_1", MinX = 88, MaxX = 284, MinZ = 478, MaxZ = 634 },
		{ Name = "Salida", MinX = -150, MaxX = 116, MinZ = 424, MaxZ = 478 },
		{ Name = "CaminoPueblo", MinX = -520, MaxX = -150, MinZ = 400, MaxZ = 580 },
		{ Name = "ZonaCarga_1", MinX = 0, MaxX = 76, MinZ = 351, MaxZ = 433 },
		{ Name = "SpawnLocation", MinX = 236, MaxX = 262, MinZ = 460, MaxZ = 486 },
		{ Name = "BosqueHongos_Centro", MinX = 0, MaxX = 140, MinZ = 724, MaxZ = 908 },
		{ Name = "ViaTren_1", MinX = 728, MaxX = 1472, MinZ = 206, MaxZ = 238 },
		{ Name = "Escalera_1", MinX = 594, MaxX = 636, MinZ = 262, MaxZ = 326 },
		{ Name = "Escalera_2", MinX = 910, MaxX = 952, MinZ = 262, MaxZ = 326 },
		{ Name = "Escalera_3", MinX = 1142, MaxX = 1184, MinZ = 378, MaxZ = 438 },
		{ Name = "Escalera_4", MinX = 794, MaxX = 836, MinZ = 612, MaxZ = 680 },
		{ Name = "Escalera_5", MinX = 1230, MaxX = 1272, MinZ = 550, MaxZ = 622 },
		{ Name = "Escalera_6", MinX = 80, MaxX = 120, MinZ = 318, MaxZ = 390 },
	} :: { NoBuildRect },
}

return table.freeze(GridConfig)

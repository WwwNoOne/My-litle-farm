--!strict
-- Configuración espacial de referencia para la Parcela V1 (960 x 768 studs, origen NW en 0,0,0).
-- Fuente: pending_task.md y docs/references/parcela_v1_greybox.png

export type ZoneRect = {
	Id: string,
	Label: string,
	Category: "Crop" | "Buildable" | "Special" | "Crossing" | "Entrance",
	X: number, -- borde oeste (origen NW)
	Z: number, -- borde norte (origen NW)
	Width: number, -- tamaño en X (studs)
	Depth: number, -- tamaño en Z (studs)
	TargetY: number, -- cota objetivo de la terraza (studs)
	UnlockedInV1Start: boolean,
}

export type RiverNode = {
	X: number,
	Z: number,
	WaterY: number,
}

local PlotLayoutConfig = {
	WidthX = 960,
	DepthZ = 768,
	InitialZoneWidth = 320,
	InitialZoneDepth = 256,

	RiverWidth = 32,
	RiverBankWidth = 12,
	RiverDepth = 6,

	TileSize = 6,
	TileGap = 2,

	SpawnPosition = { X = 90, Y = 8, Z = 738 },

	RiverPath = {
		{ X = 225, Z = 0, WaterY = 46 },
		{ X = 338, Z = 55, WaterY = 44 },
		{ X = 392, Z = 120, WaterY = 41 },
		{ X = 355, Z = 188, WaterY = 36 },
		{ X = 280, Z = 256, WaterY = 30 }, -- Cruce previsto 1
		{ X = 345, Z = 325, WaterY = 23 },
		{ X = 490, Z = 390, WaterY = 17 },
		{ X = 648, Z = 455, WaterY = 12 },
		{ X = 695, Z = 515, WaterY = 8 },
		{ X = 635, Z = 578, WaterY = 4 },
		{ X = 582, Z = 640, WaterY = 1 }, -- Cruce previsto 2
		{ X = 638, Z = 705, WaterY = -2 },
		{ X = 775, Z = 768, WaterY = -4 },
	} :: { RiverNode },

	Zones = {
		-- Zona Inicial (Suroeste: X 0..320, Z 512..768)
		{
			Id = "Entrada_1",
			Label = "Entrada (TP Pueblo)",
			Category = "Entrance",
			X = 48,
			Z = 724,
			Width = 84,
			Depth = 36,
			TargetY = 4,
			UnlockedInV1Start = true,
		},
		{
			Id = "ZonaEdificable_1",
			Label = "Zona edificable (Casa)",
			Category = "Buildable",
			X = 28,
			Z = 564,
			Width = 106,
			Depth = 144,
			TargetY = 4,
			UnlockedInV1Start = true,
		},
		{
			Id = "ZonaCultivo_Inicial",
			Label = "Cultivo inicial (80x64)",
			Category = "Crop",
			X = 158,
			Z = 640,
			Width = 80,
			Depth = 64,
			TargetY = 4,
			UnlockedInV1Start = true,
		},

		-- Reserva de cultivo y Ribera (Sur)
		{
			Id = "ZonaCultivo_Reserva",
			Label = "Reserva de cultivo (208x112)",
			Category = "Crop",
			X = 328,
			Z = 612,
			Width = 208,
			Depth = 112,
			TargetY = 4,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaRibera_1",
			Label = "Ribera (Reserva recreativa)",
			Category = "Special",
			X = 720,
			Z = 590,
			Width = 210,
			Depth = 130,
			TargetY = 2,
			UnlockedInV1Start = false,
		},

		-- Terraza intermedia Oeste (Cultivo 01..04)
		{
			Id = "ZonaCultivo_01",
			Label = "Cultivo 01 (112x96)",
			Category = "Crop",
			X = 12,
			Z = 300,
			Width = 112,
			Depth = 96,
			TargetY = 20,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_02",
			Label = "Cultivo 02 (112x96)",
			Category = "Crop",
			X = 136,
			Z = 300,
			Width = 112,
			Depth = 96,
			TargetY = 20,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_03",
			Label = "Cultivo 03 (112x96)",
			Category = "Crop",
			X = 12,
			Z = 412,
			Width = 112,
			Depth = 96,
			TargetY = 16,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_04",
			Label = "Cultivo 04 (112x96)",
			Category = "Crop",
			X = 136,
			Z = 412,
			Width = 112,
			Depth = 96,
			TargetY = 16,
			UnlockedInV1Start = false,
		},

		-- Terraza baja-media Centro (Cultivo 05..06)
		{
			Id = "ZonaCultivo_05",
			Label = "Cultivo 05 (112x96)",
			Category = "Crop",
			X = 324,
			Z = 460,
			Width = 112,
			Depth = 96,
			TargetY = 10,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_06",
			Label = "Cultivo 06 (112x96)",
			Category = "Crop",
			X = 448,
			Z = 460,
			Width = 112,
			Depth = 96,
			TargetY = 10,
			UnlockedInV1Start = false,
		},

		-- Terraza intermedia-alta Este (Cultivo B, C y Ampliación)
		{
			Id = "ZonaCultivo_B",
			Label = "Cultivo B (96x56)",
			Category = "Crop",
			X = 460,
			Z = 270,
			Width = 96,
			Depth = 56,
			TargetY = 26,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_C",
			Label = "Cultivo C (128x112)",
			Category = "Crop",
			X = 612,
			Z = 270,
			Width = 128,
			Depth = 112,
			TargetY = 26,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaEdificable_2",
			Label = "Zona edificable (Ampliación)",
			Category = "Buildable",
			X = 776,
			Z = 300,
			Width = 152,
			Depth = 140,
			TargetY = 26,
			UnlockedInV1Start = false,
		},

		-- Terraza alta Norte (Exploración, Cultivo A, Pradera, Mirador)
		{
			Id = "ZonaExploracion_1",
			Label = "Exploración (Zona alta)",
			Category = "Special",
			X = 20,
			Z = 24,
			Width = 132,
			Depth = 166,
			TargetY = 48,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaCultivo_A",
			Label = "Cultivo A (180x144)",
			Category = "Crop",
			X = 470,
			Z = 30,
			Width = 180,
			Depth = 144,
			TargetY = 44,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaPradera_1",
			Label = "Pradera (Reserva animales)",
			Category = "Special",
			X = 710,
			Z = 32,
			Width = 226,
			Depth = 158,
			TargetY = 52,
			UnlockedInV1Start = false,
		},
		{
			Id = "ZonaMirador_1",
			Label = "Mirador (+68)",
			Category = "Special",
			X = 760,
			Z = 206,
			Width = 170,
			Depth = 48,
			TargetY = 68,
			UnlockedInV1Start = false,
		},

		-- Cruces previstos del río (Capa 2: Puentes)
		{
			Id = "CrucePrevisto_1",
			Label = "Cruce previsto 1 (Puente)",
			Category = "Crossing",
			X = 254,
			Z = 248,
			Width = 52,
			Depth = 16,
			TargetY = 33,
			UnlockedInV1Start = false,
		},
		{
			Id = "CrucePrevisto_2",
			Label = "Cruce previsto 2 (Puente)",
			Category = "Crossing",
			X = 556,
			Z = 632,
			Width = 52,
			Depth = 16,
			TargetY = 4,
			UnlockedInV1Start = false,
		},
	} :: { ZoneRect },
}

return table.freeze(PlotLayoutConfig)

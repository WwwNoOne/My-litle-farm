--!strict
-- Forma provisional de cada pieza de construcción, solo como datos (PieceBuilder crea las Parts).
-- Medidas en studs respecto al centro de la base de la pieza. El frente mira a -Z.
-- Cuando exista el modelo final en ReplicatedStorage.Assets, su receta deja de usarse.

local HouseLayout = require("../Core/HouseLayout")

export type Vec = { number }

export type PartSpec = {
	Name: string,
	Shape: string, -- "Block" | "Cylinder" | "Ball" | "Wedge"
	Size: Vec, -- ancho, alto, fondo
	At: Vec, -- x, altura de la base, z
	Color: string,
	Material: string,
	Solid: boolean,
	Transparency: number,
	Axis: string, -- eje de los cilindros: "X" | "Y" | "Z"
	Pitch: number, -- giros en grados sobre el centro de la parte
	Yaw: number,
	Roll: number,
	Light: number?, -- alcance de la luz
	Overhang: boolean, -- puede sobresalir de la medida (copas de árbol)
}

type Opts = {
	Solid: boolean?,
	Transparency: number?,
	Axis: string?,
	Pitch: number?,
	Yaw: number?,
	Roll: number?,
	Light: number?,
	Overhang: boolean?,
}

local PieceRecipes = {
	Colors = {
		Wood = { 168, 118, 72 },
		WoodLight = { 196, 150, 96 },
		WoodDark = { 112, 76, 46 },
		Cream = { 246, 236, 214 },
		Red = { 186, 62, 54 },
		Brick = { 194, 102, 82 },
		Stone = { 168, 164, 156 },
		StoneDark = { 122, 118, 112 },
		Metal = { 84, 88, 96 },
		Black = { 46, 46, 50 },
		Sage = { 112, 158, 94 },
		Leaf = { 88, 152, 76 },
		LeafDark = { 66, 122, 62 },
		Pink = { 246, 118, 162 },
		Yellow = { 248, 204, 84 },
		Glow = { 255, 232, 162 },
		Fire = { 255, 148, 62 },
		Glass = { 196, 232, 246 },
		Water = { 92, 172, 206 },
		Earth = { 166, 128, 86 },
		Soil = { 92, 64, 42 },
		Clay = { 196, 108, 72 },
		Blue = { 82, 132, 186 },
		White = { 255, 252, 246 },
		Fabric = { 218, 178, 128 },
	} :: { [string]: Vec },

	Recipes = {} :: { [string]: { PartSpec } },
}

local function part(
	shape: string,
	name: string,
	size: Vec,
	at: Vec,
	color: string,
	material: string,
	opts: Opts?
): PartSpec
	local o: Opts = opts or {}
	return {
		Name = name,
		Shape = shape,
		Size = size,
		At = at,
		Color = color,
		Material = material,
		Solid = o.Solid ~= false,
		Transparency = o.Transparency or 0,
		Axis = o.Axis or "Y",
		Pitch = o.Pitch or 0,
		Yaw = o.Yaw or 0,
		Roll = o.Roll or 0,
		Light = o.Light,
		Overhang = o.Overhang == true,
	}
end

local function box(name: string, size: Vec, at: Vec, color: string, material: string, opts: Opts?)
	return part("Block", name, size, at, color, material, opts)
end

local function cyl(name: string, size: Vec, at: Vec, color: string, material: string, opts: Opts?)
	return part("Cylinder", name, size, at, color, material, opts)
end

local function ball(name: string, d: number, at: Vec, color: string, opts: Opts?)
	return part("Ball", name, { d, d, d }, at, color, "SmoothPlastic", opts)
end

local DECOR: Opts = { Solid = false }

-- Une listas de partes; permite componer piezas con los ayudantes de abajo.
local function join(...: { PartSpec }): { PartSpec }
	local out: { PartSpec } = {}
	for _, list in ipairs({ ... }) do
		for _, p in ipairs(list) do
			table.insert(out, p)
		end
	end
	return out
end

-- Tejado a dos aguas con la cumbrera a lo largo de X.
local function gable(w: number, h: number, d: number, y: number, color: string): { PartSpec }
	return {
		part("Wedge", "RoofFront", { w, h, d / 2 }, { 0, y, -d / 4 }, color, "Slate"),
		part("Wedge", "RoofBack", { w, h, d / 2 }, { 0, y, d / 4 }, color, "Slate", { Yaw = 180 }),
	}
end

local function wheels(xs: Vec, z: number, d: number): { PartSpec }
	local out: { PartSpec } = {}
	for _, x in ipairs(xs) do
		for _, side in ipairs({ -1, 1 }) do
			table.insert(
				out,
				cyl("Wheel", { d, d, 0.8 }, { x, 0, side * z }, "Black", "SmoothPlastic", {
					Axis = "Z",
				})
			)
		end
	end
	return out
end

local function legs(w: number, h: number, d: number, t: number): { PartSpec }
	local out: { PartSpec } = {}
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			table.insert(
				out,
				box(
					"Leg",
					{ t, h, t },
					{ sx * (w - t) / 2, 0, sz * (d - t) / 2 },
					"WoodDark",
					"Wood"
				)
			)
		end
	end
	return out
end

-- Postes en los dos extremos: tapan la esquina donde se unen dos paredes o cercas.
local function endPosts(length: number, h: number, t: number, color: string): { PartSpec }
	return {
		box("PostL", { t, h, t }, { -length / 2, 0, 0 }, color, "SmoothPlastic"),
		box("PostR", { t, h, t }, { length / 2, 0, 0 }, color, "SmoothPlastic"),
	}
end

local function flowers(points: { Vec }, y: number): { PartSpec }
	local colors = { "Pink", "Yellow", "White", "Red" }
	local out: { PartSpec } = {}
	for i, p in ipairs(points) do
		table.insert(
			out,
			ball("Blossom", 0.9, { p[1], y, p[2] }, colors[(i - 1) % #colors + 1], DECOR)
		)
	end
	return out
end

local R = PieceRecipes.Recipes

----------------------------------------------------------------
-- GRANJA: estructuras
----------------------------------------------------------------
R.Granero = join({
	box("Body", { 37, 14, 28 }, { 0, 0, 0 }, "Red", "WoodPlanks"),
	box("Door", { 12, 11, 0.6 }, { 0, 0, -14.2 }, "Cream", "WoodPlanks", DECOR),
	box("Loft", { 5, 3.4, 0.6 }, { 0, 14.6, -7.6 }, "Cream", "WoodPlanks", DECOR),
}, gable(39.5, 9.5, 31.5, 14, "WoodDark"))

R.Garaje = join({
	box("WallBack", { 37, 13, 1.2 }, { 0, 0, 14 }, "Cream", "WoodPlanks"),
	box("WallL", { 1.2, 13, 28 }, { -18, 0, 0 }, "Cream", "WoodPlanks"),
	box("WallR", { 1.2, 13, 28 }, { 18, 0, 0 }, "Cream", "WoodPlanks"),
	box("PostFront", { 1.4, 13, 1.4 }, { 0, 0, -13.4 }, "WoodDark", "Wood"),
	box("Ceiling", { 37.2, 0.8, 29.2 }, { 0, 13, 0 }, "WoodLight", "WoodPlanks"),
}, gable(39.5, 8, 31.5, 13.8, "Metal"))

R.Gallinero = join({
	box("Body", { 20, 10, 18 }, { 0, 1.5, 0 }, "WoodLight", "WoodPlanks"),
	box("Base", { 21, 1.5, 19 }, { 0, 0, 0 }, "StoneDark", "Slate"),
	box("Door", { 4, 5, 0.6 }, { 0, 1.5, -9.2 }, "WoodDark", "Wood", DECOR),
	box(
		"Ramp",
		{ 3, 0.3, 3 },
		{ 0, 0.7, -10.4 },
		"Wood",
		"WoodPlanks",
		{ Pitch = -28, Solid = false }
	),
	box("WindowL", { 3, 3, 0.5 }, { -6, 5.5, -9.1 }, "Glass", "SmoothPlastic", DECOR),
	box("WindowR", { 3, 3, 0.5 }, { 6, 5.5, -9.1 }, "Glass", "SmoothPlastic", DECOR),
}, gable(23, 7, 22, 11.5, "Red"))

R.Establo = join({
	box("Body", { 45, 12, 19 }, { 0, 0, 1.5 }, "Wood", "WoodPlanks"),
}, gable(47.5, 8, 23.5, 12, "Red"))
for i = -2, 2 do
	table.insert(
		R.Establo,
		box("Stall", { 5.6, 7, 0.6 }, { i * 8.6, 0, -8.2 }, "WoodDark", "WoodPlanks", DECOR)
	)
end

R.Cobertizo = join({
	box("Body", { 13, 9, 12 }, { 0, 0, 0.5 }, "Sage", "WoodPlanks"),
	box("Door", { 4.4, 7, 0.6 }, { 0, 0, -5.7 }, "WoodDark", "WoodPlanks", DECOR),
}, gable(15.5, 5, 15.5, 9, "WoodDark"))

R.Invernadero = join({
	box("Base", { 31, 1.4, 15 }, { 0, 0, 0 }, "Stone", "Slate"),
	box("Glass", { 30, 8, 14 }, { 0, 1.4, 0 }, "Glass", "Glass", { Transparency = 0.55 }),
	box("Door", { 4, 7, 0.5 }, { 0, 1.4, -7.1 }, "Cream", "Wood", DECOR),
	part("Wedge", "RoofFront", { 30.6, 5, 7.4 }, { 0, 9.4, -3.7 }, "Glass", "Glass", {
		Transparency = 0.5,
	}),
	part("Wedge", "RoofBack", { 30.6, 5, 7.4 }, { 0, 9.4, 3.7 }, "Glass", "Glass", {
		Transparency = 0.5,
		Yaw = 180,
	}),
})
for i = -3, 3 do
	table.insert(
		R.Invernadero,
		box("Frame", { 0.5, 8.2, 14.4 }, { i * 5, 1.4, 0 }, "Cream", "SmoothPlastic", {
			Solid = false,
			Transparency = 0.2,
		})
	)
end

R.Molino = {
	box("Base", { 14, 2, 14 }, { 0, 0, 0 }, "StoneDark", "Slate"),
	cyl("Tower", { 12, 22, 12 }, { 0, 2, 0 }, "Cream", "Concrete"),
	cyl("Cap", { 13.5, 3.5, 13.5 }, { 0, 24, 0 }, "Red", "WoodPlanks"),
	box("Door", { 3.6, 6.5, 0.8 }, { 0, 2, -5.9 }, "WoodDark", "Wood", DECOR),
	box("BladeA", { 1.6, 15.5, 0.5 }, { 0, 16.2, -7.1 }, "Wood", "WoodPlanks", {
		Solid = false,
		Roll = 45,
	}),
	box("BladeB", { 1.6, 15.5, 0.5 }, { 0, 16.2, -7.1 }, "Wood", "WoodPlanks", {
		Solid = false,
		Roll = -45,
	}),
	ball("Hub", 1.8, { 0, 23, -7 }, "WoodDark", DECOR),
}

R.Silo = {
	cyl("Body", { 13.5, 26, 13.5 }, { 0, 0, 0 }, "Brick", "Brick"),
	ball("Dome", 13.5, { 0, 19.5, 0 }, "Metal"),
	box("Hatch", { 3, 4, 0.6 }, { 0, 0, -6.7 }, "Metal", "Metal", DECOR),
}

----------------------------------------------------------------
-- GRANJA: maquinaria y vehículos (los vehículos miran a -X)
----------------------------------------------------------------
R.Compostador = {
	box("Box", { 6, 4.2, 6 }, { 0, 0, 0 }, "Wood", "WoodPlanks"),
	box("Soil", { 5.2, 0.5, 5.2 }, { 0, 4, 0 }, "Soil", "Ground", DECOR),
}

R.Empacadora = join({
	box("Top", { 14.5, 0.6, 5.5 }, { 0, 3, 0 }, "WoodLight", "WoodPlanks"),
	box("CrateA", { 3.6, 2.4, 3.6 }, { -4.8, 3.6, 0 }, "Wood", "WoodPlanks"),
	box("CrateB", { 3.6, 2.4, 3.6 }, { 4.8, 3.6, 0 }, "Wood", "WoodPlanks"),
	cyl("Roller", { 3.6, 1.2, 1.2 }, { 0, 3.6, 0 }, "Metal", "Metal", { Axis = "X" }),
}, legs(14, 3, 5, 0.7))

R.CarritoManual = join({
	box("Bed", { 5, 2, 2.6 }, { 0.8, 1.4, 0 }, "Wood", "WoodPlanks"),
	box("HandleL", { 3, 0.3, 0.3 }, { -2.4, 2.8, -1 }, "WoodDark", "Wood", DECOR),
	box("HandleR", { 3, 0.3, 0.3 }, { -2.4, 2.8, 1 }, "WoodDark", "Wood", DECOR),
}, wheels({ 1 }, 1.55, 2.6))

R.Tractor = join({
	box("Hood", { 6.4, 3, 3 }, { -3.6, 2.2, 0 }, "Red", "SmoothPlastic"),
	box("Seat", { 5, 1.4, 4 }, { 2.6, 2.2, 0 }, "Red", "SmoothPlastic"),
	box("Cabin", { 4, 3.6, 3.8 }, { 2.8, 3.6, 0 }, "Glass", "Glass", { Transparency = 0.45 }),
	box("Roof", { 4.8, 0.5, 4.6 }, { 2.8, 7.2, 0 }, "Red", "SmoothPlastic"),
	cyl("Exhaust", { 0.5, 2.6, 0.5 }, { -4.6, 5.2, 0 }, "Metal", "Metal", DECOR),
}, wheels({ 3.6 }, 2.9, 5), wheels({ -4.6 }, 2.2, 3))

R.Pickup = join({
	box("Chassis", { 15, 1.8, 6.4 }, { 0, 1.4, 0 }, "Blue", "SmoothPlastic"),
	box("Hood", { 4, 1.6, 6 }, { -5.2, 3.2, 0 }, "Blue", "SmoothPlastic"),
	box("Cabin", { 4.6, 3.6, 5.8 }, { -1, 3.2, 0 }, "Glass", "Glass", { Transparency = 0.35 }),
	box("Roof", { 4.8, 0.5, 6 }, { -1, 6.8, 0 }, "Blue", "SmoothPlastic"),
	box("SideL", { 6, 1.6, 0.4 }, { 4.4, 3.2, -3 }, "Blue", "SmoothPlastic"),
	box("SideR", { 6, 1.6, 0.4 }, { 4.4, 3.2, 3 }, "Blue", "SmoothPlastic"),
	box("Tail", { 0.4, 1.6, 6 }, { 7.2, 3.2, 0 }, "Blue", "SmoothPlastic"),
}, wheels({ -4.8, 4.8 }, 3, 2.8))

R.Remolque = join({
	box("Bed", { 11, 0.8, 6 }, { 1.6, 2.2, 0 }, "Wood", "WoodPlanks"),
	box("SideL", { 11, 2, 0.4 }, { 1.6, 3, -2.8 }, "WoodLight", "WoodPlanks"),
	box("SideR", { 11, 2, 0.4 }, { 1.6, 3, 2.8 }, "WoodLight", "WoodPlanks"),
	box("Tail", { 0.4, 2, 6 }, { 6.9, 3, 0 }, "WoodLight", "WoodPlanks"),
	box("Hitch", { 3.8, 0.5, 0.7 }, { -5.6, 2.2, 0 }, "Metal", "Metal", DECOR),
}, wheels({ 1.6 }, 3.4, 3))

R.Camion = join({
	box("Chassis", { 22.5, 1.4, 7.6 }, { 0, 2, 0 }, "Metal", "Metal"),
	box("Cabin", { 5.6, 6, 9 }, { -8.4, 3.4, 0 }, "Sage", "SmoothPlastic"),
	box("Windshield", { 0.4, 2.6, 7.6 }, { -11.3, 6, 0 }, "Glass", "SmoothPlastic", DECOR),
	box("Cargo", { 15.6, 9, 10 }, { 3.4, 3.4, 0 }, "Cream", "SmoothPlastic"),
}, wheels({ -8, 2.4, 7.4 }, 4.6, 3.6))

R.CarretaCaballo = join({
	box("Bed", { 13, 0.8, 7.4 }, { 4, 3.2, 0 }, "Wood", "WoodPlanks"),
	box("SideL", { 13, 2.4, 0.5 }, { 4, 4, -3.5 }, "WoodLight", "WoodPlanks"),
	box("SideR", { 13, 2.4, 0.5 }, { 4, 4, 3.5 }, "WoodLight", "WoodPlanks"),
	box("Bench", { 2, 1.6, 6.4 }, { -1.4, 4, 0 }, "WoodDark", "Wood"),
	box("ShaftL", { 9, 0.5, 0.5 }, { -7, 3, -2 }, "WoodDark", "Wood", DECOR),
	box("ShaftR", { 9, 0.5, 0.5 }, { -7, 3, 2 }, "WoodDark", "Wood", DECOR),
}, wheels({ 0.6, 7.6 }, 4.4, 4.6))

----------------------------------------------------------------
-- GRANJA: caminos, cercas, luces y plantas
----------------------------------------------------------------
R.CaminoTierra = { box("Pad", { 7.9, 0.28, 7.9 }, { 0, 0, 0 }, "Earth", "Ground", DECOR) }
R.CaminoPiedra = { box("Pad", { 7.9, 0.28, 7.9 }, { 0, 0, 0 }, "Stone", "Cobblestone", DECOR) }

R.CercaMadera = join({
	box("RailTop", { 8, 0.65, 0.5 }, { 0, 2.7, 0 }, "Wood", "WoodPlanks"),
	box("RailLow", { 8, 0.65, 0.5 }, { 0, 1.2, 0 }, "Wood", "WoodPlanks"),
}, endPosts(8, 4, 0.9, "WoodDark"))

R.PuertaCerca = join({
	box("GatePostL", { 0.9, 5, 0.9 }, { -2.9, 0, 0 }, "WoodDark", "Wood"),
	box("GatePostR", { 0.9, 5, 0.9 }, { 2.9, 0, 0 }, "WoodDark", "Wood"),
	box("RailL", { 1.1, 0.65, 0.5 }, { -3.5, 2.7, 0 }, "Wood", "WoodPlanks"),
	box("RailR", { 1.1, 0.65, 0.5 }, { 3.5, 2.7, 0 }, "Wood", "WoodPlanks"),
	box("Leaf", { 4.8, 2.6, 0.4 }, { 0, 0.6, 0 }, "WoodLight", "WoodPlanks", DECOR),
}, endPosts(8, 4, 0.9, "WoodDark"))

R.PortonCerca = join({
	box("GatePostL", { 0.9, 6, 0.9 }, { -7, 0, 0 }, "WoodDark", "Wood"),
	box("GatePostR", { 0.9, 6, 0.9 }, { 7, 0, 0 }, "WoodDark", "Wood"),
	box("LeafL", { 6.2, 3, 0.4 }, { -3.2, 0.6, 0 }, "WoodLight", "WoodPlanks", DECOR),
	box("LeafR", { 6.2, 3, 0.4 }, { 3.2, 0.6, 0 }, "WoodLight", "WoodPlanks", DECOR),
}, endPosts(16, 4, 0.9, "WoodDark"))

R.FarolBajo = {
	box("Post", { 0.8, 2.4, 0.8 }, { 0, 0, 0 }, "WoodDark", "Wood"),
	box("Lamp", { 1.4, 1.2, 1.4 }, { 0, 2.4, 0 }, "Glow", "Neon", { Solid = false, Light = 16 }),
}
R.FarolJardin = {
	box("Base", { 1.8, 0.6, 1.8 }, { 0, 0, 0 }, "Metal", "Metal"),
	box("Post", { 0.7, 9, 0.7 }, { 0, 0.6, 0 }, "Metal", "Metal"),
	box("Lamp", { 1.8, 1.8, 1.8 }, { 0, 9.6, 0 }, "Glow", "Neon", { Solid = false, Light = 28 }),
	box("Hat", { 2.4, 0.4, 2.4 }, { 0, 11.4, 0 }, "Metal", "Metal", DECOR),
}

R.MacetaFlores = join({
	cyl("Pot", { 2.8, 1.8, 2.8 }, { 0, 0, 0 }, "Clay", "Concrete"),
	ball("Foliage", 2.4, { 0, 0.9, 0 }, "Leaf", DECOR),
}, flowers({ { -0.7, -0.5 }, { 0.7, -0.4 }, { 0, 0.7 } }, 2.7))
R.JardineraFlores = join({
	box("Planter", { 7.2, 1.4, 2.4 }, { 0, 0, 0 }, "Wood", "WoodPlanks"),
	box("Foliage", { 6.6, 0.9, 1.9 }, { 0, 1.4, 0 }, "Leaf", "Grass", DECOR),
}, flowers({ { -2.6, 0.3 }, { -1.3, -0.4 }, { 0, 0.4 }, { 1.3, -0.3 }, { 2.6, 0.3 } }, 2))
R.MacizoFlores = join(
	{
		cyl("Border", { 7.6, 0.9, 7.6 }, { 0, 0, 0 }, "Stone", "Slate"),
		cyl("Soil", { 6.6, 0.2, 6.6 }, { 0, 0.8, 0 }, "Soil", "Ground", DECOR),
		ball("Bush", 3.4, { 0, 0.4, 0 }, "LeafDark", DECOR),
	},
	flowers({ { -2.2, 0 }, { 2.2, 0 }, { 0, -2.2 }, { 0, 2.2 }, { 1.6, 1.6 }, { -1.6, -1.6 } }, 1),
	flowers({ { 0, -0.6 }, { 0.8, 0.5 }, { -0.8, 0.5 } }, 3.3)
)

R.SetoJardin = {
	box("Hedge", { 8, 3.4, 0.9 }, { 0, 0, 0 }, "LeafDark", "Grass"),
	box("Crown", { 7.6, 0.4, 0.7 }, { 0, 3.4, 0 }, "Leaf", "Grass", DECOR),
}
R.ArbolSombra = {
	cyl("Trunk", { 2, 11, 2 }, { 0, 0, 0 }, "WoodDark", "Wood"),
	ball("CanopyLow", 13, { 0, 8.5, 0 }, "LeafDark", { Solid = false, Overhang = true }),
	ball("CanopyTop", 9, { 0.8, 14.5, -0.6 }, "Leaf", { Solid = false, Overhang = true }),
}

local function pond(w: number, d: number): { PartSpec }
	return {
		box("RimN", { w - 0.4, 1.4, 1.6 }, { 0, 0, -(d - 2) / 2 }, "Stone", "Slate"),
		box("RimS", { w - 0.4, 1.4, 1.6 }, { 0, 0, (d - 2) / 2 }, "Stone", "Slate"),
		box("RimW", { 1.6, 1.3, d - 2 }, { -(w - 2) / 2, 0, 0 }, "Stone", "Slate"),
		box("RimE", { 1.6, 1.3, d - 2 }, { (w - 2) / 2, 0, 0 }, "Stone", "Slate"),
		box("Water", { w - 3, 0.9, d - 3 }, { 0, 0, 0 }, "Water", "SmoothPlastic", {
			Solid = false,
			Transparency = 0.15,
		}),
		cyl("LilyA", { 2, 0.15, 2 }, { -w / 5, 0.9, 1.6 }, "Leaf", "SmoothPlastic", DECOR),
		cyl("LilyB", { 1.6, 0.15, 1.6 }, { w / 6, 0.9, -2 }, "Leaf", "SmoothPlastic", DECOR),
		ball("LilyFlower", 0.7, { -w / 5, 1, 1.6 }, "Pink", DECOR),
	}
end
R.EstanquePequeno = pond(16, 16)
R.EstanqueGrande = pond(32, 16)

----------------------------------------------------------------
-- GRANJA: decoración
----------------------------------------------------------------
R.BancoMadera = {
	box("Seat", { 6.6, 0.5, 2.2 }, { 0, 1.5, 0 }, "Wood", "WoodPlanks"),
	box("Back", { 6.6, 1.8, 0.4 }, { 0, 2, 0.9 }, "Wood", "WoodPlanks"),
	box("LegL", { 0.6, 1.5, 2 }, { -2.6, 0, 0 }, "WoodDark", "Wood"),
	box("LegR", { 0.6, 1.5, 2 }, { 2.6, 0, 0 }, "WoodDark", "Wood"),
}
R.CartelMadera = {
	box("Post", { 0.6, 6.6, 0.6 }, { 0, 0, 0.3 }, "WoodDark", "Wood"),
	box("Board", { 3.6, 2, 0.4 }, { 0, 4.2, -0.2 }, "WoodLight", "WoodPlanks"),
}
R.BarrilMadera = {
	cyl("Barrel", { 2.8, 3.6, 2.8 }, { 0, 0, 0 }, "Wood", "WoodPlanks"),
	cyl("RingLow", { 3, 0.3, 3 }, { 0, 0.8, 0 }, "Metal", "Metal", DECOR),
	cyl("RingTop", { 3, 0.3, 3 }, { 0, 2.6, 0 }, "Metal", "Metal", DECOR),
}
R.Pergola = join({
	box("BeamF", { 7.8, 0.6, 0.6 }, { 0, 10, -1.5 }, "WoodDark", "Wood"),
	box("BeamB", { 7.8, 0.6, 0.6 }, { 0, 10, 1.5 }, "WoodDark", "Wood"),
	box("SlatA", { 0.5, 0.5, 3.9 }, { -2.8, 10.6, 0 }, "Wood", "Wood", DECOR),
	box("SlatB", { 0.5, 0.5, 3.9 }, { 0, 10.6, 0 }, "Wood", "Wood", DECOR),
	box("SlatC", { 0.5, 0.5, 3.9 }, { 2.8, 10.6, 0 }, "Wood", "Wood", DECOR),
	box("VineL", { 0.9, 7, 1.6 }, { -3.2, 3, 0 }, "Leaf", "Grass", DECOR),
	box("VineR", { 0.9, 5, 1.6 }, { 3.2, 5, 0 }, "Leaf", "Grass", DECOR),
}, legs(7.4, 10, 3.6, 0.6))
R.MesaPicnic = join({
	box("Top", { 6.4, 0.5, 3 }, { 0, 2.8, 0 }, "WoodLight", "WoodPlanks"),
	box("BenchF", { 6.4, 0.4, 1.3 }, { 0, 1.5, -3 }, "Wood", "WoodPlanks"),
	box("BenchB", { 6.4, 0.4, 1.3 }, { 0, 1.5, 3 }, "Wood", "WoodPlanks"),
	box("FeetL", { 0.5, 1.5, 7 }, { -2.4, 0, 0 }, "WoodDark", "Wood"),
	box("FeetR", { 0.5, 1.5, 7 }, { 2.4, 0, 0 }, "WoodDark", "Wood"),
	box("PostL", { 0.5, 1.3, 1.6 }, { -2.4, 1.5, 0 }, "WoodDark", "Wood"),
	box("PostR", { 0.5, 1.3, 1.6 }, { 2.4, 1.5, 0 }, "WoodDark", "Wood"),
})
R.FuentePiedra = {
	cyl("Basin", { 15, 2.2, 15 }, { 0, 0, 0 }, "Stone", "Slate"),
	cyl("Water", { 13, 0.2, 13 }, { 0, 2.1, 0 }, "Water", "SmoothPlastic", DECOR),
	cyl("Column", { 2.4, 7, 2.4 }, { 0, 2.2, 0 }, "Stone", "Slate"),
	cyl("Bowl", { 7, 1, 7 }, { 0, 7, 0 }, "Stone", "Slate"),
	cyl("BowlWater", { 6, 0.2, 6 }, { 0, 7.9, 0 }, "Water", "SmoothPlastic", DECOR),
	ball("Finial", 2.2, { 0, 9, 0 }, "StoneDark", DECOR),
}

----------------------------------------------------------------
-- CASA: tramos de muro y baranda, y cuartos completos
----------------------------------------------------------------
local function plainWall(length: number): { PartSpec }
	return join({
		box("Panel", { length, 12, 1 }, { 0, 0, 0 }, "Cream", "WoodPlanks"),
	}, endPosts(length, 12, 1.12, "WoodDark"))
end
R.Muro_Lisa = plainWall(8)

-- Pared con un hueco centrado; el vidrio es opcional.
local function openWall(length: number, gap: number, y0: number, y1: number, glass: boolean)
	local side = (length - gap) / 2
	local out = join({
		box("Header", { length, 12 - y1, 1 }, { 0, y1, 0 }, "Cream", "WoodPlanks"),
		box("SideL", { side, y1, 1 }, { -(length - side) / 2, 0, 0 }, "Cream", "WoodPlanks"),
		box("SideR", { side, y1, 1 }, { (length - side) / 2, 0, 0 }, "Cream", "WoodPlanks"),
		box("Lintel", { gap + 0.8, 0.5, 1.2 }, { 0, y1 - 0.1, 0 }, "WoodDark", "Wood", DECOR),
	}, endPosts(length, 12, 1.12, "WoodDark"))
	if y0 > 0 then
		table.insert(out, box("Bottom", { gap, y0, 1 }, { 0, 0, 0 }, "Cream", "WoodPlanks"))
		table.insert(
			out,
			box("Sill", { gap + 0.8, 0.4, 1.2 }, { 0, y0 - 0.1, 0 }, "WoodDark", "Wood", DECOR)
		)
	end
	if glass then
		table.insert(
			out,
			box("Glass", { gap, y1 - y0, 0.3 }, { 0, y0, 0 }, "Glass", "Glass", {
				Transparency = 0.45,
			})
		)
	end
	return out
end
R.Muro_Ventana = openWall(8, 4.8, 4.2, 9, true)
R.Muro_Puerta = openWall(8, 5, 0, 9, false)
R.Muro_Arco = openWall(8, 6.6, 0, 10.2, false)

local function railing(length: number): { PartSpec }
	local out = join({
		box("RailTop", { length, 0.4, 0.6 }, { 0, 3.4, 0 }, "Wood", "Wood"),
		box("Guard", { length, 3.4, 0.2 }, { 0, 0, 0 }, "Wood", "SmoothPlastic", {
			Transparency = 1,
		}),
	}, endPosts(length, 4, 0.7, "WoodDark"))
	for i = 1, length - 1 do
		table.insert(
			out,
			box("Baluster", { 0.3, 3.4, 0.3 }, { i - length / 2, 0, 0 }, "WoodLight", "Wood", DECOR)
		)
	end
	return out
end
R.Baranda_Baranda = railing(8)
R.Baranda_Abierto = join({
	box("Threshold", { 7, 0.1, 1 }, { 0, 0.4, 0 }, "Wood", "Wood", DECOR),
}, endPosts(8, 4, 0.7, "WoodDark"))

-- Cuarto entero para la miniatura y la vista previa. Ya colocado, HouseShell levanta sus muros por tramos.
local function room(kind: string, w: number, d: number): { PartSpec }
	local out = { box("Floor", { w, 0.4, d }, { 0, 0, 0 }, "WoodLight", "WoodPlanks") }
	for _, side in ipairs({
		{ Yaw = 0, Length = w, Offset = d / 2, Front = true },
		{ Yaw = 180, Length = w, Offset = d / 2, Front = false },
		{ Yaw = 90, Length = d, Offset = w / 2, Front = false },
		{ Yaw = 270, Length = d, Offset = w / 2, Front = false },
	}) do
		local count = side.Length / 8
		local cos, sin = math.cos(math.rad(side.Yaw)), math.sin(math.rad(side.Yaw))
		for i = 0, count - 1 do
			local style = HouseLayout.DefaultStyle(kind, side.Front, i, count)
			local section = if kind == "Cuarto" then R[`Muro_{style}`] else R[`Baranda_{style}`]
			for _, p in ipairs(section) do
				local copy = table.clone(p)
				local x = p.At[1] + (i + 0.5) * 8 - side.Length / 2
				local z = p.At[3] - side.Offset
				copy.At = { x * cos + z * sin, p.At[2], -x * sin + z * cos }
				copy.Yaw = p.Yaw + side.Yaw
				table.insert(out, copy)
			end
		end
	end
	return out
end
for name, size in pairs({
	P_Cuadrado = { 16, 16 },
	P_Largo = { 24, 16 },
	M_Cuadrado = { 24, 24 },
	M_Largo = { 32, 24 },
	G_Cuadrado = { 32, 32 },
	G_Largo = { 48, 32 },
}) do
	R[`Cuarto_{name}`] = room("Cuarto", size[1], size[2])
	R[`Terraza_{name}`] = room("Terraza", size[1], size[2])
end

-- Sube de +Z a -Z. La rampa invisible evita tropezar con los peldaños.
do
	local slope = math.deg(math.atan2(12, 12))
	local length = math.sqrt(12 ^ 2 + 12 ^ 2)
	local stairs: { PartSpec } = {
		box("Ramp", { 3.8, 0.4, length - 0.8 }, { 0, 5.7, 0 }, "Wood", "SmoothPlastic", {
			Pitch = slope,
			Transparency = 1,
		}),
	}
	for i = 1, 12 do
		table.insert(
			stairs,
			box(
				"Step",
				{ 3.7, 0.7, 1 },
				{ 0, i - 0.7, 6.5 - i },
				if i % 2 == 0 then "Wood" else "WoodLight",
				"WoodPlanks",
				DECOR
			)
		)
	end
	for _, side in ipairs({ -1, 1 }) do
		table.insert(
			stairs,
			box(
				"Stringer",
				{ 0.25, 0.8, length - 1.2 },
				{ side * 1.87, 5.5, 0 },
				"WoodDark",
				"Wood",
				{
					Solid = false,
					Pitch = slope,
				}
			)
		)
		table.insert(
			stairs,
			box(
				"Handrail",
				{ 0.22, 0.22, length - 4 },
				{ side * 1.87, 6.9, 1 },
				"WoodDark",
				"Wood",
				{
					Solid = false,
					Pitch = slope,
				}
			)
		)
	end
	R.EscaleraInterior = stairs
end

----------------------------------------------------------------
-- CASA: muebles (el respaldo queda en +Z, contra la pared)
----------------------------------------------------------------
R.SofaMadera = {
	box("Seat", { 7.2, 1.6, 3 }, { 0, 0.3, 0 }, "Fabric", "Fabric"),
	box("Back", { 7.2, 3.2, 0.7 }, { 0, 0.3, 1.35 }, "Wood", "WoodPlanks"),
	box("ArmL", { 0.7, 2.5, 3.2 }, { -3.4, 0, 0 }, "WoodDark", "Wood"),
	box("ArmR", { 0.7, 2.5, 3.2 }, { 3.4, 0, 0 }, "WoodDark", "Wood"),
}
R.MesaRustica = join({
	box("Top", { 7.4, 0.5, 7.4 }, { 0, 2.7, 0 }, "Wood", "WoodPlanks"),
}, legs(6.6, 2.7, 6.6, 0.6))
R.MesaLarga = join({
	box("Top", { 11.4, 0.5, 7.4 }, { 0, 2.7, 0 }, "Wood", "WoodPlanks"),
	box("Runner", { 11.42, 0.06, 1.6 }, { 0, 3.15, 0 }, "Red", "Fabric", DECOR),
}, legs(10.6, 2.7, 6.6, 0.7))
R.CocinaEstufa = {
	box("Counter", { 7.6, 3.2, 3.4 }, { 0, 0, 0.1 }, "Cream", "WoodPlanks"),
	box("CounterTop", { 7.8, 0.35, 3.7 }, { 0, 3.2, 0.1 }, "StoneDark", "Slate"),
	box("BurnerL", { 1.3, 0.15, 1.3 }, { -1.8, 3.55, 0 }, "Black", "Metal", DECOR),
	box("BurnerR", { 1.3, 0.15, 1.3 }, { 1.8, 3.55, 0 }, "Black", "Metal", DECOR),
	box("Oven", { 3, 1.8, 0.2 }, { 0, 0.6, -1.65 }, "Black", "Metal", DECOR),
	box("Backsplash", { 7.6, 2.2, 0.3 }, { 0, 3.55, 1.75 }, "Wood", "Wood", DECOR),
}
R.CamaCozy = {
	box("Frame", { 7, 1.2, 7.2 }, { 0, 0.2, 0 }, "WoodDark", "Wood"),
	box("Mattress", { 6.6, 0.9, 6.6 }, { 0, 1.3, 0 }, "White", "Fabric"),
	box("Quilt", { 6.7, 0.35, 4.2 }, { 0, 2.05, -1.2 }, "Red", "Fabric", DECOR),
	box("Pillow", { 5.4, 0.5, 1.5 }, { 0, 2.15, 2.3 }, "Cream", "Fabric", DECOR),
	box("Headboard", { 7, 3.8, 0.5 }, { 0, 0.2, 3.6 }, "Wood", "WoodPlanks"),
}
R.SillonCozy = {
	box("Seat", { 3.2, 1.5, 3 }, { 0, 0.2, 0 }, "Sage", "Fabric"),
	box("Back", { 3.2, 3.2, 0.7 }, { 0, 0.2, 1.4 }, "Wood", "Wood"),
}
R.Estanteria = {
	box("Back", { 7.2, 7.6, 0.4 }, { 0, 0, 1.7 }, "Wood", "WoodPlanks"),
	box("SideL", { 0.4, 7.6, 2 }, { -3.4, 0, 0.9 }, "WoodDark", "Wood"),
	box("SideR", { 0.4, 7.6, 2 }, { 3.4, 0, 0.9 }, "WoodDark", "Wood"),
	box("ShelfA", { 6.6, 0.3, 1.9 }, { 0, 0.4, 0.9 }, "Wood", "Wood"),
	box("ShelfB", { 6.6, 0.3, 1.9 }, { 0, 2.8, 0.9 }, "Wood", "Wood"),
	box("ShelfC", { 6.6, 0.3, 1.9 }, { 0, 5.2, 0.9 }, "Wood", "Wood"),
	box("Top", { 7.2, 0.3, 2 }, { 0, 7.5, 0.9 }, "WoodDark", "Wood"),
	box("BooksA", { 4.6, 1.5, 1.2 }, { -0.8, 3.1, 0.9 }, "Red", "SmoothPlastic", DECOR),
	box("BooksB", { 5.2, 1.5, 1.2 }, { 0.5, 5.5, 0.9 }, "Blue", "SmoothPlastic", DECOR),
}
R.Armario = {
	box("Body", { 7.2, 10, 3.2 }, { 0, 0.3, 0.3 }, "Wood", "WoodPlanks"),
	box("Crown", { 7.6, 0.5, 3.6 }, { 0, 10.3, 0.2 }, "WoodDark", "Wood"),
	box("DoorL", { 3.3, 8.8, 0.2 }, { -1.75, 0.8, -1.4 }, "WoodLight", "WoodPlanks", DECOR),
	box("DoorR", { 3.3, 8.8, 0.2 }, { 1.75, 0.8, -1.4 }, "WoodLight", "WoodPlanks", DECOR),
}
R.Chimenea = {
	box("PillarL", { 2, 5, 3.2 }, { -2.8, 0, 0.3 }, "Stone", "Cobblestone"),
	box("PillarR", { 2, 5, 3.2 }, { 2.8, 0, 0.3 }, "Stone", "Cobblestone"),
	box("Back", { 3.6, 5, 0.6 }, { 0, 0, 1.6 }, "StoneDark", "Slate"),
	box("Mantel", { 7.8, 0.6, 3.8 }, { 0, 5, 0.1 }, "WoodDark", "Wood"),
	box("Flue", { 5, 5.4, 2.6 }, { 0, 5.6, 0.6 }, "Stone", "Cobblestone"),
	box("Logs", { 2.6, 0.7, 1.2 }, { 0, 0, 0.4 }, "WoodDark", "Wood", DECOR),
	ball("Fire", 1.5, { 0, 0.6, 0.4 }, "Fire", { Solid = false, Light = 20 }),
}
R.TableroEncargos = {
	box("Frame", { 6.8, 4.4, 0.5 }, { 0, 2.6, 1.4 }, "WoodDark", "Wood"),
	box("Cork", { 6.2, 3.6, 0.2 }, { 0, 3, 1.1 }, "Fabric", "Fabric", DECOR),
	box("NoteA", { 1.2, 1.4, 0.1 }, { -1.6, 4.2, 0.98 }, "White", "SmoothPlastic", DECOR),
	box("NoteB", { 1.2, 1.4, 0.1 }, { 1.2, 3.8, 0.98 }, "Yellow", "SmoothPlastic", DECOR),
	box("StandL", { 0.5, 4.6, 0.5 }, { -2.7, 0, 1.4 }, "WoodDark", "Wood"),
	box("StandR", { 0.5, 4.6, 0.5 }, { 2.7, 0, 1.4 }, "WoodDark", "Wood"),
}

----------------------------------------------------------------
-- CASA: luces, alfombras, plantas y adornos
----------------------------------------------------------------
R.LamparaMesa = {
	cyl("Base", { 1.8, 0.3, 1.8 }, { 0, 0, 0 }, "WoodDark", "Wood"),
	box("Stand", { 0.4, 5.2, 0.4 }, { 0, 0.3, 0 }, "WoodDark", "Wood"),
	cyl("Shade", { 2.2, 1.6, 2.2 }, { 0, 5.3, 0 }, "Glow", "Neon", { Solid = false, Light = 26 }),
}
R.LamparaTecho = {
	box("Mount", { 1, 0.3, 1 }, { 0, 3.7, 0 }, "Metal", "Metal", DECOR),
	box("Chain", { 0.2, 1.8, 0.2 }, { 0, 1.9, 0 }, "Metal", "Metal", DECOR),
	cyl("Shade", { 2.6, 0.5, 2.6 }, { 0, 1.5, 0 }, "WoodDark", "Wood", DECOR),
	ball("Bulb", 1.3, { 0, 0.5, 0 }, "Glow", { Solid = false, Light = 28 }),
}
R.LamparaPared = {
	box("Plate", { 0.9, 1.6, 0.2 }, { 0, 0.4, 0.4 }, "WoodDark", "Wood", DECOR),
	box("Lamp", { 1, 1.2, 0.7 }, { 0, 1.2, -0.05 }, "Glow", "Neon", { Solid = false, Light = 16 }),
}

local function rug(w: number, d: number): { PartSpec }
	return {
		box("Body", { w - 0.4, 0.12, d - 0.4 }, { 0, 0, 0 }, "Red", "Fabric", DECOR),
		box("Center", { w - 2, 0.16, d - 2 }, { 0, 0, 0 }, "Cream", "Fabric", DECOR),
	}
end
R.AlfombraTejida = rug(8, 8)
R.AlfombraGrande = rug(12, 8)

R.PlantaInterior = {
	cyl("Pot", { 2, 1.7, 2 }, { 0, 0, 0 }, "Clay", "Concrete"),
	ball("Leaves", 2.9, { 0, 1.4, 0 }, "Leaf", DECOR),
	ball("LeavesTop", 1.9, { 0.2, 3.4, 0.1 }, "Sage", DECOR),
}

R.Jarron = {
	cyl("Vase", { 0.8, 1, 0.8 }, { 0, 0, 0 }, "Blue", "SmoothPlastic", DECOR),
	ball("Bouquet", 1, { 0, 0.9, 0 }, "Pink", DECOR),
}
R.PlatoFruta = {
	cyl("Plate", { 1.7, 0.2, 1.7 }, { 0, 0, 0 }, "White", "SmoothPlastic", DECOR),
	ball("Apple", 0.7, { -0.35, 0.2, 0.1 }, "Red", DECOR),
	ball("Lemon", 0.6, { 0.35, 0.2, -0.2 }, "Yellow", DECOR),
	ball("Lime", 0.6, { 0.15, 0.2, 0.45 }, "Leaf", DECOR),
}
R.Trofeo = {
	box("Base", { 0.9, 0.4, 0.9 }, { 0, 0, 0 }, "WoodDark", "Wood", DECOR),
	cyl("Stem", { 0.3, 0.5, 0.3 }, { 0, 0.4, 0 }, "Yellow", "Metal", DECOR),
	cyl("Cup", { 1, 0.9, 1 }, { 0, 0.9, 0 }, "Yellow", "Metal", DECOR),
}
R.CuadroPaisaje = {
	box("Frame", { 3.6, 2.8, 0.3 }, { 0, 0.6, 0.1 }, "WoodDark", "Wood", DECOR),
	box("Sky", { 3.1, 2.3, 0.1 }, { 0, 0.85, -0.08 }, "Glass", "SmoothPlastic", DECOR),
	box("Hills", { 3.1, 0.9, 0.12 }, { 0, 0.85, -0.1 }, "Leaf", "SmoothPlastic", DECOR),
}

-- Recuerdos de misiones: una caja con la medida del modelo que la sustituirá
R.InsigniaInspectora = {
	box("Caja", { 1.4, 1.4, 0.4 }, { 0, 0, 0 }, "Yellow", "SmoothPlastic", DECOR),
}
R.RedInsectos = {
	box("Mango", { 0.25, 2.4, 0.25 }, { 0, 0, 0 }, "Wood", "SmoothPlastic", DECOR),
	box("Aro", { 1.4, 1.4, 0.25 }, { 0, 2.4, 0 }, "Cream", "SmoothPlastic", DECOR),
}
R.CuadernoLuna = {
	box("Caja", { 1.2, 0.3, 1.6 }, { 0, 0, 0 }, "Pink", "SmoothPlastic", DECOR),
}
R.FotoAbuelos = {
	box("Caja", { 2.4, 1.9, 0.25 }, { 0, 0.8, 0.1 }, "Cream", "SmoothPlastic", DECOR),
}
R.BancoTrabajo = {
	box("Caja", { 7, 3.4, 3.2 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
}
R.CampanillaPuerta = {
	box("Caja", { 0.9, 1.4, 0.4 }, { 0, 1, 0 }, "Yellow", "SmoothPlastic", DECOR),
}
R.CajaHerramientas = {
	box("Caja", { 1.8, 1, 1 }, { 0, 0, 0 }, "Red", "SmoothPlastic", DECOR),
}
R.CuadroPolilla = {
	box("Caja", { 2.2, 2.8, 0.25 }, { 0, 0.6, 0.1 }, "White", "SmoothPlastic", DECOR),
}
R.ProyectorEstrellas = {
	box("Caja", { 1.2, 1.2, 1.2 }, { 0, 0, 0 }, "Blue", "Neon", { Solid = false, Light = 20 }),
}
R.HongoLuminosoMesa = {
	box("Caja", { 1.2, 1.4, 1.2 }, { 0, 0, 0 }, "Sage", "Neon", { Solid = false, Light = 14 }),
}
R.FarolEsporas = {
	box("Caja", { 1, 1.8, 1 }, { 0, 0, 0 }, "Glow", "Neon", { Solid = false, Light = 18 }),
}
R.SombreroFlora = {
	box("Caja", { 2.4, 2.4, 0.4 }, { 0, 0.8, 0 }, "Leaf", "SmoothPlastic", DECOR),
}
R.BancoMerienda = {
	box("Tabla", { 7, 0.4, 2.2 }, { 0, 1.4, 0 }, "Wood", "SmoothPlastic"),
	box("PiedraIzq", { 1.8, 1.4, 2 }, { -2.4, 0, 0 }, "Stone", "SmoothPlastic"),
	box("PiedraDer", { 1.8, 1.4, 2 }, { 2.4, 0, 0 }, "Stone", "SmoothPlastic"),
}
R.BancoFlorido = {
	box("Caja", { 6, 1.8, 2 }, { 0, 0, 0 }, "WoodLight", "SmoothPlastic"),
	box("Flor", { 0.6, 0.9, 0.6 }, { 2.2, 1.8, 0 }, "Pink", "Neon", { Solid = false, Light = 8 }),
}
R.NenufarRunico = {
	box("Caja", { 3, 1, 3 }, { 0, 0, 0 }, "Stone", "SmoothPlastic"),
	box("Marca", { 1.4, 0.2, 1.4 }, { 0, 1, 0 }, "Glow", "Neon", { Solid = false, Light = 12 }),
}
-- Recuerdos de la Tanda 2 (pueblo)
R.TacoPera = {
	box("Caja", { 1.2, 1, 1 }, { 0, 0, 0 }, "Yellow", "SmoothPlastic", DECOR),
}
R.EstanteHerramientas = {
	box("Caja", { 3.4, 2.4, 0.4 }, { 0, 0.8, 0 }, "WoodDark", "SmoothPlastic", DECOR),
}
R.JarronAromatico = {
	box("Caja", { 0.9, 1.7, 0.9 }, { 0, 0, 0 }, "Pink", "SmoothPlastic", DECOR),
}
R.TarroGalletas = {
	box("Caja", { 1.1, 1.4, 1.1 }, { 0, 0, 0 }, "Fabric", "SmoothPlastic", DECOR),
}
R.OllaMadeline = {
	box("Caja", { 1.6, 1.1, 1.6 }, { 0, 0, 0 }, "Red", "SmoothPlastic", DECOR),
}
R.CestaMadeline = {
	box("Caja", { 1.8, 1.2, 1.2 }, { 0, 0, 0 }, "WoodLight", "SmoothPlastic", DECOR),
}
R.EstanteRecetas = {
	box("Caja", { 3.4, 5.6, 1.6 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
}
R.CajaRustica = {
	box("Caja", { 3.2, 2.2, 2.6 }, { 0, 0, 0 }, "WoodLight", "SmoothPlastic"),
}
R.PizarraPrecios = {
	box("Pizarra", { 3, 4, 0.6 }, { 0, 0, 0 }, "Black", "SmoothPlastic"),
}
R.ToldoMercado = {
	box("Mostrador", { 7, 3, 2.4 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
	box("PosteIzq", { 0.5, 6.4, 0.5 }, { -3.4, 0, 2 }, "WoodDark", "SmoothPlastic"),
	box("PosteDer", { 0.5, 6.4, 0.5 }, { 3.4, 0, 2 }, "WoodDark", "SmoothPlastic"),
	box("Toldo", { 7.6, 0.5, 6 }, { 0, 6.4, 0 }, "Red", "SmoothPlastic", DECOR),
}
R.SillaJardin = {
	box("Asiento", { 2.2, 1.6, 2.2 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
	box("Respaldo", { 2.2, 1.8, 0.4 }, { 0, 1.6, 0.9 }, "Wood", "SmoothPlastic"),
}
R.MaceteroRustico = {
	box("Caja", { 7, 1.6, 2.4 }, { 0, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Flores", { 6.4, 1.2, 1.8 }, { 0, 1.6, 0 }, "Pink", "SmoothPlastic", DECOR),
}
R.BanderinesMercado = {
	box("PosteIzq", { 0.5, 10, 0.5 }, { -3.6, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("PosteDer", { 0.5, 10, 0.5 }, { 3.6, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Banderines", { 6.7, 1.4, 0.2 }, { 0, 8.4, 0 }, "Yellow", "SmoothPlastic", DECOR),
}
R.PilaMadera = {
	box("Tablones", { 7.4, 2.4, 3 }, { 0, 0, 0 }, "WoodLight", "SmoothPlastic"),
}
R.FarolRustico = {
	box("Poste", { 0.7, 5.6, 0.7 }, { 0, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Luz", { 1.4, 1.4, 1.4 }, { 0, 5.6, 0 }, "Glow", "Neon", { Solid = false, Light = 16 }),
}

-- Recuerdos de la Tanda 3 (vida del pueblo y Gran Aniversario)
R.JuegoTazas = {
	box("Caja", { 1.7, 0.8, 1.2 }, { 0, 0, 0 }, "White", "SmoothPlastic", DECOR),
}
R.TarroMiel = {
	box("Caja", { 1, 1.4, 1 }, { 0, 0, 0 }, "Yellow", "SmoothPlastic", DECOR),
}
R.MesaCafe = {
	box("Mesa", { 3.4, 2.6, 3.4 }, { 0, 0, 0 }, "WoodLight", "SmoothPlastic"),
}
R.CajaMusica = {
	box("Caja", { 1.5, 1, 1.1 }, { 0, 0, 0 }, "Red", "SmoothPlastic", DECOR),
}
R.PosterTeatro = {
	box("Caja", { 2.4, 3.4, 0.2 }, { 0, 0.3, 0.1 }, "Red", "SmoothPlastic", DECOR),
}
R.ManiquiPlumas = {
	box("Pie", { 1.4, 0.4, 1.4 }, { 0, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Capa", { 2.4, 4.6, 1.6 }, { 0, 0.4, 0 }, "Pink", "SmoothPlastic"),
}
R.TapizValle = {
	box("Azul", { 3.4, 1, 0.2 }, { 0, 2.4, 0.1 }, "Blue", "SmoothPlastic", DECOR),
	box("Rojo", { 3.4, 1, 0.2 }, { 0, 1.4, 0.1 }, "Red", "SmoothPlastic", DECOR),
	box("Dorado", { 3.4, 1, 0.2 }, { 0, 0.4, 0.1 }, "Yellow", "SmoothPlastic", DECOR),
}
R.EspejoSastre = {
	box("Marco", { 3, 5.6, 0.8 }, { 0, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Cristal", { 2.4, 4.8, 0.1 }, { 0, 0.4, -0.45 }, "Glass", "SmoothPlastic", DECOR),
}
R.LamparaForja = {
	box("Pie", { 0.8, 1, 0.8 }, { 0, 0, 0 }, "Metal", "SmoothPlastic", DECOR),
	box("Luz", { 1.1, 0.8, 1.1 }, { 0, 1, 0 }, "Glow", "Neon", { Solid = false, Light = 14 }),
}
R.MenuHermanos = {
	box("Caja", { 2.6, 3.2, 0.2 }, { 0, 0.4, 0.1 }, "Cream", "SmoothPlastic", DECOR),
}
R.ExhibidorPasteles = {
	box("Mueble", { 3.4, 2.6, 3 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
	box(
		"Cristal",
		{ 3.2, 2, 2.8 },
		{ 0, 2.6, 0 },
		"Glass",
		"SmoothPlastic",
		{ Transparency = 0.5 }
	),
	box("Pastel", { 2, 1, 2 }, { 0, 2.7, 0 }, "Clay", "SmoothPlastic", DECOR),
}
R.TazaAniversario = {
	box("Caja", { 0.9, 0.9, 0.9 }, { 0, 0, 0 }, "Blue", "SmoothPlastic", DECOR),
}
R.CuadroAniversario = {
	box("Marco", { 3.8, 2.8, 0.2 }, { 0, 0.6, 0.1 }, "WoodDark", "SmoothPlastic", DECOR),
	box("Foto", { 3.4, 2.4, 0.1 }, { 0, 0.8, -0.05 }, "Sage", "SmoothPlastic", DECOR),
}
R.MiniRoca = {
	box("Roca", { 2.4, 5.4, 2.4 }, { 0, 0, 0 }, "Stone", "SmoothPlastic"),
}
R.MiniYunque = {
	box("Base", { 1.6, 1.4, 1.4 }, { 0, 0, 0 }, "WoodDark", "SmoothPlastic"),
	box("Yunque", { 3, 1, 1.2 }, { 0, 1.4, 0 }, "Metal", "SmoothPlastic"),
}
R.BraseroForja = {
	box("Cuenco", { 2.6, 1.6, 2.6 }, { 0, 0, 0 }, "Metal", "SmoothPlastic"),
	box("Brasas", { 2, 0.6, 2 }, { 0, 1.6, 0 }, "Fire", "Neon", { Solid = false, Light = 16 }),
}
R.NidoGallina = {
	box("Nido", { 3, 1, 3 }, { 0, 0, 0 }, "Fabric", "SmoothPlastic"),
	box("Gallina", { 1.2, 1.4, 1.6 }, { 0, 1, 0 }, "White", "SmoothPlastic", DECOR),
}
R.FardoHeno = {
	box("Fardo", { 3.6, 2.4, 2.6 }, { 0, 0, 0 }, "Yellow", "SmoothPlastic"),
}
R.FarolEstablo = {
	box("Poste", { 0.6, 5, 0.6 }, { 0, 0, 0 }, "Wood", "SmoothPlastic"),
	box("Luz", { 1.4, 1.8, 1.4 }, { 0, 5, 0 }, "Glow", "Neon", { Solid = false, Light = 18 }),
}

return table.freeze(PieceRecipes)

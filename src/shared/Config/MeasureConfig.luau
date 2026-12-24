--!strict
-- LISTA MAESTRA DE MEDIDAS (en studs) para todas las piezas de construcción de la granja y la casa.
-- Cada pieza de BuildConfig / HouseCatalogConfig declara un SizeId de esta lista y nunca medidas propias.
-- Para añadir una pieza nueva: elegir el SizeId que le corresponda. Para añadir una medida: agregarla aquí.
--
-- X = ancho, Z = fondo, Y = alto máximo. X y Z ocupan casillas de 4 studs (Module).
-- Las piezas "Edge" van en la línea entre casillas: su Z es solo el grosor.

export type Mount = "Cell" | "Edge" | "Wall" | "Surface" | "Ceiling"
export type Layer =
	"Path"
	| "Floor"
	| "Rug"
	| "Object"
	| "Wall"
	| "Roof"
	| "Ceiling"
	| "WallDeco"
	| "Surface"

export type SizeDef = {
	Id: string,
	Domain: "Farm" | "House",
	Category: string,
	Size: string, -- "Pequeño" | "Mediano" | "Grande" | "Único"
	Shape: string?, -- "Cúbico" | "Acostado" | "Alto"
	X: number,
	Z: number,
	Y: number,
	Mount: Mount,
	Layer: Layer,
	OnPath: boolean, -- puede colocarse encima de caminos
	Snap: number, -- encaje en módulos (2 = casilla de 8 studs, 0.5 = medio módulo)
	LiftY: number, -- altura a la que cuelgan las piezas de pared
	OffsetX: number, -- desfase del encaje en X: retícula común de los cuartos
	Room: string?, -- "Cuarto" | "Terraza"
	OpensAbove: boolean, -- abre un hueco en el piso de la planta superior (escaleras)
}

export type CategoryDef = { Id: string, Label: string }

local MeasureConfig = {
	Module = 4,
	WallThickness = 1,
	FloorHeight = 12,

	-- Orden de las pestañas. Una categoría sin piezas no se muestra (Corral espera a los animales de V2).
	FarmCategories = {
		{ Id = "Estructuras", Label = "Estructuras" },
		{ Id = "Maquinaria", Label = "Maquinaria" },
		{ Id = "Vehiculos", Label = "Vehículos" },
		{ Id = "Caminos", Label = "Caminos" },
		{ Id = "Cercas", Label = "Cercas" },
		{ Id = "Lamparas", Label = "Lámparas" },
		{ Id = "ArreglosFlorales", Label = "Flores" },
		{ Id = "Arboles", Label = "Árboles y setos" },
		{ Id = "Estanques", Label = "Estanques" },
		{ Id = "Decoracion", Label = "Decoración" },
		{ Id = "Corral", Label = "Corral" },
	} :: { CategoryDef },

	HouseCategories = {
		{ Id = "Cuartos", Label = "Cuartos" },
		{ Id = "Terrazas", Label = "Terrazas" },
		{ Id = "Escaleras", Label = "Escaleras" },
		{ Id = "Muebles", Label = "Muebles" },
		{ Id = "Lamparas", Label = "Lámparas" },
		{ Id = "Alfombras", Label = "Alfombras" },
		{ Id = "Plantas", Label = "Plantas" },
		{ Id = "AdornosMesa", Label = "Adornos de mesa" },
		{ Id = "AdornosPared", Label = "Adornos de pared" },
	} :: { CategoryDef },

	SizeOrder = { "Pequeño", "Mediano", "Grande" },

	Sizes = {} :: { [string]: SizeDef },
}

type Extra = {
	Shape: string?,
	Mount: Mount?,
	Layer: Layer?,
	OnPath: boolean?,
	Snap: number?,
	LiftY: number?,
	OffsetX: number?,
	Room: string?,
	OpensAbove: boolean?,
}

local function add(
	domain: "Farm" | "House",
	id: string,
	category: string,
	size: string,
	x: number,
	z: number,
	y: number,
	extra: Extra?
)
	local e: Extra = extra or {}
	MeasureConfig.Sizes[id] = {
		Id = id,
		Domain = domain,
		Category = category,
		Size = size,
		Shape = e.Shape,
		X = x,
		Z = z,
		Y = y,
		Mount = e.Mount or "Cell",
		Layer = e.Layer or "Object",
		OnPath = e.OnPath == true,
		Snap = e.Snap or 1,
		LiftY = e.LiftY or 0,
		OffsetX = e.OffsetX or 0,
		Room = e.Room,
		OpensAbove = e.OpensAbove == true,
	}
end

local CUBE = "Cúbico"
local LONG = "Acostado"
local TALL = "Alto"

----------------------------------------------------------------
-- GRANJA
----------------------------------------------------------------
add("Farm", "Camino", "Caminos", "Único", 8, 8, 0.3, { Layer = "Path", Snap = 2 })

add("Farm", "Cerca_Tramo", "Cercas", "Mediano", 8, 0.9, 4, { Mount = "Edge", Layer = "Wall" })
add("Farm", "Cerca_Puerta", "Cercas", "Mediano", 8, 0.9, 5, { Mount = "Edge", Layer = "Wall" })
add("Farm", "Cerca_Porton", "Cercas", "Grande", 16, 0.9, 6, { Mount = "Edge", Layer = "Wall" })

add("Farm", "Lampara_Baja", "Lamparas", "Pequeño", 4, 4, 4, { OnPath = true })
add("Farm", "Lampara_Alta", "Lamparas", "Grande", 4, 4, 12, { OnPath = true })

add("Farm", "Flores_P", "ArreglosFlorales", "Pequeño", 4, 4, 4, { OnPath = true })
add("Farm", "Flores_M", "ArreglosFlorales", "Mediano", 8, 4, 4, { OnPath = true })
add("Farm", "Flores_G", "ArreglosFlorales", "Grande", 8, 8, 6, { OnPath = true })

add("Farm", "Seto", "Arboles", "Pequeño", 8, 0.9, 4, { Mount = "Edge", Layer = "Wall" })
add("Farm", "Arbol", "Arboles", "Grande", 8, 8, 24)

add("Farm", "Estanque_M", "Estanques", "Mediano", 16, 16, 2, { Shape = CUBE })
add("Farm", "Estanque_G", "Estanques", "Grande", 32, 16, 2, { Shape = LONG })

add("Farm", "Deco_P_Cubo", "Decoracion", "Pequeño", 4, 4, 4, { Shape = CUBE, OnPath = true })
add("Farm", "Deco_P_Largo", "Decoracion", "Pequeño", 8, 4, 4, { Shape = LONG, OnPath = true })
add("Farm", "Deco_P_Alto", "Decoracion", "Pequeño", 4, 4, 8, { Shape = TALL, OnPath = true })
add("Farm", "Deco_M_Cubo", "Decoracion", "Mediano", 8, 8, 8, { Shape = CUBE, OnPath = true })
add("Farm", "Deco_M_Largo", "Decoracion", "Mediano", 16, 8, 8, { Shape = LONG, OnPath = true })
add("Farm", "Deco_M_Alto", "Decoracion", "Mediano", 8, 4, 12, { Shape = TALL, OnPath = true })
add("Farm", "Deco_G_Cubo", "Decoracion", "Grande", 16, 16, 16, { Shape = CUBE, OnPath = true })
add("Farm", "Deco_G_Largo", "Decoracion", "Grande", 32, 16, 16, { Shape = LONG, OnPath = true })

add("Farm", "Maquina_P_Cubo", "Maquinaria", "Pequeño", 8, 8, 8, { Shape = CUBE })
add("Farm", "Maquina_P_Largo", "Maquinaria", "Pequeño", 16, 8, 8, { Shape = LONG })
add("Farm", "Maquina_M_Cubo", "Maquinaria", "Mediano", 12, 12, 12, { Shape = CUBE })
add("Farm", "Maquina_M_Largo", "Maquinaria", "Mediano", 24, 12, 12, { Shape = LONG })
add("Farm", "Maquina_G_Cubo", "Maquinaria", "Grande", 16, 16, 16, { Shape = CUBE })
add("Farm", "Maquina_G_Largo", "Maquinaria", "Grande", 32, 16, 16, { Shape = LONG })

add("Farm", "Estructura_P_Cubo", "Estructuras", "Pequeño", 16, 16, 16, { Shape = CUBE })
add("Farm", "Estructura_P_Largo", "Estructuras", "Pequeño", 32, 16, 16, { Shape = LONG })
add("Farm", "Estructura_P_Alto", "Estructuras", "Pequeño", 16, 16, 34, { Shape = TALL })
add("Farm", "Estructura_M_Cubo", "Estructuras", "Mediano", 24, 24, 24, { Shape = CUBE })
add("Farm", "Estructura_M_Largo", "Estructuras", "Mediano", 48, 24, 24, { Shape = LONG })
add("Farm", "Estructura_G_Cubo", "Estructuras", "Grande", 32, 32, 32, { Shape = CUBE })
add("Farm", "Estructura_G_Largo", "Estructuras", "Grande", 40, 32, 24, { Shape = LONG })

add("Farm", "Vehiculo_P", "Vehiculos", "Pequeño", 8, 4, 6, { OnPath = true })
add("Farm", "Vehiculo_M", "Vehiculos", "Mediano", 16, 8, 10, { OnPath = true })
add("Farm", "Vehiculo_G", "Vehiculos", "Grande", 24, 12, 14, { OnPath = true })

add("Farm", "Corral_P", "Corral", "Pequeño", 4, 4, 6, { OnPath = true })
add("Farm", "Corral_M", "Corral", "Mediano", 8, 4, 4, { OnPath = true })

----------------------------------------------------------------
-- CASA (12 studs por planta)
----------------------------------------------------------------
-- Cuartos y terrazas caen todos en la misma retícula de 8 studs: así siempre comparten pared.
do
	local footprints = {
		{ "P_Cuadrado", "Pequeño", "Cuadrado", 16, 16 },
		{ "P_Largo", "Pequeño", "Rectangular", 24, 16 },
		{ "M_Cuadrado", "Mediano", "Cuadrado", 24, 24 },
		{ "M_Largo", "Mediano", "Rectangular", 32, 24 },
		{ "G_Cuadrado", "Grande", "Cuadrado", 32, 32 },
		{ "G_Largo", "Grande", "Rectangular", 48, 32 },
	} :: { { any } }
	for _, kind in
		ipairs({ { "Cuarto", "Cuartos", 12 }, { "Terraza", "Terrazas", 4 } } :: { { any } })
	do
		for _, f in ipairs(footprints) do
			add("House", `{kind[1]}_{f[1]}`, kind[2], f[2], f[4], f[5], kind[3], {
				Shape = f[3],
				Layer = "Floor",
				Snap = 2,
				OffsetX = 1,
				Room = kind[1],
			})
		end
	end
end

-- Tramos automáticos del contorno de cuartos y terrazas: no se compran ni salen en el catálogo.
add("House", "Muro", "Automatico", "Único", 8, 1, 12, { Mount = "Edge", Layer = "Wall" })
add("House", "Baranda", "Automatico", "Único", 8, 1, 4, { Mount = "Edge", Layer = "Wall" })

add("House", "Escalera", "Escaleras", "Único", 4, 12, 12, { OpensAbove = true })

add("House", "Mueble_P", "Muebles", "Pequeño", 4, 4, 6)
add("House", "Mueble_M", "Muebles", "Mediano", 8, 4, 8, { Shape = LONG })
add("House", "Mueble_M_Alto", "Muebles", "Mediano", 8, 4, 11, { Shape = TALL })
add("House", "Mueble_G", "Muebles", "Grande", 8, 8, 8, { Shape = CUBE })
add("House", "Mueble_G_Largo", "Muebles", "Grande", 12, 8, 8, { Shape = LONG })

add("House", "Lampara_Pie", "Lamparas", "Mediano", 4, 4, 8)
add("House", "Lampara_Techo", "Lamparas", "Mediano", 4, 4, 4, {
	Mount = "Ceiling",
	Layer = "Ceiling",
})
add("House", "Lampara_Pared", "Lamparas", "Pequeño", 2, 1, 3, {
	Mount = "Wall",
	Layer = "WallDeco",
	Snap = 0.5,
	LiftY = 6.5,
})

add("House", "Alfombra_M", "Alfombras", "Mediano", 8, 8, 0.2, { Layer = "Rug" })
add("House", "Alfombra_G", "Alfombras", "Grande", 12, 8, 0.2, { Layer = "Rug" })

add("House", "Planta", "Plantas", "Pequeño", 4, 4, 6)

add("House", "Adorno_Mesa", "AdornosMesa", "Pequeño", 2, 2, 2, {
	Mount = "Surface",
	Layer = "Surface",
	Snap = 0.5,
})
add("House", "Adorno_Pared", "AdornosPared", "Pequeño", 4, 0.5, 4, {
	Mount = "Wall",
	Layer = "WallDeco",
	Snap = 0.5,
	LiftY = 5,
})

function MeasureConfig.Get(sizeId: string): SizeDef
	local def = MeasureConfig.Sizes[sizeId]
	assert(def, `MeasureConfig: no existe la medida "{sizeId}"`)
	return def
end

-- Texto corto para el catálogo, p. ej. "Pequeño · 8 × 4". En piezas de borde solo importa el largo.
function MeasureConfig.Describe(sizeId: string): string
	local s = MeasureConfig.Get(sizeId)
	local dims = if s.Mount == "Edge" then `{s.X} de largo` else `{s.X} × {s.Z}`
	return if s.Size == "Único" then dims else `{s.Size} · {dims}`
end

return table.freeze(MeasureConfig)

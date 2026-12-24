--!strict
-- Levanta lo que la casa calcula sola a partir de los cuartos: pisos con huecos de escalera, muros,
-- barandas, cielos y techo. Solo rehace lo que cambió. La forma sale de HouseLayout y RoofMath.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local MeasureConfig = require(Shared:WaitForChild("Config"):WaitForChild("MeasureConfig"))
local HouseLayout = require(Shared:WaitForChild("Core"):WaitForChild("HouseLayout"))
local PlacementGrid = require(Shared:WaitForChild("Core"):WaitForChild("PlacementGrid"))
local RoofMath = require(Shared:WaitForChild("Core"):WaitForChild("RoofMath"))
local PieceBuilder = require(Shared:WaitForChild("Placement"):WaitForChild("PieceBuilder"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))

local FOLDER_NAME = "Parcela_Casa_Estructura"
local MODULE = MeasureConfig.Module
local FLOOR_THICKNESS = 0.4
local CEILING_THICKNESS = 0.25
local ROOF_STEP = 2 -- studs que sube el techo por cada módulo de 4
local EAVE_WIDTH = 2.4
local EAVE_HEIGHT = 0.5

local FINISH_LOOK = {
	Tablones = { Color = Color3.fromRGB(196, 150, 96), Material = Enum.Material.WoodPlanks },
	Piedra = { Color = Color3.fromRGB(168, 164, 156), Material = Enum.Material.Cobblestone },
}
local ROOF_COLOR = Color3.fromRGB(186, 74, 58)
local CEILING_COLOR = Color3.fromRGB(206, 176, 134)
local EAVE_COLOR = Color3.fromRGB(112, 76, 46)

local HouseShell = {}

local domain = PlacementRules.House
local folder: Folder? = nil
local built: { [string]: { Signature: string, Model: Model } } = {}

local function getFolder(): Folder
	if not folder then
		local f = Instance.new("Folder")
		f.Name = FOLDER_NAME
		f.Parent = Workspace
		folder = f
	end
	return folder :: Folder
end
HouseShell.Init = getFolder

local function newPart(
	name: string,
	size: Vector3,
	cframe: CFrame,
	look: { Color: Color3, Material: Enum.Material }
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = look.Color
	p.Material = look.Material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function toWorld(gx: number, gz: number): (number, number)
	return domain.OriginX + gx * MODULE, domain.OriginZ + gz * MODULE
end

local function addSlabs(
	model: Model,
	name: string,
	cells: HouseLayout.CellSet,
	baseY: number,
	thickness: number,
	look: { Color: Color3, Material: Enum.Material }
)
	for _, r in ipairs(RoofMath.MergeRects(cells)) do
		local x, z = toWorld(r.X + r.W / 2, r.Z + r.D / 2)
		newPart(
			name,
			Vector3.new(r.W * MODULE, thickness, r.D * MODULE),
			CFrame.new(x, baseY + thickness / 2, z),
			look
		).Parent =
			model
	end
end

-- Modelo de un cuarto o terraza: solo su piso.
function HouseShell.BuildRoom(index: PlacementGrid.Index, room: PlacementGrid.Piece): Model
	local model = Instance.new("Model")
	model.WorldPivot = PlacementRules.GetCFrame(domain, room)
	local look = (FINISH_LOOK :: any)[room.Finish or HouseLayout.DefaultFinish]
	addSlabs(
		model,
		"Floor",
		HouseLayout.GetFloorCells(index, room),
		room.BaseY,
		FLOOR_THICKNESS,
		look
	)
	return model
end

-- Cambia cuando el piso debe rehacerse: acabado o huecos de escalera.
function HouseShell.GetRoomSignature(index: PlacementGrid.Index, room: PlacementGrid.Piece): string
	local missing: { string } = {}
	local cells = HouseLayout.GetFloorCells(index, room)
	local w, d = PlacementGrid.Footprint(room.Size, room.RotDeg)
	for x = room.Gx, room.Gx + w - 1 do
		for z = room.Gz, room.Gz + d - 1 do
			if not cells[`{x},{z}`] then
				table.insert(missing, `{x},{z}`)
			end
		end
	end
	return `{room.Finish or HouseLayout.DefaultFinish}|{table.concat(missing, ";")}`
end

local function buildWall(wall: HouseLayout.Wall, baseY: number): Model
	local piece = HouseLayout.WallPiece(wall)
	piece.BaseY = baseY
	local name = `{wall.Kind}_{wall.Style}`
	local model =
		PieceBuilder.Build(domain.AssetFolder, name, name, PlacementRules.GetCFrame(domain, piece))
	model:SetAttribute("WallKey", wall.Key)
	model:SetAttribute("Style", wall.Style)
	return model
end

local function buildRoof(roof: RoofMath.Roof, topY: number): Model
	local model = Instance.new("Model")
	local look = { Color = ROOF_COLOR, Material = Enum.Material.ClayRoofTiles }
	local eaveLook = { Color = EAVE_COLOR, Material = Enum.Material.Wood }
	local baseY = topY + CEILING_THICKNESS

	for _, s in ipairs(roof.Slopes) do
		local x, z = toWorld(s.X + s.W / 2, s.Z + s.D / 2)
		-- La cuña de Roblox sube hacia +Z
		local yaw = if s.RiseZ > 0
			then 0
			elseif s.RiseZ < 0 then 180
			elseif s.RiseX > 0 then 90
			else 270
		local p = newPart(
			"Slope",
			Vector3.new((if s.RiseX == 0 then s.W else s.D) * MODULE, ROOF_STEP, MODULE),
			CFrame.new(x, baseY + (s.Step + 0.5) * ROOF_STEP, z)
				* CFrame.Angles(0, math.rad(yaw), 0),
			look
		)
		p.Shape = Enum.PartType.Wedge
		p.Parent = model
	end
	for _, h in ipairs(roof.Hips) do
		local x, z = toWorld(h.X + 0.5, h.Z + 0.5)
		-- La esquina de Roblox tiene su vértice alto hacia (+X, -Z)
		local yaw = if h.HighX > 0 and h.HighZ < 0
			then 0
			elseif h.HighX < 0 and h.HighZ < 0 then 90
			elseif h.HighX < 0 then 180
			else 270
		local p = newPart(
			"Hip",
			Vector3.new(MODULE, ROOF_STEP, MODULE),
			CFrame.new(x, baseY + (h.Step + 0.5) * ROOF_STEP, z)
				* CFrame.Angles(0, math.rad(yaw), 0),
			look
		)
		p.Shape = Enum.PartType.CornerWedge
		p.Parent = model
	end
	for _, e in ipairs(roof.Eaves) do
		local half = e.Length / 2
		local x, z =
			toWorld(if e.Vertical then e.X else e.X + half, if e.Vertical then e.Z + half else e.Z)
		local length = e.Length * MODULE + EAVE_WIDTH
		-- Los verticales quedan un pelo más bajos para que no parpadeen en las esquinas
		local lift = if e.Vertical then 0.02 else 0.04
		newPart(
			"Eave",
			if e.Vertical
				then Vector3.new(EAVE_WIDTH, EAVE_HEIGHT, length)
				else Vector3.new(length, EAVE_HEIGHT, EAVE_WIDTH),
			CFrame.new(x, topY + EAVE_HEIGHT / 2 + lift, z),
			eaveLook
		).Parent =
			model
	end
	model.WorldPivot = CFrame.new(model:GetBoundingBox().Position)
	return model
end

local function keyList(cells: HouseLayout.CellSet): string
	local list: { string } = {}
	for key in pairs(cells) do
		table.insert(list, key)
	end
	table.sort(list)
	return table.concat(list, ";")
end

-- Deja la estructura igual a lo calculado. Devuelve los muros vigentes.
function HouseShell.Sync(
	index: PlacementGrid.Index,
	walls: { [string]: HouseLayout.Wall },
	groundY: number
)
	local wanted: { [string]: boolean } = {}
	local parent = getFolder()

	local function ensure(
		id: string,
		signature: string,
		kind: string,
		level: number,
		build: () -> Model
	)
		wanted[id] = true
		local existing = built[id]
		if existing and existing.Signature == signature then
			return
		end
		if existing then
			existing.Model:Destroy()
		end
		local model = build()
		model.Name = id
		model:SetAttribute("ShellKind", kind)
		model:SetAttribute("HouseFloorLevel", level)
		model.Parent = parent
		built[id] = { Signature = signature, Model = model }
	end

	for key, wall in pairs(walls) do
		ensure(`Muro_{key}`, `{wall.Kind}|{wall.Style}`, "Wall", wall.Level, function()
			return buildWall(wall, PlacementRules.GetFloorY(domain, groundY, wall.Level))
		end)
	end
	for level = 1, HouseCatalogConfig.MaxFloorLevel do
		local cells = HouseLayout.GetRoofCells(index, level)
		if next(cells) == nil then
			continue
		end
		local topY = PlacementRules.GetFloorY(domain, groundY, level) + MeasureConfig.FloorHeight
		local function isHigher(x: number, z: number): boolean
			return PlacementGrid.GetCell(index, level + 1, "Floor", x, z) ~= nil
		end
		local roof = RoofMath.Build(cells, isHigher)
		local signature = keyList(cells)
		ensure(`Cielo_{level}`, signature, "Ceiling", level, function()
			local model = Instance.new("Model")
			addSlabs(model, "Ceiling", cells, topY, CEILING_THICKNESS, {
				Color = CEILING_COLOR,
				Material = Enum.Material.WoodPlanks,
			})
			return model
		end)
		ensure(`Techo_{level}`, `{signature}|{#roof.Eaves}`, "Roof", level, function()
			return buildRoof(roof, topY)
		end)
	end

	for id, entry in pairs(built) do
		if not wanted[id] then
			entry.Model:Destroy()
			built[id] = nil
		end
	end
end

return HouseShell

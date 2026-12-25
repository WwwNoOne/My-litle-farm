--!strict
-- Construcción en la granja y la casa: vista previa real, colocación, movimiento y retiro.
-- Con ratón se coloca al hacer clic; en táctil, tocar ubica la pieza y el botón Colocar confirma.
-- Usa las mismas PlacementRules que el servidor, así el color y el motivo siempre coinciden.
-- En la casa además gobierna la planta activa, qué muros estorban a la cámara y el menú de estilo.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local MeasureConfig = require(Shared:WaitForChild("Config"):WaitForChild("MeasureConfig"))
local ResourceConfig = require(Shared:WaitForChild("Config"):WaitForChild("ResourceConfig"))
local HouseLayout = require(Shared:WaitForChild("Core"):WaitForChild("HouseLayout"))
local PlacementGrid = require(Shared:WaitForChild("Core"):WaitForChild("PlacementGrid"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))
local PieceBuilder = require(Shared:WaitForChild("Placement"):WaitForChild("PieceBuilder"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))
local HouseHud = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("HouseHud"))
local PlacementToolbar =
	require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("PlacementToolbar"))

export type SubMode = "Place" | "Move" | "Demolish" | "Style"

type Session = {
	Domain: PlacementRules.Domain,
	SubMode: SubMode,
	ItemId: string?,
	Moving: Model?,
	Index: PlacementGrid.Index,
	Pieces: { [Instance]: PlacementGrid.Piece },
}

type Aim = { X: number, Z: number, Rot: number?, Level: number? }

local COLOR_VALID = Color3.fromRGB(92, 224, 118)
local COLOR_INVALID = Color3.fromRGB(232, 86, 78)
local MAX_RAY = 340
local RECHECK_SECONDS = 0.2
local SHELL_FOLDER = "Parcela_Casa_Estructura"
local CONFIRM_SECONDS = 4
local SEE_THROUGH = 0.6 -- muros interiores entre la cámara y el cuarto

local PlacementController = Knit.CreateController({
	Name = "PlacementController",
})

local uiController: any = nil
local houseCamera: any = nil
local toolbar: any = nil
local houseHud: any = nil

local function newSession(domain: PlacementRules.Domain): Session
	return {
		Domain = domain,
		SubMode = "Place",
		ItemId = nil,
		Moving = nil,
		Index = PlacementGrid.NewIndex(),
		Pieces = {},
	}
end

local sessions = {
	Build = newSession(PlacementRules.Farm),
	House = newSession(PlacementRules.House),
}

local rotationDeg = 0
local floorLevel = 1
local pinned: Aim? = nil -- posición marcada con el dedo
local pressStart: Vector3? = nil

local ghost: Model? = nil
local ghostId: string? = nil
local ghostColors: { [BasePart]: Color3 } = {}
local ghostValid: boolean? = nil

local current: { Piece: PlacementGrid.Piece, Result: PlacementRules.Result, Problem: string? }? =
	nil
local lastKey = ""
local lastCheck = 0

-- Estructura calculada de la casa: muros vigentes y los modelos que envió el servidor
local shellModels: { [Model]: string } = {} -- modelo -> clave del muro, o "" si es techo o cielo
local shellFade: { [Model]: number } = {}
local styles: HouseLayout.Styles = {}
local walls: { [string]: HouseLayout.Wall } = {}
local wallsDirty = false

local styled: Model? = nil -- muro o cuarto con el menú de estilo abierto
local styleBox: Highlight? = nil
local confirmRemove: { Model: Model, Until: number }? = nil
local touchCount = 0
local multiTouch = false

local function getSession(): Session?
	local mode = uiController:GetActiveMode()
	return if mode == "Build" then sessions.Build elseif mode == "House" then sessions.House else nil
end

local function isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function getRootPosition(): Vector3?
	local char = Players.LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function getMouseScreenPos(): Vector2
	-- GetMouseLocation incluye la barra superior; ScreenPointToRay e input.Position no
	local position = UserInputService:GetMouseLocation()
	local inset = GuiService:GetGuiInset()
	return position - inset
end

----------------------------------------------------------------
-- Piezas colocadas (copia local del índice del servidor)
----------------------------------------------------------------
local function watchPieces(session: Session)
	local domain = session.Domain
	local folder = Workspace:WaitForChild(domain.FolderName)

	local function add(model: Instance)
		local piece = PlacementRules.ReadPiece(domain, model)
		if not piece then
			return
		end
		session.Pieces[model] = piece
		PlacementGrid.Add(session.Index, piece)
		wallsDirty = wallsDirty or piece.Size.Room ~= nil
		model:GetAttributeChangedSignal("BaseY"):Connect(function()
			local baseY = model:GetAttribute("BaseY")
			if typeof(baseY) == "number" then
				piece.BaseY = baseY
			end
		end)
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(model)
		local piece = session.Pieces[model]
		session.Pieces[model] = nil
		-- Al mover, la pieza nueva puede llegar antes de que se vaya la vieja con el mismo Uid
		if piece and session.Index.ByUid[piece.Uid] == piece then
			PlacementGrid.Remove(session.Index, piece.Uid)
		end
		wallsDirty = wallsDirty or (piece ~= nil and piece.Size.Room ~= nil)
	end)
	for _, model in ipairs(folder:GetChildren()) do
		add(model)
	end
end

----------------------------------------------------------------
-- Plantas y techo visibles al editar la casa
----------------------------------------------------------------
local function setHidden(model: Model, hide: boolean)
	if (model:GetAttribute("LocalHidden") == true) == hide then
		return
	end
	model:SetAttribute("LocalHidden", hide)
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			if hide then
				part:SetAttribute("OrigTransparency", part.Transparency)
				part.Transparency = 1
			else
				local original = part:GetAttribute("OrigTransparency")
				part.Transparency = if typeof(original) == "number" then original else 0
			end
		elseif part:IsA("Light") then
			part.Enabled = not hide
		end
	end
end

local function watchShell()
	local folder = Workspace:WaitForChild(SHELL_FOLDER)
	local function add(model: Instance)
		if model:IsA("Model") then
			local key = model:GetAttribute("WallKey")
			shellModels[model] = if typeof(key) == "string" then key else ""
			wallsDirty = true
		end
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(model)
		if model:IsA("Model") then
			shellModels[model] = nil
			shellFade[model] = nil
			wallsDirty = true
		end
	end)
	for _, model in ipairs(folder:GetChildren()) do
		add(model)
	end
end

-- Los muros no llegan como datos: se calculan aquí igual que en el servidor.
local function refreshWalls()
	wallsDirty = false
	styles = {}
	for model, key in pairs(shellModels) do
		if key ~= "" then
			styles[key] = model:GetAttribute("Style") :: any
		end
	end
	walls = HouseLayout.RebuildWalls(sessions.House.Index, styles)
end

-- Cuánto se desvanece un muro de la planta activa para dejar ver el interior.
local function getWallFade(wall: HouseLayout.Wall): number
	if wall.Kind ~= "Muro" or houseCamera:IsTopView() then
		return 0
	end
	local sideX, sideZ = houseCamera:GetSide()
	if wall.OutX ~= 0 or wall.OutZ ~= 0 then
		return if wall.OutX * sideX + wall.OutZ * sideZ > 0.2 then 1 else 0
	end
	return if math.abs(if wall.Vertical then sideX else sideZ) > 0.3 then SEE_THROUGH else 0
end

local function setFade(model: Model, fade: number)
	if (shellFade[model] or 0) == fade then
		return
	end
	shellFade[model] = fade
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = fade
		end
	end
end

local function syncVisibility()
	local editing = uiController:GetActiveMode() == "House"
	for model, key in pairs(shellModels) do
		local level = model:GetAttribute("HouseFloorLevel")
		local fade = 0
		if editing and typeof(level) == "number" then
			local wall = walls[key]
			if level > floorLevel or model:GetAttribute("ShellKind") == "Roof" then
				fade = 1
			elseif level == floorLevel then
				fade = if wall then getWallFade(wall) else 1
			end
		end
		setFade(model, fade)
	end
	for model, piece in pairs(sessions.House.Pieces) do
		if model:IsA("Model") then
			local hide = editing and piece.Level > floorLevel
			if
				editing
				and not hide
				and piece.Level == floorLevel
				and piece.Size.Mount == "Wall"
			then
				-- Los cuadros desaparecen con su muro
				local wall = walls[HouseLayout.GetOrnamentKeys(piece)[1]]
				hide = wall ~= nil and getWallFade(wall) == 1
			end
			setHidden(model, hide)
		end
	end
end

----------------------------------------------------------------
-- Vista previa
----------------------------------------------------------------
local function setMoving(session: Session, model: Model?)
	local previous = session.Moving
	if previous then
		for _, part in ipairs(previous:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end
	session.Moving = model
	pinned = nil
	if model then
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0.7
			end
		end
		local piece = session.Pieces[model]
		if piece then
			rotationDeg = piece.RotDeg
			local position = model:GetPivot().Position
			pinned = { X = position.X, Z = position.Z, Rot = nil, Level = nil }
		end
	end
end

local function hideGhost()
	if ghost then
		ghost.Parent = nil
	end
	current = nil
	lastKey = ""
end

local function showGhost(
	domain: PlacementRules.Domain,
	def: PlacementRules.ItemDef,
	cframe: CFrame,
	valid: boolean
)
	if ghostId ~= def.Id or not ghost then
		if ghost then
			ghost:Destroy()
		end
		local model = PieceBuilder.Build(domain.AssetFolder, def.Id, def.ModelName, cframe)
		model.Name = "PlacementGhost"
		ghostColors = {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				d.CastShadow = false
				d.Material = Enum.Material.SmoothPlastic
				if d.Transparency < 1 then
					d.Transparency = math.max(0.35, d.Transparency)
				end
				ghostColors[d] = d.Color
			elseif d:IsA("Light") then
				d.Enabled = false
			end
		end
		ghost = model
		ghostId = def.Id
		ghostValid = nil
	end
	local model = ghost :: Model
	if ghostValid ~= valid then
		ghostValid = valid
		local tint = if valid then COLOR_VALID else COLOR_INVALID
		for part, color in pairs(ghostColors) do
			part.Color = color:Lerp(tint, 0.6)
		end
	end
	model:PivotTo(cframe)
	model.Parent = Workspace
end

local function raycast(screenPos: Vector2, include: { Instance }): RaycastResult?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local ray = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = include
	return Workspace:Raycast(ray.Origin, ray.Direction * MAX_RAY, params)
end

-- Primera pieza visible bajo el punto: las plantas y techos ocultos no estorban
local function raycastPieces(session: Session, screenPos: Vector2): (RaycastResult?, Model?)
	local visible: { Instance } = {}
	local isHouse = session.Domain.Id == "House"
	for model, piece in pairs(session.Pieces) do
		if
			model:GetAttribute("LocalHidden") ~= true
			and (not isHouse or piece.Level == floorLevel) -- todo ocurre en la planta elegida
		then
			table.insert(visible, model)
		end
	end
	local hit = raycast(screenPos, visible)
	local node: Instance? = if hit then hit.Instance else nil
	while node do
		if session.Pieces[node] and node:IsA("Model") then
			return hit, node
		end
		node = node.Parent
	end
	return nil, nil
end

-- Muro de la planta activa bajo el punto, sin contar los que se ocultan por la cámara
local function raycastWalls(screenPos: Vector2): (RaycastResult?, Model?)
	local visible: { Instance } = {}
	for model, key in pairs(shellModels) do
		local wall = walls[key]
		if wall and wall.Level == floorLevel and shellFade[model] ~= 1 then
			table.insert(visible, model)
		end
	end
	local hit = raycast(screenPos, visible)
	local model = if hit then hit.Instance:FindFirstAncestorOfClass("Model") else nil
	return hit, model
end

-- Lo que se puede cambiar de estilo: un muro o el piso de un cuarto
local function pickStyled(session: Session, screenPos: Vector2): Model?
	local wallHit, wallModel = raycastWalls(screenPos)
	local pieceHit, pieceModel = raycastPieces(session, screenPos)
	if wallHit and (not pieceHit or wallHit.Distance <= pieceHit.Distance) then
		return wallModel
	end
	local piece = if pieceModel then session.Pieces[pieceModel] else nil
	return if piece and piece.Size.Room then pieceModel else nil
end

local function pickModel(session: Session, screenPos: Vector2): Model?
	if session.SubMode == "Style" then
		return pickStyled(session, screenPos)
	end
	local _, model = raycastPieces(session, screenPos)
	return model
end

-- Punto del mundo al que apunta la pantalla para esta pieza.
local function aimAt(session: Session, size: MeasureConfig.SizeDef, screenPos: Vector2): Aim?
	if session.Domain.Id == "Farm" then
		local hit = raycast(screenPos, { Workspace.Terrain })
		return if hit then { X = hit.Position.X, Z = hit.Position.Z } else nil
	end

	if size.Mount == "Wall" then
		local hit, model = raycastWalls(screenPos)
		if hit and model then
			-- Orientación de la pared entera (no la del poste o marco tocado), del lado de la cámara
			local front = model:GetPivot().LookVector
			local camera = Workspace.CurrentCamera
			local toCamera = if camera
				then camera.CFrame.Position - model:GetPivot().Position
				else front
			if toCamera:Dot(front) < 0 then
				front = -front
			end
			return {
				X = hit.Position.X,
				Z = hit.Position.Z,
				Rot = PlacementGrid.RotationFacing(front.X, front.Z),
				Level = nil,
			}
		end
	elseif size.Mount == "Surface" then
		local hit = raycastPieces(session, screenPos)
		if hit then
			return { X = hit.Position.X, Z = hit.Position.Z, Rot = nil, Level = nil }
		end
	end

	-- Plano de la planta activa
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local ray = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local planeY = PlacementRules.GetFloorY(
		session.Domain,
		PlacementRules.GetGroundY(session.Domain, 0, 0),
		floorLevel
	) + 0.4
	if math.abs(ray.Direction.Y) < 0.001 then
		return nil
	end
	local t = (planeY - ray.Origin.Y) / ray.Direction.Y
	if t <= 0 or t > MAX_RAY then
		return nil
	end
	local point = ray.Origin + ray.Direction * t
	return { X = point.X, Z = point.Z }
end

local function getActiveDef(session: Session): PlacementRules.ItemDef?
	if session.SubMode == "Place" then
		return if session.ItemId then session.Domain.GetItem(session.ItemId) else nil
	elseif session.SubMode == "Move" and session.Moving then
		local piece = session.Pieces[session.Moving]
		return if piece then session.Domain.GetItem(piece.ItemId) else nil
	end
	return nil
end

local function updatePreview(session: Session)
	-- La pieza que se movía pudo desaparecer (movida o retirada)
	if session.Moving and not session.Pieces[session.Moving] then
		session.Moving = nil
		pinned = nil
	end
	local def = getActiveDef(session)
	if not def then
		hideGhost()
		return
	end
	local domain = session.Domain
	local size = MeasureConfig.Get(def.SizeId)
	local aim = if isTouch() then pinned else aimAt(session, size, getMouseScreenPos())
	if not aim then
		hideGhost()
		return
	end

	local moving = if session.Moving then session.Pieces[session.Moving] else nil
	local rot = aim.Rot or rotationDeg
	local gx, gz =
		PlacementGrid.SnapToPoint(size, rot, aim.X, aim.Z, domain.OriginX, domain.OriginZ)
	local level = aim.Level or floorLevel
	local uid = if moving then moving.Uid else "preview"
	if size.Room then
		local probe = PlacementRules.MakePiece(domain, def, uid, gx, gz, rot, level)
		gx, gz = HouseLayout.Magnet(session.Index, probe, uid)
	end
	local key = `{def.Id}:{gx},{gz}:{rot}:{level}`
	local now = os.clock()
	if key == lastKey and now - lastCheck < RECHECK_SECONDS then
		return
	end
	lastKey = key
	lastCheck = now

	local piece = PlacementRules.MakePiece(domain, def, uid, gx, gz, rot, level)
	local result: PlacementRules.Result
	if moving and size.Room then
		result = PlacementRules.CheckRoomMove(
			domain,
			session.Index,
			styles,
			moving,
			piece,
			getRootPosition()
		)
	else
		result = PlacementRules.Check(
			domain,
			session.Index,
			piece,
			getRootPosition(),
			if moving then moving.Uid else nil
		)
	end
	piece.BaseY = result.BaseY

	local problem = result.Problem
	if not problem and moving then
		if not size.Room and #PlacementGrid.GetDependents(session.Index, moving.Uid) > 0 then
			problem = "Quita primero lo que está encima o colgado"
		end
	elseif not problem then
		local wood, stone, coins = uiController:GetResources(domain.Currency)
		local affordable, missing =
			RepairMath.CanAfford(wood, stone, coins, PlacementRules.GetCost(def))
		if not affordable then
			problem = `Te falta: {RepairMath.FormatMissingSummary(missing, domain.Currency)}`
		end
		problem = PlacementRules.FindKeepsakeProblem(def, uiController:GetProfile()) or problem
	end
	current = { Piece = piece, Result = result, Problem = problem }
	showGhost(domain, def, PlacementRules.GetCFrame(domain, piece), problem == nil)
end

local function commit(session: Session)
	local state = current
	if not state then
		return
	end
	if state.Problem then
		uiController:ShowToast(state.Problem)
		return
	end
	local piece = state.Piece
	local remotes = session.Domain.Remotes
	if session.SubMode == "Move" and session.Moving then
		Net.Get(remotes.Move)
			:FireServer(session.Moving, piece.Gx, piece.Gz, piece.RotDeg, piece.Level)
		setMoving(session, nil)
	else
		Net.Get(remotes.Place)
			:FireServer(piece.Gx, piece.Gz, piece.ItemId, piece.RotDeg, piece.Level)
	end
	pinned = nil
	lastKey = ""
end

local function closeStyle()
	styled = nil
	if styleBox then
		styleBox.Adornee = nil
	end
end

-- Quitar un cuarto se lleva todo lo de dentro: pide un segundo toque.
local function confirmsRemoval(session: Session, model: Model): boolean
	local piece = session.Pieces[model]
	if not piece or not piece.Size.Room then
		return true
	end
	local pending = confirmRemove
	confirmRemove = nil
	if pending and pending.Model == model and os.clock() < pending.Until then
		return true
	end
	local taken, problem = HouseLayout.PlanRemove(session.Index, styles, piece)
	if not taken then
		uiController:ShowToast(PlacementRules.GetProblemText(problem or ""))
		return false
	end
	confirmRemove = { Model = model, Until = os.clock() + CONFIRM_SECONDS }
	uiController:ShowToast(
		if #taken > 0
			then `Toca otra vez para quitar el cuarto y las {#taken} cosas que tiene`
			else "Toca otra vez para quitar el cuarto"
	)
	return false
end

local function handleTap(screenPos: Vector2)
	local session = getSession()
	if not session or uiController:IsModalOpen() or uiController:IsCarryingCargo() then
		return
	end
	if session.SubMode == "Demolish" then
		local model = pickModel(session, screenPos)
		if model and confirmsRemoval(session, model) then
			Net.Get(session.Domain.Remotes.Remove):FireServer(model)
		end
		return
	end
	if session.SubMode == "Style" then
		styled = pickStyled(session, screenPos)
		if styleBox then
			styleBox.Adornee = styled
		end
		return
	end
	if session.SubMode == "Move" and not session.Moving then
		local model = pickModel(session, screenPos)
		if model then
			setMoving(session, model)
		end
		return
	end

	local def = getActiveDef(session)
	if not def then
		return
	end
	if isTouch() then
		pinned = aimAt(session, MeasureConfig.Get(def.SizeId), screenPos)
		lastKey = ""
	else
		updatePreview(session)
		commit(session)
	end
end

----------------------------------------------------------------
-- Barra
----------------------------------------------------------------
local function buildView(session: Session): PlacementToolbar.View
	local touch = isTouch()
	local def = getActiveDef(session)
	local title, status, tone = "Construir", "Elige una pieza en el catálogo", "Info"
	if session.SubMode == "Demolish" then
		title = "Quitar"
		status = if session.Domain.Id == "House"
			then "Toca un mueble, o el piso para quitar el cuarto"
			else "Toca una pieza: te devolvemos todo su costo"
	elseif session.SubMode == "Style" then
		title, status = "Estilo", "Toca una pared o el piso de un cuarto"
	elseif session.SubMode == "Move" and not def then
		title = "Mover"
		status = if session.Domain.Id == "House"
			then "Toca un mueble, o el piso para mover el cuarto entero"
			else "Toca la pieza que quieres mover"
	elseif def then
		local prefix = if session.SubMode == "Move" then "Mover: " else ""
		title = `{prefix}{def.DisplayName} · {MeasureConfig.Describe(def.SizeId)}`
		if current and current.Problem then
			status, tone = current.Problem, "Error"
		elseif current then
			status = if touch then "Pulsa Colocar" else "Haz clic para colocar"
			tone = "Ok"
		else
			status = if touch then "Toca dónde ponerla" else "Apunta al lugar"
		end
	end

	return {
		Title = title,
		Status = status,
		Tone = tone,
		SubMode = session.SubMode,
		CanRotate = def ~= nil and MeasureConfig.Get(def.SizeId).Mount ~= "Wall",
		Pending = touch and current ~= nil,
		Blocked = current ~= nil and current.Problem ~= nil,
		ShowKeys = not touch,
		HasStyles = session.Domain.Id == "House",
	}
end

local function buildHouseView(): HouseHud.View
	local menu: HouseHud.StyleMenu? = nil
	local model = styled
	if model and not model.Parent then
		-- El servidor rehace el modelo al cambiarlo: seguir con el que ocupa su lugar
		local key, uid = model:GetAttribute("WallKey"), model:GetAttribute("HouseUid")
		model = nil
		for candidate, candidateKey in pairs(shellModels) do
			if key ~= nil and candidateKey == key then
				model = candidate
			end
		end
		for candidate, piece in pairs(sessions.House.Pieces) do
			if uid ~= nil and piece.Uid == uid and candidate:IsA("Model") then
				model = candidate
			end
		end
		styled = model
		if styleBox then
			styleBox.Adornee = model
		end
	end
	if model then
		local wall = walls[shellModels[model] or ""]
		local piece = sessions.House.Pieces[model]
		if wall then
			menu = {
				Title = if wall.Kind == "Muro" then "Pared" else "Baranda",
				Current = wall.Style,
				Options = HouseLayout.GetAllowedStyles(wall.Kind, wall.Level, wall.Void),
			}
		elseif piece then
			menu = {
				Title = "Piso del cuarto",
				Current = piece.Finish or HouseLayout.DefaultFinish,
				Options = HouseLayout.Finishes,
			}
		end
	end
	return { Level = floorLevel, IsTop = houseCamera:IsTopView(), Style = menu }
end

local function pickStyle(option: string)
	local model = styled
	if not model then
		return
	end
	local key = shellModels[model]
	if key and key ~= "" then
		Net.Get("SetHouseWall"):FireServer(key, option)
	else
		Net.Get("SetRoomFinish"):FireServer(model, option)
	end
end

local function getFloorHeight(): number
	local domain = PlacementRules.House
	return PlacementRules.GetFloorY(domain, PlacementRules.GetGroundY(domain, 0, 0), floorLevel) + 2
end

local function enterHouseCamera()
	local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
	for model, piece in pairs(sessions.House.Pieces) do
		if piece.Size.Room and model:IsA("Model") then
			local center = model:GetPivot().Position
			local w, d = PlacementGrid.WorldSpan(piece.Size, piece.RotDeg)
			minX, maxX = math.min(minX, center.X - w / 2), math.max(maxX, center.X + w / 2)
			minZ, maxZ = math.min(minZ, center.Z - d / 2), math.max(maxZ, center.Z + d / 2)
		end
	end
	if minX > maxX then
		-- Sin casa todavía: el centro de la zona
		local b = HouseCatalogConfig.ZoneBounds
		local x, z = (b.MinX + b.MaxX) / 2, (b.MinZ + b.MaxZ) / 2
		minX, maxX, minZ, maxZ = x - 20, x + 20, z - 20, z + 20
	end
	local radius = Vector2.new(maxX - minX, maxZ - minZ).Magnitude / 2 + 4
	houseCamera:Enter((minX + maxX) / 2, (minZ + maxZ) / 2, getFloorHeight(), radius)
end

----------------------------------------------------------------
-- API para UIController e InteractionController
----------------------------------------------------------------
function PlacementController:SelectItem(mode: "Build" | "House", itemId: string)
	local session = sessions[mode]
	setMoving(session, nil)
	session.SubMode = "Place"
	session.ItemId = itemId
	closeStyle()
	lastKey = ""
end

function PlacementController:GetSelectedItem(mode: "Build" | "House"): string?
	return sessions[mode].ItemId
end

function PlacementController:SetSubMode(mode: "Build" | "House", subMode: SubMode)
	local session = sessions[mode]
	setMoving(session, nil)
	session.SubMode = subMode
	confirmRemove = nil
	closeStyle()
	hideGhost()
end

-- Pieza bajo el puntero cuando se va a mover o quitar (para el resaltado).
function PlacementController:GetPickTarget(screenPos: Vector2): Model?
	local session = getSession()
	if
		session
		and (
			session.SubMode == "Demolish"
			or session.SubMode == "Style"
			or (session.SubMode == "Move" and not session.Moving)
		)
	then
		return pickModel(session, screenPos)
	end
	return nil
end

function PlacementController:Refresh()
	syncVisibility()
end

function PlacementController:Rotate()
	rotationDeg = (rotationDeg + 90) % 360
	lastKey = ""
end

-- Planta que se edita: colocar, mover, quitar y dar estilo ocurren siempre en ella.
function PlacementController:SetFloor(level: number)
	floorLevel = math.clamp(level, 1, HouseCatalogConfig.MaxFloorLevel)
	pinned = nil
	lastKey = ""
	closeStyle()
	houseCamera:SetHeight(getFloorHeight())
	syncVisibility()
end

function PlacementController:_confirm()
	local session = getSession()
	if not session then
		return
	end
	if current and isTouch() then
		commit(session)
	elseif session.SubMode ~= "Place" or not session.ItemId then
		self:SetSubMode(uiController:GetActiveMode(), "Place")
		if not session.ItemId then
			uiController:OpenCatalog()
		end
	else
		uiController:ShowToast(if isTouch() then "Toca dónde ponerla" else "Haz clic en el lugar")
	end
end

function PlacementController:KnitInit()
	uiController = Knit.GetController("UIController")
	houseCamera = Knit.GetController("HouseCameraController")
end

function PlacementController:KnitStart()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlacementHud"
	gui.DisplayOrder = 1 -- por encima de los controles táctiles
	gui.ResetOnSpawn = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	toolbar = PlacementToolbar.new(gui, {
		Confirm = function()
			self:_confirm()
		end,
		Rotate = function()
			self:Rotate()
		end,
		Move = function()
			self:SetSubMode(uiController:GetActiveMode(), "Move")
		end,
		Remove = function()
			self:SetSubMode(uiController:GetActiveMode(), "Demolish")
		end,
		Style = function()
			self:SetSubMode("House", "Style")
		end,
		Catalog = function()
			uiController:OpenCatalog()
		end,
		Exit = function()
			for _, mode in ipairs({ "Build", "House" }) do
				self:SetSubMode(mode :: any, "Place")
				sessions[mode].ItemId = nil
			end
			uiController:ExitToHand()
		end,
	})

	houseHud = HouseHud.new(gui, HouseCatalogConfig.MaxFloorLevel, {
		SetFloor = function(level: number)
			self:SetFloor(level)
		end,
		Turn = function(direction: number)
			houseCamera:Turn(direction)
		end,
		ToggleTop = function()
			houseCamera:ToggleTop()
		end,
		PickStyle = pickStyle,
		CloseStyle = closeStyle,
	})
	local box = Instance.new("Highlight")
	box.Name = "StyleHighlight"
	box.FillColor = Color3.fromRGB(252, 214, 120)
	box.FillTransparency = 0.7
	box.OutlineColor = Color3.fromRGB(234, 184, 72)
	box.Parent = gui
	styleBox = box

	task.spawn(watchShell)
	for _, session in pairs(sessions) do
		task.spawn(function()
			watchPieces(session)
			if session.Domain.Id == "House" then
				local folder = Workspace:WaitForChild(session.Domain.FolderName)
				folder.ChildAdded:Connect(function()
					task.defer(syncVisibility)
				end)
			end
			syncVisibility()
		end)
	end

	local lastSync = 0
	RunService.Heartbeat:Connect(function()
		if wallsDirty then
			refreshWalls()
			syncVisibility()
			lastKey = ""
		end
		local session = getSession()
		local inHouse = session == sessions.House
		if inHouse then
			local root = getRootPosition()
			if not PlacementRules.IsInRange(PlacementRules.House, root, 0, 0) then
				-- Reapareció o lo llevaron a otro sitio
				uiController:ExitToHand()
				return
			end
			if not houseCamera:IsActive() then
				floorLevel = 1
				enterHouseCamera()
			end
			if os.clock() - lastSync > 0.1 then
				lastSync = os.clock()
				syncVisibility()
			end
		elseif houseCamera:IsActive() then
			houseCamera:Exit()
			closeStyle()
			syncVisibility()
		end
		houseHud.Render(
			if inHouse and not uiController:IsModalOpen() then buildHouseView() else nil
		)
		if not session or uiController:IsModalOpen() or uiController:IsCarryingCargo() then
			hideGhost()
			toolbar.Render(nil)
			return
		end
		updatePreview(session)
		toolbar.Render(buildView(session))
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if input.UserInputType == Enum.UserInputType.Touch then
			touchCount += 1
			multiTouch = multiTouch or touchCount > 1 -- pellizcar no es tocar
		end
		local session = getSession()
		if gameProcessed or not session or uiController:IsModalOpen() then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			pressStart = input.Position
		elseif input.KeyCode == Enum.KeyCode.R then
			self:Rotate()
		elseif session.Domain.Id == "House" then
			if
				input.KeyCode == Enum.KeyCode.PageUp
				or input.KeyCode == Enum.KeyCode.RightBracket
			then
				self:SetFloor(floorLevel + 1)
			elseif
				input.KeyCode == Enum.KeyCode.PageDown
				or input.KeyCode == Enum.KeyCode.LeftBracket
			then
				self:SetFloor(floorLevel - 1)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject, gameProcessed: boolean)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local start = pressStart
		pressStart = nil
		local wasMulti = multiTouch
		if input.UserInputType == Enum.UserInputType.Touch then
			touchCount = math.max(0, touchCount - 1)
			if touchCount == 0 then
				multiTouch = false
			end
		end
		if
			gameProcessed
			or wasMulti
			or not start
			or (input.Position - start).Magnitude > ResourceConfig.MobileTapMaxDragPixels
		then
			return
		end
		handleTap(Vector2.new(start.X, start.Y))
	end)
end

return PlacementController

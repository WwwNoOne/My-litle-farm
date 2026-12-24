--!strict
-- Controles propios del editor de la casa: selector de planta (izquierda), cámara (derecha) y menú de
-- estilo para el muro o piso tocado. Solo dibuja; la lógica vive en PlacementController.

local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent:WaitForChild("Theme"))

export type Callbacks = {
	SetFloor: (number) -> (),
	Turn: (number) -> (),
	ToggleTop: () -> (),
	PickStyle: (string) -> (),
	CloseStyle: () -> (),
}

export type StyleMenu = {
	Title: string,
	Current: string,
	Options: { string },
}

export type View = {
	Level: number,
	IsTop: boolean,
	Style: StyleMenu?,
}

local BUTTON = 40
local GAP = 5
local MAX_OPTIONS = 4

local HouseHud = {}

local function column(parent: Instance, name: string, title: string, rows: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = Theme.Cream
	frame.Active = true
	frame.Visible = false
	frame.Size = UDim2.fromOffset(BUTTON + 26, 24 + rows * (BUTTON + GAP) + 4)
	frame.Parent = parent
	Theme.Corner(frame, 12)
	Theme.Stroke(frame, Theme.Wood, 2)
	local label = Theme.Label(frame, title, 12)
	label.Size = UDim2.new(1, 0, 0, 22)
	label.Position = UDim2.fromOffset(0, 2)
	return frame
end

function HouseHud.new(parent: Instance, maxFloor: number, callbacks: Callbacks)
	local function button(frame: Frame, row: number, name: string, text: string, fn: () -> ())
		local b = Theme.Button(frame, text, UDim2.fromOffset(BUTTON + 14, BUTTON), fn)
		b.Name = name
		b.Position = UDim2.fromOffset(6, 24 + (row - 1) * (BUTTON + GAP))
		Theme.Stroke(b, Theme.Wood, 1.2)
		return b
	end

	local floors = column(parent, "FloorSelector", "Piso", maxFloor)
	floors.AnchorPoint = Vector2.new(0, 0.5)
	local floorButtons: { TextButton } = {}
	for level = 1, maxFloor do
		-- El piso más alto arriba, como en un ascensor
		local b = button(floors, maxFloor - level + 1, `Floor_{level}`, tostring(level), function()
			callbacks.SetFloor(level)
		end)
		b.TextSize = 18
		floorButtons[level] = b
	end

	local camera = column(parent, "CameraControls", "Cámara", 3)
	camera.AnchorPoint = Vector2.new(1, 0.5)
	button(camera, 1, "TurnLeft", "<", function()
		callbacks.Turn(-1)
	end).TextSize = 20
	button(camera, 2, "TurnRight", ">", function()
		callbacks.Turn(1)
	end).TextSize = 20
	local top = button(camera, 3, "TopView", "Arriba", callbacks.ToggleTop)

	local scales: { UIScale } = {}
	for _, frame in ipairs({ floors, camera }) do
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		table.insert(scales, scale)
	end
	local function layout()
		local current = Workspace.CurrentCamera
		if not current then
			return
		end
		local low = current.ViewportSize.Y < Theme.LowScreen
		for _, scale in ipairs(scales) do
			scale.Scale = if low then 0.8 else 1
		end
		-- En pantallas bajas suben un poco para no tapar la barra; en las demás, la cámara va bajo los
		-- botones de la derecha
		floors.Position = UDim2.new(0, 12, 0.5, if low then -8 else 0)
		camera.Position = UDim2.new(1, -12, 0.5, if low then -8 else 40)
	end
	local function watch()
		local current = Workspace.CurrentCamera
		if current then
			current:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
		end
		layout()
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watch)
	watch()

	local style = Instance.new("Frame")
	style.Name = "StyleMenu"
	style.AnchorPoint = Vector2.new(0.5, 1)
	style.Size = UDim2.fromOffset(470, 76)
	style.BackgroundColor3 = Theme.Cream
	style.Active = true
	style.Visible = false
	style.Parent = parent
	Theme.Corner(style, 12)
	Theme.Stroke(style, Theme.Gold, 2)
	Theme.FitBottom(style, 470, 76, 170, 94)
	local title = Theme.Label(style, "", 13)
	title.Size = UDim2.new(1, -40, 0, 26)
	title.Position = UDim2.fromOffset(12, 2)
	title.TextXAlignment = Enum.TextXAlignment.Left
	local close = Theme.Button(style, "X", UDim2.fromOffset(24, 24), callbacks.CloseStyle)
	close.Name = "CloseStyle"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -6, 0, 4)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(10, 32)
	row.Size = UDim2.new(1, -20, 0, 36)
	row.Parent = style
	Theme.Row(row, 8, Enum.HorizontalAlignment.Center)
	local options: { string } = {}
	local optionButtons: { TextButton } = {}
	for i = 1, MAX_OPTIONS do
		local b = Theme.Button(row, "", UDim2.fromOffset(104, 36), function()
			if options[i] then
				callbacks.PickStyle(options[i])
			end
		end)
		b.Name = `Option_{i}`
		b.LayoutOrder = i
		Theme.Stroke(b, Theme.Wood, 1.2)
		optionButtons[i] = b
	end

	local hud = {}

	function hud.Render(view: View?)
		floors.Visible = view ~= nil
		camera.Visible = view ~= nil
		local menu = if view then view.Style else nil
		style.Visible = menu ~= nil
		if not view then
			return
		end
		for level, b in ipairs(floorButtons) do
			local active = level == view.Level
			b.BackgroundColor3 = if active then Theme.Gold else Theme.Slot
		end
		top.BackgroundColor3 = if view.IsTop then Theme.Gold else Theme.Slot
		if menu then
			title.Text = menu.Title
			options = menu.Options
			for i, b in ipairs(optionButtons) do
				local option = menu.Options[i]
				b.Visible = option ~= nil
				if option then
					b.Text = option
					b.BackgroundColor3 = if option == menu.Current then Theme.Gold else Theme.Slot
				end
			end
		end
	end

	return hud
end

return HouseHud

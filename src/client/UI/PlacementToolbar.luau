--!strict
-- Barra única de construcción para la granja y la casa: Colocar, Rotar, Mover, Quitar, Estilo (solo
-- casa), Catálogo y Salir. Solo dibuja lo que recibe en Render; la lógica vive en PlacementController.

local Theme = require(script.Parent:WaitForChild("Theme"))

export type Callbacks = {
	Confirm: () -> (),
	Rotate: () -> (),
	Move: () -> (),
	Remove: () -> (),
	Style: () -> (),
	Catalog: () -> (),
	Exit: () -> (),
}

export type View = {
	Title: string,
	Status: string,
	Tone: string, -- "Ok" | "Error" | "Info"
	SubMode: string, -- "Place" | "Move" | "Demolish" | "Style"
	CanRotate: boolean,
	Pending: boolean, -- hay una posición marcada esperando confirmación (táctil)
	Blocked: boolean,
	ShowKeys: boolean,
	HasStyles: boolean, -- la casa permite cambiar muros y pisos
}

local HEIGHT = 34
local DESIGN_WIDTH = 640

local PlacementToolbar = {}

function PlacementToolbar.new(parent: Instance, callbacks: Callbacks)
	local frame = Instance.new("Frame")
	frame.Name = "PlacementToolbar"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.Size = UDim2.fromOffset(0, 82)
	frame.BackgroundColor3 = Theme.Cream
	frame.Active = true -- los toques sobre la barra no llegan al mundo
	frame.Visible = false
	frame.Parent = parent
	Theme.Corner(frame, 12)
	Theme.Stroke(frame, Theme.Wood, 2)
	local setLowGap = Theme.FitBottom(frame, DESIGN_WIDTH, 82, 82, nil)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = frame

	local info = Instance.new("Frame")
	info.Name = "Info"
	info.BackgroundTransparency = 1
	info.Position = UDim2.fromOffset(0, 6)
	info.Size = UDim2.new(1, 0, 0, 26)
	info.Parent = frame
	Theme.Row(info, 10, Enum.HorizontalAlignment.Center)
	local title = Theme.Label(info, "", 14)
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, 24)
	title.LayoutOrder = 1
	local status = Theme.Label(info, "", 13)
	status.AutomaticSize = Enum.AutomaticSize.X
	status.Size = UDim2.fromOffset(0, 24)
	status.LayoutOrder = 2

	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Position = UDim2.fromOffset(0, 38)
	row.Size = UDim2.new(0, 0, 0, HEIGHT)
	row.Parent = frame
	Theme.Row(row, 6)

	local order = 0
	local function button(name: string, text: string, width: number, onActivated: () -> ())
		order += 1
		local b = Theme.Button(row, text, UDim2.fromOffset(width, HEIGHT), onActivated)
		b.Name = name
		b.LayoutOrder = order
		Theme.Stroke(b, Theme.Wood, 1.2)
		return b
	end

	local place = button("PlaceButton", "Colocar", 88, callbacks.Confirm)
	local rotate = button("RotateButton", "Rotar", 80, callbacks.Rotate)
	local move = button("MoveButton", "Mover", 70, callbacks.Move)
	local remove = button("RemoveButton", "Quitar", 70, callbacks.Remove)
	local style = button("StyleButton", "Estilo", 70, callbacks.Style)
	button("CatalogButton", "Catálogo", 82, callbacks.Catalog)
	local exit = button("ExitButton", "Salir", 60, callbacks.Exit)
	exit.BackgroundColor3 = Theme.WoodDark
	exit.TextColor3 = Theme.White

	local function paint(b: TextButton, active: boolean, color: Color3)
		b.BackgroundColor3 = if active then color else Theme.Slot
		b.TextColor3 = if active then Theme.White else Theme.WoodDark
	end

	local toolbar = { Frame = frame }

	function toolbar.Render(view: View?)
		frame.Visible = view ~= nil
		if not view then
			return
		end
		-- En teléfono, el editor de la casa esconde la barra de modos: esta baja a su sitio
		setLowGap(if view.HasStyles then 6 else nil)
		title.Text = view.Title
		status.Text = view.Status
		status.TextColor3 = if view.Tone == "Error"
			then Theme.RedDark
			elseif view.Tone == "Ok" then Theme.SageDark
			else Theme.WoodMuted

		paint(place, view.Pending or view.SubMode == "Place", Theme.Sage)
		place.BackgroundTransparency = if view.Pending and view.Blocked then 0.5 else 0
		paint(move, view.SubMode == "Move", Theme.Sage)
		paint(remove, view.SubMode == "Demolish", Theme.Red)
		-- Siempre presente para que los demás botones no cambien de sitio
		rotate.BackgroundColor3 = if view.CanRotate then Theme.Gold else Theme.Slot
		rotate.TextTransparency = if view.CanRotate then 0 else 0.6
		rotate.Text = if view.ShowKeys then "Rotar (R)" else "Rotar"

		style.Visible = view.HasStyles
		paint(style, view.SubMode == "Style", Theme.Sage)
	end

	return toolbar
end

return PlacementToolbar

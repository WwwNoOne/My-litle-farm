--!strict
-- Paleta y ayudantes de la interfaz de construcción (misma paleta que UIController).

local Workspace = game:GetService("Workspace")

local Theme = {
	Cream = Color3.fromRGB(250, 243, 224),
	Slot = Color3.fromRGB(240, 229, 202),
	SlotEmpty = Color3.fromRGB(234, 223, 196),
	Wood = Color3.fromRGB(166, 120, 74),
	WoodDark = Color3.fromRGB(78, 52, 32),
	WoodMuted = Color3.fromRGB(128, 96, 68),
	Sage = Color3.fromRGB(120, 160, 96),
	SageDark = Color3.fromRGB(74, 112, 58),
	Gold = Color3.fromRGB(234, 184, 72),
	GoldSoft = Color3.fromRGB(252, 236, 182),
	White = Color3.fromRGB(255, 252, 244),
	Red = Color3.fromRGB(198, 82, 74),
	RedDark = Color3.fromRGB(164, 52, 46),
}

function Theme.Corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function Theme.Stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function Theme.Row(
	parent: Instance,
	padding: number,
	align: Enum.HorizontalAlignment?
): UIListLayout
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, padding)
	l.Parent = parent
	return l
end

function Theme.Label(parent: Instance, text: string, textSize: number, color: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = textSize
	t.TextColor3 = color or Theme.WoodDark
	t.Text = text
	t.Parent = parent
	return t
end

function Theme.Button(
	parent: Instance,
	text: string,
	size: UDim2,
	onActivated: () -> ()
): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.BackgroundColor3 = Theme.Slot
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Theme.WoodDark
	b.Text = text
	b.Parent = parent
	Theme.Corner(b, 8)
	b.Activated:Connect(onActivated)
	return b
end

local TOP_BAR = 58 -- barra de Roblox: nada propio debajo de ella
Theme.LowScreen = 480 -- alto por debajo del cual se compacta la interfaz (teléfono)

-- Ancla el marco abajo y lo reduce si la pantalla es menor que su diseño.
-- lowGap es la separación en pantallas bajas; la función devuelta la cambia (nil = bottomGap).
function Theme.FitBottom(
	frame: GuiObject,
	designWidth: number,
	designHeight: number,
	bottomGap: number,
	lowGap: number?
): (number?) -> ()
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	local function update()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local view = camera.ViewportSize
		local gap = if lowGap and view.Y < Theme.LowScreen then lowGap else bottomGap
		frame.Position = UDim2.new(0.5, 0, 1, -gap)
		scale.Scale = math.clamp(
			math.min((view.X - 16) / designWidth, (view.Y - TOP_BAR - gap - 4) / designHeight),
			0.5,
			1
		)
	end
	local function watch()
		local camera = Workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
		end
		update()
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watch)
	watch()
	return function(gap: number?)
		if gap ~= lowGap then
			lowGap = gap
			update()
		end
	end
end

return Theme

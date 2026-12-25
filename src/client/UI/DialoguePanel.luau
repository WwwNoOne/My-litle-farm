--!strict
-- Cuadro de conversación: nombre, texto que se escribe solo, y opciones al terminar.
-- Un toque completa el texto o pasa de página. Las opciones de siempre van en filas de tres;
-- las respuestas de una escena son largas y van una debajo de otra.

local Players = game:GetService("Players")

local Theme = require(script.Parent:WaitForChild("Theme"))

export type Option = { Id: string, Label: string }

local WIDTH = 620
local TEXT_HEIGHT = 106 -- cuadro sin las opciones
local OPTION_HEIGHT = 40
local OPTION_GAP = 6
local COLUMNS = 3
local MAX_ROWS = 3
local MAX_HEIGHT = TEXT_HEIGHT + MAX_ROWS * (OPTION_HEIGHT + OPTION_GAP) + 6
local LETTERS_PER_SECOND = 55

local DialoguePanel = {}
DialoguePanel.__index = DialoguePanel

function DialoguePanel.new(onChoice: (string) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "MyLittleFarmDialogue"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Name = "Cuadro"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Size = UDim2.fromOffset(WIDTH, MAX_HEIGHT)
	frame.BackgroundColor3 = Theme.Cream
	frame.Parent = gui
	Theme.Corner(frame, 16)
	Theme.Stroke(frame, Theme.Wood, 3)
	Theme.FitBottom(frame, WIDTH, MAX_HEIGHT + 20, 24, 8)

	local tag = Theme.Label(frame, "", 18, Theme.White)
	tag.Name = "Nombre"
	tag.BackgroundTransparency = 0
	tag.BackgroundColor3 = Theme.Wood
	tag.AutomaticSize = Enum.AutomaticSize.X
	tag.Size = UDim2.fromOffset(0, 32)
	tag.Position = UDim2.fromOffset(22, -18)
	tag.ZIndex = 3
	Theme.Corner(tag, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.Parent = tag

	local text = Theme.Label(frame, "", 19)
	text.Name = "Texto"
	text.Font = Enum.Font.GothamMedium
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.LineHeight = 1.1
	text.Position = UDim2.fromOffset(26, 28)
	text.Size = UDim2.new(1, -52, 0, 74)

	local advance = Instance.new("TextButton")
	advance.Name = "Avanzar"
	advance.BackgroundTransparency = 1
	advance.Text = ""
	advance.Size = UDim2.fromScale(1, 1)
	advance.ZIndex = 2
	advance.Parent = frame

	local more = Theme.Label(frame, "▼", 16, Theme.Wood)
	more.Name = "Sigue"
	more.AnchorPoint = Vector2.new(1, 1)
	more.Position = UDim2.new(1, -20, 1, -12)
	more.Size = UDim2.fromOffset(20, 20)

	local options = Instance.new("Frame")
	options.Name = "Opciones"
	options.BackgroundTransparency = 1
	options.AnchorPoint = Vector2.new(0.5, 1)
	options.Position = UDim2.new(0.5, 0, 1, -12)
	options.Size = UDim2.new(1, -36, 0, OPTION_HEIGHT)
	options.ZIndex = 3
	options.Parent = frame
	local grid = Instance.new("UIGridLayout")
	grid.CellPadding = UDim2.fromOffset(OPTION_GAP, OPTION_GAP)
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = options

	local self = setmetatable({
		Gui = gui,
		_frame = frame,
		_grid = grid,
		_tag = tag,
		_text = text,
		_more = more,
		_options = options,
		_onChoice = onChoice,
		_names = {} :: { string },
		_pages = {} :: { string },
		_page = 0,
		_optionsHeight = 0,
		_run = 0,
		_choices = {} :: { Option },
		_writing = false,
	}, DialoguePanel)

	advance.Activated:Connect(function()
		self:Advance()
	end)
	return self
end

function DialoguePanel:_showOptions()
	self._more.Visible = false
	for index, option in ipairs(self._choices) do
		local button: TextButton
		button = Theme.Button(
			self._options,
			option.Label,
			UDim2.fromOffset(0, OPTION_HEIGHT), -- el ancho lo pone la rejilla
			function()
				if self._options.Visible then
					self._options.Visible = false -- una sola respuesta por página
					self._onChoice(option.Id)
				end
			end
		)
		button.LayoutOrder = index
		button.TextSize = 14
		button.TextWrapped = true
		button.ZIndex = 3
		if option.Id == "Bye" then
			button.TextColor3 = Theme.WoodMuted
		end
		Theme.Stroke(button, Theme.Wood, 1)
	end
	self._options.Visible = true
end

function DialoguePanel:_finishPage()
	self._writing = false
	self._text.MaxVisibleGraphemes = -1
	if self._page >= #self._pages then
		self:_showOptions()
	else
		self._more.Visible = true
	end
end

function DialoguePanel:_write(page: number)
	self._run += 1
	local run = self._run
	self._page = page
	self._more.Visible = false
	self._options.Visible = false
	for _, child in ipairs(self._options:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	-- Solo la última página reserva sitio para las opciones
	local extra = if page >= #self._pages then self._optionsHeight else 0
	self._frame.Size = UDim2.fromOffset(WIDTH, TEXT_HEIGHT + extra + 6)
	self._tag.Text = self._names[page] or self._names[1] or ""
	local content = self._pages[page] or ""
	self._text.Text = content
	self._text.MaxVisibleGraphemes = 0
	self._writing = true
	task.spawn(function()
		local total = utf8.len(content) or #content
		local start = os.clock()
		while self._run == run and self._writing do
			local shown = math.floor((os.clock() - start) * LETTERS_PER_SECOND)
			if shown >= total then
				self:_finishPage()
				return
			end
			self._text.MaxVisibleGraphemes = shown
			task.wait()
		end
	end)
end

function DialoguePanel:Advance()
	if self._writing then
		self:_finishPage()
	elseif self._page < #self._pages then
		self:_write(self._page + 1)
	end
end

-- names: quién dice cada página; con uno solo vale para todas.
function DialoguePanel:Show(
	names: { string },
	pages: { string },
	choices: { Option },
	isScene: boolean?
)
	local columns = if isScene then 1 else math.min(COLUMNS, #choices)
	local rows = math.ceil(#choices / columns)
	local height = rows * (OPTION_HEIGHT + OPTION_GAP)
	self._optionsHeight = height
	self._options.Size = UDim2.new(1, -36, 0, height - OPTION_GAP)
	self._grid.CellSize = UDim2.new(1 / columns, -OPTION_GAP, 0, OPTION_HEIGHT)
	self._names = names
	self._pages = pages
	self._choices = choices
	self.Gui.Enabled = true
	self:_write(1)
end

function DialoguePanel:Hide()
	self._run += 1
	self._writing = false
	self.Gui.Enabled = false
end

return DialoguePanel

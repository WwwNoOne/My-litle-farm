--!strict
-- Misiones en pantalla: resumen compacto arriba a la izquierda, diario (una misión por página)
-- y aviso al avanzar. Los datos los pone QuestController.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent:WaitForChild("Theme"))

export type Line = { Text: string, Done: boolean }
export type Entry = {
	Title: string,
	Giver: string,
	Summary: string,
	Hint: string?,
	Lines: { Line },
	Reward: string,
	Done: boolean,
	Quiet: boolean?, -- el diario la cuenta, pero el resumen no pide nada
}

local TRACKER_WIDTH = 290
local WIDTH = 460
local HEIGHT = 270
local MAX_LINES = 3
local BANNER_SECONDS = 4
local NARROW_SCREEN = 1000 -- por debajo, el aviso y el resumen no caben a la vez

local QuestPanel = {}
QuestPanel.__index = QuestPanel

local function textLine(
	parent: Instance,
	name: string,
	size: number,
	x: number,
	y: number,
	h: number
): TextLabel
	local label = Theme.Label(parent, "", size)
	label.Name = name
	label.Position = UDim2.fromOffset(x, y)
	label.Size = UDim2.new(1, -x * 2, 0, h)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextWrapped = true
	return label
end

function QuestPanel.new()
	local gui = Instance.new("ScreenGui")
	gui.Name = "MyLittleFarmQuests"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 2
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local self: any = setmetatable({
		Gui = gui,
		_entries = {} :: { Entry },
		_page = 1,
		_banner = 0,
	}, QuestPanel)

	local tracker = Instance.new("TextButton")
	tracker.Name = "Resumen"
	tracker.Text = ""
	tracker.Position = UDim2.fromOffset(14, 54)
	tracker.Size = UDim2.fromOffset(TRACKER_WIDTH, 48)
	tracker.BackgroundColor3 = Theme.Cream
	tracker.BackgroundTransparency = 0.08
	tracker.Visible = false
	tracker.Parent = gui
	Theme.Corner(tracker, 10)
	Theme.Stroke(tracker, Theme.Wood, 1.8)
	self._tracker = tracker
	self._trackerTitle = textLine(tracker, "Titulo", 13, 10, 7, 16)
	self._trackerTitle.TextTruncate = Enum.TextTruncate.AtEnd
	self._trackerLines = {}
	for i = 1, MAX_LINES do
		local label = textLine(tracker, `Objetivo_{i}`, 12, 10, 8 + i * 18, 16)
		label.Font = Enum.Font.GothamMedium
		label.TextTruncate = Enum.TextTruncate.AtEnd
		self._trackerLines[i] = label
	end

	local diary = Instance.new("Frame")
	diary.Name = "Diario"
	diary.AnchorPoint = Vector2.new(0.5, 1)
	diary.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	diary.BackgroundColor3 = Theme.Cream
	diary.Active = true
	diary.Visible = false
	diary.Parent = gui
	Theme.Corner(diary, 14)
	Theme.Stroke(diary, Theme.Wood, 2.5)
	Theme.FitBottom(diary, WIDTH, HEIGHT, 92, 6)
	self._diary = diary

	self._title = textLine(diary, "Titulo", 18, 20, 16, 22)
	self._giver = textLine(diary, "Quien", 12, 20, 40, 16)
	self._giver.TextColor3 = Theme.WoodMuted
	self._summary = textLine(diary, "Resumen", 14, 20, 62, 36)
	self._summary.Font = Enum.Font.GothamMedium
	self._lines = {}
	for i = 1, MAX_LINES do
		self._lines[i] = textLine(diary, `Objetivo_{i}`, 14, 20, 84 + i * 21, 18)
	end
	self._hint = textLine(diary, "Pista", 12, 20, 172, 30)
	self._hint.Font = Enum.Font.GothamMedium
	self._hint.TextColor3 = Theme.WoodMuted
	self._reward = textLine(diary, "Recompensa", 12, 20, 206, 16)
	self._reward.TextColor3 = Theme.SageDark

	local close = Theme.Button(diary, "X", UDim2.fromOffset(28, 28), function()
		self:SetOpen(false)
	end)
	close.Name = "Cerrar"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -8, 0, 8)
	local function pageButton(name: string, text: string, x: number, step: number): TextButton
		local button = Theme.Button(diary, text, UDim2.fromOffset(44, 30), function()
			self._page += step
			self:_refreshDiary()
		end)
		button.Name = name
		button.TextSize = 18
		button.AnchorPoint = Vector2.new(0.5, 1)
		button.Position = UDim2.new(0.5, x, 1, -10)
		return button
	end
	self._prev = pageButton("Anterior", "<", -70, -1)
	self._next = pageButton("Siguiente", ">", 70, 1)
	self._pageLabel = Theme.Label(diary, "", 12, Theme.WoodMuted)
	self._pageLabel.AnchorPoint = Vector2.new(0.5, 1)
	self._pageLabel.Position = UDim2.new(0.5, 0, 1, -15)
	self._pageLabel.Size = UDim2.fromOffset(80, 20)

	local banner = Instance.new("Frame")
	banner.Name = "Aviso"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 54)
	banner.Size = UDim2.fromOffset(330, 58)
	banner.BackgroundColor3 = Theme.GoldSoft
	banner.Visible = false
	banner.ZIndex = 5
	banner.Parent = gui
	Theme.Corner(banner, 12)
	Theme.Stroke(banner, Theme.Gold, 2.5)
	self._bannerFrame = banner
	self._bannerTitle = textLine(banner, "Titulo", 15, 12, 9, 18)
	self._bannerText = textLine(banner, "Texto", 12, 12, 30, 18)
	for _, label in ipairs({ self._bannerTitle, self._bannerText }) do
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.ZIndex = 6
	end

	tracker.Activated:Connect(function()
		self:SetOpen(not diary.Visible)
	end)
	return self
end

local function writeLine(label: TextLabel, line: Line?)
	label.Visible = line ~= nil
	if line then
		label.Text = (if line.Done then "✓ " else "• ") .. line.Text
		label.TextColor3 = if line.Done then Theme.SageDark else Theme.WoodDark
	end
end

-- El resumen muestra la primera entrada sin terminar, o el aviso si no hay ninguna.
function QuestPanel:SetEntries(entries: { Entry }, idleText: string?)
	self._entries = entries
	local current: Entry? = entries[1]
	if current and (current.Done or current.Quiet) then
		current = nil
	end
	local lines = if current then current.Lines else {}
	self._trackerTitle.Text = if current then current.Title else idleText or "Diario"
	for i, label in ipairs(self._trackerLines) do
		writeLine(label, lines[i])
	end
	self._tracker.Size = UDim2.fromOffset(TRACKER_WIDTH, 30 + math.min(#lines, MAX_LINES) * 18)
	self._hasContent = #entries > 0 or idleText ~= nil
	self:_refreshDiary()
end

function QuestPanel:_refreshDiary()
	local total = #self._entries
	self._page = math.clamp(self._page, 1, math.max(1, total))
	local entry: Entry? = self._entries[self._page]
	self._prev.Visible = self._page > 1
	self._next.Visible = self._page < total
	self._pageLabel.Text = if total > 1 then `{self._page} / {total}` else ""
	self._title.Text = if entry then entry.Title else "Diario"
	self._giver.Text = if entry
		then (if entry.Done then `{entry.Giver} · Completada` else entry.Giver)
		else ""
	self._summary.Text = if entry
		then entry.Summary
		else "Habla con tus vecinos: alguien tendrá algo que contarte."
	for i, label in ipairs(self._lines) do
		writeLine(label, if entry then entry.Lines[i] else nil)
	end
	self._hint.Text = if entry then entry.Hint or "" else ""
	self._reward.Text = if entry then `Recompensa: {entry.Reward}` else ""
end

function QuestPanel:SetOpen(isOpen: boolean)
	if isOpen then
		self._page = 1
		self._bannerFrame.Visible = false
		self:_refreshDiary()
	end
	self._diary.Visible = isOpen
end

function QuestPanel:SetVisible(isVisible: boolean)
	local camera = Workspace.CurrentCamera
	local covered = self._bannerFrame.Visible
		and camera ~= nil
		and camera.ViewportSize.X < NARROW_SCREEN
	self._tracker.Visible = isVisible and self._hasContent == true and not covered
	if not isVisible then
		self._diary.Visible = false
		self._bannerFrame.Visible = false
	end
end

function QuestPanel:ShowBanner(title: string, text: string)
	self._banner += 1
	local id = self._banner
	self._bannerTitle.Text = title
	self._bannerText.Text = text
	self._bannerFrame.Visible = not self._diary.Visible
	task.delay(BANNER_SECONDS, function()
		if self._banner == id then
			self._bannerFrame.Visible = false
		end
	end)
end

return QuestPanel

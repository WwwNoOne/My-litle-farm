--!strict
-- Catálogo común de la granja y la casa: una pestaña por categoría de MeasureConfig, filtro por tamaño
-- y 5 huecos fijos por página con miniatura 3D, medida y costo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MeasureConfig = require(Shared:WaitForChild("Config"):WaitForChild("MeasureConfig"))
local RepairMath = require(Shared:WaitForChild("Core"):WaitForChild("RepairMath"))
local UIPagination = require(Shared:WaitForChild("Core"):WaitForChild("UIPagination"))
local PieceBuilder = require(Shared:WaitForChild("Placement"):WaitForChild("PieceBuilder"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))
local Theme = require(script.Parent:WaitForChild("Theme"))

export type Options = {
	Name: string,
	Domain: PlacementRules.Domain,
	GetResources: () -> (number, number, number), -- madera, piedra y el dinero de Domain
	GetProfile: () -> any,
	OnPick: (PlacementRules.ItemDef) -> (),
	OnMove: () -> (),
	OnRemove: () -> (),
	OnClose: () -> (),
}

type Slot = {
	Button: TextButton,
	Stroke: UIStroke,
	View: ViewportFrame,
	Name: TextLabel,
	Measure: TextLabel,
	Cost: TextLabel,
	ShownId: string?,
}

local SLOTS = 5
local WIDTH = 640
local HEIGHT = 236
local ALL = "Todos"

local CatalogPanel = {}

local function showThumbnail(
	view: ViewportFrame,
	domain: PlacementRules.Domain,
	def: PlacementRules.ItemDef
)
	view:ClearAllChildren()
	local model = PieceBuilder.Build(domain.AssetFolder, def.Id, def.ModelName, CFrame.identity)
	model.Parent = view
	local box, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local distance = (size.Magnitude / 2) / math.tan(math.rad(15)) * 0.92
	local direction = Vector3.new(-0.75, 0.6, -1).Unit
	camera.CFrame = CFrame.lookAt(box.Position + direction * distance, box.Position)
	camera.Parent = view
	view.CurrentCamera = camera
end

function CatalogPanel.new(parent: Instance, options: Options)
	local domain = options.Domain
	local categories: { MeasureConfig.CategoryDef } = {}
	for _, category in ipairs(domain.Categories) do
		if #domain.GetByCategory(category.Id) > 0 then
			table.insert(categories, category)
		end
	end

	local activeCategory = categories[1].Id
	local activeSize = ALL
	local page = 1
	local selectedId: string? = nil
	local refresh: () -> ()

	local frame = Instance.new("Frame")
	frame.Name = options.Name
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	frame.BackgroundColor3 = Theme.Cream
	frame.Active = true
	frame.Visible = false
	frame.Parent = parent
	Theme.Corner(frame, 14)
	Theme.Stroke(frame, Theme.Wood, 2.5)
	Theme.FitBottom(frame, WIDTH, HEIGHT, 84, 6)

	local tabs = Instance.new("Frame")
	tabs.Name = "Tabs"
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromOffset(10, 8)
	tabs.Size = UDim2.new(1, -52, 0, 58)
	tabs.Parent = frame
	local tabLayout = Theme.Row(tabs, 5)
	tabLayout.Wraps = true
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	local tabButtons: { [string]: TextButton } = {}
	for i, category in ipairs(categories) do
		local tab = Theme.Button(tabs, category.Label, UDim2.fromOffset(0, 26), function()
			activeCategory = category.Id
			activeSize = ALL
			page = 1
			refresh()
		end)
		tab.Name = `Tab_{category.Id}`
		tab.AutomaticSize = Enum.AutomaticSize.X
		tab.TextSize = 12
		tab.LayoutOrder = i
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = tab
		tabButtons[category.Id] = tab
	end

	local close = Theme.Button(frame, "X", UDim2.fromOffset(28, 28), options.OnClose)
	close.Name = "CloseButton"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -8, 0, 8)

	local carousel = Instance.new("Frame")
	carousel.BackgroundTransparency = 1
	carousel.Position = UDim2.fromOffset(8, 72)
	carousel.Size = UDim2.new(1, -16, 0, 122)
	carousel.Parent = frame
	local prev = Theme.Button(carousel, "<", UDim2.fromOffset(30, 56), function()
		page -= 1
		refresh()
	end)
	prev.Name = "PrevButton"
	prev.TextSize = 18
	prev.AnchorPoint = Vector2.new(0, 0.5)
	prev.Position = UDim2.fromScale(0, 0.5)
	local nextButton = Theme.Button(carousel, ">", UDim2.fromOffset(30, 56), function()
		page += 1
		refresh()
	end)
	nextButton.Name = "NextButton"
	nextButton.TextSize = 18
	nextButton.AnchorPoint = Vector2.new(1, 0.5)
	nextButton.Position = UDim2.fromScale(1, 0.5)

	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Position = UDim2.fromOffset(34, 0)
	row.Size = UDim2.new(1, -68, 1, 0)
	row.Parent = carousel
	Theme.Row(row, 6, Enum.HorizontalAlignment.Center)

	local function getItems(): { PlacementRules.ItemDef }
		local out: { PlacementRules.ItemDef } = {}
		for _, def in ipairs(domain.GetByCategory(activeCategory)) do
			-- Los recuerdos solo aparecen cuando se han ganado
			local owned = not def.Keepsake or (options.GetProfile().Keepsakes or {})[def.Id]
			if
				owned
				and (activeSize == ALL or MeasureConfig.Get(def.SizeId).Size == activeSize)
			then
				table.insert(out, def)
			end
		end
		return out
	end

	local slots: { Slot } = {}
	for i = 1, SLOTS do
		local button = Theme.Button(row, "", UDim2.fromOffset(104, 120), function()
			local def = UIPagination.GetPageSlice(getItems(), page, SLOTS)[i]
			if def then
				options.OnPick(def)
			end
		end)
		button.Name = `Slot_{i}`
		button.LayoutOrder = i
		local view = Instance.new("ViewportFrame")
		view.BackgroundTransparency = 1
		view.Position = UDim2.new(0.5, -34, 0, 3)
		view.Size = UDim2.fromOffset(68, 62)
		view.Ambient = Color3.fromRGB(190, 186, 176)
		view.LightColor = Color3.fromRGB(255, 248, 232)
		view.LightDirection = Vector3.new(0.6, -1, 0.8)
		view.Parent = button
		local function line(y: number, textSize: number, color: Color3): TextLabel
			local label = Theme.Label(button, "", textSize, color)
			label.Position = UDim2.fromOffset(2, y)
			label.Size = UDim2.new(1, -4, 0, 16)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			return label
		end
		local name = line(66, 11, Theme.WoodDark)
		local measure = line(80, 10, Theme.WoodMuted)
		local cost = line(96, 11, Theme.WoodDark)
		cost.Size = UDim2.new(1, -4, 0, 23)
		cost.TextWrapped = true -- los costos de tres recursos ocupan dos líneas
		table.insert(slots, {
			Button = button,
			Stroke = Theme.Stroke(button, Theme.Wood, 1.5),
			View = view,
			Name = name,
			Measure = measure,
			Cost = cost,
			ShownId = nil,
		})
	end

	local footer = Instance.new("Frame")
	footer.BackgroundTransparency = 1
	footer.Position = UDim2.new(0, 12, 1, -36)
	footer.Size = UDim2.new(1, -24, 0, 28)
	footer.Parent = frame
	Theme.Row(footer, 6)
	local move = Theme.Button(footer, "Mover", UDim2.fromOffset(74, 28), options.OnMove)
	move.Name = "MoveButton"
	move.LayoutOrder = 1
	move.BackgroundColor3 = Theme.Sage
	move.TextColor3 = Theme.White
	local remove = Theme.Button(footer, "Quitar", UDim2.fromOffset(74, 28), options.OnRemove)
	remove.Name = "RemoveButton"
	remove.LayoutOrder = 2
	remove.BackgroundColor3 = Theme.Red
	remove.TextColor3 = Theme.White

	local chips: { [string]: TextButton } = {}
	for i, size in ipairs({ ALL, table.unpack(MeasureConfig.SizeOrder) }) do
		local chip = Theme.Button(footer, size, UDim2.fromOffset(82, 28), function()
			activeSize = size
			page = 1
			refresh()
		end)
		chip.Name = `Size_{i}`
		chip.LayoutOrder = 10 + i
		chip.TextSize = 12
		chips[size] = chip
	end
	local spacer = Instance.new("Frame")
	spacer.BackgroundTransparency = 1
	spacer.Size = UDim2.fromOffset(16, 1)
	spacer.LayoutOrder = 5
	spacer.Parent = footer

	local pageLabel = Theme.Label(frame, "", 12, Theme.WoodMuted)
	pageLabel.AnchorPoint = Vector2.new(1, 1)
	pageLabel.Position = UDim2.new(1, -14, 1, -12)
	pageLabel.Size = UDim2.fromOffset(60, 20)
	pageLabel.TextXAlignment = Enum.TextXAlignment.Right

	refresh = function()
		for id, tab in pairs(tabButtons) do
			tab.BackgroundColor3 = if id == activeCategory then Theme.Gold else Theme.Slot
		end

		local present: { [string]: boolean } = {}
		local sizeCount = 0
		for _, def in ipairs(domain.GetByCategory(activeCategory)) do
			local size = MeasureConfig.Get(def.SizeId).Size
			if not present[size] then
				present[size] = true
				sizeCount += 1
			end
		end
		for size, chip in pairs(chips) do
			chip.Visible = sizeCount > 1 and (size == ALL or present[size] == true)
			chip.BackgroundColor3 = if size == activeSize then Theme.GoldSoft else Theme.Slot
		end

		local items = getItems()
		local pages = UIPagination.GetPageCount(#items, SLOTS)
		page = UIPagination.ClampPage(page, #items, SLOTS)
		local slice = UIPagination.GetPageSlice(items, page, SLOTS)
		prev.Visible = page > 1
		nextButton.Visible = page < pages
		pageLabel.Text = if pages > 1 then `{page} / {pages}` else ""

		local wood, stone, coins = options.GetResources()
		for i, slot in ipairs(slots) do
			local def = slice[i]
			slot.Button.Visible = def ~= nil
			if def then
				if slot.ShownId ~= def.Id then
					slot.ShownId = def.Id
					showThumbnail(slot.View, domain, def)
				end
				local costWood, costStone, costCoins = PlacementRules.GetCost(def)
				local affordable =
					RepairMath.CanAfford(wood, stone, coins, costWood, costStone, costCoins)
				slot.Name.Text = def.DisplayName
				slot.Measure.Text = MeasureConfig.Describe(def.SizeId)
				slot.Cost.Text =
					RepairMath.FormatCostSummary(costWood, costStone, costCoins, domain.Currency)
				if def.Keepsake then
					affordable = PlacementRules.FindKeepsakeProblem(def, options.GetProfile())
						== nil
					slot.Cost.Text = if affordable then "Recuerdo" else "Ya colocado"
				end
				slot.Cost.TextSize = if #slot.Cost.Text > 18 then 10 else 11
				slot.Cost.TextColor3 = if affordable then Theme.SageDark else Theme.RedDark
				local selected = def.Id == selectedId
				slot.Button.BackgroundColor3 = if selected then Theme.GoldSoft else Theme.Slot
				slot.Stroke.Color = if selected then Theme.Gold else Theme.Wood
			end
		end
	end

	return {
		Frame = frame,
		Refresh = function(currentId: string?)
			selectedId = currentId
			refresh()
		end,
	}
end

return CatalogPanel

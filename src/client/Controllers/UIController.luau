--!strict
-- Interfaz contextual cozy (simple, orientada a lógica y escalable por slots fijos y paginación).
-- Referencia: docs/UI_DESIGN.md (HUD, Mano libre, 6 Herramientas fijas, Carrusel Semillas,
-- Modo Construcción, Editor de Casa e Inventario tipo libro de 15 slots por página).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local CropConfig = require(Shared:WaitForChild("Config"):WaitForChild("CropConfig"))
local ToolConfig = require(Shared:WaitForChild("Config"):WaitForChild("ToolConfig"))
local BuildConfig = require(Shared:WaitForChild("Config"):WaitForChild("BuildConfig"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local ShopConfig = require(Shared:WaitForChild("Config"):WaitForChild("ShopConfig"))
local TransportConfig = require(Shared:WaitForChild("Config"):WaitForChild("TransportConfig"))
local LogisticsMath = require(Shared:WaitForChild("Core"):WaitForChild("LogisticsMath"))
local UIPagination = require(Shared:WaitForChild("Core"):WaitForChild("UIPagination"))

export type UIMode = "Hand" | "Tool" | "Seed" | "Build" | "House"
export type BuildSubMode = "Place" | "Move" | "Demolish"
type OpenPanel =
	"None"
	| "Tools"
	| "Seeds"
	| "Build"
	| "House"
	| "Inventory"
	| "Shop"
	| "Cargo"
	| "LoadingTable"

type InventoryEntry = {
	Id: string,
	Name: string,
	Category: string,
	Quantity: number,
	ShortIcon: string,
	Color: Color3,
	Description: string,
	SellValue: number,
	EquipAction: string?, -- "Tool" | "Seed"
}

local UIController = Knit.CreateController({
	Name = "UIController",
})

-- Paleta cozy inspirada en docs/UI_DESIGN.md (fácil de reemplazar con ImageLabels en fase de Arte)
local C_CREAM = Color3.fromRGB(250, 243, 224)
local C_SLOT = Color3.fromRGB(240, 229, 202)
local C_SLOT_EMPTY = Color3.fromRGB(234, 223, 196)
local C_WOOD = Color3.fromRGB(166, 120, 74)
local C_WOOD_DARK = Color3.fromRGB(78, 52, 32)
local C_WOOD_MUTED = Color3.fromRGB(128, 96, 68)
local C_SAGE = Color3.fromRGB(120, 160, 96)
local C_GOLD = Color3.fromRGB(234, 184, 72)
local C_GOLD_SOFT = Color3.fromRGB(252, 236, 182)
local C_WHITE = Color3.fromRGB(255, 252, 244)
local C_RED = Color3.fromRGB(198, 82, 74)

-- Estado principal
local activeMode: UIMode = "Hand"
local openPanel: OpenPanel = "None"
local equippedTool: string = "Fist"
local selectedSeedId: string? = nil
local lastSeedId: string? = nil
local selectedBuildId: string? = nil
local buildSubMode: BuildSubMode = "Place"
local movingStructure: Model? = nil
local selectedHouseId: string? = nil
local houseSubMode: BuildSubMode = "Place"
local movingHouseItem: Model? = nil
local houseFloorLevel = 1
local hideHouseRoof = true
local buildRotationDeg = 0

-- Paginación y pestañas activas
local seedPage = 1
local buildCategory = "Edificios"
local buildPage = 1
local houseCategory = "Muebles"
local housePage = 1
local invCategory = "Materiales"
local invPage = 1
local selectedInvEntry: InventoryEntry? = nil
local activeShopId: string = "Market"
local loadShopFilter: string = "All" -- "All" | "Market" | "Restaurant"
local loadPriceSort: string = "PriceDesc" -- "PriceDesc" | "PriceAsc"

-- Snapshot de perfil recibido del servidor
local profileState: { [string]: any } = {
	Coins = 25,
	Wood = 0,
	Stone = 0,
	Day = 1,
	Level = 1,
	EquippedTool = "Fist",
	ToolLevels = {},
	Inventory = {},
	Seeds = {},
	TransportTier = "Canasta",
	Cargo = {},
	CarryingCargo = false,
	CurrentLocation = "Farm",
}

-- Referencias de nodos UI para refresco reactivo
local statusLabel: TextLabel? = nil
local coinsLabel: TextLabel? = nil
local cargoHudButton: TextButton? = nil
local toastLabel: TextLabel? = nil
local toastToken = 0

local dockFrame: Frame? = nil
local carrySlotFrame: Frame? = nil
local carrySlotLabel: TextLabel? = nil
local carryPutDownBtn: TextButton? = nil

local loadingTitleLabel: TextLabel? = nil
local loadingListFrame: ScrollingFrame? = nil
local loadingShopFilterBtns: { [string]: TextButton } = {}
local loadingPriceSortBtn: TextButton? = nil
local loadingPickupBtn: TextButton? = nil

local shopTitleLabel: TextLabel? = nil
local shopSubLabel: TextLabel? = nil
local shopListFrame: ScrollingFrame? = nil
local shopFooterBtn: TextButton? = nil

local cargoTitleLabel: TextLabel? = nil
local cargoListFrame: ScrollingFrame? = nil
local cargoLoadBtn: TextButton? = nil
local cargoUnloadBtn: TextButton? = nil

local dockButtons: { [UIMode]: TextButton } = {}
local activePillFrame: Frame? = nil
local activePillLabel: TextLabel? = nil
local activePillRotateBtn: TextButton? = nil
local activePillMoveBtn: TextButton? = nil
local activePillDemolishBtn: TextButton? = nil
local activePillFloorDownBtn: TextButton? = nil
local activePillFloorLabel: TextLabel? = nil
local activePillFloorUpBtn: TextButton? = nil
local activePillRoofBtn: TextButton? = nil
local activePillChangeBtn: TextButton? = nil
local activePillCancelBtn: TextButton? = nil

local panels: { [OpenPanel]: Frame } = {}

-- Slots fijos reutilizables (creados una sola vez, actualizados por página)
local toolSlotRefs: { { Button: TextButton, Badge: TextLabel, Name: TextLabel, Level: TextLabel, Stroke: UIStroke } } =
	{}

local seedSlotRefs: { { Button: TextButton, Badge: TextLabel, Name: TextLabel, Count: TextLabel, Stroke: UIStroke } } =
	{}
local seedPageLabel: TextLabel? = nil
local seedSummaryLabel: TextLabel? = nil

local buildTabButtons: { [string]: TextButton } = {}
local buildSlotRefs: { { Button: TextButton, Badge: TextLabel, Name: TextLabel, Cost: TextLabel, Stroke: UIStroke } } =
	{}
local buildPageLabel: TextLabel? = nil

local houseTabButtons: { [string]: TextButton } = {}
local houseSlotRefs: { { Button: TextButton, Badge: TextLabel, Name: TextLabel, Cost: TextLabel, Stroke: UIStroke } } =
	{}
local housePageLabel: TextLabel? = nil

local invTabButtons: { [string]: TextButton } = {}
local invSlotRefs: { { Button: TextButton, Badge: TextLabel, Name: TextLabel, Count: TextLabel, Stroke: UIStroke } } =
	{}
local invPageLabel: TextLabel? = nil
local invHeaderCountLabel: TextLabel? = nil
local invDetailTitle: TextLabel? = nil
local invDetailBadge: TextLabel? = nil
local invDetailSub: TextLabel? = nil
local invDetailDesc: TextLabel? = nil
local invDetailValue: TextLabel? = nil
local invDetailActionBtn: TextButton? = nil

----------------------------------------------------------------
-- Helpers de construcción de UI limpia
----------------------------------------------------------------
local function addCorner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function addStroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function showToast(message: string)
	local lbl = toastLabel
	if not lbl then
		return
	end
	toastToken += 1
	local token = toastToken
	lbl.Text = message
	lbl.Visible = true
	task.delay(2.8, function()
		if toastToken == token and lbl then
			lbl.Visible = false
		end
	end)
end

local function formatBuildCost(item: BuildConfig.BuildItemDef): string
	local parts: { string } = {}
	if item.CostWood > 0 then
		table.insert(parts, `Madera x{item.CostWood}`)
	end
	if item.CostStone > 0 then
		table.insert(parts, `Piedra x{item.CostStone}`)
	end
	if item.CostCoins > 0 then
		table.insert(parts, `{item.CostCoins} M`)
	end
	return if #parts > 0 then table.concat(parts, " · ") else "Gratis"
end

local function buildInventoryList(category: string): { InventoryEntry }
	local list: { InventoryEntry } = {}
	local inv = if typeof(profileState.Inventory) == "table" then profileState.Inventory else {}
	local seeds = if typeof(profileState.Seeds) == "table" then profileState.Seeds else {}
	local toolLevels = if typeof(profileState.ToolLevels) == "table"
		then profileState.ToolLevels
		else {}

	if category == "Materiales" then
		local wood = profileState.Wood or 0
		if wood > 0 then
			table.insert(list, {
				Id = "Wood",
				Name = "Madera",
				Category = "Material",
				Quantity = wood,
				ShortIcon = "MD",
				Color = Color3.fromRGB(168, 118, 72),
				Description = "Madera obtenida de limpieza y tala. Útil para reparar puentes y construir.",
				SellValue = 3,
				EquipAction = nil,
			})
		end
		local stone = profileState.Stone or 0
		if stone > 0 then
			table.insert(list, {
				Id = "Stone",
				Name = "Piedra",
				Category = "Material",
				Quantity = stone,
				ShortIcon = "PD",
				Color = Color3.fromRGB(142, 138, 132),
				Description = "Piedra útil para caminos, muros y reparaciones.",
				SellValue = 4,
				EquipAction = nil,
			})
		end
		local fiber = inv.Fiber or 0
		if fiber > 0 then
			table.insert(list, {
				Id = "Fiber",
				Name = "Fibra vegetal",
				Category = "Material",
				Quantity = fiber,
				ShortIcon = "FB",
				Color = Color3.fromRGB(132, 178, 86),
				Description = "Obtenida al limpiar maleza y hojas. Útil para cuerdas y artesanías.",
				SellValue = 2,
				EquipAction = nil,
			})
		end
	elseif category == "Cosechas" then
		for _, cropId in ipairs(CropConfig.SeedOrder) do
			local qty = inv[cropId] or 0
			local def = CropConfig.Crops[cropId]
			if qty > 0 and def then
				table.insert(list, {
					Id = def.Id,
					Name = def.DisplayName,
					Category = "Cosecha",
					Quantity = qty,
					ShortIcon = string.upper(string.sub(def.DisplayName, 1, 2)),
					Color = Color3.fromRGB(
						def.PlaceholderColor[1],
						def.PlaceholderColor[2],
						def.PlaceholderColor[3]
					),
					Description = "Cosecha fresca de tu granja. Se puede vender en el Mercado.",
					SellValue = def.BaseSellPrice,
					EquipAction = nil,
				})
			end
		end
		-- Frutas y recolectables silvestres
		local wildSpecs = {
			{
				Id = "Apple",
				Name = "Manzana",
				Icon = "MZ",
				Color = Color3.fromRGB(218, 56, 52),
				Val = 6,
			},
			{
				Id = "WildBerry",
				Name = "Bayas",
				Icon = "BY",
				Color = Color3.fromRGB(198, 62, 112),
				Val = 5,
			},
			{
				Id = "WildHerb",
				Name = "Hierba",
				Icon = "HB",
				Color = Color3.fromRGB(132, 198, 92),
				Val = 4,
			},
		}
		for _, w in ipairs(wildSpecs) do
			local qty = inv[w.Id] or 0
			if qty > 0 then
				table.insert(list, {
					Id = w.Id,
					Name = w.Name,
					Category = "Recolectable",
					Quantity = qty,
					ShortIcon = w.Icon,
					Color = w.Color,
					Description = "Producto natural recolectado en el Valle de la Estrella.",
					SellValue = w.Val,
					EquipAction = nil,
				})
			end
		end
	elseif category == "Semillas" then
		for _, cropId in ipairs(CropConfig.SeedOrder) do
			local qty = seeds[cropId] or 0
			local def = CropConfig.Crops[cropId]
			if qty > 0 and def then
				table.insert(list, {
					Id = def.Id,
					Name = def.SeedDisplayName,
					Category = "Semilla",
					Quantity = qty,
					ShortIcon = string.upper(string.sub(def.DisplayName, 1, 2)),
					Color = C_SAGE,
					Description = if def.RequiresTilledSoil
						then "Se planta sobre tierra labrada (1×1)."
						else `Se planta directo en pasto ({def.FootprintCells}×{def.FootprintCells}).`,
					SellValue = math.floor(def.SeedPrice * 0.5),
					EquipAction = "Seed",
				})
			end
		end
	elseif category == "Herramientas" then
		for _, toolId in ipairs(ToolConfig.Order) do
			local def = ToolConfig.Tools[toolId]
			if def then
				local lv = toolLevels[toolId] or 1
				table.insert(list, {
					Id = def.ToolKind,
					Name = `{def.DisplayName} (Nv.{lv})`,
					Category = "Herramienta",
					Quantity = 1,
					ShortIcon = def.ShortIcon,
					Color = Color3.fromRGB(def.Color[1], def.Color[2], def.Color[3]),
					Description = def.Description,
					SellValue = 0,
					EquipAction = "Tool",
				})
			end
		end
	elseif category == "Especiales" then
		local essence = inv.MagicEssence or 0
		if essence > 0 then
			table.insert(list, {
				Id = "MagicEssence",
				Name = "Esencia Mágica",
				Category = "Especial",
				Quantity = essence,
				ShortIcon = "EM",
				Color = Color3.fromRGB(116, 214, 255),
				Description = "Obtenida en el Bosque de Hongos. Úsala en el Árbol Mágico para desbloquear mejoras.",
				SellValue = 0,
				EquipAction = nil,
			})
		end
	end

	return list
end

----------------------------------------------------------------
-- Refrescos de vista
----------------------------------------------------------------
local refreshAll: () -> ()

local function sendEquipTool(toolKind: string)
	equippedTool = toolKind
	Net.Get("EquipTool"):FireServer(toolKind)
end

local function setOpenPanel(nextPanel: OpenPanel)
	openPanel = nextPanel
	for key, frame in pairs(panels) do
		frame.Visible = (key == openPanel)
	end
	refreshAll()
end

local function selectMode(mode: UIMode, togglePopup: boolean)
	if profileState.CarryingCargo == true then
		showToast(
			"Llevas la canasta en mano — déjala en la Mesa de Carga o véndela en el Mercado"
		)
		return
	end
	if mode == "Hand" then
		activeMode = "Hand"
		selectedSeedId = nil
		selectedBuildId = nil
		selectedHouseId = nil
		sendEquipTool("Fist")
		setOpenPanel("None")
		return
	end

	if mode == "Tool" then
		activeMode = "Tool"
		selectedSeedId = nil
		selectedBuildId = nil
		selectedHouseId = nil
		if togglePopup and openPanel == "Tools" then
			setOpenPanel("None")
		else
			setOpenPanel("Tools")
		end
	elseif mode == "Seed" then
		activeMode = "Seed"
		selectedBuildId = nil
		selectedHouseId = nil
		sendEquipTool("Fist")
		-- Conservar última semilla si sigue disponible
		local seeds = if typeof(profileState.Seeds) == "table" then profileState.Seeds else {}
		if not selectedSeedId and lastSeedId and (seeds[lastSeedId] or 0) > 0 then
			selectedSeedId = lastSeedId
		end
		if togglePopup and openPanel == "Seeds" then
			setOpenPanel("None")
		else
			setOpenPanel("Seeds")
		end
	elseif mode == "Build" then
		activeMode = "Build"
		selectedSeedId = nil
		selectedHouseId = nil
		sendEquipTool("Fist")
		if togglePopup and openPanel == "Build" then
			setOpenPanel("None")
		else
			setOpenPanel("Build")
		end
	elseif mode == "House" then
		activeMode = "House"
		selectedSeedId = nil
		selectedBuildId = nil
		sendEquipTool("Fist")
		if togglePopup and openPanel == "House" then
			setOpenPanel("None")
		else
			setOpenPanel("House")
		end
	end
end

local function getProduceDisplayName(itemId: string): string
	local cropDef = CropConfig.Crops[itemId]
	if cropDef then
		return cropDef.DisplayName
	end
	return ShopConfig.ExtraDisplayNames[itemId] or itemId
end

local function getProduceSellPrice(itemId: string): number
	local cropDef = CropConfig.Crops[itemId]
	if cropDef and cropDef.BaseSellPrice > 0 then
		return cropDef.BaseSellPrice
	end
	return ShopConfig.ExtraSellPrices[itemId] or 0
end

local function refreshTopHud()
	local locLabel = if profileState.CurrentLocation == "Town" then "Pueblo Central" else "Granja"
	if statusLabel then
		if activeMode == "Build" then
			statusLabel.Text = `MODO CONSTRUCCIÓN  •  Nivel {profileState.Level or 1}`
		elseif activeMode == "House" then
			statusLabel.Text = "EDITOR DE CASA  •  ZonaCasa_1"
		else
			statusLabel.Text =
				`Nivel {profileState.Level or 1}  •  Día {profileState.Day or 1}  •  {locLabel}`
		end
	end
	if coinsLabel then
		coinsLabel.Text = `{profileState.Coins or 0} M`
	end
	if cargoHudButton then
		local tierId = if typeof(profileState.TransportTier) == "string"
			then profileState.TransportTier
			else "Canasta"
		local tier = TransportConfig.GetTier(tierId)
		local cargo = if typeof(profileState.Cargo) == "table" then profileState.Cargo else {}
		local used = LogisticsMath.GetCargoCount(cargo)
		cargoHudButton.Text = `{tier.DisplayName}: {used}/{tier.Capacity}`
	end
end

local function refreshDock()
	local carrying = profileState.CarryingCargo == true
	for mode, btn in pairs(dockButtons) do
		btn.Visible = not carrying
		local isActive = (activeMode == mode)
		btn.BackgroundColor3 = if isActive then C_GOLD_SOFT else C_SLOT
		local stroke = btn:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = if isActive then C_GOLD else C_WOOD
			stroke.Thickness = if isActive then 2.5 else 1.5
		end
	end
	if dockFrame then
		dockFrame.Size = if carrying then UDim2.new(0, 326, 0, 62) else UDim2.new(0, 444, 0, 62)
	end
	if carrySlotFrame then
		carrySlotFrame.Visible = carrying
	end
	if carrySlotLabel and carrying then
		local tierId = if typeof(profileState.TransportTier) == "string"
			then profileState.TransportTier
			else "Canasta"
		local tier = TransportConfig.GetTier(tierId)
		local cargo = if typeof(profileState.Cargo) == "table" then profileState.Cargo else {}
		local used = LogisticsMath.GetCargoCount(cargo)
		carrySlotLabel.Text = `{tier.DisplayName} en mano ({used}/{tier.Capacity})`
	end
	if carryPutDownBtn then
		carryPutDownBtn.Visible = carrying and (profileState.CurrentLocation ~= "Town")
	end
end

local function applyModelHiddenState(model: Model, hide: boolean)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			if desc:GetAttribute("OrigTransparency") == nil then
				desc:SetAttribute("OrigTransparency", desc.Transparency)
			end
			if desc:GetAttribute("OrigCanQuery") == nil then
				desc:SetAttribute("OrigCanQuery", desc.CanQuery)
			end
			if hide then
				desc.Transparency = 1
				desc.CanQuery = false
			else
				local origT = desc:GetAttribute("OrigTransparency")
				local origQ = desc:GetAttribute("OrigCanQuery")
				desc.Transparency = if typeof(origT) == "number" then origT else 0
				desc.CanQuery = if typeof(origQ) == "boolean" then origQ else true
			end
		end
	end
end

local function syncHouseRoofVisibility()
	local houseFolder = Workspace:FindFirstChild("Parcela_Casa_Interior")
	if not houseFolder then
		return
	end
	local inHouseMode = (activeMode == "House")
	for _, child in ipairs(houseFolder:GetChildren()) do
		if child:IsA("Model") then
			local itemLevelAttr = child:GetAttribute("HouseFloorLevel")
			local itemLevel = if typeof(itemLevelAttr) == "number" then itemLevelAttr else 1
			local itemLayer = child:GetAttribute("Layer")
			local hide = inHouseMode
				and (
					itemLevel > houseFloorLevel
					or (itemLevel == houseFloorLevel and itemLayer == "Roof" and hideHouseRoof)
				)
			applyModelHiddenState(child, hide)
		end
	end
end

local function refreshActivePill()
	local pill = activePillFrame
	local lbl = activePillLabel
	local rotBtn = activePillRotateBtn
	local moveBtn = activePillMoveBtn
	local demBtn = activePillDemolishBtn
	local flDownBtn = activePillFloorDownBtn
	local flLbl = activePillFloorLabel
	local flUpBtn = activePillFloorUpBtn
	local roofBtn = activePillRoofBtn
	local changeBtn = activePillChangeBtn
	local cancelBtn = activePillCancelBtn
	if
		not pill
		or not lbl
		or not rotBtn
		or not moveBtn
		or not demBtn
		or not flDownBtn
		or not flLbl
		or not flUpBtn
		or not roofBtn
		or not changeBtn
		or not cancelBtn
	then
		return
	end

	-- Ocultar píldora mientras cualquier panel/mochila esté abierto o en Mano Libre
	if openPanel ~= "None" or activeMode == "Hand" then
		pill.Visible = false
		return
	end

	moveBtn.Visible = false
	demBtn.Visible = false
	flDownBtn.Visible = false
	flLbl.Visible = false
	flUpBtn.Visible = false
	roofBtn.Visible = false
	changeBtn.Text = "Cambiar"

	if activeMode == "Tool" and equippedTool ~= "Fist" then
		local def = ToolConfig.Tools[equippedTool]
		local toolLevels = if typeof(profileState.ToolLevels) == "table"
			then profileState.ToolLevels
			else {}
		local lv = toolLevels[equippedTool] or 1
		lbl.Text = if def then `{def.DisplayName} (Nv.{lv})` else equippedTool
		rotBtn.Visible = false
		cancelBtn.Visible = false
		pill.Visible = true
	elseif activeMode == "Seed" and selectedSeedId then
		local def = CropConfig.Crops[selectedSeedId]
		local seeds = if typeof(profileState.Seeds) == "table" then profileState.Seeds else {}
		local qty = seeds[selectedSeedId] or 0
		lbl.Text = if def then `{def.DisplayName} × {qty}` else selectedSeedId
		rotBtn.Visible = false
		cancelBtn.Visible = false
		pill.Visible = true
	elseif activeMode == "Build" then
		moveBtn.Visible = true
		demBtn.Visible = true
		changeBtn.Text = "Catálogo"
		moveBtn.BackgroundColor3 = if buildSubMode == "Move" then C_SAGE else C_SLOT
		moveBtn.TextColor3 = if buildSubMode == "Move" then C_WHITE else C_WOOD_DARK
		demBtn.BackgroundColor3 = if buildSubMode == "Demolish" then C_RED else C_SLOT
		demBtn.TextColor3 = if buildSubMode == "Demolish" then C_WHITE else C_WOOD_DARK

		if buildSubMode == "Demolish" then
			lbl.Text = "Quitar (100%)"
			rotBtn.Visible = false
			cancelBtn.Visible = true
			pill.Visible = true
		elseif buildSubMode == "Move" then
			if movingStructure and movingStructure.Parent then
				local bId = movingStructure:GetAttribute("BuildId")
				local def = if typeof(bId) == "string" then BuildConfig.GetById(bId) else nil
				local labelName = if def then def.DisplayName else "Construcción"
				lbl.Text = `Mover: {labelName} ({buildRotationDeg}°)`
				rotBtn.Visible = true
			else
				lbl.Text = "Toca obra para mover"
				rotBtn.Visible = false
			end
			cancelBtn.Visible = true
			pill.Visible = true
		elseif selectedBuildId then
			local def = BuildConfig.GetById(selectedBuildId)
			local labelName = if def then def.DisplayName else selectedBuildId
			lbl.Text = `{labelName} ({buildRotationDeg}°)`
			rotBtn.Visible = true
			cancelBtn.Visible = true
			pill.Visible = true
		else
			pill.Visible = false
		end
	elseif activeMode == "House" then
		moveBtn.Visible = true
		demBtn.Visible = true
		flDownBtn.Visible = true
		flLbl.Visible = true
		flUpBtn.Visible = true
		roofBtn.Visible = true
		changeBtn.Text = "Catálogo"
		moveBtn.BackgroundColor3 = if houseSubMode == "Move" then C_SAGE else C_SLOT
		moveBtn.TextColor3 = if houseSubMode == "Move" then C_WHITE else C_WOOD_DARK
		demBtn.BackgroundColor3 = if houseSubMode == "Demolish" then C_RED else C_SLOT
		demBtn.TextColor3 = if houseSubMode == "Demolish" then C_WHITE else C_WOOD_DARK
		flLbl.Text = `Piso {houseFloorLevel}/{HouseCatalogConfig.MaxFloorLevel}`
		flDownBtn.BackgroundColor3 = if houseFloorLevel > 1 then C_GOLD_SOFT else C_SLOT
		flUpBtn.BackgroundColor3 = if houseFloorLevel < HouseCatalogConfig.MaxFloorLevel
			then C_GOLD_SOFT
			else C_SLOT
		roofBtn.Text = if hideHouseRoof then "Techo: OFF" else "Techo: ON"
		roofBtn.BackgroundColor3 = if hideHouseRoof then C_GOLD_SOFT else C_SLOT

		if houseSubMode == "Demolish" then
			lbl.Text = "Quitar mueble (100%)"
			rotBtn.Visible = false
			cancelBtn.Visible = true
			pill.Visible = true
		elseif houseSubMode == "Move" then
			if movingHouseItem and movingHouseItem.Parent then
				local hId = movingHouseItem:GetAttribute("HouseItemId")
				local def = if typeof(hId) == "string" then HouseCatalogConfig.GetById(hId) else nil
				local labelName = if def then def.DisplayName else "Objeto"
				lbl.Text = `Mover: {labelName} ({buildRotationDeg}°)`
				rotBtn.Visible = true
			else
				lbl.Text = "Toca mueble para mover"
				rotBtn.Visible = false
			end
			cancelBtn.Visible = true
			pill.Visible = true
		elseif selectedHouseId then
			local def = HouseCatalogConfig.GetById(selectedHouseId)
			local labelName = if def then def.DisplayName else selectedHouseId
			lbl.Text = `{labelName} ({buildRotationDeg}°)`
			rotBtn.Visible = true
			cancelBtn.Visible = true
			pill.Visible = true
		else
			pill.Visible = false
		end
	else
		pill.Visible = false
	end
end

local function refreshToolPopup()
	local toolLevels = if typeof(profileState.ToolLevels) == "table"
		then profileState.ToolLevels
		else {}
	for i, slot in ipairs(toolSlotRefs) do
		local toolId = ToolConfig.Order[i]
		local def = if toolId then ToolConfig.Tools[toolId] else nil
		if def then
			local lv = toolLevels[toolId] or 1
			local isEq = (equippedTool == def.ToolKind)
			slot.Badge.Text = def.ShortIcon
			slot.Badge.BackgroundColor3 = Color3.fromRGB(def.Color[1], def.Color[2], def.Color[3])
			slot.Name.Text = def.DisplayName
			slot.Level.Text = `Nv.{lv}`
			slot.Button.BackgroundColor3 = if isEq then C_GOLD_SOFT else C_SLOT
			slot.Stroke.Color = if isEq then C_GOLD else C_WOOD
			slot.Stroke.Thickness = if isEq then 2.5 else 1.5
		end
	end
end

local function refreshSeedPopup()
	local seeds = if typeof(profileState.Seeds) == "table" then profileState.Seeds else {}
	local order = CropConfig.SeedOrder
	local totalPages = UIPagination.GetPageCount(#order, 5)
	seedPage = UIPagination.ClampPage(seedPage, #order, 5)
	local slice = UIPagination.GetPageSlice(order, seedPage, 5)

	for i, slot in ipairs(seedSlotRefs) do
		local cropId = slice[i]
		local def = if cropId then CropConfig.Crops[cropId] else nil
		if def then
			local qty = seeds[cropId] or 0
			local isSel = (selectedSeedId == cropId)
			slot.Button.Visible = true
			slot.Button.Active = true
			slot.Badge.Visible = true
			slot.Badge.Text = string.upper(string.sub(def.DisplayName, 1, 2))
			slot.Badge.BackgroundColor3 = Color3.fromRGB(
				def.PlaceholderColor[1],
				def.PlaceholderColor[2],
				def.PlaceholderColor[3]
			)
			slot.Name.Text = def.DisplayName
			slot.Count.Text = `×{qty}`
			slot.Button.BackgroundColor3 = if isSel then C_GOLD_SOFT else C_SLOT
			slot.Name.TextTransparency = if qty > 0 then 0 else 0.45
			slot.Count.TextTransparency = if qty > 0 then 0 else 0.45
			slot.Stroke.Color = if isSel then C_GOLD else C_WOOD
			slot.Stroke.Thickness = if isSel then 2.5 else 1.5
		else
			-- Slot fijo vacío (mantiene la estructura del carrusel)
			slot.Button.Visible = true
			slot.Button.Active = false
			slot.Badge.Visible = false
			slot.Name.Text = ""
			slot.Count.Text = ""
			slot.Button.BackgroundColor3 = C_SLOT_EMPTY
			slot.Stroke.Color = C_WOOD_MUTED
			slot.Stroke.Thickness = 1
		end
	end

	if seedPageLabel then
		seedPageLabel.Text = `{seedPage} / {totalPages}`
	end
	if seedSummaryLabel then
		if selectedSeedId and CropConfig.Crops[selectedSeedId] then
			local d = CropConfig.Crops[selectedSeedId]
			local qty = seeds[selectedSeedId] or 0
			seedSummaryLabel.Text = `Seleccionado: {d.SeedDisplayName}  •  Cantidad: {qty}`
		else
			seedSummaryLabel.Text = "Elige una semilla del carrusel para plantar"
		end
	end
end

local function refreshBuildPopup()
	for catId, tabBtn in pairs(buildTabButtons) do
		local active = (catId == buildCategory)
		tabBtn.BackgroundColor3 = if active then C_GOLD_SOFT else C_SLOT
		tabBtn.TextColor3 = if active then C_WOOD_DARK else C_WOOD_MUTED
	end

	local items = BuildConfig.GetByCategory(buildCategory)
	local totalPages = UIPagination.GetPageCount(#items, BuildConfig.SlotsPerPage)
	buildPage = UIPagination.ClampPage(buildPage, #items, BuildConfig.SlotsPerPage)
	local slice = UIPagination.GetPageSlice(items, buildPage, BuildConfig.SlotsPerPage)

	for i, slot in ipairs(buildSlotRefs) do
		local item = slice[i]
		if item then
			local isSel = (selectedBuildId == item.Id)
			slot.Button.Active = true
			slot.Badge.Visible = true
			slot.Badge.Text = item.ShortIcon
			slot.Badge.BackgroundColor3 = C_WOOD
			slot.Name.Text = item.DisplayName
			slot.Cost.Text = formatBuildCost(item)
			slot.Button.BackgroundColor3 = if isSel then C_GOLD_SOFT else C_SLOT
			slot.Stroke.Color = if isSel then C_GOLD else C_WOOD
			slot.Stroke.Thickness = if isSel then 2.5 else 1.5
		else
			slot.Button.Active = false
			slot.Badge.Visible = false
			slot.Name.Text = ""
			slot.Cost.Text = ""
			slot.Button.BackgroundColor3 = C_SLOT_EMPTY
			slot.Stroke.Color = C_WOOD_MUTED
			slot.Stroke.Thickness = 1
		end
	end

	if buildPageLabel then
		buildPageLabel.Text = `{buildPage} / {totalPages}`
	end
end

local function refreshHousePopup()
	for catId, tabBtn in pairs(houseTabButtons) do
		local active = (catId == houseCategory)
		tabBtn.BackgroundColor3 = if active then C_GOLD_SOFT else C_SLOT
		tabBtn.TextColor3 = if active then C_WOOD_DARK else C_WOOD_MUTED
	end

	local items = HouseCatalogConfig.GetByCategory(houseCategory)
	local totalPages = UIPagination.GetPageCount(#items, HouseCatalogConfig.SlotsPerPage)
	housePage = UIPagination.ClampPage(housePage, #items, HouseCatalogConfig.SlotsPerPage)
	local slice = UIPagination.GetPageSlice(items, housePage, HouseCatalogConfig.SlotsPerPage)

	for i, slot in ipairs(houseSlotRefs) do
		local item = slice[i]
		if item then
			local isSel = (selectedHouseId == item.Id)
			slot.Button.Active = true
			slot.Badge.Visible = true
			slot.Badge.Text = item.ShortIcon
			slot.Badge.BackgroundColor3 = C_SAGE
			slot.Name.Text = item.DisplayName
			slot.Cost.Text = `{item.CostCoins} M`
			slot.Button.BackgroundColor3 = if isSel then C_GOLD_SOFT else C_SLOT
			slot.Stroke.Color = if isSel then C_GOLD else C_WOOD
			slot.Stroke.Thickness = if isSel then 2.5 else 1.5
		else
			slot.Button.Active = false
			slot.Badge.Visible = false
			slot.Name.Text = ""
			slot.Cost.Text = ""
			slot.Button.BackgroundColor3 = C_SLOT_EMPTY
			slot.Stroke.Color = C_WOOD_MUTED
			slot.Stroke.Thickness = 1
		end
	end

	if housePageLabel then
		housePageLabel.Text = `{housePage} / {totalPages}`
	end
end

local function refreshInventoryDetail(entry: InventoryEntry?)
	selectedInvEntry = entry
	if
		not invDetailTitle
		or not invDetailBadge
		or not invDetailSub
		or not invDetailDesc
		or not invDetailValue
		or not invDetailActionBtn
	then
		return
	end
	if not entry then
		invDetailTitle.Text = "Selecciona un objeto"
		invDetailBadge.Visible = false
		invDetailSub.Text = ""
		invDetailDesc.Text = "Haz clic o toca cualquier casilla para ver sus detalles."
		invDetailValue.Text = ""
		invDetailActionBtn.Visible = false
		return
	end

	invDetailTitle.Text = entry.Name
	invDetailBadge.Visible = true
	invDetailBadge.Text = entry.ShortIcon
	invDetailBadge.BackgroundColor3 = entry.Color
	invDetailSub.Text = `{entry.Category}  •  Cantidad: {entry.Quantity}`
	invDetailDesc.Text = entry.Description
	invDetailValue.Text = if entry.SellValue > 0
		then `Valor base: {entry.SellValue} M`
		else "No vendible"
	invDetailActionBtn.Visible = (entry.EquipAction ~= nil)
	invDetailActionBtn.Text = if entry.EquipAction == "Seed" then "Plantar" else "Equipar"
end

local function refreshInventoryModal()
	for catId, tabBtn in pairs(invTabButtons) do
		local active = (catId == invCategory)
		tabBtn.BackgroundColor3 = if active then C_GOLD_SOFT else C_SLOT
		tabBtn.TextColor3 = if active then C_WOOD_DARK else C_WOOD_MUTED
	end

	local entries = buildInventoryList(invCategory)
	local totalPages = UIPagination.GetPageCount(#entries, 15)
	invPage = UIPagination.ClampPage(invPage, #entries, 15)
	local slice = UIPagination.GetPageSlice(entries, invPage, 15)

	if invHeaderCountLabel then
		invHeaderCountLabel.Text = `Objetos en pestaña: {#entries}`
	end
	if invPageLabel then
		invPageLabel.Text = `Página {invPage} / {totalPages}`
	end

	local foundSelected: InventoryEntry? = nil
	for i, slot in ipairs(invSlotRefs) do
		local entry = slice[i]
		if entry then
			local isSel = selectedInvEntry ~= nil and selectedInvEntry.Id == entry.Id
			if isSel then
				foundSelected = entry
			end
			slot.Button.Active = true
			slot.Badge.Visible = true
			slot.Badge.Text = entry.ShortIcon
			slot.Badge.BackgroundColor3 = entry.Color
			slot.Name.Text = entry.Name
			slot.Count.Text = `×{entry.Quantity}`
			slot.Button.BackgroundColor3 = if isSel then C_GOLD_SOFT else C_SLOT
			slot.Stroke.Color = if isSel then C_GOLD else C_WOOD
			slot.Stroke.Thickness = if isSel then 2.2 else 1.2
		else
			slot.Button.Active = false
			slot.Badge.Visible = false
			slot.Name.Text = ""
			slot.Count.Text = ""
			slot.Button.BackgroundColor3 = C_SLOT_EMPTY
			slot.Stroke.Color = C_WOOD_MUTED
			slot.Stroke.Thickness = 1
		end
	end

	refreshInventoryDetail(foundSelected or slice[1])
end

local function clearListRows(scroll: ScrollingFrame)
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextLabel") then
			ch:Destroy()
		end
	end
end

local function refreshCargoModal()
	local title = cargoTitleLabel
	local list = cargoListFrame
	local loadBtn = cargoLoadBtn
	local unloadBtn = cargoUnloadBtn
	if not title or not list or not loadBtn or not unloadBtn then
		return
	end

	local tierId = if typeof(profileState.TransportTier) == "string"
		then profileState.TransportTier
		else "Canasta"
	local tier = TransportConfig.GetTier(tierId)
	local cargo = if typeof(profileState.Cargo) == "table" then profileState.Cargo else {}
	local used = LogisticsMath.GetCargoCount(cargo)
	local inFarm = (profileState.CurrentLocation ~= "Town")

	title.Text = `{tier.DisplayName}  •  Carga: {used}/{tier.Capacity}`
	loadBtn.Visible = inFarm
	unloadBtn.Visible = inFarm

	clearListRows(list)
	local count = 0
	for itemId, qty in pairs(cargo) do
		if qty > 0 then
			count += 1
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 34)
			row.BackgroundColor3 = C_SLOT
			row.Parent = list
			addCorner(row, 8)

			local nm = Instance.new("TextLabel")
			nm.Position = UDim2.new(0, 10, 0, 0)
			nm.Size = UDim2.new(0.6, 0, 1, 0)
			nm.BackgroundTransparency = 1
			nm.Font = Enum.Font.GothamBold
			nm.TextSize = 13
			nm.TextColor3 = C_WOOD_DARK
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.Text = `{getProduceDisplayName(itemId)}  ×{qty}`
			nm.Parent = row

			local val = Instance.new("TextLabel")
			val.AnchorPoint = Vector2.new(1, 0)
			val.Position = UDim2.new(1, -10, 0, 0)
			val.Size = UDim2.new(0.35, 0, 1, 0)
			val.BackgroundTransparency = 1
			val.Font = Enum.Font.GothamBold
			val.TextSize = 12
			val.TextColor3 = C_WOOD_MUTED
			val.TextXAlignment = Enum.TextXAlignment.Right
			val.Text = `≈ {qty * getProduceSellPrice(itemId)} M`
			val.Parent = row
		end
	end

	if count == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, -8, 0, 44)
		empty.BackgroundTransparency = 1
		empty.Font = Enum.Font.Gotham
		empty.TextSize = 13
		empty.TextColor3 = C_WOOD_MUTED
		empty.TextWrapped = true
		empty.Text = if inFarm
			then "Tu transporte está vacío. Cosecha o pulsa 'Cargar desde granja' antes de ir al Pueblo."
			else "Tu carga está vacía. Regresa a la granja para traer más cosechas."
		empty.Parent = list
	end
end

local function refreshShopModal()
	local title = shopTitleLabel
	local sub = shopSubLabel
	local list = shopListFrame
	local footerBtn = shopFooterBtn
	if not title or not sub or not list or not footerBtn then
		return
	end

	local shopDef = ShopConfig.GetShop(activeShopId)
	title.Text = if shopDef then shopDef.DisplayName else "Comercio"
	sub.Text =
		`Monedas: {profileState.Coins or 0} M  •  Madera: {profileState.Wood or 0}  •  Piedra: {profileState.Stone or 0}`

	clearListRows(list)
	footerBtn.Visible = false

	if activeShopId == "Market" then
		local carrying = profileState.CarryingCargo == true
		local cargo = if typeof(profileState.Cargo) == "table" then profileState.Cargo else {}
		local priceMap: { [string]: number } = {}
		for itemId in pairs(cargo) do
			priceMap[itemId] = getProduceSellPrice(itemId)
		end
		local totalCoins, totalItems = LogisticsMath.ComputeSellTotal(cargo, priceMap, 1.0)

		if not carrying then
			local warnLbl = Instance.new("TextLabel")
			warnLbl.Size = UDim2.new(1, -8, 0, 62)
			warnLbl.BackgroundTransparency = 1
			warnLbl.Font = Enum.Font.GothamBold
			warnLbl.TextSize = 13
			warnLbl.TextColor3 = C_WOOD_MUTED
			warnLbl.TextWrapped = true
			warnLbl.Text =
				"No traes tu canasta en mano. Carga tus productos en la Mesa de Carga de tu granja, tómala en la mano y tráela al Mercado."
			warnLbl.Parent = list
			return
		end

		for itemId, qty in pairs(cargo) do
			if qty > 0 then
				local unit = getProduceSellPrice(itemId)
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 42)
				row.BackgroundColor3 = C_SLOT
				row.Parent = list
				addCorner(row, 8)
				addStroke(row, C_WOOD, 1)

				local lbl = Instance.new("TextLabel")
				lbl.Position = UDim2.new(0, 10, 0, 0)
				lbl.Size = UDim2.new(0.55, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 13
				lbl.TextColor3 = C_WOOD_DARK
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Text = `{getProduceDisplayName(itemId)} ×{qty}  ({unit} M c/u)`
				lbl.Parent = row

				local sellOne = Instance.new("TextButton")
				sellOne.AnchorPoint = Vector2.new(1, 0.5)
				sellOne.Position = UDim2.new(1, -8, 0.5, 0)
				sellOne.Size = UDim2.new(0, 126, 0, 28)
				sellOne.BackgroundColor3 = C_SAGE
				sellOne.Font = Enum.Font.GothamBold
				sellOne.TextSize = 12
				sellOne.TextColor3 = C_WHITE
				sellOne.Text = `Vender (+{qty * unit} M)`
				sellOne.Parent = row
				addCorner(sellOne, 7)
				local sellId = itemId
				sellOne.Activated:Connect(function()
					Net.Get("SellProduce"):FireServer(sellId)
				end)
			end
		end

		if totalItems == 0 then
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, -8, 0, 54)
			empty.BackgroundTransparency = 1
			empty.Font = Enum.Font.Gotham
			empty.TextSize = 13
			empty.TextColor3 = C_WOOD_MUTED
			empty.TextWrapped = true
			empty.Text =
				"No llevas cosechas en tu transporte. Vuelve a tu granja, cosecha o carga tu Canasta/Caja y tráela aquí."
			empty.Parent = list
		else
			footerBtn.Visible = true
			footerBtn.Text = `Vender toda la carga ({totalItems} prod. → +{totalCoins} M)`
		end
	elseif activeShopId == "Nursery" then
		for _, cropId in ipairs(CropConfig.SeedOrder) do
			local def = CropConfig.Crops[cropId]
			if def then
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 44)
				row.BackgroundColor3 = C_SLOT
				row.Parent = list
				addCorner(row, 8)
				addStroke(row, C_WOOD, 1)

				local lbl = Instance.new("TextLabel")
				lbl.Position = UDim2.new(0, 10, 0, 4)
				lbl.Size = UDim2.new(0.52, 0, 0, 20)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 13
				lbl.TextColor3 = C_WOOD_DARK
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Text = `{def.SeedDisplayName}  ({def.SeedPrice} M)`
				lbl.Parent = row

				local subLbl = Instance.new("TextLabel")
				subLbl.Position = UDim2.new(0, 10, 0, 22)
				subLbl.Size = UDim2.new(0.52, 0, 0, 18)
				subLbl.BackgroundTransparency = 1
				subLbl.Font = Enum.Font.Gotham
				subLbl.TextSize = 11
				subLbl.TextColor3 = C_WOOD_MUTED
				subLbl.TextXAlignment = Enum.TextXAlignment.Left
				subLbl.Text = if def.BaseSellPrice > 0
					then `Venta base: {def.BaseSellPrice} M`
					else "Árbol talable para tu bosque"
				subLbl.Parent = row

				local buy1 = Instance.new("TextButton")
				buy1.AnchorPoint = Vector2.new(1, 0.5)
				buy1.Position = UDim2.new(1, -86, 0.5, 0)
				buy1.Size = UDim2.new(0, 74, 0, 28)
				buy1.BackgroundColor3 = C_SAGE
				buy1.Font = Enum.Font.GothamBold
				buy1.TextSize = 12
				buy1.TextColor3 = C_WHITE
				buy1.Text = "×1"
				buy1.Parent = row
				addCorner(buy1, 7)
				local cid = cropId
				buy1.Activated:Connect(function()
					Net.Get("BuyItem"):FireServer("Nursery", cid, 1)
				end)

				local buy5 = Instance.new("TextButton")
				buy5.AnchorPoint = Vector2.new(1, 0.5)
				buy5.Position = UDim2.new(1, -8, 0.5, 0)
				buy5.Size = UDim2.new(0, 72, 0, 28)
				buy5.BackgroundColor3 = C_GOLD
				buy5.Font = Enum.Font.GothamBold
				buy5.TextSize = 12
				buy5.TextColor3 = C_WOOD_DARK
				buy5.Text = `×5 ({def.SeedPrice * 5}M)`
				buy5.Parent = row
				addCorner(buy5, 7)
				buy5.Activated:Connect(function()
					Net.Get("BuyItem"):FireServer("Nursery", cid, 5)
				end)
			end
		end
	elseif activeShopId == "Hardware" then
		local currentTierId = if typeof(profileState.TransportTier) == "string"
			then profileState.TransportTier
			else "Canasta"
		local currentTier = TransportConfig.GetTier(currentTierId)

		for _, offer in ipairs(ShopConfig.HardwareOffers) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 52)
			row.BackgroundColor3 = C_SLOT
			row.Parent = list
			addCorner(row, 8)
			addStroke(row, C_WOOD, 1)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.new(0, 10, 0, 4)
			lbl.Size = UDim2.new(0.62, 0, 0, 20)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextColor3 = C_WOOD_DARK
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = offer.DisplayName
			lbl.Parent = row

			local costParts: { string } = {}
			if offer.CostCoins > 0 then
				table.insert(costParts, `{offer.CostCoins} M`)
			end
			if offer.CostWood > 0 then
				table.insert(costParts, `Madera ×{offer.CostWood}`)
			end
			if offer.CostStone > 0 then
				table.insert(costParts, `Piedra ×{offer.CostStone}`)
			end

			local desc = Instance.new("TextLabel")
			desc.Position = UDim2.new(0, 10, 0, 24)
			desc.Size = UDim2.new(0.62, 0, 0, 22)
			desc.BackgroundTransparency = 1
			desc.Font = Enum.Font.Gotham
			desc.TextSize = 11
			desc.TextColor3 = C_WOOD_MUTED
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.TextTruncate = Enum.TextTruncate.AtEnd
			desc.Text = `{table.concat(costParts, " · ")} — {offer.Description}`
			desc.Parent = row

			local owned = false
			if offer.Kind == "TransportUpgrade" then
				local targetTier = TransportConfig.GetTier(offer.TargetId)
				owned = currentTier.Order >= targetTier.Order
			end

			local buyBtn = Instance.new("TextButton")
			buyBtn.AnchorPoint = Vector2.new(1, 0.5)
			buyBtn.Position = UDim2.new(1, -8, 0.5, 0)
			buyBtn.Size = UDim2.new(0, 114, 0, 30)
			buyBtn.BackgroundColor3 = if owned then C_SLOT_EMPTY else C_SAGE
			buyBtn.Font = Enum.Font.GothamBold
			buyBtn.TextSize = 12
			buyBtn.TextColor3 = if owned then C_WOOD_MUTED else C_WHITE
			buyBtn.Text = if owned then "Obtenido" else "Comprar"
			buyBtn.Active = not owned
			buyBtn.Parent = row
			addCorner(buyBtn, 7)
			if not owned then
				local oid = offer.Id
				buyBtn.Activated:Connect(function()
					Net.Get("BuyItem"):FireServer("Hardware", oid, 1)
				end)
			end
		end
	end
end

local function refreshLoadingTablePanel()
	local title = loadingTitleLabel
	local list = loadingListFrame
	local sortBtn = loadingPriceSortBtn
	local pickBtn = loadingPickupBtn
	if not title or not list or not sortBtn or not pickBtn then
		return
	end

	local tierId = if typeof(profileState.TransportTier) == "string"
		then profileState.TransportTier
		else "Canasta"
	local tier = TransportConfig.GetTier(tierId)
	local cargo = if typeof(profileState.Cargo) == "table" then profileState.Cargo else {}
	local inv = if typeof(profileState.Inventory) == "table" then profileState.Inventory else {}
	local used = LogisticsMath.GetCargoCount(cargo)

	title.Text = `{tier.DisplayName} ({used}/{tier.Capacity})`
	sortBtn.Text = if loadPriceSort == "PriceDesc" then "Precio ↓" else "Precio ↑"
	pickBtn.BackgroundColor3 = if used > 0 then C_SAGE else C_SLOT_EMPTY
	pickBtn.TextColor3 = if used > 0 then C_WHITE else C_WOOD_MUTED
	pickBtn.Text = if used > 0 then `Llevar en mano ({used})` else "Llevar en mano"

	for filterId, btn in pairs(loadingShopFilterBtns) do
		local active = (filterId == loadShopFilter)
		btn.BackgroundColor3 = if active then C_GOLD_SOFT else C_SLOT
		btn.TextColor3 = if active then C_WOOD_DARK else C_WOOD_MUTED
	end

	local rawEntries: { LogisticsMath.SellableEntry } = {}
	for itemId, qty in pairs(inv) do
		local price = getProduceSellPrice(itemId)
		if qty > 0 and price > 0 then
			table.insert(rawEntries, {
				Id = itemId,
				Name = getProduceDisplayName(itemId),
				Quantity = qty,
				UnitPrice = price,
				Shops = ShopConfig.ItemShopTags[itemId] or { Market = true },
			})
		end
	end

	local filtered = LogisticsMath.FilterAndSortSellables(rawEntries, loadShopFilter, loadPriceSort)
	clearListRows(list)

	for _, entry in ipairs(filtered) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -6, 0, 44)
		row.BackgroundColor3 = C_SLOT
		row.Parent = list
		addCorner(row, 8)
		addStroke(row, C_WOOD, 1)

		local clickBtn = Instance.new("TextButton")
		clickBtn.Position = UDim2.new(0, 6, 0, 2)
		clickBtn.Size = UDim2.new(1, -74, 1, -4)
		clickBtn.BackgroundTransparency = 1
		clickBtn.Text = ""
		clickBtn.Parent = row

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 4, 0, 2)
		nm.Size = UDim2.new(1, -4, 0, 20)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 13
		nm.TextColor3 = C_WOOD_DARK
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.Text = `{entry.Name}  ×{entry.Quantity}`
		nm.Parent = clickBtn

		local priceLbl = Instance.new("TextLabel")
		priceLbl.Position = UDim2.new(0, 4, 0, 21)
		priceLbl.Size = UDim2.new(1, -4, 0, 17)
		priceLbl.BackgroundTransparency = 1
		priceLbl.Font = Enum.Font.Gotham
		priceLbl.TextSize = 11
		priceLbl.TextColor3 = C_WOOD_MUTED
		priceLbl.TextXAlignment = Enum.TextXAlignment.Left
		local shopText = if entry.Shops.Restaurant then "Mercado · Rest." else "Mercado"
		priceLbl.Text = `{entry.UnitPrice} M c/u  •  {shopText}`
		priceLbl.Parent = clickBtn

		local idCap = entry.Id
		clickBtn.Activated:Connect(function()
			Net.Get("DepositToBasket"):FireServer(idCap, 1)
		end)

		local allBtn = Instance.new("TextButton")
		allBtn.AnchorPoint = Vector2.new(1, 0.5)
		allBtn.Position = UDim2.new(1, -6, 0.5, 0)
		allBtn.Size = UDim2.new(0, 56, 0, 28)
		allBtn.BackgroundColor3 = C_GOLD
		allBtn.Font = Enum.Font.GothamBold
		allBtn.TextSize = 11
		allBtn.TextColor3 = C_WOOD_DARK
		allBtn.Text = "+Todo"
		allBtn.Parent = row
		addCorner(allBtn, 6)
		local qtyCap = entry.Quantity
		allBtn.Activated:Connect(function()
			Net.Get("DepositToBasket"):FireServer(idCap, qtyCap)
		end)
	end

	if #filtered == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, -8, 0, 56)
		empty.BackgroundTransparency = 1
		empty.Font = Enum.Font.Gotham
		empty.TextSize = 12
		empty.TextColor3 = C_WOOD_MUTED
		empty.TextWrapped = true
		empty.Text =
			"No hay productos vendibles en tu inventario con este filtro. Recoge manzanas o cosechas primero."
		empty.Parent = list
	end
end

refreshAll = function()
	refreshTopHud()
	refreshDock()
	refreshActivePill()
	syncHouseRoofVisibility()
	if openPanel == "Tools" then
		refreshToolPopup()
	elseif openPanel == "Seeds" then
		refreshSeedPopup()
	elseif openPanel == "Build" then
		refreshBuildPopup()
	elseif openPanel == "House" then
		refreshHousePopup()
	elseif openPanel == "Inventory" then
		refreshInventoryModal()
	elseif openPanel == "Shop" then
		refreshShopModal()
	elseif openPanel == "Cargo" then
		refreshCargoModal()
	elseif openPanel == "LoadingTable" then
		refreshLoadingTablePanel()
	end
end

----------------------------------------------------------------
-- Construcción de la jerarquía ScreenGui (simple y limpia)
----------------------------------------------------------------
local function buildUI()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local old = playerGui:FindFirstChild("MyLittleFarmHud")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "MyLittleFarmHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = playerGui

	-- === 1. TOP HUD (Izquierda: Estado | Derecha: Monedas + Inventario) ===
	local topLeft = Instance.new("Frame")
	topLeft.Position = UDim2.new(0, 14, 0, 10)
	topLeft.Size = UDim2.new(0, 260, 0, 36)
	topLeft.BackgroundColor3 = C_CREAM
	topLeft.Parent = gui
	addCorner(topLeft, 12)
	addStroke(topLeft, C_WOOD, 2)

	local sLbl = Instance.new("TextLabel")
	sLbl.Size = UDim2.fromScale(1, 1)
	sLbl.BackgroundTransparency = 1
	sLbl.Font = Enum.Font.GothamBold
	sLbl.TextSize = 13
	sLbl.TextColor3 = C_WOOD_DARK
	sLbl.Text = "Nivel 1  •  Día 1  •  Mañana"
	sLbl.Parent = topLeft
	statusLabel = sLbl

	-- Top Right: Coins pill + Backpack button
	local coinsPill = Instance.new("Frame")
	coinsPill.AnchorPoint = Vector2.new(1, 0)
	coinsPill.Position = UDim2.new(1, -14, 0, 10)
	coinsPill.Size = UDim2.new(0, 132, 0, 36)
	coinsPill.BackgroundColor3 = C_CREAM
	coinsPill.Parent = gui
	addCorner(coinsPill, 12)
	addStroke(coinsPill, C_WOOD, 2)

	local cLbl = Instance.new("TextLabel")
	cLbl.Size = UDim2.fromScale(1, 1)
	cLbl.BackgroundTransparency = 1
	cLbl.Font = Enum.Font.GothamBold
	cLbl.TextSize = 15
	cLbl.TextColor3 = C_WOOD_DARK
	cLbl.Text = "25 M"
	cLbl.Parent = coinsPill
	coinsLabel = cLbl

	local invBtn = Instance.new("TextButton")
	invBtn.Name = "OpenInventoryBtn"
	invBtn.AnchorPoint = Vector2.new(1, 0)
	invBtn.Position = UDim2.new(1, -14, 0, 54)
	invBtn.Size = UDim2.new(0, 132, 0, 36)
	invBtn.BackgroundColor3 = C_CREAM
	invBtn.Font = Enum.Font.GothamBold
	invBtn.TextSize = 14
	invBtn.TextColor3 = C_WOOD_DARK
	invBtn.Text = "Inventario"
	invBtn.Parent = gui
	addCorner(invBtn, 12)
	addStroke(invBtn, C_WOOD, 2)
	invBtn.Activated:Connect(function()
		if openPanel == "Inventory" then
			setOpenPanel("None")
		else
			setOpenPanel("Inventory")
		end
	end)

	-- Indicador contextual de carga / transporte (Canasta -> Caja -> Carrito Manual)
	local cargoBtn = Instance.new("TextButton")
	cargoBtn.Name = "CargoStatusBtn"
	cargoBtn.AnchorPoint = Vector2.new(1, 0)
	cargoBtn.Position = UDim2.new(1, -14, 0, 98)
	cargoBtn.Size = UDim2.new(0, 146, 0, 32)
	cargoBtn.BackgroundColor3 = C_GOLD_SOFT
	cargoBtn.Font = Enum.Font.GothamBold
	cargoBtn.TextSize = 12
	cargoBtn.TextColor3 = C_WOOD_DARK
	cargoBtn.Text = "Canasta: 0/12"
	cargoBtn.Parent = gui
	addCorner(cargoBtn, 10)
	addStroke(cargoBtn, C_WOOD, 1.8)
	cargoBtn.Activated:Connect(function()
		if openPanel == "Cargo" then
			setOpenPanel("None")
		else
			setOpenPanel("Cargo")
		end
	end)
	cargoHudButton = cargoBtn

	-- Toast discreto superior central
	local toast = Instance.new("TextLabel")
	toast.Name = "ActionToast"
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 12)
	toast.Size = UDim2.new(0, 360, 0, 34)
	toast.BackgroundColor3 = C_SAGE
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 14
	toast.TextColor3 = C_WHITE
	toast.Text = ""
	toast.Visible = false
	toast.Parent = gui
	addCorner(toast, 10)
	addStroke(toast, C_WOOD_DARK, 1.5)
	toastLabel = toast

	-- === 2. DOCK INFERIOR (5 accesos fijos: Mano, Herramientas, Semillas, Construir, Casa) ===
	local dock = Instance.new("Frame")
	dock.Name = "BottomDock"
	dock.AnchorPoint = Vector2.new(0.5, 1)
	dock.Position = UDim2.new(0.5, 0, 1, -12)
	dock.Size = UDim2.new(0, 444, 0, 62)
	dock.BackgroundColor3 = C_CREAM
	dock.Parent = gui
	addCorner(dock, 14)
	addStroke(dock, C_WOOD, 2.5)
	dockFrame = dock

	-- Slot único cuando el jugador lleva la canasta en la mano (bloquea el resto del dock)
	local carrySlot = Instance.new("Frame")
	carrySlot.Name = "CarriedBasketSingleSlot"
	carrySlot.Size = UDim2.new(1, -16, 0, 46)
	carrySlot.BackgroundColor3 = C_GOLD_SOFT
	carrySlot.Visible = false
	carrySlot.Parent = dock
	addCorner(carrySlot, 10)
	addStroke(carrySlot, C_GOLD, 2)
	carrySlotFrame = carrySlot

	local csLbl = Instance.new("TextLabel")
	csLbl.Position = UDim2.new(0, 12, 0, 0)
	csLbl.Size = UDim2.new(1, -100, 1, 0)
	csLbl.BackgroundTransparency = 1
	csLbl.Font = Enum.Font.GothamBold
	csLbl.TextSize = 13
	csLbl.TextColor3 = C_WOOD_DARK
	csLbl.TextXAlignment = Enum.TextXAlignment.Left
	csLbl.Text = "Canasta en mano (0/12)"
	csLbl.Parent = carrySlot
	carrySlotLabel = csLbl

	local csDrop = Instance.new("TextButton")
	csDrop.AnchorPoint = Vector2.new(1, 0.5)
	csDrop.Position = UDim2.new(1, -8, 0.5, 0)
	csDrop.Size = UDim2.new(0, 82, 0, 30)
	csDrop.BackgroundColor3 = C_WOOD
	csDrop.Font = Enum.Font.GothamBold
	csDrop.TextSize = 11
	csDrop.TextColor3 = C_WHITE
	csDrop.Text = "Soltar"
	csDrop.Parent = carrySlot
	addCorner(csDrop, 7)
	csDrop.Activated:Connect(function()
		Net.Get("PutDownBasket"):FireServer()
	end)
	carryPutDownBtn = csDrop

	local dockLayout = Instance.new("UIListLayout")
	dockLayout.FillDirection = Enum.FillDirection.Horizontal
	dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	dockLayout.Padding = UDim.new(0, 8)
	dockLayout.Parent = dock

	local dockSpecs: { { Mode: UIMode, Label: string, Tag: string } } = {
		{ Mode = "Hand", Label = "Mano", Tag = "MN" },
		{ Mode = "Tool", Label = "Herram.", Tag = "HR" },
		{ Mode = "Seed", Label = "Semillas", Tag = "SM" },
		{ Mode = "Build", Label = "Construir", Tag = "CN" },
		{ Mode = "House", Label = "Casa", Tag = "CS" },
	}

	for _, spec in ipairs(dockSpecs) do
		local btn = Instance.new("TextButton")
		btn.Name = `Dock_{spec.Mode}`
		btn.Size = UDim2.new(0, 78, 0, 48)
		btn.BackgroundColor3 = C_SLOT
		btn.Text = ""
		btn.Parent = dock
		addCorner(btn, 10)
		addStroke(btn, C_WOOD, 1.5)

		local tag = Instance.new("TextLabel")
		tag.Position = UDim2.new(0.5, -14, 0, 4)
		tag.Size = UDim2.new(0, 28, 0, 22)
		tag.BackgroundColor3 = C_WOOD
		tag.Font = Enum.Font.GothamBold
		tag.TextSize = 11
		tag.TextColor3 = C_WHITE
		tag.Text = spec.Tag
		tag.Parent = btn
		addCorner(tag, 6)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Position = UDim2.new(0, 2, 1, -20)
		nameLbl.Size = UDim2.new(1, -4, 0, 18)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 11
		nameLbl.TextColor3 = C_WOOD_DARK
		nameLbl.Text = spec.Label
		nameLbl.Parent = btn

		btn.Activated:Connect(function()
			selectMode(spec.Mode, true)
		end)
		dockButtons[spec.Mode] = btn
	end

	-- === 3. PÍLDORA COMPACTA ACTIVA (encima del dock cuando el selector está recogido) ===
	local pill = Instance.new("Frame")
	pill.Name = "ActiveIndicatorPill"
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, -82)
	pill.Size = UDim2.new(0, 0, 0, 38)
	pill.AutomaticSize = Enum.AutomaticSize.X
	pill.BackgroundColor3 = C_CREAM
	pill.Visible = false
	pill.Parent = gui
	addCorner(pill, 10)
	addStroke(pill, C_WOOD, 2)
	activePillFrame = pill

	local pPad = Instance.new("UIPadding")
	pPad.PaddingLeft = UDim.new(0, 12)
	pPad.PaddingRight = UDim.new(0, 10)
	pPad.Parent = pill

	local pLayout = Instance.new("UIListLayout")
	pLayout.FillDirection = Enum.FillDirection.Horizontal
	pLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	pLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	pLayout.Padding = UDim.new(0, 6)
	pLayout.Parent = pill

	local pLbl = Instance.new("TextLabel")
	pLbl.Size = UDim2.new(0, 0, 0, 28)
	pLbl.AutomaticSize = Enum.AutomaticSize.X
	pLbl.BackgroundTransparency = 1
	pLbl.Font = Enum.Font.GothamBold
	pLbl.TextSize = 13
	pLbl.TextColor3 = C_WOOD_DARK
	pLbl.TextXAlignment = Enum.TextXAlignment.Left
	pLbl.Parent = pill
	activePillLabel = pLbl

	local rotBtn = Instance.new("TextButton")
	rotBtn.Name = "RotateButton"
	rotBtn.Size = UDim2.new(0, 76, 0, 26)
	rotBtn.BackgroundColor3 = C_GOLD
	rotBtn.Font = Enum.Font.GothamBold
	rotBtn.TextSize = 11
	rotBtn.TextColor3 = C_WOOD_DARK
	rotBtn.Text = "Rotar (R)"
	rotBtn.Visible = false
	rotBtn.Parent = pill
	addCorner(rotBtn, 7)
	rotBtn.Activated:Connect(function()
		buildRotationDeg = (buildRotationDeg + 90) % 360
		refreshActivePill()
	end)
	activePillRotateBtn = rotBtn

	local movePillBtn = Instance.new("TextButton")
	movePillBtn.Name = "MoveButton"
	movePillBtn.Size = UDim2.new(0, 58, 0, 26)
	movePillBtn.BackgroundColor3 = C_SLOT
	movePillBtn.Font = Enum.Font.GothamBold
	movePillBtn.TextSize = 11
	movePillBtn.TextColor3 = C_WOOD_DARK
	movePillBtn.Text = "Mover"
	movePillBtn.Visible = false
	movePillBtn.Parent = pill
	addCorner(movePillBtn, 7)
	addStroke(movePillBtn, C_WOOD, 1.2)
	movePillBtn.Activated:Connect(function()
		if activeMode == "House" then
			if houseSubMode == "Move" and selectedHouseId then
				houseSubMode = "Place"
				movingHouseItem = nil
			else
				houseSubMode = "Move"
				movingHouseItem = nil
				showToast("Toca un objeto de tu casa para moverlo")
			end
		else
			if buildSubMode == "Move" and selectedBuildId then
				buildSubMode = "Place"
				movingStructure = nil
			else
				buildSubMode = "Move"
				movingStructure = nil
				showToast("Toca una construcción para moverla")
			end
		end
		refreshActivePill()
	end)
	activePillMoveBtn = movePillBtn

	local demPillBtn = Instance.new("TextButton")
	demPillBtn.Name = "DemolishButton"
	demPillBtn.Size = UDim2.new(0, 58, 0, 26)
	demPillBtn.BackgroundColor3 = C_SLOT
	demPillBtn.Font = Enum.Font.GothamBold
	demPillBtn.TextSize = 11
	demPillBtn.TextColor3 = C_WOOD_DARK
	demPillBtn.Text = "Quitar"
	demPillBtn.Visible = false
	demPillBtn.Parent = pill
	addCorner(demPillBtn, 7)
	addStroke(demPillBtn, C_WOOD, 1.2)
	demPillBtn.Activated:Connect(function()
		if activeMode == "House" then
			if houseSubMode == "Demolish" and selectedHouseId then
				houseSubMode = "Place"
			else
				houseSubMode = "Demolish"
				movingHouseItem = nil
				showToast("Toca un mueble/pared de casa para quitarlo (100% reembolso)")
			end
		else
			if buildSubMode == "Demolish" and selectedBuildId then
				buildSubMode = "Place"
			else
				buildSubMode = "Demolish"
				movingStructure = nil
				showToast("Toca una construcción para quitarla (100% reembolso)")
			end
		end
		refreshActivePill()
	end)
	activePillDemolishBtn = demPillBtn

	local flDownBtn = Instance.new("TextButton")
	flDownBtn.Name = "FloorDownButton"
	flDownBtn.Size = UDim2.new(0, 24, 0, 26)
	flDownBtn.BackgroundColor3 = C_SLOT
	flDownBtn.Font = Enum.Font.GothamBold
	flDownBtn.TextSize = 11
	flDownBtn.TextColor3 = C_WOOD_DARK
	flDownBtn.Text = "▼"
	flDownBtn.Visible = false
	flDownBtn.Parent = pill
	addCorner(flDownBtn, 7)
	addStroke(flDownBtn, C_WOOD, 1.2)
	flDownBtn.Activated:Connect(function()
		if houseFloorLevel > 1 then
			houseFloorLevel -= 1
			syncHouseRoofVisibility()
			refreshActivePill()
			showToast(`Editando Planta {houseFloorLevel}/{HouseCatalogConfig.MaxFloorLevel}`)
		end
	end)
	activePillFloorDownBtn = flDownBtn

	local flLbl = Instance.new("TextLabel")
	flLbl.Name = "FloorLevelLabel"
	flLbl.Size = UDim2.new(0, 56, 0, 26)
	flLbl.BackgroundColor3 = C_CREAM
	flLbl.Font = Enum.Font.GothamBold
	flLbl.TextSize = 11
	flLbl.TextColor3 = C_WOOD_DARK
	flLbl.Text = `Piso 1/{HouseCatalogConfig.MaxFloorLevel}`
	flLbl.Visible = false
	flLbl.Parent = pill
	addCorner(flLbl, 7)
	addStroke(flLbl, C_WOOD, 1.0)
	activePillFloorLabel = flLbl

	local flUpBtn = Instance.new("TextButton")
	flUpBtn.Name = "FloorUpButton"
	flUpBtn.Size = UDim2.new(0, 24, 0, 26)
	flUpBtn.BackgroundColor3 = C_GOLD_SOFT
	flUpBtn.Font = Enum.Font.GothamBold
	flUpBtn.TextSize = 11
	flUpBtn.TextColor3 = C_WOOD_DARK
	flUpBtn.Text = "▲"
	flUpBtn.Visible = false
	flUpBtn.Parent = pill
	addCorner(flUpBtn, 7)
	addStroke(flUpBtn, C_WOOD, 1.2)
	flUpBtn.Activated:Connect(function()
		if houseFloorLevel < HouseCatalogConfig.MaxFloorLevel then
			houseFloorLevel += 1
			syncHouseRoofVisibility()
			refreshActivePill()
			showToast(`Editando Planta {houseFloorLevel}/{HouseCatalogConfig.MaxFloorLevel}`)
		end
	end)
	activePillFloorUpBtn = flUpBtn

	local roofBtn = Instance.new("TextButton")
	roofBtn.Name = "RoofToggleButton"
	roofBtn.Size = UDim2.new(0, 74, 0, 26)
	roofBtn.BackgroundColor3 = C_GOLD_SOFT
	roofBtn.Font = Enum.Font.GothamBold
	roofBtn.TextSize = 11
	roofBtn.TextColor3 = C_WOOD_DARK
	roofBtn.Text = "Techo: OFF"
	roofBtn.Visible = false
	roofBtn.Parent = pill
	addCorner(roofBtn, 7)
	addStroke(roofBtn, C_WOOD, 1.2)
	roofBtn.Activated:Connect(function()
		hideHouseRoof = not hideHouseRoof
		syncHouseRoofVisibility()
		refreshActivePill()
	end)
	activePillRoofBtn = roofBtn

	local changeBtn = Instance.new("TextButton")
	changeBtn.Name = "ChangeButton"
	changeBtn.Size = UDim2.new(0, 68, 0, 26)
	changeBtn.BackgroundColor3 = C_SLOT
	changeBtn.Font = Enum.Font.GothamBold
	changeBtn.TextSize = 11
	changeBtn.TextColor3 = C_WOOD_DARK
	changeBtn.Text = "Cambiar"
	changeBtn.Parent = pill
	addCorner(changeBtn, 7)
	addStroke(changeBtn, C_WOOD, 1.2)
	changeBtn.Activated:Connect(function()
		if activeMode == "Tool" then
			setOpenPanel("Tools")
		elseif activeMode == "Seed" then
			setOpenPanel("Seeds")
		elseif activeMode == "Build" then
			setOpenPanel("Build")
		elseif activeMode == "House" then
			setOpenPanel("House")
		end
	end)
	activePillChangeBtn = changeBtn

	local cancelBtn = Instance.new("TextButton")
	cancelBtn.Size = UDim2.new(0, 32, 0, 26)
	cancelBtn.BackgroundColor3 = C_RED
	cancelBtn.Font = Enum.Font.GothamBold
	cancelBtn.TextSize = 12
	cancelBtn.TextColor3 = C_WHITE
	cancelBtn.Text = "X"
	cancelBtn.Visible = false
	cancelBtn.Parent = pill
	addCorner(cancelBtn, 7)
	cancelBtn.Activated:Connect(function()
		selectedBuildId = nil
		movingStructure = nil
		buildSubMode = "Place"
		selectedHouseId = nil
		movingHouseItem = nil
		houseSubMode = "Place"
		selectMode("Hand", false)
	end)
	activePillCancelBtn = cancelBtn

	-- === 4. SELECTOR DE HERRAMIENTAS (6 SLOTS FIJOS — nunca más de 6) ===
	local toolPanel = Instance.new("Frame")
	toolPanel.Name = "ToolSelectorPopup"
	toolPanel.AnchorPoint = Vector2.new(0.5, 1)
	toolPanel.Position = UDim2.new(0.5, 0, 1, -84)
	toolPanel.Size = UDim2.new(0, 516, 0, 118)
	toolPanel.BackgroundColor3 = C_CREAM
	toolPanel.Visible = false
	toolPanel.Parent = gui
	addCorner(toolPanel, 14)
	addStroke(toolPanel, C_WOOD, 2.5)
	panels.Tools = toolPanel

	local tTitle = Instance.new("TextLabel")
	tTitle.Position = UDim2.new(0, 12, 0, 6)
	tTitle.Size = UDim2.new(1, -48, 0, 22)
	tTitle.BackgroundTransparency = 1
	tTitle.Font = Enum.Font.GothamBold
	tTitle.TextSize = 13
	tTitle.TextColor3 = C_WOOD_DARK
	tTitle.Text = "SELECTOR DE HERRAMIENTAS (6 FIJAS)"
	tTitle.Parent = toolPanel

	local tClose = Instance.new("TextButton")
	tClose.AnchorPoint = Vector2.new(1, 0)
	tClose.Position = UDim2.new(1, -8, 0, 6)
	tClose.Size = UDim2.new(0, 24, 0, 22)
	tClose.BackgroundColor3 = C_SLOT
	tClose.Font = Enum.Font.GothamBold
	tClose.TextSize = 12
	tClose.TextColor3 = C_WOOD_DARK
	tClose.Text = "X"
	tClose.Parent = toolPanel
	addCorner(tClose, 6)
	tClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local tRow = Instance.new("Frame")
	tRow.Position = UDim2.new(0, 10, 0, 32)
	tRow.Size = UDim2.new(1, -20, 0, 76)
	tRow.BackgroundTransparency = 1
	tRow.Parent = toolPanel

	local tLayout = Instance.new("UIListLayout")
	tLayout.FillDirection = Enum.FillDirection.Horizontal
	tLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tLayout.Padding = UDim.new(0, 8)
	tLayout.Parent = tRow

	for i = 1, ToolConfig.MaxSlots do
		local btn = Instance.new("TextButton")
		btn.Name = `ToolSlot_{i}`
		btn.Size = UDim2.new(0, 74, 0, 72)
		btn.BackgroundColor3 = C_SLOT
		btn.Text = ""
		btn.Parent = tRow
		addCorner(btn, 10)
		local st = addStroke(btn, C_WOOD, 1.5)

		local badge = Instance.new("TextLabel")
		badge.Position = UDim2.new(0.5, -18, 0, 6)
		badge.Size = UDim2.new(0, 36, 0, 28)
		badge.BackgroundColor3 = C_WOOD
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 13
		badge.TextColor3 = C_WHITE
		badge.Parent = btn
		addCorner(badge, 8)

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 2, 0, 36)
		nm.Size = UDim2.new(1, -4, 0, 16)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 11
		nm.TextColor3 = C_WOOD_DARK
		nm.Parent = btn

		local lv = Instance.new("TextLabel")
		lv.Position = UDim2.new(0, 2, 0, 52)
		lv.Size = UDim2.new(1, -4, 0, 14)
		lv.BackgroundTransparency = 1
		lv.Font = Enum.Font.Gotham
		lv.TextSize = 10
		lv.TextColor3 = C_WOOD_MUTED
		lv.Parent = btn

		local slotIndex = i
		btn.Activated:Connect(function()
			local toolId = ToolConfig.Order[slotIndex]
			local def = if toolId then ToolConfig.Tools[toolId] else nil
			if def then
				activeMode = "Tool"
				selectedSeedId = nil
				sendEquipTool(def.ToolKind)
				setOpenPanel("None")
				showToast(`{def.DisplayName} equipada`)
			end
		end)

		table.insert(toolSlotRefs, {
			Button = btn,
			Badge = badge,
			Name = nm,
			Level = lv,
			Stroke = st,
		})
	end

	-- === 5. BOLSA DE SEMILLAS (CARRUSEL DE 5 SLOTS FIJOS + PÁGINAS) ===
	local seedPanel = Instance.new("Frame")
	seedPanel.Name = "SeedCarouselPopup"
	seedPanel.AnchorPoint = Vector2.new(0.5, 1)
	seedPanel.Position = UDim2.new(0.5, 0, 1, -84)
	seedPanel.Size = UDim2.new(0, 540, 0, 152)
	seedPanel.BackgroundColor3 = C_CREAM
	seedPanel.Visible = false
	seedPanel.Parent = gui
	addCorner(seedPanel, 14)
	addStroke(seedPanel, C_WOOD, 2.5)
	panels.Seeds = seedPanel

	local sHeader = Instance.new("Frame")
	sHeader.Size = UDim2.new(1, 0, 0, 30)
	sHeader.BackgroundColor3 = C_SAGE
	sHeader.Parent = seedPanel
	addCorner(sHeader, 12)

	local sTitle = Instance.new("TextLabel")
	sTitle.Size = UDim2.new(1, -40, 1, 0)
	sTitle.Position = UDim2.new(0, 12, 0, 0)
	sTitle.BackgroundTransparency = 1
	sTitle.Font = Enum.Font.GothamBold
	sTitle.TextSize = 14
	sTitle.TextColor3 = C_WHITE
	sTitle.Text = "BOLSA DE SEMILLAS"
	sTitle.Parent = sHeader

	local sClose = Instance.new("TextButton")
	sClose.AnchorPoint = Vector2.new(1, 0.5)
	sClose.Position = UDim2.new(1, -6, 0.5, 0)
	sClose.Size = UDim2.new(0, 24, 0, 22)
	sClose.BackgroundColor3 = C_CREAM
	sClose.Font = Enum.Font.GothamBold
	sClose.TextSize = 12
	sClose.TextColor3 = C_WOOD_DARK
	sClose.Text = "X"
	sClose.Parent = sHeader
	addCorner(sClose, 6)
	sClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local sCarousel = Instance.new("Frame")
	sCarousel.Position = UDim2.new(0, 8, 0, 36)
	sCarousel.Size = UDim2.new(1, -16, 0, 82)
	sCarousel.BackgroundTransparency = 1
	sCarousel.Parent = seedPanel

	local sPrev = Instance.new("TextButton")
	sPrev.Position = UDim2.new(0, 0, 0.5, -24)
	sPrev.Size = UDim2.new(0, 32, 0, 48)
	sPrev.BackgroundColor3 = C_SLOT
	sPrev.Font = Enum.Font.GothamBold
	sPrev.TextSize = 18
	sPrev.TextColor3 = C_WOOD_DARK
	sPrev.Text = "<"
	sPrev.Parent = sCarousel
	addCorner(sPrev, 8)
	addStroke(sPrev, C_WOOD, 1.5)
	sPrev.Activated:Connect(function()
		seedPage -= 1
		refreshSeedPopup()
	end)

	local sNext = Instance.new("TextButton")
	sNext.AnchorPoint = Vector2.new(1, 0.5)
	sNext.Position = UDim2.new(1, 0, 0.5, 0)
	sNext.Size = UDim2.new(0, 32, 0, 48)
	sNext.BackgroundColor3 = C_SLOT
	sNext.Font = Enum.Font.GothamBold
	sNext.TextSize = 18
	sNext.TextColor3 = C_WOOD_DARK
	sNext.Text = ">"
	sNext.Parent = sCarousel
	addCorner(sNext, 8)
	addStroke(sNext, C_WOOD, 1.5)
	sNext.Activated:Connect(function()
		seedPage += 1
		refreshSeedPopup()
	end)

	local sSlotsRow = Instance.new("Frame")
	sSlotsRow.Position = UDim2.new(0, 38, 0, 0)
	sSlotsRow.Size = UDim2.new(1, -76, 1, 0)
	sSlotsRow.BackgroundTransparency = 1
	sSlotsRow.Parent = sCarousel

	local sRowLayout = Instance.new("UIListLayout")
	sRowLayout.FillDirection = Enum.FillDirection.Horizontal
	sRowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	sRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	sRowLayout.Padding = UDim.new(0, 6)
	sRowLayout.Parent = sSlotsRow

	for i = 1, 5 do
		local btn = Instance.new("TextButton")
		btn.Name = `SeedSlot_{i}`
		btn.Size = UDim2.new(0, 84, 0, 76)
		btn.BackgroundColor3 = C_SLOT
		btn.Text = ""
		btn.Parent = sSlotsRow
		addCorner(btn, 10)
		local st = addStroke(btn, C_WOOD, 1.5)

		local badge = Instance.new("TextLabel")
		badge.Position = UDim2.new(0.5, -18, 0, 6)
		badge.Size = UDim2.new(0, 36, 0, 28)
		badge.BackgroundColor3 = C_SAGE
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 12
		badge.TextColor3 = C_WHITE
		badge.Parent = btn
		addCorner(badge, 8)

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 2, 0, 36)
		nm.Size = UDim2.new(1, -4, 0, 18)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 11
		nm.TextColor3 = C_WOOD_DARK
		nm.Parent = btn

		local cnt = Instance.new("TextLabel")
		cnt.Position = UDim2.new(0, 2, 0, 54)
		cnt.Size = UDim2.new(1, -4, 0, 16)
		cnt.BackgroundTransparency = 1
		cnt.Font = Enum.Font.GothamBold
		cnt.TextSize = 11
		cnt.TextColor3 = C_WOOD_MUTED
		cnt.Parent = btn

		local slotIdx = i
		btn.Activated:Connect(function()
			local slice = UIPagination.GetPageSlice(CropConfig.SeedOrder, seedPage, 5)
			local cropId = slice[slotIdx]
			if not cropId then
				return
			end
			local seeds = if typeof(profileState.Seeds) == "table" then profileState.Seeds else {}
			if (seeds[cropId] or 0) <= 0 then
				showToast("No tienes semillas de este tipo")
				return
			end
			activeMode = "Seed"
			selectedSeedId = cropId
			lastSeedId = cropId
			sendEquipTool("Fist")
			setOpenPanel("None")
		end)

		table.insert(seedSlotRefs, {
			Button = btn,
			Badge = badge,
			Name = nm,
			Count = cnt,
			Stroke = st,
		})
	end

	local sSummary = Instance.new("TextLabel")
	sSummary.Position = UDim2.new(0, 14, 1, -28)
	sSummary.Size = UDim2.new(1, -90, 0, 22)
	sSummary.BackgroundTransparency = 1
	sSummary.Font = Enum.Font.GothamBold
	sSummary.TextSize = 12
	sSummary.TextColor3 = C_WOOD_DARK
	sSummary.TextXAlignment = Enum.TextXAlignment.Left
	sSummary.Parent = seedPanel
	seedSummaryLabel = sSummary

	local sPageLbl = Instance.new("TextLabel")
	sPageLbl.AnchorPoint = Vector2.new(1, 1)
	sPageLbl.Position = UDim2.new(1, -14, 1, -6)
	sPageLbl.Size = UDim2.new(0, 64, 0, 22)
	sPageLbl.BackgroundTransparency = 1
	sPageLbl.Font = Enum.Font.GothamBold
	sPageLbl.TextSize = 12
	sPageLbl.TextColor3 = C_WOOD_MUTED
	sPageLbl.TextXAlignment = Enum.TextXAlignment.Right
	sPageLbl.Parent = seedPanel
	seedPageLabel = sPageLbl

	-- === 6. MODO CONSTRUCCIÓN (4 SLOTS FIJOS POR PÁGINA + 5 PESTAÑAS) ===
	local buildPanel = Instance.new("Frame")
	buildPanel.Name = "BuildCatalogPopup"
	buildPanel.AnchorPoint = Vector2.new(0.5, 1)
	buildPanel.Position = UDim2.new(0.5, 0, 1, -84)
	buildPanel.Size = UDim2.new(0, 560, 0, 158)
	buildPanel.BackgroundColor3 = C_CREAM
	buildPanel.Visible = false
	buildPanel.Parent = gui
	addCorner(buildPanel, 14)
	addStroke(buildPanel, C_WOOD, 2.5)
	panels.Build = buildPanel

	local bTabs = Instance.new("Frame")
	bTabs.Position = UDim2.new(0, 10, 0, 8)
	bTabs.Size = UDim2.new(1, -46, 0, 28)
	bTabs.BackgroundTransparency = 1
	bTabs.Parent = buildPanel

	local bTabLayout = Instance.new("UIListLayout")
	bTabLayout.FillDirection = Enum.FillDirection.Horizontal
	bTabLayout.Padding = UDim.new(0, 6)
	bTabLayout.Parent = bTabs

	for _, cat in ipairs(BuildConfig.Categories) do
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(0, 94, 0, 26)
		tb.BackgroundColor3 = C_SLOT
		tb.Font = Enum.Font.GothamBold
		tb.TextSize = 11
		tb.TextColor3 = C_WOOD_DARK
		tb.Text = cat.Label
		tb.Parent = bTabs
		addCorner(tb, 8)
		tb.Activated:Connect(function()
			buildCategory = cat.Id
			buildPage = 1
			refreshBuildPopup()
		end)
		buildTabButtons[cat.Id] = tb
	end

	local bClose = Instance.new("TextButton")
	bClose.AnchorPoint = Vector2.new(1, 0)
	bClose.Position = UDim2.new(1, -8, 0, 8)
	bClose.Size = UDim2.new(0, 26, 0, 26)
	bClose.BackgroundColor3 = C_SLOT
	bClose.Font = Enum.Font.GothamBold
	bClose.TextSize = 12
	bClose.TextColor3 = C_WOOD_DARK
	bClose.Text = "X"
	bClose.Parent = buildPanel
	addCorner(bClose, 6)
	bClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local bCarousel = Instance.new("Frame")
	bCarousel.Position = UDim2.new(0, 10, 0, 42)
	bCarousel.Size = UDim2.new(1, -20, 0, 84)
	bCarousel.BackgroundTransparency = 1
	bCarousel.Parent = buildPanel

	local bPrev = Instance.new("TextButton")
	bPrev.Position = UDim2.new(0, 0, 0.5, -24)
	bPrev.Size = UDim2.new(0, 30, 0, 48)
	bPrev.BackgroundColor3 = C_SLOT
	bPrev.Font = Enum.Font.GothamBold
	bPrev.TextSize = 18
	bPrev.TextColor3 = C_WOOD_DARK
	bPrev.Text = "<"
	bPrev.Parent = bCarousel
	addCorner(bPrev, 8)
	bPrev.Activated:Connect(function()
		buildPage -= 1
		refreshBuildPopup()
	end)

	local bNext = Instance.new("TextButton")
	bNext.AnchorPoint = Vector2.new(1, 0.5)
	bNext.Position = UDim2.new(1, 0, 0.5, 0)
	bNext.Size = UDim2.new(0, 30, 0, 48)
	bNext.BackgroundColor3 = C_SLOT
	bNext.Font = Enum.Font.GothamBold
	bNext.TextSize = 18
	bNext.TextColor3 = C_WOOD_DARK
	bNext.Text = ">"
	bNext.Parent = bCarousel
	addCorner(bNext, 8)
	bNext.Activated:Connect(function()
		buildPage += 1
		refreshBuildPopup()
	end)

	local bRow = Instance.new("Frame")
	bRow.Position = UDim2.new(0, 36, 0, 0)
	bRow.Size = UDim2.new(1, -72, 1, 0)
	bRow.BackgroundTransparency = 1
	bRow.Parent = bCarousel

	local bRowLayout = Instance.new("UIListLayout")
	bRowLayout.FillDirection = Enum.FillDirection.Horizontal
	bRowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	bRowLayout.Padding = UDim.new(0, 8)
	bRowLayout.Parent = bRow

	for i = 1, BuildConfig.SlotsPerPage do
		local btn = Instance.new("TextButton")
		btn.Name = `BuildSlot_{i}`
		btn.Size = UDim2.new(0, 110, 0, 78)
		btn.BackgroundColor3 = C_SLOT
		btn.Text = ""
		btn.Parent = bRow
		addCorner(btn, 10)
		local st = addStroke(btn, C_WOOD, 1.5)

		local badge = Instance.new("TextLabel")
		badge.Position = UDim2.new(0.5, -16, 0, 6)
		badge.Size = UDim2.new(0, 32, 0, 24)
		badge.BackgroundColor3 = C_WOOD
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 11
		badge.TextColor3 = C_WHITE
		badge.Parent = btn
		addCorner(badge, 6)

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 4, 0, 32)
		nm.Size = UDim2.new(1, -8, 0, 18)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 11
		nm.TextColor3 = C_WOOD_DARK
		nm.Parent = btn

		local cost = Instance.new("TextLabel")
		cost.Position = UDim2.new(0, 4, 0, 52)
		cost.Size = UDim2.new(1, -8, 0, 20)
		cost.BackgroundTransparency = 1
		cost.Font = Enum.Font.Gotham
		cost.TextSize = 10
		cost.TextColor3 = C_WOOD_MUTED
		cost.TextWrapped = true
		cost.Parent = btn

		local slotIdx = i
		btn.Activated:Connect(function()
			local items = BuildConfig.GetByCategory(buildCategory)
			local slice = UIPagination.GetPageSlice(items, buildPage, BuildConfig.SlotsPerPage)
			local item = slice[slotIdx]
			if not item then
				return
			end
			selectedBuildId = item.Id
			buildSubMode = "Place"
			movingStructure = nil
			activeMode = "Build"
			sendEquipTool("Fist")
			setOpenPanel("None")
			showToast(`Colocando: {item.DisplayName} (R o Girar para rotar)`)
		end)

		table.insert(buildSlotRefs, {
			Button = btn,
			Badge = badge,
			Name = nm,
			Cost = cost,
			Stroke = st,
		})
	end

	local bMoveBtn = Instance.new("TextButton")
	bMoveBtn.AnchorPoint = Vector2.new(0, 1)
	bMoveBtn.Position = UDim2.new(0, 14, 1, -5)
	bMoveBtn.Size = UDim2.new(0, 84, 0, 24)
	bMoveBtn.BackgroundColor3 = C_SAGE
	bMoveBtn.Font = Enum.Font.GothamBold
	bMoveBtn.TextSize = 11
	bMoveBtn.TextColor3 = C_WHITE
	bMoveBtn.Text = "Mover"
	bMoveBtn.Parent = buildPanel
	addCorner(bMoveBtn, 7)
	bMoveBtn.Activated:Connect(function()
		selectedBuildId = nil
		movingStructure = nil
		buildSubMode = "Move"
		activeMode = "Build"
		sendEquipTool("Fist")
		setOpenPanel("None")
		showToast("Toca una construcción tuya para moverla")
	end)

	local bDemolishBtn = Instance.new("TextButton")
	bDemolishBtn.AnchorPoint = Vector2.new(0, 1)
	bDemolishBtn.Position = UDim2.new(0, 106, 1, -5)
	bDemolishBtn.Size = UDim2.new(0, 96, 0, 24)
	bDemolishBtn.BackgroundColor3 = C_RED
	bDemolishBtn.Font = Enum.Font.GothamBold
	bDemolishBtn.TextSize = 11
	bDemolishBtn.TextColor3 = C_WHITE
	bDemolishBtn.Text = "Quitar (100%)"
	bDemolishBtn.Parent = buildPanel
	addCorner(bDemolishBtn, 7)
	bDemolishBtn.Activated:Connect(function()
		selectedBuildId = nil
		movingStructure = nil
		buildSubMode = "Demolish"
		activeMode = "Build"
		sendEquipTool("Fist")
		setOpenPanel("None")
		showToast("Toca una construcción para quitarla (reembolso 100%)")
	end)

	local bPageLbl = Instance.new("TextLabel")
	bPageLbl.AnchorPoint = Vector2.new(1, 1)
	bPageLbl.Position = UDim2.new(1, -14, 1, -6)
	bPageLbl.Size = UDim2.new(0, 70, 0, 20)
	bPageLbl.BackgroundTransparency = 1
	bPageLbl.Font = Enum.Font.GothamBold
	bPageLbl.TextSize = 12
	bPageLbl.TextColor3 = C_WOOD_MUTED
	bPageLbl.TextXAlignment = Enum.TextXAlignment.Right
	bPageLbl.Parent = buildPanel
	buildPageLabel = bPageLbl

	-- === 7. EDITOR DE CASA (6 SLOTS FIJOS POR PÁGINA + 5 PESTAÑAS) ===
	local housePanel = Instance.new("Frame")
	housePanel.Name = "HouseEditorPopup"
	housePanel.AnchorPoint = Vector2.new(0.5, 1)
	housePanel.Position = UDim2.new(0.5, 0, 1, -84)
	housePanel.Size = UDim2.new(0, 580, 0, 158)
	housePanel.BackgroundColor3 = C_CREAM
	housePanel.Visible = false
	housePanel.Parent = gui
	addCorner(housePanel, 14)
	addStroke(housePanel, C_WOOD, 2.5)
	panels.House = housePanel

	local hTabs = Instance.new("Frame")
	hTabs.Position = UDim2.new(0, 10, 0, 8)
	hTabs.Size = UDim2.new(1, -46, 0, 28)
	hTabs.BackgroundTransparency = 1
	hTabs.Parent = housePanel

	local hTabLayout = Instance.new("UIListLayout")
	hTabLayout.FillDirection = Enum.FillDirection.Horizontal
	hTabLayout.Padding = UDim.new(0, 6)
	hTabLayout.Parent = hTabs

	for _, cat in ipairs(HouseCatalogConfig.Categories) do
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(0, 96, 0, 26)
		tb.BackgroundColor3 = C_SLOT
		tb.Font = Enum.Font.GothamBold
		tb.TextSize = 11
		tb.TextColor3 = C_WOOD_DARK
		tb.Text = cat.Label
		tb.Parent = hTabs
		addCorner(tb, 8)
		tb.Activated:Connect(function()
			houseCategory = cat.Id
			housePage = 1
			refreshHousePopup()
		end)
		houseTabButtons[cat.Id] = tb
	end

	local hClose = Instance.new("TextButton")
	hClose.AnchorPoint = Vector2.new(1, 0)
	hClose.Position = UDim2.new(1, -8, 0, 8)
	hClose.Size = UDim2.new(0, 26, 0, 26)
	hClose.BackgroundColor3 = C_SLOT
	hClose.Font = Enum.Font.GothamBold
	hClose.TextSize = 12
	hClose.TextColor3 = C_WOOD_DARK
	hClose.Text = "X"
	hClose.Parent = housePanel
	addCorner(hClose, 6)
	hClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local hCarousel = Instance.new("Frame")
	hCarousel.Position = UDim2.new(0, 8, 0, 42)
	hCarousel.Size = UDim2.new(1, -16, 0, 84)
	hCarousel.BackgroundTransparency = 1
	hCarousel.Parent = housePanel

	local hPrev = Instance.new("TextButton")
	hPrev.Position = UDim2.new(0, 0, 0.5, -24)
	hPrev.Size = UDim2.new(0, 28, 0, 48)
	hPrev.BackgroundColor3 = C_SLOT
	hPrev.Font = Enum.Font.GothamBold
	hPrev.TextSize = 16
	hPrev.TextColor3 = C_WOOD_DARK
	hPrev.Text = "<"
	hPrev.Parent = hCarousel
	addCorner(hPrev, 8)
	hPrev.Activated:Connect(function()
		housePage -= 1
		refreshHousePopup()
	end)

	local hNext = Instance.new("TextButton")
	hNext.AnchorPoint = Vector2.new(1, 0.5)
	hNext.Position = UDim2.new(1, 0, 0.5, 0)
	hNext.Size = UDim2.new(0, 28, 0, 48)
	hNext.BackgroundColor3 = C_SLOT
	hNext.Font = Enum.Font.GothamBold
	hNext.TextSize = 16
	hNext.TextColor3 = C_WOOD_DARK
	hNext.Text = ">"
	hNext.Parent = hCarousel
	addCorner(hNext, 8)
	hNext.Activated:Connect(function()
		housePage += 1
		refreshHousePopup()
	end)

	local hRow = Instance.new("Frame")
	hRow.Position = UDim2.new(0, 34, 0, 0)
	hRow.Size = UDim2.new(1, -68, 1, 0)
	hRow.BackgroundTransparency = 1
	hRow.Parent = hCarousel

	local hRowLayout = Instance.new("UIListLayout")
	hRowLayout.FillDirection = Enum.FillDirection.Horizontal
	hRowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	hRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	hRowLayout.Padding = UDim.new(0, 6)
	hRowLayout.Parent = hRow

	for i = 1, HouseCatalogConfig.SlotsPerPage do
		local btn = Instance.new("TextButton")
		btn.Name = `HouseSlot_{i}`
		btn.Size = UDim2.new(0, 76, 0, 78)
		btn.BackgroundColor3 = C_SLOT
		btn.Text = ""
		btn.Parent = hRow
		addCorner(btn, 10)
		local st = addStroke(btn, C_WOOD, 1.5)

		local badge = Instance.new("TextLabel")
		badge.Position = UDim2.new(0.5, -15, 0, 6)
		badge.Size = UDim2.new(0, 30, 0, 24)
		badge.BackgroundColor3 = C_SAGE
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 11
		badge.TextColor3 = C_WHITE
		badge.Parent = btn
		addCorner(badge, 6)

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 2, 0, 32)
		nm.Size = UDim2.new(1, -4, 0, 24)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 10
		nm.TextColor3 = C_WOOD_DARK
		nm.TextWrapped = true
		nm.Parent = btn

		local cost = Instance.new("TextLabel")
		cost.Position = UDim2.new(0, 2, 1, -18)
		cost.Size = UDim2.new(1, -4, 0, 16)
		cost.BackgroundTransparency = 1
		cost.Font = Enum.Font.GothamBold
		cost.TextSize = 10
		cost.TextColor3 = C_WOOD_MUTED
		cost.Parent = btn

		local slotIdx = i
		btn.Activated:Connect(function()
			local items = HouseCatalogConfig.GetByCategory(houseCategory)
			local slice =
				UIPagination.GetPageSlice(items, housePage, HouseCatalogConfig.SlotsPerPage)
			local item = slice[slotIdx]
			if not item then
				return
			end
			selectedHouseId = item.Id
			houseSubMode = "Place"
			movingHouseItem = nil
			if item.Layer == "Roof" then
				hideHouseRoof = false
			end
			activeMode = "House"
			sendEquipTool("Fist")
			setOpenPanel("None")
			showToast(`Casa: {item.DisplayName} (R o Rotar para girar · solo en ZonaCasa_1)`)
		end)

		table.insert(houseSlotRefs, {
			Button = btn,
			Badge = badge,
			Name = nm,
			Cost = cost,
			Stroke = st,
		})
	end

	local hMoveBtn = Instance.new("TextButton")
	hMoveBtn.AnchorPoint = Vector2.new(0, 1)
	hMoveBtn.Position = UDim2.new(0, 14, 1, -5)
	hMoveBtn.Size = UDim2.new(0, 84, 0, 24)
	hMoveBtn.BackgroundColor3 = C_SAGE
	hMoveBtn.Font = Enum.Font.GothamBold
	hMoveBtn.TextSize = 11
	hMoveBtn.TextColor3 = C_WHITE
	hMoveBtn.Text = "Mover"
	hMoveBtn.Parent = housePanel
	addCorner(hMoveBtn, 7)
	hMoveBtn.Activated:Connect(function()
		selectedHouseId = nil
		movingHouseItem = nil
		houseSubMode = "Move"
		activeMode = "House"
		sendEquipTool("Fist")
		setOpenPanel("None")
		showToast("Toca un objeto de tu casa para moverlo")
	end)

	local hDemBtn = Instance.new("TextButton")
	hDemBtn.AnchorPoint = Vector2.new(0, 1)
	hDemBtn.Position = UDim2.new(0, 106, 1, -5)
	hDemBtn.Size = UDim2.new(0, 96, 0, 24)
	hDemBtn.BackgroundColor3 = C_RED
	hDemBtn.Font = Enum.Font.GothamBold
	hDemBtn.TextSize = 11
	hDemBtn.TextColor3 = C_WHITE
	hDemBtn.Text = "Quitar (100%)"
	hDemBtn.Parent = housePanel
	addCorner(hDemBtn, 7)
	hDemBtn.Activated:Connect(function()
		selectedHouseId = nil
		movingHouseItem = nil
		houseSubMode = "Demolish"
		activeMode = "House"
		sendEquipTool("Fist")
		setOpenPanel("None")
		showToast("Toca un mueble/pared de tu casa para quitarlo (100% reembolso)")
	end)

	local hPageLbl = Instance.new("TextLabel")
	hPageLbl.AnchorPoint = Vector2.new(1, 1)
	hPageLbl.Position = UDim2.new(1, -14, 1, -6)
	hPageLbl.Size = UDim2.new(0, 70, 0, 20)
	hPageLbl.BackgroundTransparency = 1
	hPageLbl.Font = Enum.Font.GothamBold
	hPageLbl.TextSize = 12
	hPageLbl.TextColor3 = C_WOOD_MUTED
	hPageLbl.TextXAlignment = Enum.TextXAlignment.Right
	hPageLbl.Parent = housePanel
	housePageLabel = hPageLbl

	-- === 8. MI MOCHILA / INVENTARIO (LIBRO DE 15 SLOTS FIJOS POR PÁGINA + INSPECTOR) ===
	local invModal = Instance.new("Frame")
	invModal.Name = "InventoryBookModal"
	invModal.AnchorPoint = Vector2.new(0.5, 0.5)
	invModal.Position = UDim2.new(0.5, 0, 0.48, 0)
	invModal.Size = UDim2.new(0, 680, 0, 390)
	invModal.BackgroundColor3 = C_CREAM
	invModal.Visible = false
	invModal.Parent = gui
	addCorner(invModal, 16)
	addStroke(invModal, C_WOOD, 3)
	panels.Inventory = invModal

	local invHead = Instance.new("Frame")
	invHead.Size = UDim2.new(1, 0, 0, 40)
	invHead.BackgroundColor3 = C_SAGE
	invHead.Parent = invModal
	addCorner(invHead, 14)

	local invTitle = Instance.new("TextLabel")
	invTitle.Position = UDim2.new(0, 16, 0, 0)
	invTitle.Size = UDim2.new(0, 220, 1, 0)
	invTitle.BackgroundTransparency = 1
	invTitle.Font = Enum.Font.GothamBold
	invTitle.TextSize = 16
	invTitle.TextColor3 = C_WHITE
	invTitle.TextXAlignment = Enum.TextXAlignment.Left
	invTitle.Text = "MI MOCHILA"
	invTitle.Parent = invHead

	local invCount = Instance.new("TextLabel")
	invCount.Position = UDim2.new(0, 220, 0, 0)
	invCount.Size = UDim2.new(0, 220, 1, 0)
	invCount.BackgroundTransparency = 1
	invCount.Font = Enum.Font.Gotham
	invCount.TextSize = 13
	invCount.TextColor3 = C_WHITE
	invCount.TextXAlignment = Enum.TextXAlignment.Left
	invCount.Parent = invHead
	invHeaderCountLabel = invCount

	local invClose = Instance.new("TextButton")
	invClose.AnchorPoint = Vector2.new(1, 0.5)
	invClose.Position = UDim2.new(1, -10, 0.5, 0)
	invClose.Size = UDim2.new(0, 74, 0, 28)
	invClose.BackgroundColor3 = C_CREAM
	invClose.Font = Enum.Font.GothamBold
	invClose.TextSize = 12
	invClose.TextColor3 = C_WOOD_DARK
	invClose.Text = "Cerrar X"
	invClose.Parent = invHead
	addCorner(invClose, 8)
	invClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	-- Página izquierda: Pestañas + Cuadrícula 3x5 (15 slots fijos) + Paginación
	local leftPage = Instance.new("Frame")
	leftPage.Position = UDim2.new(0, 12, 0, 48)
	leftPage.Size = UDim2.new(0, 412, 1, -58)
	leftPage.BackgroundTransparency = 1
	leftPage.Parent = invModal

	local iTabs = Instance.new("Frame")
	iTabs.Size = UDim2.new(1, 0, 0, 30)
	iTabs.BackgroundTransparency = 1
	iTabs.Parent = leftPage

	local iTabLayout = Instance.new("UIListLayout")
	iTabLayout.FillDirection = Enum.FillDirection.Horizontal
	iTabLayout.Padding = UDim.new(0, 5)
	iTabLayout.Parent = iTabs

	local invCategories = { "Materiales", "Cosechas", "Semillas", "Herramientas", "Especiales" }
	for _, cat in ipairs(invCategories) do
		local tb = Instance.new("TextButton")
		tb.Size = UDim2.new(0, 78, 0, 28)
		tb.BackgroundColor3 = C_SLOT
		tb.Font = Enum.Font.GothamBold
		tb.TextSize = 11
		tb.TextColor3 = C_WOOD_DARK
		tb.Text = cat
		tb.Parent = iTabs
		addCorner(tb, 8)
		tb.Activated:Connect(function()
			invCategory = cat
			invPage = 1
			selectedInvEntry = nil
			refreshInventoryModal()
		end)
		invTabButtons[cat] = tb
	end

	local gridFrame = Instance.new("Frame")
	gridFrame.Position = UDim2.new(0, 0, 0, 38)
	gridFrame.Size = UDim2.new(1, 0, 0, 248)
	gridFrame.BackgroundTransparency = 1
	gridFrame.Parent = leftPage

	local gridLayout = Instance.new("UIGridLayout")
	gridLayout.CellSize = UDim2.new(0, 76, 0, 76)
	gridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
	gridLayout.FillDirectionMaxCells = 5
	gridLayout.Parent = gridFrame

	for i = 1, 15 do
		local btn = Instance.new("TextButton")
		btn.Name = `InvSlot_{i}`
		btn.BackgroundColor3 = C_SLOT_EMPTY
		btn.Text = ""
		btn.Parent = gridFrame
		addCorner(btn, 10)
		local st = addStroke(btn, C_WOOD_MUTED, 1)

		local badge = Instance.new("TextLabel")
		badge.Position = UDim2.new(0.5, -16, 0, 6)
		badge.Size = UDim2.new(0, 32, 0, 26)
		badge.BackgroundColor3 = C_WOOD
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 11
		badge.TextColor3 = C_WHITE
		badge.Visible = false
		badge.Parent = btn
		addCorner(badge, 6)

		local nm = Instance.new("TextLabel")
		nm.Position = UDim2.new(0, 2, 0, 34)
		nm.Size = UDim2.new(1, -4, 0, 20)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.GothamBold
		nm.TextSize = 10
		nm.TextColor3 = C_WOOD_DARK
		nm.TextWrapped = true
		nm.Parent = btn

		local cnt = Instance.new("TextLabel")
		cnt.Position = UDim2.new(0, 2, 1, -18)
		cnt.Size = UDim2.new(1, -4, 0, 16)
		cnt.BackgroundTransparency = 1
		cnt.Font = Enum.Font.GothamBold
		cnt.TextSize = 10
		cnt.TextColor3 = C_WOOD_MUTED
		cnt.Parent = btn

		local slotIdx = i
		btn.Activated:Connect(function()
			local entries = buildInventoryList(invCategory)
			local slice = UIPagination.GetPageSlice(entries, invPage, 15)
			if slice[slotIdx] then
				selectedInvEntry = slice[slotIdx]
				refreshInventoryModal()
			end
		end)

		table.insert(invSlotRefs, {
			Button = btn,
			Badge = badge,
			Name = nm,
			Count = cnt,
			Stroke = st,
		})
	end

	-- Controles de página izquierda
	local iPrev = Instance.new("TextButton")
	iPrev.Position = UDim2.new(0, 0, 1, -30)
	iPrev.Size = UDim2.new(0, 74, 0, 28)
	iPrev.BackgroundColor3 = C_SLOT
	iPrev.Font = Enum.Font.GothamBold
	iPrev.TextSize = 12
	iPrev.TextColor3 = C_WOOD_DARK
	iPrev.Text = "< Ant."
	iPrev.Parent = leftPage
	addCorner(iPrev, 8)
	iPrev.Activated:Connect(function()
		invPage -= 1
		refreshInventoryModal()
	end)

	local iNext = Instance.new("TextButton")
	iNext.AnchorPoint = Vector2.new(1, 1)
	iNext.Position = UDim2.new(1, 0, 1, -2)
	iNext.Size = UDim2.new(0, 74, 0, 28)
	iNext.BackgroundColor3 = C_SLOT
	iNext.Font = Enum.Font.GothamBold
	iNext.TextSize = 12
	iNext.TextColor3 = C_WOOD_DARK
	iNext.Text = "Sig. >"
	iNext.Parent = leftPage
	addCorner(iNext, 8)
	iNext.Activated:Connect(function()
		invPage += 1
		refreshInventoryModal()
	end)

	local iPageLbl = Instance.new("TextLabel")
	iPageLbl.AnchorPoint = Vector2.new(0.5, 1)
	iPageLbl.Position = UDim2.new(0.5, 0, 1, -2)
	iPageLbl.Size = UDim2.new(0, 140, 0, 28)
	iPageLbl.BackgroundTransparency = 1
	iPageLbl.Font = Enum.Font.GothamBold
	iPageLbl.TextSize = 12
	iPageLbl.TextColor3 = C_WOOD_MUTED
	iPageLbl.Parent = leftPage
	invPageLabel = iPageLbl

	-- Página derecha: Inspector de detalle
	local rightPage = Instance.new("Frame")
	rightPage.AnchorPoint = Vector2.new(1, 0)
	rightPage.Position = UDim2.new(1, -12, 0, 48)
	rightPage.Size = UDim2.new(0, 232, 1, -58)
	rightPage.BackgroundColor3 = C_SLOT
	rightPage.Parent = invModal
	addCorner(rightPage, 12)
	addStroke(rightPage, C_WOOD, 1.5)

	local dTitle = Instance.new("TextLabel")
	dTitle.Position = UDim2.new(0, 10, 0, 12)
	dTitle.Size = UDim2.new(1, -20, 0, 28)
	dTitle.BackgroundTransparency = 1
	dTitle.Font = Enum.Font.GothamBold
	dTitle.TextSize = 16
	dTitle.TextColor3 = C_WOOD_DARK
	dTitle.Parent = rightPage
	invDetailTitle = dTitle

	local dBadge = Instance.new("TextLabel")
	dBadge.AnchorPoint = Vector2.new(0.5, 0)
	dBadge.Position = UDim2.new(0.5, 0, 0, 48)
	dBadge.Size = UDim2.new(0, 68, 0, 68)
	dBadge.BackgroundColor3 = C_WOOD
	dBadge.Font = Enum.Font.GothamBold
	dBadge.TextSize = 24
	dBadge.TextColor3 = C_WHITE
	dBadge.Visible = false
	dBadge.Parent = rightPage
	addCorner(dBadge, 14)
	invDetailBadge = dBadge

	local dSub = Instance.new("TextLabel")
	dSub.Position = UDim2.new(0, 10, 0, 124)
	dSub.Size = UDim2.new(1, -20, 0, 22)
	dSub.BackgroundTransparency = 1
	dSub.Font = Enum.Font.GothamBold
	dSub.TextSize = 12
	dSub.TextColor3 = C_WOOD_MUTED
	dSub.Parent = rightPage
	invDetailSub = dSub

	local dDesc = Instance.new("TextLabel")
	dDesc.Position = UDim2.new(0, 12, 0, 152)
	dDesc.Size = UDim2.new(1, -24, 0, 86)
	dDesc.BackgroundTransparency = 1
	dDesc.Font = Enum.Font.Gotham
	dDesc.TextSize = 12
	dDesc.TextColor3 = C_WOOD_DARK
	dDesc.TextWrapped = true
	dDesc.TextYAlignment = Enum.TextYAlignment.Top
	dDesc.Parent = rightPage
	invDetailDesc = dDesc

	local dVal = Instance.new("TextLabel")
	dVal.Position = UDim2.new(0, 12, 1, -78)
	dVal.Size = UDim2.new(1, -24, 0, 22)
	dVal.BackgroundTransparency = 1
	dVal.Font = Enum.Font.GothamBold
	dVal.TextSize = 13
	dVal.TextColor3 = C_WOOD_DARK
	dVal.Parent = rightPage
	invDetailValue = dVal

	local dBtn = Instance.new("TextButton")
	dBtn.AnchorPoint = Vector2.new(0.5, 1)
	dBtn.Position = UDim2.new(0.5, 0, 1, -14)
	dBtn.Size = UDim2.new(1, -28, 0, 38)
	dBtn.BackgroundColor3 = C_SAGE
	dBtn.Font = Enum.Font.GothamBold
	dBtn.TextSize = 14
	dBtn.TextColor3 = C_WHITE
	dBtn.Text = "Equipar"
	dBtn.Visible = false
	dBtn.Parent = rightPage
	addCorner(dBtn, 10)
	dBtn.Activated:Connect(function()
		local e = selectedInvEntry
		if not e then
			return
		end
		if e.EquipAction == "Tool" then
			activeMode = "Tool"
			selectedSeedId = nil
			sendEquipTool(e.Id)
			setOpenPanel("None")
		elseif e.EquipAction == "Seed" then
			activeMode = "Seed"
			selectedSeedId = e.Id
			lastSeedId = e.Id
			sendEquipTool("Fist")
			setOpenPanel("None")
		end
	end)
	invDetailActionBtn = dBtn

	-- === 9. MODAL DE TIENDAS DEL PUEBLO (Mercado, Vivero y Ferretería V1) ===
	local shopModal = Instance.new("Frame")
	shopModal.Name = "ShopModal"
	shopModal.AnchorPoint = Vector2.new(0.5, 0.5)
	shopModal.Position = UDim2.fromScale(0.5, 0.48)
	shopModal.Size = UDim2.new(0, 560, 0, 390)
	shopModal.BackgroundColor3 = C_CREAM
	shopModal.Visible = false
	shopModal.Parent = gui
	addCorner(shopModal, 16)
	addStroke(shopModal, C_WOOD, 3)
	panels.Shop = shopModal

	local shTitle = Instance.new("TextLabel")
	shTitle.Position = UDim2.new(0, 16, 0, 10)
	shTitle.Size = UDim2.new(1, -60, 0, 28)
	shTitle.BackgroundTransparency = 1
	shTitle.Font = Enum.Font.GothamBold
	shTitle.TextSize = 18
	shTitle.TextColor3 = C_WOOD_DARK
	shTitle.TextXAlignment = Enum.TextXAlignment.Left
	shTitle.Text = "Comercio"
	shTitle.Parent = shopModal
	shopTitleLabel = shTitle

	local shSub = Instance.new("TextLabel")
	shSub.Position = UDim2.new(0, 16, 0, 38)
	shSub.Size = UDim2.new(1, -32, 0, 20)
	shSub.BackgroundTransparency = 1
	shSub.Font = Enum.Font.GothamBold
	shSub.TextSize = 12
	shSub.TextColor3 = C_WOOD_MUTED
	shSub.TextXAlignment = Enum.TextXAlignment.Left
	shSub.Parent = shopModal
	shopSubLabel = shSub

	local shClose = Instance.new("TextButton")
	shClose.AnchorPoint = Vector2.new(1, 0)
	shClose.Position = UDim2.new(1, -12, 0, 10)
	shClose.Size = UDim2.new(0, 30, 0, 30)
	shClose.BackgroundColor3 = C_RED
	shClose.Font = Enum.Font.GothamBold
	shClose.TextSize = 14
	shClose.TextColor3 = C_WHITE
	shClose.Text = "X"
	shClose.Parent = shopModal
	addCorner(shClose, 8)
	shClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local shScroll = Instance.new("ScrollingFrame")
	shScroll.Position = UDim2.new(0, 14, 0, 64)
	shScroll.Size = UDim2.new(1, -28, 1, -122)
	shScroll.BackgroundTransparency = 1
	shScroll.BorderSizePixel = 0
	shScroll.ScrollBarThickness = 6
	shScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	shScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	shScroll.Parent = shopModal
	shopListFrame = shScroll

	local shLayout = Instance.new("UIListLayout")
	shLayout.Padding = UDim.new(0, 6)
	shLayout.Parent = shScroll

	local shFooter = Instance.new("TextButton")
	shFooter.AnchorPoint = Vector2.new(0.5, 1)
	shFooter.Position = UDim2.new(0.5, 0, 1, -12)
	shFooter.Size = UDim2.new(1, -28, 0, 38)
	shFooter.BackgroundColor3 = C_SAGE
	shFooter.Font = Enum.Font.GothamBold
	shFooter.TextSize = 14
	shFooter.TextColor3 = C_WHITE
	shFooter.Text = "Vender toda la carga"
	shFooter.Visible = false
	shFooter.Parent = shopModal
	addCorner(shFooter, 10)
	shFooter.Activated:Connect(function()
		Net.Get("SellProduce"):FireServer(nil)
	end)
	shopFooterBtn = shFooter

	-- === 10. MODAL DE TRANSPORTE / CARGA DE COSECHAS V1 ===
	local cargoModal = Instance.new("Frame")
	cargoModal.Name = "CargoModal"
	cargoModal.AnchorPoint = Vector2.new(0.5, 0.5)
	cargoModal.Position = UDim2.fromScale(0.5, 0.48)
	cargoModal.Size = UDim2.new(0, 440, 0, 320)
	cargoModal.BackgroundColor3 = C_CREAM
	cargoModal.Visible = false
	cargoModal.Parent = gui
	addCorner(cargoModal, 16)
	addStroke(cargoModal, C_WOOD, 2.5)
	panels.Cargo = cargoModal

	local cgTitle = Instance.new("TextLabel")
	cgTitle.Position = UDim2.new(0, 16, 0, 12)
	cgTitle.Size = UDim2.new(1, -56, 0, 26)
	cgTitle.BackgroundTransparency = 1
	cgTitle.Font = Enum.Font.GothamBold
	cgTitle.TextSize = 16
	cgTitle.TextColor3 = C_WOOD_DARK
	cgTitle.TextXAlignment = Enum.TextXAlignment.Left
	cgTitle.Parent = cargoModal
	cargoTitleLabel = cgTitle

	local cgClose = Instance.new("TextButton")
	cgClose.AnchorPoint = Vector2.new(1, 0)
	cgClose.Position = UDim2.new(1, -10, 0, 10)
	cgClose.Size = UDim2.new(0, 28, 0, 28)
	cgClose.BackgroundColor3 = C_RED
	cgClose.Font = Enum.Font.GothamBold
	cgClose.TextSize = 13
	cgClose.TextColor3 = C_WHITE
	cgClose.Text = "X"
	cgClose.Parent = cargoModal
	addCorner(cgClose, 7)
	cgClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	local cgScroll = Instance.new("ScrollingFrame")
	cgScroll.Position = UDim2.new(0, 14, 0, 46)
	cgScroll.Size = UDim2.new(1, -28, 1, -104)
	cgScroll.BackgroundTransparency = 1
	cgScroll.BorderSizePixel = 0
	cgScroll.ScrollBarThickness = 6
	cgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cgScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	cgScroll.Parent = cargoModal
	cargoListFrame = cgScroll

	local cgLayout = Instance.new("UIListLayout")
	cgLayout.Padding = UDim.new(0, 6)
	cgLayout.Parent = cgScroll

	local cgLoad = Instance.new("TextButton")
	cgLoad.AnchorPoint = Vector2.new(0, 1)
	cgLoad.Position = UDim2.new(0, 14, 1, -12)
	cgLoad.Size = UDim2.new(0.48, -16, 0, 36)
	cgLoad.BackgroundColor3 = C_SAGE
	cgLoad.Font = Enum.Font.GothamBold
	cgLoad.TextSize = 12
	cgLoad.TextColor3 = C_WHITE
	cgLoad.Text = "Cargar desde granja"
	cgLoad.Parent = cargoModal
	addCorner(cgLoad, 9)
	cgLoad.Activated:Connect(function()
		Net.Get("ManageCargo"):FireServer("LoadAll")
	end)
	cargoLoadBtn = cgLoad

	local cgUnload = Instance.new("TextButton")
	cgUnload.AnchorPoint = Vector2.new(1, 1)
	cgUnload.Position = UDim2.new(1, -14, 1, -12)
	cgUnload.Size = UDim2.new(0.48, -16, 0, 36)
	cgUnload.BackgroundColor3 = C_SLOT
	cgUnload.Font = Enum.Font.GothamBold
	cgUnload.TextSize = 12
	cgUnload.TextColor3 = C_WOOD_DARK
	cgUnload.Text = "Descargar a granja"
	cgUnload.Parent = cargoModal
	addCorner(cgUnload, 9)
	addStroke(cgUnload, C_WOOD, 1.5)
	cgUnload.Activated:Connect(function()
		Net.Get("ManageCargo"):FireServer("UnloadAll")
	end)
	cargoUnloadBtn = cgUnload

	-- === 11. MENÚ LATERAL DERECHO — ZONA DE CARGA (MesaCarga_1: depositar con filtros por Tienda y Precio) ===
	local loadPanel = Instance.new("Frame")
	loadPanel.Name = "LoadingTableSidePanel"
	loadPanel.AnchorPoint = Vector2.new(1, 0.5)
	loadPanel.Position = UDim2.new(1, -16, 0.52, 0)
	loadPanel.Size = UDim2.new(0, 326, 0, 424)
	loadPanel.BackgroundColor3 = C_CREAM
	loadPanel.Visible = false
	loadPanel.Parent = gui
	addCorner(loadPanel, 14)
	addStroke(loadPanel, C_WOOD, 2.5)
	panels.LoadingTable = loadPanel

	local ltTitle = Instance.new("TextLabel")
	ltTitle.Position = UDim2.new(0, 14, 0, 10)
	ltTitle.Size = UDim2.new(1, -50, 0, 24)
	ltTitle.BackgroundTransparency = 1
	ltTitle.Font = Enum.Font.GothamBold
	ltTitle.TextSize = 16
	ltTitle.TextColor3 = C_WOOD_DARK
	ltTitle.TextXAlignment = Enum.TextXAlignment.Left
	ltTitle.Text = "Canasta (0/12)"
	ltTitle.Parent = loadPanel
	loadingTitleLabel = ltTitle

	local ltClose = Instance.new("TextButton")
	ltClose.AnchorPoint = Vector2.new(1, 0)
	ltClose.Position = UDim2.new(1, -10, 0, 8)
	ltClose.Size = UDim2.new(0, 26, 0, 26)
	ltClose.BackgroundColor3 = C_RED
	ltClose.Font = Enum.Font.GothamBold
	ltClose.TextSize = 12
	ltClose.TextColor3 = C_WHITE
	ltClose.Text = "X"
	ltClose.Parent = loadPanel
	addCorner(ltClose, 7)
	ltClose.Activated:Connect(function()
		setOpenPanel("None")
	end)

	-- Fila de filtros por Tienda + Orden por Precio
	local filterRow = Instance.new("Frame")
	filterRow.Position = UDim2.new(0, 10, 0, 40)
	filterRow.Size = UDim2.new(1, -20, 0, 28)
	filterRow.BackgroundTransparency = 1
	filterRow.Parent = loadPanel

	local flLayout = Instance.new("UIListLayout")
	flLayout.FillDirection = Enum.FillDirection.Horizontal
	flLayout.Padding = UDim.new(0, 5)
	flLayout.Parent = filterRow

	for _, fSpec in ipairs({
		{ Id = "All", Label = "Todas", W = 56 },
		{ Id = "Market", Label = "Mercado", W = 68 },
		{ Id = "Restaurant", Label = "Restaur.", W = 70 },
	}) do
		local fb = Instance.new("TextButton")
		fb.Size = UDim2.new(0, fSpec.W, 0, 26)
		fb.BackgroundColor3 = C_SLOT
		fb.Font = Enum.Font.GothamBold
		fb.TextSize = 11
		fb.TextColor3 = C_WOOD_DARK
		fb.Text = fSpec.Label
		fb.Parent = filterRow
		addCorner(fb, 7)
		addStroke(fb, C_WOOD, 1)
		fb.Activated:Connect(function()
			loadShopFilter = fSpec.Id
			refreshLoadingTablePanel()
		end)
		loadingShopFilterBtns[fSpec.Id] = fb
	end

	local sortBtn = Instance.new("TextButton")
	sortBtn.Size = UDim2.new(0, 86, 0, 26)
	sortBtn.BackgroundColor3 = C_GOLD
	sortBtn.Font = Enum.Font.GothamBold
	sortBtn.TextSize = 11
	sortBtn.TextColor3 = C_WOOD_DARK
	sortBtn.Text = "Precio ↓"
	sortBtn.Parent = filterRow
	addCorner(sortBtn, 7)
	sortBtn.Activated:Connect(function()
		loadPriceSort = if loadPriceSort == "PriceDesc" then "PriceAsc" else "PriceDesc"
		refreshLoadingTablePanel()
	end)
	loadingPriceSortBtn = sortBtn

	local ltHint = Instance.new("TextLabel")
	ltHint.Position = UDim2.new(0, 12, 0, 70)
	ltHint.Size = UDim2.new(1, -24, 0, 16)
	ltHint.BackgroundTransparency = 1
	ltHint.Font = Enum.Font.Gotham
	ltHint.TextSize = 11
	ltHint.TextColor3 = C_WOOD_MUTED
	ltHint.TextXAlignment = Enum.TextXAlignment.Left
	ltHint.Text = "Clic en un producto para depositarlo en la canasta:"
	ltHint.Parent = loadPanel

	local ltScroll = Instance.new("ScrollingFrame")
	ltScroll.Position = UDim2.new(0, 10, 0, 90)
	ltScroll.Size = UDim2.new(1, -20, 1, -148)
	ltScroll.BackgroundTransparency = 1
	ltScroll.BorderSizePixel = 0
	ltScroll.ScrollBarThickness = 5
	ltScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ltScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	ltScroll.Parent = loadPanel
	loadingListFrame = ltScroll

	local ltLayout = Instance.new("UIListLayout")
	ltLayout.Padding = UDim.new(0, 6)
	ltLayout.Parent = ltScroll

	local ltEmptyBtn = Instance.new("TextButton")
	ltEmptyBtn.AnchorPoint = Vector2.new(0, 1)
	ltEmptyBtn.Position = UDim2.new(0, 12, 1, -12)
	ltEmptyBtn.Size = UDim2.new(0, 92, 0, 36)
	ltEmptyBtn.BackgroundColor3 = C_SLOT
	ltEmptyBtn.Font = Enum.Font.GothamBold
	ltEmptyBtn.TextSize = 12
	ltEmptyBtn.TextColor3 = C_WOOD_DARK
	ltEmptyBtn.Text = "Vaciar"
	ltEmptyBtn.Parent = loadPanel
	addCorner(ltEmptyBtn, 9)
	addStroke(ltEmptyBtn, C_WOOD, 1.5)
	ltEmptyBtn.Activated:Connect(function()
		Net.Get("ManageCargo"):FireServer("UnloadAll")
	end)

	local ltPickBtn = Instance.new("TextButton")
	ltPickBtn.AnchorPoint = Vector2.new(1, 1)
	ltPickBtn.Position = UDim2.new(1, -12, 1, -12)
	ltPickBtn.Size = UDim2.new(1, -122, 0, 36)
	ltPickBtn.BackgroundColor3 = C_SAGE
	ltPickBtn.Font = Enum.Font.GothamBold
	ltPickBtn.TextSize = 13
	ltPickBtn.TextColor3 = C_WHITE
	ltPickBtn.Text = "Llevar en mano"
	ltPickBtn.Parent = loadPanel
	addCorner(ltPickBtn, 9)
	ltPickBtn.Activated:Connect(function()
		Net.Get("PickupBasket"):FireServer()
		setOpenPanel("None")
	end)
	loadingPickupBtn = ltPickBtn
end

----------------------------------------------------------------
-- API pública para FarmController & InteractionController
----------------------------------------------------------------
function UIController:GetActiveMode(): UIMode
	return activeMode
end

function UIController:GetEquippedTool(): string
	return equippedTool
end

function UIController:GetSelectedSeed(): string?
	return if activeMode == "Seed" then selectedSeedId else nil
end

function UIController:ClearSelectedSeed()
	if selectedSeedId ~= nil then
		selectedSeedId = nil
		refreshAll()
	end
end

function UIController:IsModalOpen(): boolean
	return openPanel ~= "None"
end

function UIController:IsCarryingCargo(): boolean
	return profileState.CarryingCargo == true
end

function UIController:GetSelectedBuildId(): string?
	return if activeMode == "Build" and buildSubMode == "Place" then selectedBuildId else nil
end

function UIController:GetBuildSubMode(): BuildSubMode
	return buildSubMode
end

function UIController:GetBuildRotationDeg(): number
	return buildRotationDeg
end

function UIController:GetMovingStructure(): Model?
	if
		activeMode == "Build"
		and buildSubMode == "Move"
		and movingStructure
		and movingStructure.Parent
	then
		return movingStructure
	end
	return nil
end

function UIController:SetMovingStructure(model: Model?)
	movingStructure = model
	if model then
		local rotAttr = model:GetAttribute("RotDeg")
		if typeof(rotAttr) == "number" then
			buildRotationDeg = rotAttr % 360
		end
	end
	refreshAll()
end

function UIController:RotateBuild90()
	if activeMode == "Build" or activeMode == "House" then
		buildRotationDeg = (buildRotationDeg + 90) % 360
		refreshActivePill()
	end
end

function UIController:GetSelectedHouseItemId(): string?
	return if activeMode == "House" and houseSubMode == "Place" then selectedHouseId else nil
end

function UIController:GetHouseSubMode(): BuildSubMode
	return houseSubMode
end

function UIController:GetHouseFloorLevel(): number
	return houseFloorLevel
end

function UIController:StepHouseFloorLevel(delta: number)
	if activeMode ~= "House" then
		return
	end
	local nextLv = math.clamp(houseFloorLevel + delta, 1, HouseCatalogConfig.MaxFloorLevel)
	if nextLv ~= houseFloorLevel then
		houseFloorLevel = nextLv
		syncHouseRoofVisibility()
		refreshActivePill()
		showToast(`Editando Planta {houseFloorLevel}/{HouseCatalogConfig.MaxFloorLevel}`)
	end
end

function UIController:GetMovingHouseItem(): Model?
	if
		activeMode == "House"
		and houseSubMode == "Move"
		and movingHouseItem
		and movingHouseItem.Parent
	then
		return movingHouseItem
	end
	return nil
end

function UIController:SetMovingHouseItem(model: Model?)
	movingHouseItem = model
	if model then
		local rotAttr = model:GetAttribute("RotDeg")
		if typeof(rotAttr) == "number" then
			buildRotationDeg = rotAttr % 360
		end
	end
	refreshAll()
end

function UIController:KnitStart()
	-- Ocultar hotbar gris por defecto de Roblox para usar nuestro dock contextual limpio
	local okCore, errCore = pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	if not okCore then
		warn(`[MyLittleFarm][UIController] Could not hide default Backpack: {tostring(errCore)}`)
	end

	local ok, err = pcall(buildUI)
	if not ok then
		warn(`[MyLittleFarm][UIController] UI init failed: {tostring(err)}`)
	end
	refreshAll()

	Net.Get("ProfileUpdated").OnClientEvent:Connect(function(profile)
		if typeof(profile) ~= "table" then
			return
		end
		profileState = profile
		if typeof(profile.EquippedTool) == "string" then
			equippedTool = profile.EquippedTool
		end
		if profile.CarryingCargo == true then
			activeMode = "Hand"
			selectedSeedId = nil
			selectedBuildId = nil
			if
				openPanel == "Tools"
				or openPanel == "Seeds"
				or openPanel == "Build"
				or openPanel == "House"
				or openPanel == "LoadingTable"
			then
				setOpenPanel("None")
			end
		end
		-- Si se agotó la semilla seleccionada, avisar brevemente
		if selectedSeedId and typeof(profile.Seeds) == "table" then
			if (profile.Seeds[selectedSeedId] or 0) <= 0 then
				local def = CropConfig.Crops[selectedSeedId]
				local name = if def then def.DisplayName else selectedSeedId
				showToast(`Se agotaron tus semillas de {name}`)
				selectedSeedId = nil
			end
		end
		refreshAll()
	end)

	Net.Get("ResourceFeedback").OnClientEvent:Connect(function(payload)
		if typeof(payload) == "table" and typeof(payload.Message) == "string" then
			showToast(payload.Message)
		end
	end)

	Net.Get("OpenShop").OnClientEvent:Connect(function(shopId)
		if typeof(shopId) == "string" then
			activeShopId = shopId
			setOpenPanel("Shop")
		end
	end)

	Net.Get("OpenLoadingTable").OnClientEvent:Connect(function()
		setOpenPanel("LoadingTable")
	end)

	-- Mantener visibilidad de plantas/techos sincronizada cuando el servidor crea nuevas piezas de casa
	local function watchHouseFolder(folder: Instance)
		folder.ChildAdded:Connect(function()
			task.defer(syncHouseRoofVisibility)
		end)
		syncHouseRoofVisibility()
	end
	local existingHouseFolder = Workspace:FindFirstChild("Parcela_Casa_Interior")
	if existingHouseFolder then
		watchHouseFolder(existingHouseFolder)
	else
		Workspace.ChildAdded:Connect(function(child: Instance)
			if child.Name == "Parcela_Casa_Interior" then
				watchHouseFolder(child)
			end
		end)
	end

	-- Tecla R en PC para rotar 90° y PageUp/PageDown (o [ / ]) para cambiar planta en Casa
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or openPanel ~= "None" then
			return
		end
		if input.KeyCode == Enum.KeyCode.R and (activeMode == "Build" or activeMode == "House") then
			self:RotateBuild90()
		elseif
			activeMode == "House"
			and (input.KeyCode == Enum.KeyCode.PageUp or input.KeyCode == Enum.KeyCode.RightBracket)
		then
			self:StepHouseFloorLevel(1)
		elseif
			activeMode == "House"
			and (
				input.KeyCode == Enum.KeyCode.PageDown
				or input.KeyCode == Enum.KeyCode.LeftBracket
			)
		then
			self:StepHouseFloorLevel(-1)
		end
	end)
end

return UIController

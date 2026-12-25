--!strict
-- Lado del jugador de los habitantes: cuadro de diálogo, burbujas y miradas.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))
local QuestMath = require(Shared:WaitForChild("Core"):WaitForChild("QuestMath"))
local DialoguePanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("DialoguePanel"))

local NPCController = Knit.CreateController({
	Name = "NPCController",
})

local LOOK_WEIGHT = 0.65

local gazes: { [Model]: IKControl } = {}
local cameraTween: Tween? = nil
local NOTE_CLOSE = "NoteClose"
local panel: any
local noteOpen = false

-- Plano de tres cuartos del personaje por el hombro del jugador; si algo tapa, se queda la cámara normal.
local function frameConversation(id: string)
	local folder = Workspace:FindFirstChild("HabitantesNPC")
	local model = if folder then folder:FindFirstChild(`NPC_{id}`) else nil
	local head = if model then model:FindFirstChild("Head") else nil
	local root = if model then model:FindFirstChild("HumanoidRootPart") else nil
	local char = Players.LocalPlayer.Character
	local own = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local camera = Workspace.CurrentCamera
	if
		not (model and head and head:IsA("BasePart") and root and root:IsA("BasePart"))
		or not (own and own:IsA("BasePart"))
		or camera.CameraType ~= Enum.CameraType.Custom
	then
		return
	end
	local delta = own.Position - root.Position
	local flat = Vector3.new(delta.X, 0, delta.Z)
	local front = if flat.Magnitude < 0.5 or model:GetAttribute("Sentado")
		then root.CFrame.LookVector
		else flat.Unit
	local side = front:Cross(Vector3.yAxis)

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder, char } :: { Instance }
	for _, sign in ipairs({ 1, -1 }) do
		local eye = head.Position + front * 7 + side * (3.4 * sign) + Vector3.new(0, 0.6, 0)
		if not Workspace:Raycast(head.Position, (eye - head.Position) * 1.1, params) then
			camera.CameraType = Enum.CameraType.Scriptable
			local tween = TweenService:Create(
				camera,
				TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = CFrame.lookAt(eye, head.Position - Vector3.new(0, 1.5, 0)) }
			)
			cameraTween = tween
			tween:Play()
			return
		end
	end
end

local function releaseCamera()
	local tween = cameraTween
	if tween then
		tween:Cancel()
		cameraTween = nil
		Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
end

local function setConversation(active: boolean)
	ProximityPromptService.Enabled = not active
	GuiService.TouchControlsEnabled = not active
	local hud = Players.LocalPlayer.PlayerGui:FindFirstChild("MyLittleFarmHud")
	if hud and hud:IsA("ScreenGui") then
		hud.Enabled = not active
	end
end

local function ensureGaze(model: Model): IKControl?
	local existing = gazes[model]
	if existing then
		return existing
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local head = model:FindFirstChild("Head")
	local neckRoot = model:FindFirstChild("UpperTorso")
	if not humanoid or not head or not neckRoot then
		return nil
	end
	local ik = Instance.new("IKControl")
	ik.Name = "Mirada"
	ik.Type = Enum.IKControlType.LookAt
	ik.ChainRoot = neckRoot
	ik.EndEffector = head
	ik.SmoothTime = 0.2
	ik.Weight = 0
	ik.Parent = humanoid
	gazes[model] = ik
	return ik
end

-- Quien está cerca y de frente sigue al jugador con la cabeza.
local function updateGazes(dt: number)
	local folder = Workspace:FindFirstChild("HabitantesNPC")
	local char = Players.LocalPlayer.Character
	local target = if char then char:FindFirstChild("Head") else nil
	if not folder then
		return
	end
	for _, model in ipairs(folder:GetChildren()) do
		local root = model:FindFirstChild("HumanoidRootPart")
		if model:IsA("Model") and root and root:IsA("BasePart") then
			local goal = 0
			if target and target:IsA("BasePart") then
				local delta = target.Position - root.Position
				if
					delta.Magnitude < NPCConfig.GreetDistance
					and delta.Unit:Dot(root.CFrame.LookVector) > 0.25
				then
					goal = LOOK_WEIGHT
				end
			end
			if goal > 0 or gazes[model] then
				local ik = ensureGaze(model)
				if ik then
					if goal > 0 then
						ik.Target = target
					end
					ik.Weight += (goal - ik.Weight) * math.min(1, dt * 5)
				end
			end
		end
	end
	for model in pairs(gazes) do
		if not model:IsDescendantOf(Workspace) then
			gazes[model] = nil
		end
	end
end

-- Con varios avisos juntos solo saldría el más cercano. Junto a alguien con quien toca hablar por una
-- misión se callan los demás habitantes, y junto a cualquiera se calla el aviso de su tienda (él ya
-- ofrece comprar).
local muted: { [ProximityPrompt]: number } = {}
local function updatePrompts()
	local folder = Workspace:FindFirstChild("HabitantesNPC")
	local char = Players.LocalPlayer.Character
	local own = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not folder or not own or not own:IsA("BasePart") then
		return
	end
	local quests = Knit.GetController("QuestController")
	local near: { [ProximityPrompt]: boolean } = {} -- al alcance; true si es de una misión
	local canTalk, expected = false, false
	for _, model in ipairs(folder:GetChildren()) do
		local root = model:FindFirstChild("HumanoidRootPart")
		local prompt = if root then root:FindFirstChild("HablarPrompt") else nil
		if root and root:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt") then
			local reach = muted[prompt] or prompt.MaxActivationDistance
			if prompt.Enabled and (root.Position - own.Position).Magnitude <= reach then
				local isExpected = quests:IsExpectedBy(string.sub(model.Name, 5))
				near[prompt] = isExpected
				canTalk = true
				expected = expected or isExpected
			end
		end
	end
	for prompt, reach in pairs(muted) do
		if not expected or near[prompt] ~= false then
			prompt.MaxActivationDistance = reach
			muted[prompt] = nil
		end
	end
	if expected then
		for prompt, isExpected in pairs(near) do
			if not isExpected and not muted[prompt] then
				muted[prompt] = prompt.MaxActivationDistance
				prompt.MaxActivationDistance = 0
			end
		end
	end

	local town = Workspace:FindFirstChild("Pueblo_Central")
	local shops = if town then town:FindFirstChild("Tiendas") else nil
	for _, shop in ipairs(if shops then shops:GetChildren() else {}) do
		local prompt = shop:FindFirstChild("ShopPrompt", true)
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Enabled = not canTalk
		end
	end
end

-- Texto de algo que el jugador mira (una pista). Usa el mismo cuadro, sin servidor.
function NPCController:ShowNote(title: string, pages: { string })
	if panel and not panel.Gui.Enabled then
		noteOpen = true
		setConversation(true)
		panel:Show({ title }, pages, { { Id = NOTE_CLOSE, Label = "Cerrar" } })
	end
end

function NPCController:IsNoteOpen(): boolean
	return noteOpen
end

function NPCController:KnitStart()
	panel = DialoguePanel.new(function(id: string)
		if id == NOTE_CLOSE then
			noteOpen = false
			panel:Hide()
			setConversation(false)
			return
		end
		Net.Get("NPCChoice"):FireServer(id)
	end)

	Net.Get("NPCDialogue").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		if payload.Close then
			panel:Hide()
			setConversation(false)
			releaseCamera()
		else
			noteOpen = false
			setConversation(true)
			if not cameraTween then
				frameConversation(payload.NPCId)
			end
			-- En una escena puede intervenir alguien más
			local texts: { string }, names: { string } = {}, {}
			for index, page in ipairs(payload.Pages) do
				local speaker, text = QuestMath.SplitPage(page)
				local def = if speaker then NPCConfig.Get(speaker) else nil
				texts[index] = text
				names[index] = if def then def.DisplayName else payload.Name
			end
			panel:Show(names, texts, payload.Options, payload.IsScene)
		end
	end)

	Net.Get("NPCSpeak").OnClientEvent:Connect(function(model: any, text: any)
		if typeof(model) == "Instance" and typeof(text) == "string" then
			local head = model:FindFirstChild("Head")
			if head then
				TextChatService:DisplayBubble(head, text)
			end
		end
	end)

	RunService.RenderStepped:Connect(updateGazes)
	task.spawn(function()
		while true do
			updatePrompts()
			task.wait(0.25)
		end
	end)
end

return NPCController

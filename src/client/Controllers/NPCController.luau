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
local DialoguePanel = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("DialoguePanel"))

local NPCController = Knit.CreateController({
	Name = "NPCController",
})

local LOOK_WEIGHT = 0.65

local gazes: { [Model]: IKControl } = {}
local cameraTween: Tween? = nil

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

function NPCController:KnitStart()
	local panel = DialoguePanel.new(function(id: string)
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
			setConversation(true)
			if not cameraTween then
				frameConversation(payload.NPCId)
			end
			panel:Show(payload.Name, payload.Pages, payload.Options, payload.IsScene)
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
end

return NPCController

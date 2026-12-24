--!strict
-- Cámara del editor de la casa: sube y encuadra la casa, con cuatro esquinas y vista desde arriba.
-- PC: clic derecho gira, rueda acerca, WASD desplaza, Q/E cambian de esquina.
-- Táctil: un dedo desplaza, dos dedos acercan y giran. El personaje se queda quieto mientras tanto.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local HouseCatalogConfig = require(Shared:WaitForChild("Config"):WaitForChild("HouseCatalogConfig"))
local HouseMath = require(Shared:WaitForChild("Core"):WaitForChild("HouseMath"))

local BIND_NAME = "HouseEditorCamera"
local FIELD_OF_VIEW = 50
local CORNER_PITCH = 48
local TOP_PITCH = 86
local TOP_LIMIT = 74 -- a partir de aquí se considera vista desde arriba
local MIN_PITCH = 18
local MIN_DISTANCE = 22
local MAX_DISTANCE = 190
local PAN_SPEED = 0.9 -- distancias de cámara por segundo
local SMOOTH = 12
local SCREEN_LIFT = 0.07 -- sube la casa en pantalla para que la barra no la tape

type Rig = { X: number, Y: number, Z: number, Yaw: number, Pitch: number, Distance: number }

local HouseCameraController = Knit.CreateController({
	Name = "HouseCameraController",
})

local active = false
local target: Rig = { X = 0, Y = 0, Z = 0, Yaw = 225, Pitch = CORNER_PITCH, Distance = 80 }
local shown: Rig = table.clone(target)
local previousFov = 70
local lastMouse: Vector2? = nil -- con clic derecho pulsado, última posición del ratón
local frozenRoot: BasePart? = nil
local touches: { [InputObject]: Vector2 } = {}

-- Ancla al personaje solo en este cliente: ni las teclas de la cámara ni quitar un piso lo mueven.
local function setFrozen(frozen: boolean)
	if frozen then
		local char = Players.LocalPlayer.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if root and root:IsA("BasePart") then
			frozenRoot = root
			root.Anchored = true
		end
	elseif frozenRoot then
		frozenRoot.Anchored = false
		frozenRoot = nil
	end
	-- Sin joystick en pantalla, los dedos quedan libres para la cámara
	GuiService.TouchControlsEnabled = not frozen
end

local function toCFrame(rig: Rig): CFrame
	return CFrame.new(rig.X, rig.Y, rig.Z)
		* CFrame.Angles(0, math.rad(rig.Yaw), 0)
		* CFrame.Angles(-math.rad(rig.Pitch), 0, 0)
		* CFrame.new(0, -rig.Distance * SCREEN_LIFT, rig.Distance)
end

local function clampTarget()
	local b = HouseCatalogConfig.ZoneBounds
	target.X = math.clamp(target.X, b.MinX, b.MaxX)
	target.Z = math.clamp(target.Z, b.MinZ, b.MaxZ)
	target.Pitch = math.clamp(target.Pitch, MIN_PITCH, TOP_PITCH)
	target.Distance = math.clamp(target.Distance, MIN_DISTANCE, MAX_DISTANCE)
end

-- Desplaza el punto de mira en los ejes de la pantalla (derecha, adelante).
local function pan(right: number, forward: number)
	local yaw = math.rad(target.Yaw)
	target.X += right * math.cos(yaw) - forward * math.sin(yaw)
	target.Z += -right * math.sin(yaw) - forward * math.cos(yaw)
	clampTarget()
end

local function panPixels(delta: Vector2)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local perPixel = 2
		* target.Distance
		* math.tan(math.rad(FIELD_OF_VIEW) / 2)
		/ camera.ViewportSize.Y
	pan(-delta.X * perPixel, delta.Y * perPixel / math.sin(math.rad(target.Pitch)))
end

local function update(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	if not UserInputService:GetFocusedTextBox() then
		local function axis(positive: { Enum.KeyCode }, negative: { Enum.KeyCode }): number
			local value = 0
			for _, key in ipairs(positive) do
				value += if UserInputService:IsKeyDown(key) then 1 else 0
			end
			for _, key in ipairs(negative) do
				value -= if UserInputService:IsKeyDown(key) then 1 else 0
			end
			return math.clamp(value, -1, 1)
		end
		local right = axis(
			{ Enum.KeyCode.D, Enum.KeyCode.Right },
			{ Enum.KeyCode.A, Enum.KeyCode.Left }
		)
		local forward = axis(
			{ Enum.KeyCode.W, Enum.KeyCode.Up },
			{ Enum.KeyCode.S, Enum.KeyCode.Down }
		)
		if right ~= 0 or forward ~= 0 then
			local step = PAN_SPEED * target.Distance * dt
			pan(right * step, forward * step)
		end
	end

	local alpha = 1 - math.exp(-SMOOTH * dt)
	for key, value in pairs(target :: any) do
		(shown :: any)[key] += (value - (shown :: any)[key]) * alpha
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = FIELD_OF_VIEW
	camera.CFrame = toCFrame(shown)
end

function HouseCameraController:IsActive(): boolean
	return active
end

function HouseCameraController:IsTopView(): boolean
	return target.Pitch > TOP_LIMIT
end

-- Dirección horizontal de la casa hacia la cámara, para saber qué muros estorban.
function HouseCameraController:GetSide(): (number, number)
	local yaw = math.rad(shown.Yaw)
	return math.sin(yaw), math.cos(yaw)
end

-- Encuadra un rectángulo del mundo y toma el control de la cámara.
function HouseCameraController:Enter(
	centerX: number,
	centerZ: number,
	floorY: number,
	radius: number
)
	local camera = Workspace.CurrentCamera
	if active or not camera then
		return
	end
	active = true
	previousFov = camera.FieldOfView
	local view = camera.ViewportSize
	target = {
		X = centerX,
		Y = floorY,
		Z = centerZ,
		Yaw = 225, -- se ve la fachada, que mira a -Z
		Pitch = CORNER_PITCH,
		Distance = HouseMath.FitDistance(
			radius,
			FIELD_OF_VIEW,
			view.X / math.max(1, view.Y),
			MIN_DISTANCE,
			MAX_DISTANCE
		),
	}
	clampTarget()
	-- Empieza algo más lejos y bajo para que se note que la cámara sube
	shown = table.clone(target)
	shown.Distance *= 1.35
	shown.Pitch = MIN_PITCH
	table.clear(touches)

	setFrozen(true)
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, update)
end

function HouseCameraController:Exit()
	if not active then
		return
	end
	active = false
	lastMouse = nil
	table.clear(touches)
	RunService:UnbindFromRenderStep(BIND_NAME)
	local camera = Workspace.CurrentCamera
	if camera then
		camera.FieldOfView = previousFov
		camera.CameraType = Enum.CameraType.Custom
	end
	setFrozen(false)
end

function HouseCameraController:SetHeight(floorY: number)
	target.Y = floorY
end

function HouseCameraController:Turn(direction: number)
	if self:IsTopView() then
		target.Yaw = math.floor(target.Yaw / 90 + 0.5) * 90 + direction * 90
	else
		target.Yaw = HouseMath.NextCorner(target.Yaw, direction)
	end
end

function HouseCameraController:ToggleTop()
	if self:IsTopView() then
		target.Pitch = CORNER_PITCH
		target.Yaw = HouseMath.NextCorner(target.Yaw, 1)
	else
		target.Pitch = TOP_PITCH
		target.Yaw = math.floor((target.Yaw - 45) / 90 + 0.5) * 90
	end
end

function HouseCameraController:KnitStart()
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not active or gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			lastMouse = Vector2.new(input.Position.X, input.Position.Y)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			touches[input] = Vector2.new(input.Position.X, input.Position.Y)
		elseif input.KeyCode == Enum.KeyCode.Q then
			self:Turn(-1)
		elseif input.KeyCode == Enum.KeyCode.E then
			self:Turn(1)
		end
	end)

	UserInputService.InputChanged:Connect(function(input: InputObject, gameProcessed: boolean)
		if not active then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement and lastMouse then
			local now = Vector2.new(input.Position.X, input.Position.Y)
			local delta = now - lastMouse
			lastMouse = now
			target.Yaw -= delta.X * 0.4
			target.Pitch += delta.Y * 0.3
			clampTarget()
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed then
			target.Distance *= 1 - math.clamp(input.Position.Z, -3, 3) * 0.12
			clampTarget()
		elseif input.UserInputType == Enum.UserInputType.Touch and touches[input] then
			local before = touches[input]
			local now = Vector2.new(input.Position.X, input.Position.Y)
			local other: Vector2? = nil
			for key, position in pairs(touches) do
				if key ~= input then
					other = position
					break
				end
			end
			touches[input] = now
			if not other then
				panPixels(now - before)
				return
			end
			local from, to = before - other, now - other
			if from.Magnitude > 8 and to.Magnitude > 8 then
				target.Distance *= from.Magnitude / to.Magnitude
				local turn = math.atan2(from:Cross(to), from:Dot(to))
				target.Yaw += math.deg(turn)
				clampTarget()
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		touches[input] = nil
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			lastMouse = nil
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		lastMouse = nil
		table.clear(touches)
	end)
end

return HouseCameraController

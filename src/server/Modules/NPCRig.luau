--!strict
-- Cuerpo de un NPC: copia de la plantilla, animaciones, giro y caminata. No conoce rutinas ni diálogos.
-- Quieto queda anclado (no se le puede empujar ni gasta física); solo se suelta para caminar.

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local NPCConfig = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("NPCConfig")
)

export type Rig = {
	Model: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	Prompt: ProximityPrompt,
	Tracks: { [string]: AnimationTrack },
	Playing: string?,
}

local NPCRig = {}

local ANIMATIONS = { "idle", "walk", "run", "sit", "wave" }
local LOOPED = { idle = true, walk = true, run = true, sit = true }
local STUCK_SECONDS = 2.5

function NPCRig.IsAlive(rig: Rig): boolean
	return rig.Model.Parent ~= nil
end

function NPCRig.Create(
	template: Model,
	name: string,
	displayName: string,
	parent: Instance,
	collisionGroup: string,
	idleId: string?
): Rig?
	local model = template:Clone()
	local root = model:FindFirstChild("HumanoidRootPart")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		model:Destroy()
		return nil
	end

	local ids: { [string]: string } = {}
	local animate = model:FindFirstChild("Animate")
	if animate then
		for _, key in ipairs(ANIMATIONS) do
			local holder = animate:FindFirstChild(key)
			local clip = if holder
				then holder:FindFirstChild("Animation1") or holder:FindFirstChildWhichIsA(
					"Animation"
				)
				else nil
			if clip and clip:IsA("Animation") then
				ids[key] = clip.AnimationId
			end
		end
	end
	if idleId then
		ids.idle = idleId
	end
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("LuaSourceContainer") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.CollisionGroup = collisionGroup
			desc.Anchored = desc == root
		end
	end

	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = 5.5
	humanoid.DisplayName = displayName
	humanoid.NameDisplayDistance = 32
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	for _, state in ipairs({
		Enum.HumanoidStateType.FallingDown,
		Enum.HumanoidStateType.Ragdoll,
		Enum.HumanoidStateType.Dead,
	}) do
		humanoid:SetStateEnabled(state, false)
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HablarPrompt"
	prompt.ActionText = "Hablar"
	prompt.ObjectText = displayName
	prompt.MaxActivationDistance = NPCConfig.TalkDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = root

	model.Parent = parent

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local tracks: { [string]: AnimationTrack } = {}
	for key, id in pairs(ids) do
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local track = (animator :: Animator):LoadAnimation(animation)
		track.Looped = LOOPED[key] == true
		track.Priority = if key == "idle"
			then Enum.AnimationPriority.Idle
			elseif key == "wave" then Enum.AnimationPriority.Action
			else Enum.AnimationPriority.Movement
		tracks[key] = track
	end

	return {
		Model = model,
		Root = root,
		Humanoid = humanoid,
		Prompt = prompt,
		Tracks = tracks,
		Playing = nil,
	}
end

function NPCRig.Play(rig: Rig, key: string)
	if rig.Playing == key then
		return
	end
	local previous = if rig.Playing then rig.Tracks[rig.Playing] else nil
	if previous then
		previous:Stop(0.25)
	end
	rig.Playing = key
	local track = rig.Tracks[key]
	if track then
		track:Play(0.25)
	end
end

function NPCRig.Wave(rig: Rig)
	local track = rig.Tracks.wave
	if track and rig.Playing == "idle" then
		track:Play(0.2)
	end
end

-- Caja soldada a una parte del cuerpo. Provisional, como el resto de objetos nuevos.
local function attach(
	rig: Rig,
	name: string,
	limb: string,
	size: Vector3,
	offset: CFrame,
	color: Color3
)
	local holder = rig.Model:FindFirstChild(limb)
	if not holder or not holder:IsA("BasePart") then
		return nil
	end
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	local weld = Instance.new("Weld")
	weld.Part0 = holder
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = rig.Model
	return part
end

-- Red a la espalda, frasco con luz en la mano y sombrero.
function NPCRig.Carry(rig: Rig, hasNet: boolean, hasJar: boolean, hasHat: boolean)
	for _, name in ipairs({ "RedMango", "RedAro", "Frasco", "SombreroAla", "SombreroCopa" }) do
		local old = rig.Model:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	if hasNet then
		local tilt = CFrame.new(0, 0.6, 0.75) * CFrame.Angles(0, 0, math.rad(-20))
		local wood, cloth = Color3.fromRGB(168, 118, 72), Color3.fromRGB(246, 236, 214)
		attach(rig, "RedMango", "UpperTorso", Vector3.new(0.15, 3.6, 0.15), tilt, wood)
		attach(
			rig,
			"RedAro",
			"UpperTorso",
			Vector3.new(1.3, 1.3, 0.15),
			tilt * CFrame.new(0, 2.4, 0),
			cloth
		)
	end
	if hasHat then
		local straw = Color3.fromRGB(232, 200, 130)
		local top = CFrame.new(0, 0.75, 0)
		attach(rig, "SombreroAla", "Head", Vector3.new(2.8, 0.2, 2.8), top, straw)
		attach(
			rig,
			"SombreroCopa",
			"Head",
			Vector3.new(1.5, 0.7, 1.5),
			top * CFrame.new(0, 0.4, 0),
			straw
		)
	end
	if hasJar then
		local jar = attach(
			rig,
			"Frasco",
			"RightHand",
			Vector3.new(0.6, 0.8, 0.6),
			CFrame.new(0, -0.4, -0.3),
			Color3.fromRGB(226, 255, 130)
		)
		if jar then
			jar.Transparency = 0.35
			local glow = Instance.new("PointLight")
			glow.Color = jar.Color
			glow.Range = 9
			glow.Brightness = 1
			glow.Parent = jar
		end
	end
end

-- Altura del centro del cuerpo sobre el suelo.
function NPCRig.StandHeight(rig: Rig): number
	return rig.Humanoid.HipHeight + rig.Root.Size.Y / 2
end

function NPCRig.Place(rig: Rig, ground: Vector3, yawDeg: number)
	rig.Root.Anchored = true
	rig.Model:PivotTo(
		CFrame.new(ground + Vector3.new(0, NPCRig.StandHeight(rig), 0))
			* CFrame.Angles(0, math.rad(yawDeg), 0)
	)
end

local function rest(rig: Rig)
	if not NPCRig.IsAlive(rig) then
		return
	end
	rig.Humanoid:Move(Vector3.zero)
	rig.Root.AssemblyLinearVelocity = Vector3.zero
	rig.Root.Anchored = true
	NPCRig.Play(rig, "idle")
end
NPCRig.Rest = rest

function NPCRig.TurnTo(rig: Rig, look: Vector3)
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 or not rig.Root.Anchored then
		return
	end
	local pos = rig.Root.Position
	TweenService:Create(rig.Root, TweenInfo.new(0.3), { CFrame = CFrame.lookAt(pos, pos + flat) })
		:Play()
end

local function release(rig: Rig, speed: number)
	if rig.Root.Anchored then
		rig.Root.Anchored = false
		rig.Root:SetNetworkOwner(nil)
	end
	rig.Humanoid.WalkSpeed = speed
	local key = if speed > 12 then "run" else "walk"
	NPCRig.Play(rig, key)
	local track = rig.Tracks[key]
	if track then
		track:AdjustSpeed(speed / (if key == "run" then 16 else 9))
	end
end

-- Un paso directo hacia un punto, para seguir de cerca.
function NPCRig.StepTowards(rig: Rig, target: Vector3, speed: number)
	release(rig, speed)
	rig.Humanoid:MoveTo(target)
end

function NPCRig.FindPath(from: Vector3, to: Vector3): { PathWaypoint }?
	-- Primero sin saltos (por el portón, no por encima de la cerca)
	for _, canJump in ipairs({ false, true }) do
		local path = PathfindingService:CreatePath({
			AgentRadius = 2,
			AgentHeight = 6,
			AgentCanJump = canJump,
			WaypointSpacing = 6,
		})
		local ok = pcall(function()
			path:ComputeAsync(from, to)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			return path:GetWaypoints()
		end
	end
	return nil
end

-- Camina hasta target. shouldStop corta la caminata; isPaused la detiene un momento (conversación).
function NPCRig.WalkTo(
	rig: Rig,
	target: Vector3,
	speed: number,
	shouldStop: () -> boolean,
	isPaused: () -> boolean
): boolean
	for _ = 1, 3 do
		if shouldStop() or not NPCRig.IsAlive(rig) then
			return false
		end
		local feet = rig.Root.Position - Vector3.new(0, NPCRig.StandHeight(rig), 0)
		local waypoints = NPCRig.FindPath(feet, target)
		if not waypoints then
			rest(rig)
			return false
		end
		local stuck = false
		for index = 2, #waypoints do
			local point = waypoints[index]
			local since = os.clock()
			local best = math.huge
			local jumped = false
			while true do
				if not NPCRig.IsAlive(rig) then
					return false
				elseif shouldStop() then
					rest(rig)
					return false
				elseif isPaused() then
					if not rig.Root.Anchored then
						rest(rig)
					end
					since = os.clock()
				else
					local delta = point.Position - rig.Root.Position
					local distance = Vector3.new(delta.X, 0, delta.Z).Magnitude
					if distance < 1.6 then
						break
					end
					if distance < best - 0.3 then
						best = distance
						since = os.clock()
					elseif os.clock() - since > STUCK_SECONDS then
						stuck = true
						break
					end
					release(rig, speed)
					if
						point.Action == Enum.PathWaypointAction.Jump
						and distance < 5
						and not jumped
					then
						jumped = true
						rig.Humanoid.Jump = true
					end
					rig.Humanoid:MoveTo(point.Position)
				end
				task.wait(0.08)
			end
			if stuck then
				break
			end
		end
		if not stuck then
			rest(rig)
			return true
		end
	end
	rest(rig)
	return false
end

-- Se queda quieto sin perder la altura del suelo real bajo sus pies.
function NPCRig.GroundAt(x: number, y: number, z: number, ignore: { Instance }): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(Vector3.new(x, y + 5, z), Vector3.new(0, -30, 0), params)
	return if hit then hit.Position else Vector3.new(x, y, z)
end

return NPCRig

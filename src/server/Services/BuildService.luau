--!strict
-- Modo Construcción de la granja: conecta los remotes y el guardado con PlacementHandler,
-- limpia el césped 3D bajo las piezas y da +15% de velocidad sobre los caminos colocados.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Knit = require(Packages:WaitForChild("Knit"))
local Net = require(Shared:WaitForChild("Net"))
local BuildConfig = require(Shared:WaitForChild("Config"):WaitForChild("BuildConfig"))
local MeasureConfig = require(Shared:WaitForChild("Config"):WaitForChild("MeasureConfig"))
local BuildMath = require(Shared:WaitForChild("Core"):WaitForChild("BuildMath"))
local PlacementGrid = require(Shared:WaitForChild("Core"):WaitForChild("PlacementGrid"))
local PlacementRules = require(Shared:WaitForChild("Placement"):WaitForChild("PlacementRules"))
local ServerModules = script.Parent.Parent:WaitForChild("Modules")
local PlacementHandler = require(ServerModules:WaitForChild("PlacementHandler"))
local TerrainPaint = require(ServerModules:WaitForChild("TerrainPaint"))

local BuildService = Knit.CreateService({
	Name = "BuildService",
	Client = {},
})

local domain = PlacementRules.Farm
local handler: PlacementHandler.Handler

local function clearGrass(record: PlacementHandler.Record)
	local position = record.Model:GetPivot().Position
	local spanX, spanZ = PlacementGrid.WorldSpan(record.Piece.Size, record.Piece.RotDeg)
	record.Paint = TerrainPaint.ClearGrassForStructure(
		position.X,
		record.GroundY,
		position.Z,
		spanX,
		spanZ,
		if record.Piece.Size.Layer == "Path" then Enum.Material.Ground else Enum.Material.LeafyGrass
	)
end

local function releaseGrass(record: PlacementHandler.Record)
	local paint = record.Paint
	record.Paint = nil
	TerrainPaint.ReleaseHandle(paint)
end

local function onAdded(record: PlacementHandler.Record)
	task.defer(function()
		if not record.Removed then
			clearGrass(record)
		end
	end)
end

local function onRemoved(record: PlacementHandler.Record)
	task.defer(function()
		releaseGrass(record)
		if record.Piece.Size.Layer ~= "Path" then
			return
		end
		-- Lo que estaba encima del camino vuelve a pintar césped limpio, sin dejar mancha de tierra
		for _, other in pairs(handler.Records) do
			if
				other.Paint
				and other.Piece.Size.OnPath
				and PlacementGrid.Overlaps(other.Piece, record.Piece)
			then
				releaseGrass(other)
				clearGrass(other)
			end
		end
	end)
end

local function isOnPath(position: Vector3): boolean
	return PlacementGrid.GetCell(
		handler.Index,
		1,
		"Path",
		(position.X - domain.OriginX) / MeasureConfig.Module,
		(position.Z - domain.OriginZ) / MeasureConfig.Module
	) ~= nil
end

function BuildService:KnitStart()
	handler = PlacementHandler.new(domain, {
		ProfileField = "PlacedStructures",
		ToSaved = function(piece)
			return {
				BuildId = piece.ItemId,
				Gx = piece.Gx,
				Gz = piece.Gz,
				RotDeg = piece.RotDeg,
			}
		end,
		FromSaved = function(raw)
			return {
				ItemId = raw.BuildId,
				Gx = raw.Gx,
				Gz = raw.Gz,
				RotDeg = raw.RotDeg,
				Level = 1,
			}
		end,
		OnAdded = onAdded,
		OnRemoved = onRemoved,
	})

	Net.Get(domain.Remotes.Place).OnServerEvent:Connect(function(player: Player, ...)
		handler:Place(player, ...)
	end)
	Net.Get(domain.Remotes.Remove).OnServerEvent:Connect(function(player: Player, target)
		handler:Remove(player, target)
	end)
	Net.Get(domain.Remotes.Move).OnServerEvent:Connect(function(player: Player, ...)
		handler:Move(player, ...)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		handler:Forget(player)
	end)

	local DataService = Knit.GetService("DataService")
	local loaded = false
	DataService:OnProfileLoaded(function(player: Player, profile: any)
		if loaded or typeof(profile.PlacedStructures) ~= "table" then
			return
		end
		loaded = true
		handler:Load(player, profile.PlacedStructures)
	end)
	DataService:RegisterBeforeSave(function(player: Player)
		if loaded then
			handler:Sync(player)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.2)
			for _, player in ipairs(Players:GetPlayers()) do
				local char = player.Character
				local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local humanoid = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if root and root:IsA("BasePart") and humanoid then
					local speed = BuildMath.ComputePathWalkSpeed(
						BuildConfig.BaseWalkSpeed,
						isOnPath(root.Position),
						BuildConfig.PathWalkSpeedBonus
					)
					if math.abs(humanoid.WalkSpeed - speed) > 0.05 then
						humanoid.WalkSpeed = speed
					end
				end
			end
		end
	end)
end

return BuildService

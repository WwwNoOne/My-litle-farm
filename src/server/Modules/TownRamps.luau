--!strict
-- Crea las rampas de TownRampConfig. Un modelo con el mismo nombre en Assets.Town las sustituye.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(
	ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TownRampConfig")
)

local TownRamps = {}

function TownRamps.Build()
	local folder = Instance.new("Folder")
	folder.Name = "RampasPueblo"
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local art = if assets then assets:FindFirstChild("Town") else nil
	for _, ramp in ipairs(Config.Ramps) do
		local from = Vector3.new(ramp.From[1], ramp.From[2], ramp.From[3])
		local to = Vector3.new(ramp.To[1], ramp.To[2], ramp.To[3])
		-- La cara de arriba pasa justo por From y To
		local frame = CFrame.lookAt(from:Lerp(to, 0.5), to)
		local model = if art then art:FindFirstChild(ramp.Id) else nil
		if model and model:IsA("Model") then
			local clone = model:Clone()
			clone:PivotTo(frame)
			clone.Parent = folder
		else
			local part = Instance.new("Part")
			part.Name = ramp.Id
			part.Size = Vector3.new(ramp.Width, Config.Thickness, (to - from).Magnitude)
			part.CFrame = frame * CFrame.new(0, -Config.Thickness / 2, 0)
			part.Color = Color3.fromRGB(Config.Color[1], Config.Color[2], Config.Color[3])
			part.Material = Enum.Material.SmoothPlastic
			part.Anchored = true
			part.Parent = folder
		end
	end
	folder.Parent = Workspace
end

return TownRamps

--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

export type RemoteName =
	"CleanDebris"
	| "RepairStructure"
	| "PlaceStructure"
	| "RemoveStructure"
	| "MoveStructure"
	| "PlaceHouseItem"
	| "RemoveHouseItem"
	| "MoveHouseItem"
	| "SetHouseWall"
	| "SetRoomFinish"
	| "RemoveTreeStump"
	| "TillSoil"
	| "PlantCrop"
	| "WaterCrop"
	| "HarvestCrop"
	| "RemoveCropOrSoil"
	| "EquipTool"
	| "SellProduce"
	| "BuyItem"
	| "ManageCargo"
	| "DepositToBasket"
	| "PickupBasket"
	| "PutDownBasket"
	| "OpenLoadingTable"
	| "OpenShop"
	| "OpenMagicTree"
	| "PurchaseMagicUpgrade"
	| "RequestTeleport"
	| "CompleteIntro"
	| "ProfileUpdated"
	| "PlotUpdated"
	| "InteractResource"
	| "ResourceFeedback"
	| "NPCDialogue"
	| "NPCChoice"
	| "NPCSpeak"

local REMOTE_NAMES: { RemoteName } = {
	"CleanDebris",
	"RepairStructure",
	"PlaceStructure",
	"RemoveStructure",
	"MoveStructure",
	"PlaceHouseItem",
	"RemoveHouseItem",
	"MoveHouseItem",
	"SetHouseWall",
	"SetRoomFinish",
	"RemoveTreeStump",
	"TillSoil",
	"PlantCrop",
	"WaterCrop",
	"HarvestCrop",
	"RemoveCropOrSoil",
	"EquipTool",
	"SellProduce",
	"BuyItem",
	"ManageCargo",
	"DepositToBasket",
	"PickupBasket",
	"PutDownBasket",
	"OpenLoadingTable",
	"OpenShop",
	"OpenMagicTree",
	"PurchaseMagicUpgrade",
	"RequestTeleport",
	"CompleteIntro",
	"ProfileUpdated",
	"PlotUpdated",
	"InteractResource",
	"ResourceFeedback",
	"NPCDialogue",
	"NPCChoice",
	"NPCSpeak",
}

local Net = {}
local remotesFolder: Folder? = nil

local function getFolder(): Folder
	if remotesFolder then
		return remotesFolder
	end

	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing and existing:IsA("Folder") then
			remotesFolder = existing
			return existing
		end

		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
		remotesFolder = folder
		return folder
	else
		local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
		assert(folder:IsA("Folder"), "ReplicatedStorage.Remotes must be a Folder")
		remotesFolder = folder
		return folder
	end
end

function Net.InitServer()
	assert(RunService:IsServer(), "Net.InitServer can only be called on the server")
	local folder = getFolder()
	for _, name in ipairs(REMOTE_NAMES) do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
end

function Net.Get(name: RemoteName): RemoteEvent
	local folder = getFolder()
	local remote = if RunService:IsServer()
		then folder:FindFirstChild(name)
		else folder:WaitForChild(name)
	assert(remote and remote:IsA("RemoteEvent"), `RemoteEvent "{name}" not found in {FOLDER_NAME}`)
	return remote
end

return Net

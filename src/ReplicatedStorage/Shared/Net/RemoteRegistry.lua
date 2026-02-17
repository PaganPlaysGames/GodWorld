local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = ReplicatedStorage:FindFirstChild("Remotes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	folder.Parent = ReplicatedStorage
end

local function getOrCreateRemote(name, className)
	local remote = folder:FindFirstChild(name)
	if remote then
		return remote
	end

	remote = Instance.new(className)
	remote.Name = name
	remote.Parent = folder
	return remote
end

local RemoteRegistry = {
	RequestCharacterState = getOrCreateRemote("RequestCharacterState", "RemoteFunction"),
	StateUpdated = getOrCreateRemote("StateUpdated", "RemoteEvent"),
	CombatAction = getOrCreateRemote("CombatAction", "RemoteEvent"),
	QuestAction = getOrCreateRemote("QuestAction", "RemoteEvent"),
	InventoryAction = getOrCreateRemote("InventoryAction", "RemoteEvent"),
	SystemMessage = getOrCreateRemote("SystemMessage", "RemoteEvent"),
}

return RemoteRegistry

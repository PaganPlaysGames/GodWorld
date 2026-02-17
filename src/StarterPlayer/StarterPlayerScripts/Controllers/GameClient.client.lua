local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local stateUpdated = remotes:WaitForChild("StateUpdated")
local requestState = remotes:WaitForChild("RequestCharacterState")
local systemMessage = remotes:WaitForChild("SystemMessage")
local combatAction = remotes:WaitForChild("CombatAction")
local questAction = remotes:WaitForChild("QuestAction")
local inventoryAction = remotes:WaitForChild("InventoryAction")

local hudController = require(script.Parent.Parent.UI.HUDController)

local GameClient = {
	State = nil,
}

local function pushState(newState)
	GameClient.State = newState
	hudController:Render(newState)
end

stateUpdated.OnClientEvent:Connect(pushState)

systemMessage.OnClientEvent:Connect(function(message)
	hudController:PushSystemMessage(message)
end)

local initial = requestState:InvokeServer()
if initial then
	pushState(initial)
end

questAction:FireServer({
	Action = "AcceptQuest",
	QuestId = "FirstBlood",
})

-- F: attack another player
-- H: consume one Bread
-- J: sell one CopperOre
player:GetMouse().KeyDown:Connect(function(key)
	local lowered = key:lower()

	if lowered == "f" then
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				combatAction:FireServer({
					Action = "AttackPlayer",
					TargetUserId = other.UserId,
				})
				break
			end
		end
	elseif lowered == "h" then
		inventoryAction:FireServer({
			Action = "UseItem",
			ItemId = "Bread",
		})
	elseif lowered == "j" then
		inventoryAction:FireServer({
			Action = "SellItem",
			ItemId = "CopperOre",
			Count = 1,
		})
	end
end)

return GameClient

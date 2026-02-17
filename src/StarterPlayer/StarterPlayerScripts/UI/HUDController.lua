local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("MainHUD")

local HUDController = {}
HUDController.__index = HUDController

local messageQueue = {}

local function getStatText(stats, key)
	local stat = stats and stats[key]
	if not stat then
		return string.format("%s Lv.? (0 XP)", key)
	end
	return string.format("%s Lv.%d (%d XP)", key, stat.Level or 1, stat.Exp or 0)
end

local function inventorySummary(inventory)
	if not inventory or #inventory == 0 then
		return "Inventory: empty"
	end

	local parts = {}
	for index = 1, math.min(4, #inventory) do
		local stack = inventory[index]
		table.insert(parts, string.format("%s x%d", stack.Id, stack.Count or 1))
	end
	return "Inventory: " .. table.concat(parts, ", ")
end

function HUDController:Render(state)
	screenGui.HealthLabel.Text = string.format("Health: %d / %d", state.Health or 0, state.MaxHealth or 0)
	screenGui.GoldLabel.Text = string.format("Gold: %d", state.Gold or 0)
	screenGui.AttackLabel.Text = getStatText(state.Stats, "Attack")
	screenGui.DefenseLabel.Text = getStatText(state.Stats, "Defense")
	screenGui.MagicLabel.Text = getStatText(state.Stats, "Magic")
	screenGui.GatherLabel.Text = string.format("Mining %s | Woodcutting %s", getStatText(state.Stats, "Mining"), getStatText(state.Stats, "Woodcutting"))
	screenGui.InventoryLabel.Text = inventorySummary(state.Inventory)

	local questText = "Quests: None"
	if state.ActiveQuests and #state.ActiveQuests > 0 then
		questText = "Quests: " .. state.ActiveQuests[1].Id
	end
	screenGui.QuestLabel.Text = questText
end

function HUDController:PushSystemMessage(message)
	table.insert(messageQueue, 1, tostring(message))
	if #messageQueue > 4 then
		table.remove(messageQueue)
	end
	screenGui.SystemLabel.Text = table.concat(messageQueue, "\n")
end

return setmetatable({}, HUDController)

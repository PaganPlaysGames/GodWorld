local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("MainHUD") then
	return
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MainHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local function createLabel(name, y, sizeY, textSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.new(0, 680, 0, sizeY)
	label.Position = UDim2.new(0, 16, 0, y)
	label.BackgroundTransparency = 0.3
	label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.Gotham
	label.TextSize = textSize or 14
	label.Parent = screenGui
	return label
end

createLabel("HealthLabel", 16, 24).Text = "Health: --"
createLabel("GoldLabel", 44, 24).Text = "Gold: --"
createLabel("AttackLabel", 72, 24).Text = "Attack Lv.--"
createLabel("DefenseLabel", 100, 24).Text = "Defense Lv.--"
createLabel("MagicLabel", 128, 24).Text = "Magic Lv.--"
createLabel("GatherLabel", 156, 24).Text = "Gathering --"
createLabel("QuestLabel", 184, 24).Text = "Quests: --"
createLabel("InventoryLabel", 212, 24).Text = "Inventory: --"
createLabel("HintLabel", 240, 24).Text = "Hotkeys: [F] Attack  [H] Eat Bread  [J] Sell CopperOre"
createLabel("SystemLabel", 268, 96, 13).Text = "System: Ready"

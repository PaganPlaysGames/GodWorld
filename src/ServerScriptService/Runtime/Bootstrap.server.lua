local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RemoteRegistry = require(ReplicatedStorage.Shared.Net.RemoteRegistry)

local PlayerDataService = require(script.Parent.Parent.Services.PlayerDataService)
local QuestService = require(script.Parent.Parent.Services.QuestService)
local CombatService = require(script.Parent.Parent.Services.CombatService)
local EconomyService = require(script.Parent.Parent.Services.EconomyService)
local WorldService = require(script.Parent.Parent.Services.WorldService)

local playerDataService = PlayerDataService.new(RemoteRegistry)
local questService = QuestService.new(playerDataService, RemoteRegistry)
local combatService = CombatService.new(playerDataService, questService, RemoteRegistry)
local economyService = EconomyService.new(playerDataService, questService, RemoteRegistry)
local worldService = WorldService.new(economyService, questService, playerDataService)

playerDataService:Init()
questService:Init()
combatService:Init()
economyService:Init()
worldService:Init()

game:BindToClose(function()
	playerDataService:SaveAll()
	task.wait(1)
end)

RunService.Heartbeat:Connect(function()
	playerDataService:HandleAutosave(os.time())
end)

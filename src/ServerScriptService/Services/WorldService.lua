local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local WorldService = {}
WorldService.__index = WorldService

function WorldService.new(economyService, questService, playerDataService)
	return setmetatable({
		EconomyService = economyService,
		QuestService = questService,
		PlayerDataService = playerDataService,
	}, WorldService)
end

function WorldService:tickGatheringDrops()
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = self.PlayerDataService:GetProfile(player)
		if profile then
			local woodcuttingLevel = profile.Stats.Woodcutting.Level
			local miningLevel = profile.Stats.Mining.Level

			local woodItem = woodcuttingLevel >= 8 and "OakLogs" or "Logs"
			local oreItem = miningLevel >= 8 and "TinOre" or "CopperOre"

			self.EconomyService:GrantGatheringDrop(player, woodItem, 1, "Woodcutting", GameConfig.Gathering.WoodcuttingExp)
			self.EconomyService:GrantGatheringDrop(player, oreItem, 1, "Mining", GameConfig.Gathering.MiningExp)

			if table.find(profile.CompletedQuests, "FirstBlood") and not table.find(profile.CompletedQuests, "NoviceForager") then
				self.QuestService:AcceptQuest(player, "NoviceForager")
			elseif table.find(profile.CompletedQuests, "NoviceForager") and not table.find(profile.CompletedQuests, "TimberAndStone") then
				self.QuestService:AcceptQuest(player, "TimberAndStone")
			end
		end
	end
end

function WorldService:Init()
	task.spawn(function()
		while true do
			task.wait(GameConfig.Gathering.WoodcuttingTickSeconds)
			self:tickGatheringDrops()
		end
	end)
end

return WorldService

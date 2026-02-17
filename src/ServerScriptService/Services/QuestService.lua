local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestDefinitions = require(ReplicatedStorage.Shared.Config.QuestDefinitions)

local QuestService = {}
QuestService.__index = QuestService

function QuestService.new(playerDataService, remotes)
	return setmetatable({
		PlayerDataService = playerDataService,
		Remotes = remotes,
	}, QuestService)
end

local function getQuestState(profile, questId)
	for _, quest in ipairs(profile.ActiveQuests) do
		if quest.Id == questId then
			return quest
		end
	end
	return nil
end

function QuestService:AcceptQuest(player, questId)
	local profile = self.PlayerDataService:GetProfile(player)
	local questDef = QuestDefinitions[questId]
	if not profile or not questDef then
		return
	end

	if table.find(profile.CompletedQuests, questId) or getQuestState(profile, questId) then
		return
	end

	local objectives = {}
	for index, _ in ipairs(questDef.Objectives) do
		objectives[index] = 0
	end

	table.insert(profile.ActiveQuests, {
		Id = questId,
		Progress = objectives,
		Completed = false,
	})

	self.PlayerDataService:MarkDirty(player)
	self.PlayerDataService:PushSnapshot(player)
	self.Remotes.SystemMessage:FireClient(player, string.format("Quest accepted: %s", questDef.Name))
end

function QuestService:TryCompleteQuest(player, questId)
	local profile = self.PlayerDataService:GetProfile(player)
	local questDef = QuestDefinitions[questId]
	local questState = profile and getQuestState(profile, questId)
	if not profile or not questDef or not questState then
		return
	end

	for index, objective in ipairs(questDef.Objectives) do
		if (questState.Progress[index] or 0) < objective.Required then
			return
		end
	end

	for skill, amount in pairs(questDef.Rewards.Exp or {}) do
		self.PlayerDataService:AddExp(player, skill, amount)
	end
	self.PlayerDataService:AddGold(player, questDef.Rewards.Gold or 0)
	for _, reward in ipairs(questDef.Rewards.Items or {}) do
		self.PlayerDataService:AddItem(player, reward.Id, reward.Count or 1)
	end

	for index, active in ipairs(profile.ActiveQuests) do
		if active.Id == questId then
			table.remove(profile.ActiveQuests, index)
			break
		end
	end

	table.insert(profile.CompletedQuests, questId)
	self.PlayerDataService:MarkDirty(player)
	self.PlayerDataService:PushSnapshot(player)
	self.Remotes.SystemMessage:FireClient(player, string.format("Quest complete: %s", questDef.Name))
end

function QuestService:OnEnemyKilled(player, enemyType)
	local profile = self.PlayerDataService:GetProfile(player)
	if not profile then
		return
	end

	for _, questState in ipairs(profile.ActiveQuests) do
		local questDef = QuestDefinitions[questState.Id]
		if questDef then
			for index, objective in ipairs(questDef.Objectives) do
				if objective.Type == "Kill" and objective.Target == enemyType then
					questState.Progress[index] = math.min(objective.Required, (questState.Progress[index] or 0) + 1)
				end
			end
			self:TryCompleteQuest(player, questState.Id)
		end
	end

	self.PlayerDataService:MarkDirty(player)
	self.PlayerDataService:PushSnapshot(player)
end

function QuestService:OnItemCollected(player, itemId, count)
	local profile = self.PlayerDataService:GetProfile(player)
	if not profile then
		return
	end

	for _, questState in ipairs(profile.ActiveQuests) do
		local questDef = QuestDefinitions[questState.Id]
		if questDef then
			for index, objective in ipairs(questDef.Objectives) do
				if objective.Type == "Collect" and objective.ItemId == itemId then
					questState.Progress[index] = math.min(objective.Required, (questState.Progress[index] or 0) + count)
				end
			end
			self:TryCompleteQuest(player, questState.Id)
		end
	end

	self.PlayerDataService:MarkDirty(player)
	self.PlayerDataService:PushSnapshot(player)
end

function QuestService:Init()
	self.Remotes.QuestAction.OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" then
			return
		end

		if payload.Action == "AcceptQuest" and type(payload.QuestId) == "string" then
			self:AcceptQuest(player, payload.QuestId)
		elseif payload.Action == "CompleteQuest" and type(payload.QuestId) == "string" then
			self:TryCompleteQuest(player, payload.QuestId)
		end
	end)
end

return QuestService

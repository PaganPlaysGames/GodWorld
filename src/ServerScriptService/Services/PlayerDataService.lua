local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local ItemDefinitions = require(ReplicatedStorage.Shared.Config.ItemDefinitions)
local MathUtil = require(ReplicatedStorage.Shared.Util.MathUtil)

local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService

local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local function retry(operation)
	local attempts = 0
	local lastError = ""

	repeat
		attempts += 1
		local success, result = pcall(operation)
		if success then
			return true, result
		end

		lastError = tostring(result)
		task.wait(GameConfig.DataStoreRetryDelay)
	until attempts >= GameConfig.DataStoreRetryCount

	return false, lastError
end

local function deepCloneArray(array)
	local copy = {}
	for index, value in ipairs(array) do
		copy[index] = table.clone(value)
	end
	return copy
end

local function calculateMaxHealth(stats)
	local defenseLevel = (stats.Defense and stats.Defense.Level) or 1
	return GameConfig.BaseMaxHealth + math.max(0, defenseLevel - 1) * GameConfig.HealthPerDefenseLevel
end

local function buildDefaultStats()
	local stats = {}
	for key, value in pairs(GameConfig.BaseStats) do
		stats[key] = {
			Level = value,
			Exp = 0,
		}
	end
	return stats
end

local function sanitizeProfile(raw, userId)
	local profile = type(raw) == "table" and raw or {}
	local stats = buildDefaultStats()

	if type(profile.Stats) == "table" then
		for statName, baseline in pairs(stats) do
			local saved = profile.Stats[statName]
			if type(saved) == "table" then
				baseline.Level = math.max(1, math.floor(saved.Level or baseline.Level))
				baseline.Exp = math.max(0, math.floor(saved.Exp or 0))
			end
		end
	end

	local inventory = {}
	if type(profile.Inventory) == "table" then
		for _, stack in ipairs(profile.Inventory) do
			if type(stack) == "table" and ItemDefinitions[stack.Id] then
				local count = math.max(1, math.floor(stack.Count or 1))
				table.insert(inventory, {
					Id = stack.Id,
					Count = count,
				})
			end
		end
	end

	if #inventory == 0 then
		inventory = deepCloneArray(GameConfig.StarterItems)
	end

	local clean = {
		UserId = userId,
		Health = math.max(0, math.floor(profile.Health or calculateMaxHealth(stats))),
		Gold = math.max(0, math.floor(profile.Gold or GameConfig.StarterGold)),
		Stats = stats,
		Inventory = inventory,
		ActiveQuests = type(profile.ActiveQuests) == "table" and profile.ActiveQuests or {},
		CompletedQuests = type(profile.CompletedQuests) == "table" and profile.CompletedQuests or {},
	}
	clean.Health = MathUtil.Clamp(clean.Health, 0, calculateMaxHealth(clean.Stats))
	return clean
end

local function snapshotFromProfile(profile)
	return {
		Health = profile.Health,
		MaxHealth = calculateMaxHealth(profile.Stats),
		Gold = profile.Gold,
		Stats = profile.Stats,
		Inventory = profile.Inventory,
		ActiveQuests = profile.ActiveQuests,
		CompletedQuests = profile.CompletedQuests,
	}
end

function PlayerDataService.new(remotes)
	local self = setmetatable({}, PlayerDataService)
	self.Remotes = remotes
	self.Profiles = {}
	self.Dirty = {}
	self.LastSave = 0
	return self
end

function PlayerDataService:LoadProfile(player)
	local key = tostring(player.UserId)
	local success, data = retry(function()
		return store:GetAsync(key)
	end)

	local profile = sanitizeProfile(success and data or nil, player.UserId)
	self.Profiles[player] = profile
	self.Dirty[player] = false

	if not success then
		self.Remotes.SystemMessage:FireClient(player, "Profile cloud read failed. Loaded fallback data.")
	end

	self:PushSnapshot(player)
end

function PlayerDataService:SaveProfile(player)
	local profile = self.Profiles[player]
	if not profile then
		return false
	end

	local key = tostring(player.UserId)
	local success, err = retry(function()
		store:SetAsync(key, profile)
	end)

	if success then
		self.Dirty[player] = false
		return true
	end

	warn(string.format("[PlayerDataService] Save failed for %s: %s", player.Name, tostring(err)))
	return false
end

function PlayerDataService:SaveAll()
	for player in pairs(self.Profiles) do
		self:SaveProfile(player)
	end
end

function PlayerDataService:GetProfile(player)
	return self.Profiles[player]
end

function PlayerDataService:GetMaxHealth(player)
	local profile = self:GetProfile(player)
	if not profile then
		return GameConfig.BaseMaxHealth
	end
	return calculateMaxHealth(profile.Stats)
end

function PlayerDataService:MarkDirty(player)
	if self.Profiles[player] then
		self.Dirty[player] = true
	end
end

function PlayerDataService:AddExp(player, skill, amount)
	local profile = self:GetProfile(player)
	if not profile or not profile.Stats[skill] then
		return
	end

	local stat = profile.Stats[skill]
	stat.Exp += math.max(0, amount)

	local expNeeded = MathUtil.ExpNeededForLevel(stat.Level, GameConfig.ExpCurve)
	while stat.Exp >= expNeeded do
		stat.Exp -= expNeeded
		stat.Level += 1
		expNeeded = MathUtil.ExpNeededForLevel(stat.Level, GameConfig.ExpCurve)
		self.Remotes.SystemMessage:FireClient(player, string.format("%s leveled up to %d!", skill, stat.Level))
	end

	profile.Health = MathUtil.Clamp(profile.Health, 0, calculateMaxHealth(profile.Stats))
	self:MarkDirty(player)
	self:PushSnapshot(player)
end

function PlayerDataService:AddGold(player, amount)
	local profile = self:GetProfile(player)
	if not profile then
		return
	end

	profile.Gold = math.max(0, profile.Gold + math.floor(amount))
	self:MarkDirty(player)
	self:PushSnapshot(player)
end

function PlayerDataService:FindInventoryStack(profile, itemId)
	for index, stack in ipairs(profile.Inventory) do
		if stack.Id == itemId then
			return index, stack
		end
	end
	return nil, nil
end

function PlayerDataService:AddItem(player, itemId, count)
	local profile = self:GetProfile(player)
	local itemDef = ItemDefinitions[itemId]
	if not profile or not itemDef then
		return false
	end

	count = math.max(1, math.floor(count or 1))
	local _, stack = self:FindInventoryStack(profile, itemId)
	if stack and itemDef.Stackable then
		stack.Count += count
		self:MarkDirty(player)
		self:PushSnapshot(player)
		return true
	end

	for _ = 1, count do
		if #profile.Inventory >= GameConfig.MaxInventorySlots then
			return false
		end
		table.insert(profile.Inventory, { Id = itemId, Count = itemDef.Stackable and count or 1 })
		if itemDef.Stackable then
			break
		end
	end

	self:MarkDirty(player)
	self:PushSnapshot(player)
	return true
end

function PlayerDataService:RemoveItem(player, itemId, count)
	local profile = self:GetProfile(player)
	if not profile then
		return false
	end

	count = math.max(1, math.floor(count or 1))
	local index, stack = self:FindInventoryStack(profile, itemId)
	if not stack then
		return false
	end

	if stack.Count < count then
		return false
	end

	stack.Count -= count
	if stack.Count <= 0 then
		table.remove(profile.Inventory, index)
	end

	self:MarkDirty(player)
	self:PushSnapshot(player)
	return true
end

function PlayerDataService:UseItem(player, itemId)
	local itemDef = ItemDefinitions[itemId]
	if not itemDef or itemDef.Type ~= "Consumable" then
		return false, "Item cannot be used."
	end

	if not self:RemoveItem(player, itemId, 1) then
		return false, "Item not in inventory."
	end

	local profile = self:GetProfile(player)
	if not profile then
		return false, "Profile unavailable."
	end

	if itemDef.HealAmount then
		local maxHealth = calculateMaxHealth(profile.Stats)
		profile.Health = MathUtil.Clamp(profile.Health + itemDef.HealAmount, 0, maxHealth)
	end

	self:MarkDirty(player)
	self:PushSnapshot(player)
	return true, string.format("Used %s.", itemDef.Name)
end

function PlayerDataService:PushSnapshot(player)
	local profile = self:GetProfile(player)
	if not profile then
		return
	end

	self.Remotes.StateUpdated:FireClient(player, snapshotFromProfile(profile))
end

function PlayerDataService:HandleAutosave(now)
	if now - self.LastSave < GameConfig.AutosaveIntervalSeconds then
		return
	end

	for player, isDirty in pairs(self.Dirty) do
		if isDirty then
			self:SaveProfile(player)
		end
	end
	self.LastSave = now
end

function PlayerDataService:Init()
	Players.PlayerAdded:Connect(function(player)
		self:LoadProfile(player)
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		self:LoadProfile(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		self:SaveProfile(player)
		self.Profiles[player] = nil
		self.Dirty[player] = nil
	end)

	self.Remotes.RequestCharacterState.OnServerInvoke = function(player)
		local profile = self:GetProfile(player)
		if not profile then
			return nil
		end
		return snapshotFromProfile(profile)
	end

	self.Remotes.InventoryAction.OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" then
			return
		end

		if payload.Action == "UseItem" and type(payload.ItemId) == "string" then
			local success, message = self:UseItem(player, payload.ItemId)
			self.Remotes.SystemMessage:FireClient(player, message)
			if success then
				self:MarkDirty(player)
			end
		end
	end)
end

return PlayerDataService

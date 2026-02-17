local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemDefinitions = require(ReplicatedStorage.Shared.Config.ItemDefinitions)

local EconomyService = {}
EconomyService.__index = EconomyService

function EconomyService.new(playerDataService, questService, remotes)
	return setmetatable({
		PlayerDataService = playerDataService,
		QuestService = questService,
		Remotes = remotes,
	}, EconomyService)
end

function EconomyService:GrantGatheringDrop(player, itemId, count, expSkill, expAmount)
	local added = self.PlayerDataService:AddItem(player, itemId, count)
	if not added then
		self.Remotes.SystemMessage:FireClient(player, "Inventory full.")
		return
	end

	if expSkill and expAmount then
		self.PlayerDataService:AddExp(player, expSkill, expAmount)
	end
	self.QuestService:OnItemCollected(player, itemId, count)
end

function EconomyService:SellItem(player, itemId, count)
	local itemDef = ItemDefinitions[itemId]
	if not itemDef or not itemDef.SellPrice then
		return
	end

	count = math.max(1, math.floor(count or 1))
	local removed = self.PlayerDataService:RemoveItem(player, itemId, count)
	if not removed then
		self.Remotes.SystemMessage:FireClient(player, "Not enough items to sell.")
		return
	end

	self.PlayerDataService:AddGold(player, itemDef.SellPrice * count)
	self.Remotes.SystemMessage:FireClient(player, string.format("Sold %dx %s.", count, itemDef.Name))
end

function EconomyService:Init()
	self.Remotes.InventoryAction.OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" then
			return
		end

		if payload.Action == "SellItem" and type(payload.ItemId) == "string" then
			self:SellItem(player, payload.ItemId, payload.Count)
		end
	end)
end

return EconomyService

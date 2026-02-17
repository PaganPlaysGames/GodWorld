local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local ItemDefinitions = require(ReplicatedStorage.Shared.Config.ItemDefinitions)
local MathUtil = require(ReplicatedStorage.Shared.Util.MathUtil)

local CombatService = {}
CombatService.__index = CombatService

function CombatService.new(playerDataService, questService, remotes)
	return setmetatable({
		PlayerDataService = playerDataService,
		QuestService = questService,
		Remotes = remotes,
	}, CombatService)
end

local function getWeaponBonus(profile)
	local bestPower = 0
	for _, stack in ipairs(profile.Inventory) do
		local def = ItemDefinitions[stack.Id]
		if def and def.Type == "Weapon" then
			bestPower = math.max(bestPower, def.Power or 0)
		end
	end
	return bestPower
end

local function computeDamage(attackerProfile, defenderProfile)
	local base = GameConfig.Combat.MinDamage
	local attackLevel = attackerProfile.Stats.Attack.Level
	local defenseLevel = defenderProfile.Stats.Defense.Level
	local weaponBonus = getWeaponBonus(attackerProfile)
	local offense = attackLevel * GameConfig.Combat.AttackWeight + weaponBonus
	local defense = defenseLevel * GameConfig.Combat.DefenseWeight
	local raw = base + (offense - defense * 0.35)
	return math.max(1, math.floor(raw))
end

function CombatService:TryAttackPlayer(attacker, targetPlayer)
	local attackerProfile = self.PlayerDataService:GetProfile(attacker)
	local targetProfile = self.PlayerDataService:GetProfile(targetPlayer)
	if not attackerProfile or not targetProfile then
		return
	end

	if not MathUtil.Roll(GameConfig.Combat.BaseHitChance) then
		self.Remotes.SystemMessage:FireClient(attacker, "You missed.")
		return
	end

	local damage = computeDamage(attackerProfile, targetProfile)
	if MathUtil.Roll(GameConfig.Combat.CritChance) then
		damage = math.floor(damage * GameConfig.Combat.CritMultiplier)
		self.Remotes.SystemMessage:FireClient(attacker, "Critical hit!")
	end

	targetProfile.Health = math.max(0, targetProfile.Health - damage)
	self.PlayerDataService:MarkDirty(targetPlayer)
	self.PlayerDataService:PushSnapshot(targetPlayer)
	self.PlayerDataService:AddExp(attacker, "Attack", 20)

	if targetProfile.Health <= 0 then
		targetProfile.Health = self.PlayerDataService:GetMaxHealth(targetPlayer)
		self.PlayerDataService:AddGold(attacker, 10)
		self.PlayerDataService:AddExp(attacker, "Defense", 8)
		self.QuestService:OnEnemyKilled(attacker, "TrainingDummy")
		self.PlayerDataService:MarkDirty(targetPlayer)
		self.PlayerDataService:PushSnapshot(targetPlayer)
	end
end

function CombatService:Init()
	self.Remotes.CombatAction.OnServerEvent:Connect(function(player, payload)
		if type(payload) ~= "table" or payload.Action ~= "AttackPlayer" then
			return
		end

		local targetUserId = tonumber(payload.TargetUserId)
		if not targetUserId then
			return
		end

		for _, target in ipairs(Players:GetPlayers()) do
			if target.UserId == targetUserId and target ~= player then
				self:TryAttackPlayer(player, target)
				return
			end
		end
	end)
end

return CombatService

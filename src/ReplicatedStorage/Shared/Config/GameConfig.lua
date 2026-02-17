local GameConfig = {
	DataStoreName = "GodWorld_PlayerProfiles_v2",
	AutosaveIntervalSeconds = 45,
	DataStoreRetryCount = 4,
	DataStoreRetryDelay = 1.5,
	MaxInventorySlots = 50,
	BaseStats = {
		Attack = 1,
		Defense = 1,
		Magic = 1,
		Mining = 1,
		Woodcutting = 1,
	},
	BaseMaxHealth = 100,
	HealthPerDefenseLevel = 6,
	ExpCurve = {
		Base = 100,
		Growth = 1.24,
	},
	Combat = {
		BaseHitChance = 0.78,
		MinDamage = 1,
		AttackWeight = 2.4,
		DefenseWeight = 1.85,
		CritChance = 0.08,
		CritMultiplier = 1.75,
	},
	Gathering = {
		WoodcuttingTickSeconds = 35,
		MiningTickSeconds = 45,
		WoodcuttingExp = 16,
		MiningExp = 18,
	},
	StarterItems = {
		{ Id = "BronzeSword", Count = 1 },
		{ Id = "Bread", Count = 5 },
	},
	StarterGold = 75,
}

return GameConfig

local QuestDefinitions = {
	FirstBlood = {
		Name = "First Blood",
		Description = "Defeat 3 training dummies.",
		Objectives = {
			{ Type = "Kill", Target = "TrainingDummy", Required = 3 },
		},
		Rewards = {
			Gold = 25,
			Items = {
				{ Id = "Stew", Count = 2 },
			},
			Exp = {
				Attack = 60,
				Defense = 30,
			},
		},
	},
	NoviceForager = {
		Name = "Novice Forager",
		Description = "Collect 5 logs and 5 copper ore.",
		Objectives = {
			{ Type = "Collect", ItemId = "Logs", Required = 5 },
			{ Type = "Collect", ItemId = "CopperOre", Required = 5 },
		},
		Rewards = {
			Gold = 75,
			Items = {
				{ Id = "Bread", Count = 4 },
			},
			Exp = {
				Woodcutting = 80,
				Mining = 80,
			},
		},
	},
	TimberAndStone = {
		Name = "Timber and Stone",
		Description = "Bring back 10 oak logs and 8 tin ore.",
		Objectives = {
			{ Type = "Collect", ItemId = "OakLogs", Required = 10 },
			{ Type = "Collect", ItemId = "TinOre", Required = 8 },
		},
		Rewards = {
			Gold = 180,
			Items = {
				{ Id = "OakStaff", Count = 1 },
			},
			Exp = {
				Mining = 140,
				Woodcutting = 150,
				Magic = 55,
			},
		},
	},
}

return QuestDefinitions

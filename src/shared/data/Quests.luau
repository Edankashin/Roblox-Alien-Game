--!strict
-- Field Notes: one chain per world, five steps, never expires, one step at a time, each step pays.
-- Objectives count up in profile.quests.progress by objective id; the server advances the step when the
-- player claims. Player-facing text lives in strings: FN_<stepId>_TITLE, FN_<stepId>_LEGEND, and the
-- OBJ_<kind> templates. Rewards use the same kinds the Peddler and spins use.
export type Objective = {
	id: string, -- unique across the world's chain
	kind: "catchCount" | "catchCondition" | "catchTier" | "catchTierCondition" | "collect" | "craft" | "soundHorn",
	count: number,
	tier: string?, -- catchTier, catchTierCondition
	condition: string?, -- catchCondition, catchTierCondition, soundHorn (the condition the horn needs)
	material: string?, -- collect
	lure: string?, -- craft
}
export type Reward = { kind: "gear" | "lure" | "scrap" | "spin" | "item" | "encounter" | "powerUp", id: string?, amount: number? }
export type Step = { id: string, objectives: { Objective }, rewards: { Reward } }

local FieldNotes: { [number]: { Step } } = {
	[1] = {
		{ id = "W1S1", objectives = { { id = "w1s1_catch", kind = "catchCount", count = 5 } }, rewards = { { kind = "gear", id = "Boots" } } },
		{ id = "W1S2", objectives = { { id = "w1s2_night", kind = "catchCondition", count = 1, condition = "Night" }, { id = "w1s2_crystal", kind = "collect", count = 1, material = "CaveCrystal" } }, rewards = { { kind = "gear", id = "Radar1" }, { kind = "scrap", amount = 500 }, { kind = "lure", id = "Lure1", amount = 3 } } },
		{ id = "W1S3", objectives = { { id = "w1s3_craft", kind = "craft", count = 1, lure = "Lure2" }, { id = "w1s3_rare", kind = "catchTier", count = 1, tier = "Rare" } }, rewards = { { kind = "spin", amount = 1 }, { kind = "lure", id = "Lure2", amount = 1 } } },
		{ id = "W1S4", objectives = { { id = "w1s4_epic", kind = "catchTierCondition", count = 1, tier = "Epic", condition = "Rain" } }, rewards = { { kind = "item", id = "WardenHorn", amount = 1 } } },
		{ id = "W1S5", objectives = { { id = "w1s5_horn", kind = "soundHorn", count = 1, condition = "Night" } }, rewards = { { kind = "encounter", id = "Gaiabloom" } } },
	},
	-- World 2, Frostbyte. No gear rewards yet (Radar2 is not buyable), so the steps pay Scrap, lures and spins instead.
	-- The horn is the same WardenHorn item as World 1; a second copy is harmless because it is never consumed.
	[2] = {
		{ id = "W2S1", objectives = { { id = "w2s1_catch", kind = "catchCount", count = 8 } }, rewards = { { kind = "scrap", amount = 800 }, { kind = "lure", id = "Lure1", amount = 3 } } },
		{ id = "W2S2", objectives = { { id = "w2s2_night", kind = "catchCondition", count = 1, condition = "Night" }, { id = "w2s2_core", kind = "collect", count = 1, material = "FrostCore" } }, rewards = { { kind = "scrap", amount = 1500 }, { kind = "lure", id = "Lure2", amount = 2 }, { kind = "spin", amount = 1 } } },
		{ id = "W2S3", objectives = { { id = "w2s3_craft", kind = "craft", count = 1, lure = "Lure2" }, { id = "w2s3_rare", kind = "catchTier", count = 1, tier = "Rare" } }, rewards = { { kind = "spin", amount = 2 }, { kind = "lure", id = "Lure2", amount = 1 } } },
		{ id = "W2S4", objectives = { { id = "w2s4_epic", kind = "catchTierCondition", count = 1, tier = "Epic", condition = "Blizzard" } }, rewards = { { kind = "item", id = "WardenHorn", amount = 1 }, { kind = "scrap", amount = 3000 } } },
		{ id = "W2S5", objectives = { { id = "w2s5_horn", kind = "soundHorn", count = 1, condition = "Night" } }, rewards = { { kind = "encounter", id = "Skaddle" } } },
	},
	-- World 3, Neon Nexus. Step 2 pays the Jet Boost (GAME_DESIGN gear table). R8 (Ethan, section 2): ordinary ship progression never needs an
	-- Epic, a weather event, a Chase or a mount, and the Warden's Core gates the last part, so the whole chain runs on Commons, Uncommons and
	-- the always-on night (Worlds[3].fixedClock: Night counts at once and the horn needs no Power Surge). Step 3 asks an Uncommon (Mags) where
	-- the other worlds ask a Rare, step 4 three Uncommons and two Surge Cells where they ask a weather Epic. The roster is complete (R9: Otis and Vivi are Rares, Kenshi an Epic), but the chain stays Common and Uncommon on purpose; a Rare or surge step may
	-- come back only as an optional one. Scrap pays small next to 7,000 Scrap/min: the prizes are items.
	[3] = {
		{ id = "W3S1", objectives = { { id = "w3s1_catch", kind = "catchCount", count = 10 } }, rewards = { { kind = "scrap", amount = 2000 }, { kind = "lure", id = "Lure1", amount = 3 } } },
		{ id = "W3S2", objectives = { { id = "w3s2_night", kind = "catchCondition", count = 2, condition = "Night" }, { id = "w3s2_shard", kind = "collect", count = 3, material = "DataShard" } }, rewards = { { kind = "gear", id = "JetBoost" }, { kind = "lure", id = "Lure2", amount = 2 }, { kind = "spin", amount = 1 } } },
		{ id = "W3S3", objectives = { { id = "w3s3_craft", kind = "craft", count = 1, lure = "Lure2" }, { id = "w3s3_uncommon", kind = "catchTier", count = 1, tier = "Uncommon" } }, rewards = { { kind = "spin", amount = 2 }, { kind = "lure", id = "Lure2", amount = 1 } } },
		{ id = "W3S4", objectives = { { id = "w3s4_uncommon", kind = "catchTier", count = 3, tier = "Uncommon" }, { id = "w3s4_cell", kind = "collect", count = 2, material = "SurgeCell" } }, rewards = { { kind = "item", id = "WardenHorn", amount = 1 }, { kind = "spin", amount = 1 } } },
		{ id = "W3S5", objectives = { { id = "w3s5_horn", kind = "soundHorn", count = 1, condition = "Night" } }, rewards = { { kind = "encounter", id = "Hephaestron" } } },
	},
}

return {
	FieldNotes = FieldNotes,
	HornItem = "WardenHorn", -- the item the finale needs; never consumed
}

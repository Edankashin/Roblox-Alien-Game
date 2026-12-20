--!strict
-- Ship modules per world. Each has three gates: Scrap, a key material, and assembly time at summed work speed 1x.
-- unlocksSlots: completing the module raises every station to this many slots (free slot growth, decision 16).
export type ModuleDef = { id: string, name: string, scrap: number, keyMaterial: string, keyCount: number, assemblySeconds: number, job: string, weight: number, unlocksSlots: number? }

local Worlds: { [number]: { ModuleDef } } = {
	-- World 1 pacing (2026-10-07, Ethan: not beatable in a day without hours of play; progress shows early, the goal far off;
	-- decision B14). Continuous play launches after about 3.9 h (tools/balance.py, optimistic) to 6 h (tools/progression_sim.py);
	-- one session a day launches on about day 5 at 30 min, day 6 at 45 min, day 10 at 20 min. Freebies are under 3% of the
	-- Scrap; the gates resting and offline time cannot pay are the night crystals, the rain shards and the Warden.
	[1] = {
		{ id = "HullFrame", name = "Hull Frame", scrap = 60, keyMaterial = "WreckPlate", keyCount = 3, assemblySeconds = 30, job = "Build", weight = 0.10 },
		{ id = "Thrusters", name = "Thrusters", scrap = 2000, keyMaterial = "Glowroot", keyCount = 4, assemblySeconds = 420, job = "Build", weight = 0.15, unlocksSlots = 2 },
		{ id = "LifePod", name = "Life Pod", scrap = 45000, keyMaterial = "CaveCrystal", keyCount = 9, assemblySeconds = 3600, job = "Spark", weight = 0.20 },
		{ id = "NavArray", name = "Nav Array", scrap = 180000, keyMaterial = "StormShard", keyCount = 12, assemblySeconds = 7200, job = "Spark", weight = 0.25, unlocksSlots = 3 },
		{ id = "EngineCore", name = "Engine Core", scrap = 600000, keyMaterial = "WardenCore", keyCount = 1, assemblySeconds = 14400, job = "Build", weight = 0.30 },
	},
	-- World 2, Frostbyte: assembly at 1.5x World 1. Scrap is keyed to what a median player carries in from the retuned World 1
	-- (about 5,000 Scrap/min of crew income, tools/balance.py): the first module costs about 12 minutes of that income, then a
	-- steady climb, so World 2 takes about 1.5 times World 1's play time (5.6 h continuous, day 7 at 30 min a day; decision B14).
	-- The Frost Engine takes Skaddle's Core from the finale.
	[2] = {
		{ id = "HeatShield", name = "Heat Shield", scrap = 60000, keyMaterial = "IcePlate", keyCount = 5, assemblySeconds = 90, job = "Build", weight = 0.10 },
		{ id = "IceDrill", name = "Ice Drill", scrap = 150000, keyMaterial = "GeyserPearl", keyCount = 5, assemblySeconds = 630, job = "Build", weight = 0.15, unlocksSlots = 2 },
		{ id = "CryoPod", name = "Cryo Pod", scrap = 300000, keyMaterial = "FrostCore", keyCount = 8, assemblySeconds = 5400, job = "Spark", weight = 0.20 },
		{ id = "BeaconArray", name = "Beacon Array", scrap = 600000, keyMaterial = "BlizzardShard", keyCount = 8, assemblySeconds = 10800, job = "Spark", weight = 0.25, unlocksSlots = 3 },
		{ id = "FrostEngine", name = "Frost Engine", scrap = 1000000, keyMaterial = "SkaddleCore", keyCount = 1, assemblySeconds = 21600, job = "Build", weight = 0.30 },
	},
}

-- World 3, Neon Nexus (R6): NOT in Worlds yet. tests/StorageMath needs a Storage.ModuleBonus row per module in Worlds and tools/balance.py
-- insists on exactly two worlds, so the coordinator moves this table into Worlds[3] (and adds the five ModuleBonus rows) the day
-- Worlds[3].built flips. Pacing (coordinator, docs/production/reviews/2026-12-19_progression.md): a flat 6 to 7 h from arriving to the
-- last module, not World 2's 1.57x. World 2 ends at about 7,000 Scrap/min, 6.5 h x 60 x 7,000 = 2.7 M, with the world's own growth about 3.0 M:
-- weights 1 to 5 give 200k, 400k, 600k, 800k, 1M (the progression report's 205k..1.02M, rounded). Assembly follows World 1's shape (a
-- short first module, 2 h last), not World 2's 1.5x, so the clock is Scrap-bound and time-gated only at the end. Key counts are low
-- (5, 4, 6, 8, 1) and no gating material is conditional (data/KeyMaterials: Data Shard and Surge Cell are 'Any'), so a player is never
-- idle on a weather window. The Holo Pod's Ice Plates (an 'Any' material, so no night wait) carry World 2 forward through the Outpost, as the design's Nav Array line says.
local Planned: { [number]: { ModuleDef } } = {
	[3] = {
		{ id = "CircuitHull", name = "Circuit Hull", scrap = 200000, keyMaterial = "DataShard", keyCount = 5, assemblySeconds = 120, job = "Build", weight = 0.10 },
		{ id = "PlasmaThrusters", name = "Plasma Thrusters", scrap = 400000, keyMaterial = "SurgeCell", keyCount = 4, assemblySeconds = 420, job = "Build", weight = 0.15 },
		{ id = "HoloPod", name = "Holo Pod", scrap = 600000, keyMaterial = "IcePlate", keyCount = 6, assemblySeconds = 2400, job = "Spark", weight = 0.20 },
		{ id = "LinkArray", name = "Link Array", scrap = 800000, keyMaterial = "DataShard", keyCount = 8, assemblySeconds = 3600, job = "Spark", weight = 0.25 },
		{ id = "NexusEngine", name = "Nexus Engine", scrap = 1000000, keyMaterial = "HephaestronCore", keyCount = 1, assemblySeconds = 7200, job = "Build", weight = 0.30 },
	},
}

return { Worlds = Worlds, Planned = Planned }

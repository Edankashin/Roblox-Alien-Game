--!strict
-- ReplicatedStorage.Shared.data.EconomyTrial: the Round 17 development economy (owner, 2026-12-24: "fix the progression wall",
-- Life Pod at 10,000 as the preferred development candidate, reversible, production defaults preserved). Nothing here applies
-- unless data/Flags.EconTrial is true, and that flag is false by default: only the dev.*.project.json and qa.*.project.json
-- places turn it on through ReplicatedStorage.DevFlags. With the flag off the ship parts cost exactly what data/Modules says.
-- TO REVERT: set EconTrial to false in the DevFlags attributes (or empty Modules below).
-- Each row overrides only the fields it names for one part of one world (data/Modules ids). The study behind the numbers:
-- docs/production/reviews/2026-12-24_economy_round17.md (tools/economy_r17.py) and the Round 17 report's real playthrough.
export type Override = { scrap: number?, assemblySeconds: number?, keyCount: number? }

-- World 1 is backed by a genuine no-pass playthrough (Round 17 report): Life Pod paid at 18:09 with 10,000; the nine night
-- crystals, not the Scrap, set that time. Worlds 2 and 3 come from the calibrated model only (tools/economy_r17.py "Trial A",
-- raised by about a third because the real run earned faster than the model once its slots were filled): NOT yet played.
-- World 3 prices here are the prices paid (the override runs after data/Modules DevScrapScale).
local Modules: { [number]: { [string]: Override } } = {
	[1] = {
		LifePod = { scrap = 10000, assemblySeconds = 600 },
		NavArray = { scrap = 30000, assemblySeconds = 900, keyCount = 6 }, -- 12 rain-only shards were about four rain windows (roughly 40 minutes of weather luck)
		EngineCore = { scrap = 90000, assemblySeconds = 1800 },
	},
	[2] = {
		HeatShield = { scrap = 50000 },
		IceDrill = { scrap = 80000, assemblySeconds = 300 },
		CryoPod = { scrap = 100000, assemblySeconds = 900, keyCount = 6 },
		BeaconArray = { scrap = 120000, assemblySeconds = 1500, keyCount = 5 },
		FrostEngine = { scrap = 150000, assemblySeconds = 2100 },
	},
	[3] = {
		CircuitHull = { scrap = 150000, assemblySeconds = 90 },
		PlasmaThrusters = { scrap = 220000, assemblySeconds = 240 },
		HoloPod = { scrap = 260000, assemblySeconds = 900 },
		LinkArray = { scrap = 280000, assemblySeconds = 1200 },
		CityGrid = { scrap = 180000, assemblySeconds = 300 },
		NexusEngine = { scrap = 300000, assemblySeconds = 2100 },
	},
}

return {
	Flag = "EconTrial",
	Modules = Modules,
}

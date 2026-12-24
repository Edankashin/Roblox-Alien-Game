--!strict
-- Ship modules per world. Each has three gates: Scrap, a key material, and assembly time at summed work speed 1x.
-- unlocksSlots: completing the module raises every station to this many slots (free slot growth, decision 16).
local Flags = require(script.Parent.Flags)
local EconomyTrial = require(script.Parent.EconomyTrial)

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
	-- World 3, Neon Nexus (R6 pacing, moved into Worlds in R8 lane A; Worlds[3].built stays false until the Studio run). Pacing (coordinator,
	-- docs/production/reviews/2026-12-19_progression.md): a flat 6 to 7 h from arriving to the last module, not World 2's 1.57x. World 2 ends at
	-- about 7,000 Scrap/min, 6.5 h x 60 x 7,000 = 2.7 M, with the world's own growth about 3.0 M: weights 1 to 5 give 200k, 400k, 600k, 800k, 1M
	-- (the progression report's 205k..1.02M, rounded). Assembly follows World 1's shape (a short first module, 2 h last), so the clock is
	-- Scrap-bound and time-gated only at the end. Key counts are low and every gating material is an 'Any' node on the Rooftops floor (data/
	-- KeyMaterials: Data Shard and Surge Cell), so no Epic, weather, mount or parkour gates the ship (Ethan, R8 section 2). R8 changes: the Holo
	-- Pod takes Surge Cells (World 2's Ice Plates cannot be gathered in this place); the Link Array is the Tinker job's module, so the Gadget
	-- Nook's crew speeds a ship part like the Build and Spark stations do. The last part still takes the Warden's Core (Field Notes finale).
	[3] = {
		{ id = "CircuitHull", name = "Circuit Hull", scrap = 200000, keyMaterial = "DataShard", keyCount = 5, assemblySeconds = 120, job = "Build", weight = 0.10 },
		{ id = "PlasmaThrusters", name = "Plasma Thrusters", scrap = 400000, keyMaterial = "SurgeCell", keyCount = 4, assemblySeconds = 420, job = "Build", weight = 0.12 },
		{ id = "HoloPod", name = "Holo Pod", scrap = 600000, keyMaterial = "SurgeCell", keyCount = 6, assemblySeconds = 2400, job = "Spark", weight = 0.18 },
		{ id = "LinkArray", name = "Link Array", scrap = 800000, keyMaterial = "DataShard", keyCount = 8, assemblySeconds = 3600, job = "Tinker", weight = 0.20 },
		-- R12 prototype (owner, 2026-12-23): "Light Up Neon Nexus", a midpoint objective that splits the Nexus Engine's saving stretch (1,000,000 at
		-- the live costs, 2,000,000 at the 2x dev scale) into two: this 500,000 plus an Engine of 500,000, the same 1,000,000 in all. Finishing it
		-- lights the whole city (data/CityAlive GridPoints) and adds a deck-light ring to the ship (data/Camp). A short assembly, an 'Any' key node.
		{ id = "CityGrid", name = "Light Up Neon Nexus", scrap = 500000, keyMaterial = "SurgeCell", keyCount = 5, assemblySeconds = 600, job = "Spark", weight = 0.15 },
		{ id = "NexusEngine", name = "Nexus Engine", scrap = 500000, keyMaterial = "HephaestronCore", keyCount = 1, assemblySeconds = 7200, job = "Build", weight = 0.25 },
	},
}

-- Dev testing, owner approved 2026-12-23: World 3 module Scrap costs at 2x. Revert by changing the 2 to 1 (or emptying the table). The tools
-- (tools/economy_r12.py) read the rows above unscaled and apply their own scale, so a sim never double-counts this.
local DevScrapScale: { [number]: number } = { [3] = 2 }
for worldId, scale in pairs(DevScrapScale) do
	local defs: { ModuleDef } = Worlds[worldId] or {}
	for _, def in ipairs(defs) do
		def.scrap = math.floor(def.scrap * scale + 0.5)
	end
end

-- Round 17 development economy (data/EconomyTrial), applied after the scale above so a trial price is the price paid. Off unless
-- data/Flags.EconTrial is on (dev and private QA places only); a production place never runs this loop's body.
if Flags.EconTrial then
	for worldId, rows in pairs(EconomyTrial.Modules) do
		for _, def in ipairs(Worlds[worldId] or {}) do
			local row = rows[def.id]
			if row ~= nil then
				def.scrap = row.scrap or def.scrap
				def.assemblySeconds = row.assemblySeconds or def.assemblySeconds
				def.keyCount = row.keyCount or def.keyCount
			end
		end
	end
end

return { Worlds = Worlds, DevScrapScale = DevScrapScale }

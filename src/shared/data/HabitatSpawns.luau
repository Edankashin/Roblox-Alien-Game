--!strict
-- ReplicatedStorage.Shared.data.HabitatSpawns: where each World 1 species lives (Round 19A, behind data/Flags.Round19A; owner: "Aliens
-- appear to be randomly placed in fields"). The Spawner still chooses tier and species as before, then seats the alien on a free point of
-- a habitat of the species' kind in an allowed ring (Shared/HabitatMath, rows from data/WorldGen1R19 Habitats). Every number here.

local data = {
	-- species -> habitat kinds it lives in, with a reason. Kinds: clover, dandelion, bloom, den, ridge, stream, grove, cave, glade, viewpoint.
	homes = {
		Mossbop = { "clover" }, -- a moss ball sits in the clover hollows
		Puffpuff = { "dandelion" }, -- a dandelion puff lives in the dandelion drifts
		Buzzlebee = { "bloom" }, -- a bee works the flower beds
		Sparkfox = { "den" }, -- a fox keeps a den
		Thunderhog = { "ridge" }, -- a stormy hedgehog on the rocky ridges
		Lanternewt = { "stream" }, -- a newt by the water
		Glimmo = { "grove" }, -- a jelly firefly under the trees
		Twiglet = { "grove" }, -- a stick bug among the trunks
		Zapfinch = { "grove", "glade" }, -- a bird in the canopy clearings
		Pebblet = { "cave" }, -- a pebble in the rock
		Snailbyte = { "cave" }, -- a snail on damp stone
		Rocklobber = { "cave", "stream" }, -- a crab in the cave mouth or the stream bed
		Gloomoth = { "cave" }, -- a moth in the dark
		Wisplet = { "grove", "glade" }, -- a wisp in the forest glades at night
		Spookum = { "cave", "grove" }, -- a ghost where it is dim
		Gaiabloom = { "glade", "viewpoint" }, -- the stag stands where flowers can bloom under it, in the open
		Radish = { "viewpoint" }, -- the sun disk waits on the highest ground
		Panpipe = { "ridge", "viewpoint" }, -- the goat on the crags
		Nebulyn = { "viewpoint" }, -- the star cloud on the open height
	} :: { [string]: { string } },

	-- tier -> habitat rings it may live in (1 near camp .. 4 hidden or high). A tier with no matching habitat in these rings falls back to
	-- the nearest ring that has one.
	tierRings = {
		Common = { 1, 2 },
		Uncommon = { 2, 3 },
		Rare = { 3 },
		Epic = { 3, 4 },
		Legendary = { 4 },
		Cosmic = { 4 },
		Secret = { 4 },
	} :: { [string]: { number } },

	-- tier -> how many of one species appear together at one habitat, on neighbouring points. Every other tier: alone.
	groups = {
		Common = { min = 2, max = 3 },
	} :: { [string]: { min: number, max: number } },
	clusterReachStuds = 12, -- the neighbours of a group stand within this of the first one

	minSpacingStuds = 4.5, -- two aliens are never closer than this on a habitat point
	perHabitat = { Common = 4, Uncommon = 3 } :: { [string]: number }, -- of one tier living at one habitat at a time
	perHabitatDefault = 1, -- Rare and better: one, so finding it stays an event
	worldCap = 56, -- wild aliens in World 1 when the habitat rows are loaded: 21 habitats, two or three each (first Studio run, 2026-12-25)
	wildCapScale = 1.35, -- World 1's wild cap grows with the playable area (Config.SpawnMaxWild times this), under the flag

	-- Standing quotas (owner, round 19A: "do not guarantee rare encounters in every habitat"). The approved roll weights (data/Tiers shares,
	-- unchanged) decide what is ROLLED; the quotas keep what STANDS in the world at those weights, so a skipped Common roll or a Common
	-- the players keep catching cannot let Rares pile up. A tier may stand at most ceil(share% x worldCap x headroom) aliens, Rare or better
	-- together at most ceil(their summed share% x worldCap x headroom), and at most maxRareHabitatShare of all habitats may hold one. A
	-- roll for a full tier is drawn again among the tiers with room, by their own roll weights. Common has no quota (it fills the rest).
	-- Tiers with share 0 (Cosmic outside a shower, Secret) never roll; they come only through their own paths (shower, weekly, season).
	quota = {
		headroom = 1.0, -- 1 = the standing mix may not exceed the rolled mix; raise it only by a recorded decision
		rareOrBetterFrom = "Rare",
		keepTierBelow = "Rare", -- a roll of a tier below this with no species in its biome now (a Day-only bee at night) is tried in the other habitat biomes before it falls a tier; this tier and better fall down as before
		maxRareHabitatShare = 0.6, -- of the habitats, at most this share holds a Rare or better at once
	},

	-- Rotation: a wild alien that has lived its lifetime (jittered per alien) and has no player within safeDistanceStuds (so never one being
	-- targeted or caught) leaves, and the next roll takes its slot at the approved odds. Reserved aliens (the tutorial's trainee, a Warden),
	-- timed ones, the Alien of the Week and a season's event aliens never rotate. At most perTick leave per tick.
	rotation = {
		lifeSeconds = {
			Common = 1500,
			Uncommon = 1200,
			Rare = 900,
			Epic = 900,
			Legendary = 900,
			Cosmic = 600,
			Secret = 900,
		} :: { [string]: number },
		jitter = 0.25, -- each alien's lifetime is x (1 - jitter .. 1 + jitter)
		safeDistanceStuds = 70,
		perTick = 1,
	},
}

return data

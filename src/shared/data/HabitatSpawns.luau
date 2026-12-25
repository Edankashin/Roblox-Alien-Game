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
}

return data

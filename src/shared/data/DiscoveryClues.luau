--!strict
-- ReplicatedStorage.Shared.data.DiscoveryClues: the environmental clues that tell a player an Uncommon-or-rarer alien is near, before the alien
-- itself shows (Round 19C, Flags.Round19C). Cosmetic and client-drawn from server-known facts (the wild part's SpeciesId, Tier and Habitat
-- attributes, the habitat rows of the world, data/Behavior locomotion): nothing here decides an outcome. Logic: Shared/DiscoveryCluesMath,
-- drawing: Client/World/DiscoveryClues. Every number here, never in code.
return {
	Tiers = { Uncommon = true, Rare = true, Epic = true, Legendary = true, Cosmic = true, Secret = true } :: { [string]: boolean },

	-- Distance band (studs, flat, from the local player to the alien): invisible beyond ShowFrom, fully there from FullBy, fading again from
	-- FadeFrom as the player arrives, gone at GoneBy (the alien itself is in view by then).
	Band = { ShowFrom = 130, FullBy = 90, FadeFrom = 34, GoneBy = 14 },
	MaxActive = 4, -- clue sets drawn at once (nearest first)
	ScanSeconds = 0.25, -- how often the wild folder is read for candidates
	PoolParts = 64, -- parts made once and reused; a clue set that finds the pool empty is skipped

	-- Which clue a species leaves: a species row first, then the kind of the habitat it stands in, then its locomotion (data/Behavior).
	BySpecies = { Zapfinch = "feathers" } :: { [string]: string }, -- birds drop feathers under their perches
	ByHabitatKind = { stream = "ripples" } :: { [string]: string }, -- water species near a lake or stream ring the surface
	ByLocomotion = {
		hop = "footprints",
		walk = "footprints",
		trot = "footprints",
		scuttle = "footprints",
		hover = "vegetation", -- a hoverer stirs the grass it passes over
	} :: { [string]: string },
	Fallback = "footprints",

	Footprints = { Count = 7, SpacingStuds = 2.6, TrailEndShort = 3.5, SideStuds = 0.5, JitterStuds = 0.35, Size = { 0.7, 0.05, 1.0 }, Color = "3B2A22", Transparency = 0.12, LeadStuds = 6 },
	Vegetation = { Tufts = 5, RadiusStuds = 5, Blades = 3, BladeSize = { 0.18, 1.5, 0.18 }, Color = "5F9C3F", Color2 = "7DBA52", SwayDegrees = 9, SwaySeconds = 1.6, NearStuds = 28 },
	Ripples = { Rings = 3, StartStuds = 0.8, EndStuds = 5.5, PeriodSeconds = 2.6, Thickness = 0.06, Color = "DDF4FF", Transparency = 0.35, RadiusStuds = 3 },
	Feathers = { Count = 6, RadiusStuds = 4.5, Size = { 0.16, 0.03, 0.75 }, Colors = { "8FD8F0", "FFFFFF", "BFEAF7" }, DriftStuds = 0.25, DriftSeconds = 3.2 },
}

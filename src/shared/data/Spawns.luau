--!strict
-- Which species can appear where and when. The spawner picks a tier by luck-adjusted share,
-- then a species of that tier that is available in the biome under the current condition.
-- "Any" species are always available; "Day", "Night" and a weather id ("Rain", "Blizzard") only during that condition.
export type BiomeTable = { [string]: { string } }

local Biomes: { [string]: BiomeTable } = {
	Meadow = {
		Any = { "Mossbop", "Puffpuff", "Sparkfox" },
		Day = { "Buzzlebee" },
		Night = {},
		Rain = { "Thunderhog" },
		Shower = { "Radish" }, -- Cosmics only exist during a Meteor Shower
	},
	Forest = {
		Any = { "Glimmo", "Twiglet", "Zapfinch" },
		Day = {},
		Night = { "Lanternewt" },
		Rain = {},
		Shower = { "Radish" },
	},
	Cave = {
		Any = { "Pebblet", "Snailbyte", "Rocklobber" },
		Day = {},
		Night = { "Gloomoth" },
		Rain = {},
		Shower = { "Radish" },
	},
	-- World 2, Frostbyte. Blizzard is its special weather; Frostfang is the only species that rolls in it.
	Snowfield = {
		Any = { "Flufflet", "Snowbun", "Reindazzle" },
		Day = { "Pengoo" },
		Night = {},
		Blizzard = { "Frostfang" },
		Shower = { "Fenripup" },
	},
	IceCave = {
		Any = { "Drippo", "Chipmole", "Shellberg" },
		Day = {},
		Night = { "Flapsicle", "Shimmerlynx" },
		Blizzard = {},
		Shower = { "Fenripup" },
	},
	GeyserField = {
		Any = { "Kettlepuff", "Toastoad", "Emberchin", "Capybubble" },
		Day = {},
		Night = {},
		Blizzard = {},
		Shower = { "Fenripup" },
	},
	-- World 3, Neon Nexus (R8 lane A). The whole district is the base biome Rooftops (streets, plazas and rooftops: Dot and Mags); the Server
	-- Farm is a region west of the plaza (data/NeonNexus Regions) and holds Kevin, the Epic. World 3 is always night, so "Night" is always
	-- on there. Undercity has no species yet (Nori, Benny and Otis come with the rest of the roster) and no region, so nothing rolls from it.
	Rooftops = {
		Any = { "Dot", "Mags" },
		Day = {},
		Night = {},
		PowerSurge = {},
		Shower = {},
	},
	ServerFarm = {
		Any = { "Dot", "Mags" }, -- Commons and Uncommons wander in, so a Common always exists in the biome (the tier roll never comes up empty)
		Day = {},
		Night = { "Kevin" },
		PowerSurge = {},
		Shower = {},
	},
	Undercity = {
		Any = {},
		Day = {},
		Night = {},
		PowerSurge = {},
		Shower = {},
	},
}

return {
	Biomes = Biomes,
	-- The biomes each world's layout draws, by world id: the base biome first, then its two regions
	-- (data/Meadow.luau and data/Frostbyte.luau Regions; Shared/Place picks the world the place runs).
	LiveBiomes = {
		[1] = { "Meadow", "Forest", "Cave" },
		[2] = { "Snowfield", "IceCave", "GeyserField" },
		[3] = { "Rooftops", "ServerFarm" }, -- Undercity joins when it has species and a region
	},
}

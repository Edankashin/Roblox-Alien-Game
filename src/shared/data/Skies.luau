--!strict
-- ReplicatedStorage.Shared.data.Skies: the sky of a world whose board asks for its own (World.SkyDome draws it on the client; made
-- 2026-12-16). Blocky like everything else: rings of flat colour from the horizon up, clouds and stars of square cells, planets in
-- pixel rows. A world without a row keeps the engine's sky. Colours are hex, `horizon` first, then up to the zenith;
-- `night` is the same list for the night hours (a world that is always night gives only `day`). A heavy haze (fog, rain, a blizzard:
-- data/Lighting Atmosphere) washes the whole sky toward its own colour, so the weather still reads.
export type Cloud = { color: string, shade: string, count: number, low: number, high: number } -- low, high: degrees above the horizon
export type Planet = { yaw: number, pitch: number, radius: number, color: string, shade: string, ring: string?, glow: string? } -- radius in studs at Build.Radius; glow: a lit rim (an eclipse)
export type AuroraBand = { yaw: number, wide: number, pitch: number, waves: number, sway: number, tall: number, low: string, high: string } -- degrees; tall in studs at Build.Radius
export type Aurora = { strength: number, dayShare: number, bands: { AuroraBand } } -- strength: how much of its colour the lowest cell keeps at night; dayShare of that by day
export type Sky = {
	day: { string },
	night: { string }?,
	clouds: Cloud?,
	stars: number, -- how many; shown as the sky darkens, always in a world with no `night`
	starColors: { string },
	planets: { Planet },
	aurora: Aurora?,
}

local Build = {
	Radius = 900, -- studs from the world's middle
	-- Every ring, cloud row, star and aurora cell is one draw call, so the amounts follow the device (World 2 at full cost 680 of them in
	-- view, measured 2026-12-16): `Full` on a computer or console, `Light` on a touch device.
	Full = { Rings = 34, CloudRows = 3, CloudShare = 1, StarShare = 0.6, AuroraColumns = 32, AuroraRows = 6 },
	Light = { Rings = 20, CloudRows = 2, CloudShare = 0.6, StarShare = 0.2, AuroraColumns = 18, AuroraRows = 3 },
	AuroraInward = 120, -- studs nearer than the rings, so a curtain never cuts through them
	LowestDegrees = -50, -- below the horizon, so a floating world's edge shows sky, not a black gap
	ZenithDegrees = 62, -- the last colour is reached here
	CellStuds = 12, -- a cloud or planet cell
	StarStuds = 8,
	TurnDegreesPerSecond = 0.12, -- the slow drift of clouds and stars; none under Reduced Motion
	CheckSeconds = 0.5, -- how often the colours follow the clock and the weather
	Dawn = { 5.5, 7 }, -- ClockTime hours over which night gives way to day
	Dusk = { 17.5, 19 },
	HazeFrom = 3, -- Atmosphere Haze from which the sky washes toward the haze colour, and where it is full
	HazeFull = 5,
	HazeMost = 0.85,
}

local Worlds: { [number]: Sky } = {
	-- Starhaven: a lilac evening with a pink horizon, pink-white clouds, a pale ringed moon
	[0] = {
		day = { "FFC2D8", "DCA0EC", "AE88F2", "8676EE", "6A60E0" },
		night = { "8A6BC0", "6A58B4", "4A4698", "34347C", "262660" },
		clouds = { color = "FFEAF8", shade = "F2C6EC", count = 20, low = 4, high = 30 },
		stars = 90,
		starColors = { "FFFFFF", "FFE9B0", "FFD0F0" },
		planets = { { yaw = -38, pitch = 24, radius = 92, color = "FBE3D2", shade = "EBB9C2", ring = "FFD98A" } },
	},
	-- Verdant: the board's clear bright day over pale hills, blocky white clouds; a deep blue night for the Starhollow Forest
	[1] = {
		day = { "C6ECFF", "8CD2FF", "52B0FC", "3694F4", "2874E4" },
		night = { "4E6CB4", "3A5298", "2A3C80", "1E2C66", "162052" },
		clouds = { color = "FFFFFF", shade = "D8EAFA", count = 22, low = 5, high = 34 },
		stars = 160,
		starColors = { "FFFFFF", "BFE4FF", "FFF0B8" },
		planets = {},
	},
	-- Frostbyte: a violet-blue arctic dusk with green and violet curtains, stronger at night
	[2] = {
		day = { "8CA0F2", "5C6EE2", "404EC8", "2E39A4", "222A7C" },
		night = { "4652B4", "343C98", "262C7C", "1B1F62", "13164C" },
		clouds = { color = "E4ECFF", shade = "B4C0F4", count = 14, low = 4, high = 26 },
		stars = 200,
		starColors = { "FFFFFF", "BFEFFF", "E0C8FF" },
		planets = {},
		aurora = {
			strength = 0.85,
			dayShare = 0.85,
			bands = {
				{ yaw = -8, wide = 120, pitch = 20, waves = 1.5, sway = 5, tall = 210, low = "5CF2C0", high = "7C6CF8" },
				{ yaw = 30, wide = 90, pitch = 33, waves = 1.2, sway = 5, tall = 170, low = "7CF5D8", high = "C48CFF" },
				{ yaw = 180, wide = 130, pitch = 24, waves = 1.7, sway = 5, tall = 200, low = "5CF2C0", high = "A88CFF" },
			},
		},
	},
	-- Neon Nexus: deep blue over a magenta and orange city glow
	[3] = {
		day = { "EE86C6", "9C52CC", "5646C0", "363CA4", "23276C" },
		clouds = { color = "8E5CD0", shade = "6A48B4", count = 16, low = 3, high = 24 },
		stars = 120,
		starColors = { "FFFFFF", "9FE8FF", "FFB0F0" },
		planets = { { yaw = 24, pitch = 20, radius = 64, color = "FFC08A", shade = "F08AA0" } },
	},
	-- Emberfall: a burning dusk, smoke clouds, a crescent eclipse
	[4] = {
		day = { "F59A60", "C45A6E", "8A4580", "5A3876", "3A2A5E" },
		night = { "B44A48", "7E3658", "522C58", "36244C", "241A3A" },
		clouds = { color = "9A5C82", shade = "74466E", count = 22, low = 4, high = 34 },
		stars = 60,
		starColors = { "FFD9A0", "FFB070" },
		planets = { { yaw = -44, pitch = 30, radius = 70, color = "5A3768", shade = "4C305E", glow = "FFB050" } },
	},
	-- Pearlreef: light from the surface far above, deep blue at the reef's edge
	[5] = {
		day = { "1458A4", "1670BC", "2090D0", "4CBCE6", "94E4F6" },
		night = { "0E3F86", "145298", "1C68AA", "2A80BA", "469CCB" },
		stars = 0,
		starColors = {},
		planets = {},
	},
	-- Dreamdrift: periwinkle over a pink cloud sea
	[6] = {
		day = { "F8B8EE", "C89CF6", "9488F4", "6C7AEC", "525EDC" },
		night = { "A888D8", "7E70C8", "5A58B0", "40449A", "30347E" },
		clouds = { color = "FFF2FC", shade = "F0CCF2", count = 34, low = 1, high = 36 },
		stars = 110,
		starColors = { "FFF0A8", "FFFFFF", "FFC8F0" },
		planets = {},
	},
	-- The Eclipse: violet space with a magenta glow at the rim, thick stars, a far blue planet (the eclipse itself is the world's great ring)
	[7] = {
		day = { "6A2A9C", "40207C", "26165A", "160F3E", "0C0A28" },
		clouds = { color = "7A44B8", shade = "5C349A", count = 18, low = 6, high = 44 },
		stars = 380,
		starColors = { "FFFFFF", "E0B8FF", "FF9CF0", "9FE0FF" },
		planets = { { yaw = -52, pitch = 34, radius = 58, color = "8C86D8", shade = "5A55A8" } },
	},
}

return { Build = Build, Worlds = Worlds }

--!strict
-- The look of the light per world and per condition (docs/vault/06-art-pipelines/Look-Plan.md, pass L1).
-- The client's LightingDirector merges Base <- Worlds[worldId] <- one condition look per active condition
-- (later entries in ConditionOrder win) and tweens Lighting, its Atmosphere, Bloom, ColorCorrection and
-- SunRays to the result over Config.LightingTweenSeconds. A condition can be refined for one world
-- (WorldConditions) and, inside that world, for the biome the player stands in (BiomeConditions): each
-- refinement merges straight after the condition it refines. ClockTime itself stays the server's (WorldClock).
-- Colours are RGB 0..255 triples. Sky ids of 0 keep the place's own sky. The place-level engine settings sit at the
-- bottom of the table (Style, PrioritizeLightingQuality, Technology): Lighting.LightingStyle supersedes
-- Lighting.Technology, which stays only as the fallback for older clients (docs/vault/04-roblox-engine/Lighting-Style.md).

export type Rgb = { number }
export type Atmosphere = { Density: number?, Offset: number?, Color: Rgb?, Decay: Rgb?, Glare: number?, Haze: number? }
export type Bloom = { Intensity: number?, Size: number?, Threshold: number? }
export type ColorCorrection = { Brightness: number?, Contrast: number?, Saturation: number?, TintColor: Rgb? }
export type SunRays = { Intensity: number?, Spread: number? }
export type Sky = { Bk: number, Dn: number, Ft: number, Lf: number, Rt: number, Up: number, SunAngularSize: number?, StarCount: number? }
-- The ground's colour while the look applies: each ground part's day colour lerped toward `color` by `strength` (0 to 1).
-- The ground is every part tagged GroundTag (the server tags the floor and the biome patches, Services/Meadow); a look with
-- no groundTint leaves the ground at its day colour, so the tint lifts by itself when the row stops applying.
export type GroundTint = { color: Rgb, strength: number }
export type Look = {
	Brightness: number?,
	Ambient: Rgb?,
	OutdoorAmbient: Rgb?,
	ColorShift_Top: Rgb?,
	EnvironmentDiffuseScale: number?,
	EnvironmentSpecularScale: number?,
	ExposureCompensation: number?,
	GlobalShadows: boolean?,
	ShadowSoftness: number?,
	Atmosphere: Atmosphere?,
	Bloom: Bloom?,
	ColorCorrection: ColorCorrection?,
	SunRays: SunRays?,
	Sky: Sky?,
	groundTint: GroundTint?,
}

-- A look per condition name (Conditions keys).
export type ConditionLooks = { [string]: Look }

-- Everything a look can set, with its default: the merge starts here so a tween always has a full target.
local Base: Look = {
	Brightness = 2,
	Ambient = { 70, 70, 70 },
	OutdoorAmbient = { 128, 128, 128 },
	ColorShift_Top = { 0, 0, 0 },
	EnvironmentDiffuseScale = 1,
	EnvironmentSpecularScale = 1,
	ExposureCompensation = 0,
	GlobalShadows = true,
	ShadowSoftness = 0.2,
	Atmosphere = { Density = 0.3, Offset = 0.25, Color = { 199, 170, 107 }, Decay = { 106, 112, 125 }, Glare = 0.2, Haze = 1 },
	Bloom = { Intensity = 0.6, Size = 24, Threshold = 1.5 },
	ColorCorrection = { Brightness = 0, Contrast = 0.1, Saturation = 0.1, TintColor = { 255, 255, 255 } },
	SunRays = { Intensity = 0.1, Spread = 0.6 },
	Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 14, StarCount = 2000 },
}

-- Per world (Worlds.luau ids). A world without an entry uses Base.
local Worlds: { [number]: Look } = {
	-- Verdant Crash Site, block cells (2026-10-21 worlds pass): the dioramas' warm toy light. A clear blue sky over a pale warm horizon
	-- (Blocky-Style E3: day blue 62B3EC over D8EEF5), warm sun on the tops (ColorShift_Top), soft but present shadows so every block
	-- edge reads, saturation lifted so the greens and the petals pop, a little bloom on the lanterns and the water, gentle sun rays.
	-- 2026-12-03 (B64): eased so the ground lands on the Verdant concept picture's rich emerald: at Brightness 2.3 and
	-- Saturation 0.26 a 4E9E3C grass tile rendered near-neon and a muted slate rock royal blue (seen in Play).
	-- (World 1 is below.) Starhaven, the home planet (board 00_Starhaven.jpg, 2026-12-16): a soft lilac evening sky with a pink horizon over
	-- warm sunlit cream stone: lilac air, a warm sun on the tops, the saturation of Verdant so the blossom and the grass stay clean.
	[0] = {
		Brightness = 1.45,
		Ambient = { 84, 72, 92 },
		OutdoorAmbient = { 120, 104, 108 },
		ColorShift_Top = { 40, 26, 10 },
		EnvironmentDiffuseScale = 0.6,
		EnvironmentSpecularScale = 0.6,
		ShadowSoftness = 0.4,
		Atmosphere = { Density = 0.3, Offset = 0.15, Color = { 214, 186, 246 }, Decay = { 250, 178, 214 }, Glare = 0.2, Haze = 1.8 },
		Bloom = { Intensity = 0.45, Size = 24, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.14, Saturation = 0.1, TintColor = { 255, 246, 240 } },
		SunRays = { Intensity = 0.12, Spread = 0.5 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 14, StarCount = 3000 },
	},
	[1] = {
		Brightness = 1.7,
		EnvironmentDiffuseScale = 0.6,
		OutdoorAmbient = { 112, 104, 108 }, -- deeper shade, as the board (median light 0.45; the old {140, 136, 122} gave 0.55)
		ColorShift_Top = { 44, 28, 4 },
		EnvironmentSpecularScale = 0.6,
		ShadowSoftness = 0.35,
		Atmosphere = { Density = 0.27, Offset = 0.2, Color = { 216, 236, 244 }, Decay = { 98, 170, 230 }, Glare = 0.3, Haze = 1 },
		Bloom = { Intensity = 0.4, Size = 22, Threshold = 1.6 },
		ColorCorrection = { Contrast = 0.14, Saturation = 0.08, TintColor = { 255, 246, 228 } },
		SunRays = { Intensity = 0.12, Spread = 0.5 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 16, StarCount = 3000 },
	},
	-- Neon Nexus, the night city (preview): a deep navy sky over a violet-blue haze, dim blue ambient so the cyan, magenta and amber
	-- neon (data/WorldKit recipes) is what lights the streets, bloom raised so the neon glows, saturation up, the exposure
	-- eased down. It applies day and night: the city is a night place, and the plain Night condition row merges over it.
	[3] = {
		Brightness = 1.2,
		Ambient = { 38, 44, 78 },
		OutdoorAmbient = { 58, 66, 112 },
		ColorShift_Top = { 40, 20, 80 },
		ExposureCompensation = -0.2,
		EnvironmentSpecularScale = 1,
		ShadowSoftness = 0.4,
		Atmosphere = { Density = 0.38, Offset = 0.1, Color = { 70, 44, 130 }, Decay = { 150, 54, 180 }, Glare = 0, Haze = 2.4 },
		Bloom = { Intensity = 0.35, Size = 14, Threshold = 1.7 },
		ColorCorrection = { Contrast = 0.12, Saturation = 0.25, TintColor = { 220, 226, 255 } },
		SunRays = { Intensity = 0, Spread = 0.4 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 8, StarCount = 2500 },
	},
	-- Pearlreef, the living ocean (preview, 2026-12-03): bright turquoise underwater daylight, as the concept picture 05_Pearlreef.jpg.
	-- There is no water volume and no ceiling part (the look data cannot place one), so the feeling is built from the light alone:
	-- a thick near haze (Density 0.7, Offset 0, Haze 4.5) in turquoise 2FB8CC that also fills the sky, a deep-blue Decay 1670B8 so the
	-- far reef sinks into blue-green, aqua ambient so shadows stay turquoise, a green-aqua ColorShift_Top and a faint aqua TintColor (eased 2026-12-16: the strong one turned the gold and the pink coral green) as a
	-- soft caustic-like wash, wide strong sun rays for the light shafts, bloom up for the pearl and coral tips, saturation up for the candy colours, no stars.
	[5] = {
		Brightness = 1.1,
		Ambient = { 112, 108, 136 }, -- 2026-12-16: the blue shade (70 96 130) turned every coral mauve
		OutdoorAmbient = { 156, 148, 176 },
		ColorShift_Top = { 10, 40, 50 },
		ExposureCompensation = -0.1,
		EnvironmentSpecularScale = 0.8,
		ShadowSoftness = 0.6,
		Atmosphere = { Density = 0.42, Offset = 0.1, Color = { 70, 178, 220 }, Decay = { 30, 120, 200 }, Glare = 0.1, Haze = 2.4 },
		Bloom = { Intensity = 0.45, Size = 18, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.08, Saturation = 0.1, TintColor = { 240, 252, 255 } },
		SunRays = { Intensity = 0.35, Spread = 1 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 10, StarCount = 0 },
	},
	-- Dreamdrift, the dream toybox (preview, 2026-12-03): a soft pastel dusk as the concept picture 06_Dreamdrift.jpg, eased in round 2
	-- because round 1 bleached every region to one pale lilac from above: Brightness 1.7 -> 1.35, bloom 1.1 -> 0.6 with Threshold 1.25
	-- (only the neon glows bloom), the haze thinned (Density 0.3, Haze 1.6) and its pink-lavender Color F6C4E8 over a lavender Decay
	-- 966ED2 kept for the far isles, lavender ambient (Ambient 8C6EAA, OutdoorAmbient BEA0D7) so shadows stay violet, a plum
	-- ColorShift_Top, the exposure eased, a lighter pink TintColor and saturation up (0.22) so the ground colours of the regions hold
	-- apart, faint rays and a thin scatter of stars. Day and night: the plain Night condition merges over it.
	[6] = {
		Brightness = 0.85,
		Ambient = { 150, 122, 156 }, -- 2026-12-16: the blue shade (64 5E 96) turned the pink cliffs mauve; the side toward the camp is always in shade
		OutdoorAmbient = { 190, 158, 188 },
		ColorShift_Top = { 14, 4, 22 },
		ExposureCompensation = -0.2,
		EnvironmentSpecularScale = 0.7,
		ShadowSoftness = 0.55,
		Atmosphere = { Density = 0.26, Offset = 0.15, Color = { 196, 182, 246 }, Decay = { 150, 120, 220 }, Glare = 0.2, Haze = 1.6 },
		Bloom = { Intensity = 0.3, Size = 12, Threshold = 1.9 },
		ColorCorrection = { Contrast = 0.06, Saturation = 0.14, TintColor = { 252, 246, 255 } },
		SunRays = { Intensity = 0.1, Spread = 0.6 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 12, StarCount = 3000 },
	},
	-- Emberfall, the ancient volcanic frontier (preview, 2026-12-03): a warm dark red-orange dusk as the concept picture ember_earlier.jpg.
	-- A smoky orange haze (Atmosphere Color D66234 over a deep red Decay 6E2828, Density 0.42, Haze 2.8) tints the sky and the far
	-- ridges, a warm brown-red ambient (Ambient 78463C, OutdoorAmbient AA6E5A) keeps the basalt readable and never black, an orange
	-- ColorShift_Top lights the tops, bloom up (Intensity 1.1, Threshold 0.9) so the lava, the lanterns and the crater glow, a warm
	-- TintColor and saturation up so the orange stays clean against the dark rock, a red-orange sun glare and a thin scatter of stars.
	[4] = {
		Brightness = 1.05,
		Ambient = { 120, 70, 60 },
		OutdoorAmbient = { 170, 110, 90 },
		ColorShift_Top = { 90, 40, 10 },
		ExposureCompensation = -0.1,
		EnvironmentSpecularScale = 0.8,
		ShadowSoftness = 0.45,
		Atmosphere = { Density = 0.32, Offset = 0.15, Color = { 176, 100, 112 }, Decay = { 110, 54, 92 }, Glare = 0.2, Haze = 2 },
		Bloom = { Intensity = 0.45, Size = 18, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.08, Saturation = 0.08, TintColor = { 255, 242, 234 } },
		SunRays = { Intensity = 0.2, Spread = 0.6 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 14, StarCount = 800 },
	},
	-- The Eclipse, the void hub (preview, 2026-12-03): always night (data/Worlds fixedClock = 0, WorldConditions[7].Night below is the
	-- look it wears), as the concept picture 07_The_Eclipse.jpg: a violet-black void with a readable violet ambient so the grey
	-- stone, the gold trim and the paths read as shapes, a violet haze over a magenta horizon, bloom with a low threshold so the
	-- gate's gold ring, the magenta core, the crystals and the braziers glow, and a dense sky of stars.
	[7] = {
		Brightness = 1.3,
		Ambient = { 70, 56, 120 },
		OutdoorAmbient = { 100, 84, 160 },
		ColorShift_Top = { 60, 30, 110 },
		ExposureCompensation = -0.1,
		EnvironmentSpecularScale = 1,
		ShadowSoftness = 0.4,
		Atmosphere = { Density = 0.35, Offset = 0.1, Color = { 60, 34, 110 }, Decay = { 170, 70, 200 }, Glare = 0, Haze = 2.2 },
		Bloom = { Intensity = 0.4, Size = 16, Threshold = 1.6 },
		ColorCorrection = { Contrast = 0.12, Saturation = 0.25, TintColor = { 232, 220, 255 } },
		SunRays = { Intensity = 0, Spread = 0.4 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 8, StarCount = 5000 },
	},
	-- Frostbyte, block cells: crisp, cold and still colourful (not grey). A cold blue sky over a pale haze (78A8D6 over DDE8F2), cool
	-- light on the tops, the exposure eased a touch so the snow never clips white, bloom a little stronger so snow and ice glow
	-- softly, saturation kept above zero so the pines, the heater's orange and the aliens hold their colour.
	[2] = {
		Brightness = 1.15,
		OutdoorAmbient = { 138, 124, 148 }, -- 2026-12-16: 134 144 190 turned the violet-grey cliffs plain blue; deeper shade, as the board
		ColorShift_Top = { 10, 20, 34 },
		ExposureCompensation = -0.1,
		EnvironmentSpecularScale = 0.9,
		ShadowSoftness = 0.3,
		Atmosphere = { Density = 0.32, Offset = 0.25, Color = { 221, 232, 242 }, Decay = { 120, 168, 214 }, Glare = 0.15, Haze = 1.4 },
		Bloom = { Intensity = 0.35, Size = 16, Threshold = 1.7 },
		ColorCorrection = { Contrast = 0.15, Saturation = 0.08, TintColor = { 246, 246, 255 } },
		SunRays = { Intensity = 0.08, Spread = 0.4 },
		Sky = { Bk = 0, Dn = 0, Ft = 0, Lf = 0, Rt = 0, Up = 0, SunAngularSize = 11, StarCount = 4500 },
	},
}

-- Per active condition (WorldClock conditions and normal weathers), merged over the world look in the order
-- below: a later entry wins where two set the same field, so the Meteor Shower's warm night beats plain Night.
local Conditions: { [string]: Look } = {
	-- The weekly drop's Aurora (data/Weekly): green and violet light over the whole sky, a touch dimmer, strongest at night
	-- (it sits after Night in ConditionOrder, so its tint wins over the night look).
	Aurora = {
		Brightness = 1.6,
		Ambient = { 52, 84, 78 },
		OutdoorAmbient = { 88, 140, 128 },
		ColorShift_Top = { 70, 210, 160 },
		Atmosphere = { Color = { 130, 210, 185 }, Decay = { 90, 70, 150 }, Glare = 0.3, Haze = 1.4 },
		Bloom = { Intensity = 0.7, Size = 30, Threshold = 0.9 },
		ColorCorrection = { Saturation = 0.12, TintColor = { 228, 255, 243 } },
	},
	Night = {
		Brightness = 1,
		Ambient = { 52, 58, 82 },
		OutdoorAmbient = { 84, 96, 128 },
		Atmosphere = { Density = 0.35, Glare = 0, Haze = 1.5 },
		Bloom = { Intensity = 0.8 },
		ColorCorrection = { Saturation = 0, TintColor = { 212, 222, 255 } },
		SunRays = { Intensity = 0 },
	},
	Fog = { Atmosphere = { Density = 0.5, Color = { 190, 195, 200 }, Decay = { 180, 180, 180 }, Haze = 4, Glare = 0 }, ColorCorrection = { Saturation = -0.1 } },
	Snow = { Atmosphere = { Density = 0.5, Offset = 0.35, Color = { 230, 235, 240 }, Decay = { 200, 210, 220 }, Haze = 5 } },
	Rain = {
		Brightness = 1.4,
		Atmosphere = { Density = 0.45, Color = { 150, 160, 170 }, Decay = { 120, 130, 140 }, Glare = 0, Haze = 3 },
		ColorCorrection = { Contrast = 0.05, Saturation = -0.25, TintColor = { 215, 225, 235 } },
		SunRays = { Intensity = 0 },
	},
	Blizzard = {
		Brightness = 1.2,
		-- a white-out: density near the top of the range and full haze so the sky itself goes white
		Atmosphere = { Density = 0.9, Offset = 0.6, Color = { 245, 248, 250 }, Decay = { 235, 240, 245 }, Glare = 0, Haze = 10 },
		ColorCorrection = { Brightness = 0.15, Saturation = -0.5, TintColor = { 248, 250, 255 } },
		SunRays = { Intensity = 0 },
	},
	Shower = {
		Atmosphere = { Color = { 255, 200, 150 }, Glare = 0.4 },
		Bloom = { Intensity = 0.8, Size = 28 }, -- 1.2 at 40 drowned Emberfall's lava and the lamps of Starhaven
		ColorCorrection = { Saturation = 0.3, TintColor = { 255, 230, 210 } },
	},
}

-- A condition seen in one world (Worlds.luau ids), merged right after the plain Conditions look of the same name.
-- World 1's Night is the Moonlit Forest palette (media/tiktok/NOTES.md ZPLYSA3uR: teal and violet with warm lantern
-- light from the props, not a dark scene). This is the mild version, the one the Meadow and the Cave wear: a soft
-- blue-green, so the catch bar and the wild aliens stay easy to read. The night pass of 2026-10-22 (Mac job 53 step 5: the
-- game's Starhollow was one flat navy against the store thumbnail) lifted every ambient channel by about 40 and moved the
-- ground tint from indigo to teal: a surface shows its colour times the ambient, so a dark ambient on a dark tint gave navy
-- twice. Against the plain Night row nothing is lower: Brightness stays 1, ExposureCompensation is never below the Base 0,
-- and every channel of Ambient and OutdoorAmbient is at least the plain row's ({ 52, 58, 82 } and { 84, 96, 128 });
-- tests/Lighting.spec.luau holds that line. Saturation is above the plain row's and the tint a touch warmer
-- ({ 212, 222, 255 }) so the warm lantern light glows against the cool air.
local WorldConditions: { [number]: ConditionLooks } = {
	-- Frostbyte's night is the aurora night (data/WorldFx Aurora ribbons hang in its sky): teal-green light from above over a cool
	-- cyan air, never darker than the plain Night row (every ambient channel at or above it, brightness and exposure unchanged), the
	-- snow and ice catching the colour (lifted 2026-10-22 so the frozen lake reads cyan, not slate). No groundTint: World 2 keeps
	-- its ground (tests/Lighting.spec.luau).
	[2] = {
		Night = {
			Ambient = { 62, 90, 116 },
			OutdoorAmbient = { 96, 134, 166 },
			ColorShift_Top = { 30, 92, 78 },
			Atmosphere = { Density = 0.3, Offset = 0.3, Color = { 84, 138, 158 }, Decay = { 44, 84, 134 }, Glare = 0, Haze = 1.2 },
			Bloom = { Intensity = 0.4, Size = 16, Threshold = 1.6 },
			ColorCorrection = { Saturation = 0.08, TintColor = { 236, 244, 255 } },
		},
	},
	-- Neon Nexus is always night (data/Worlds fixedClock = 0), so this row is its look: a deep blue-violet ambient bright enough that
	-- the street (1B1F3B), the plaza (2E3566) and the dark towers read as shapes (the first night shot was nearly black), a violet
	-- sky light from above and violet-magenta fog, bloom with a low threshold so every neon strip and window row glows. Never
	-- darker than the plain Night row in any channel. Stars stay (the world look's Sky StarCount).
	[3] = {
		Night = {
			Brightness = 2,
			Ambient = { 112, 100, 150 },
			OutdoorAmbient = { 156, 142, 200 },
			ColorShift_Top = { 84, 48, 150 },
			ExposureCompensation = 0.3,
			-- the city glow: a dark violet fog over a magenta-violet horizon (Decay) instead of a pure black sky; the stars stay above it
			Atmosphere = { Density = 0.38, Offset = 0.1, Color = { 70, 44, 130 }, Decay = { 150, 54, 180 }, Glare = 0, Haze = 2.4 },
			-- 2026-12-16: 1.1 at 0.95 drowned the billboards, the whale and the pods in white; only the strips glow now, and the colours are the board's own
			Bloom = { Intensity = 0.35, Size = 14, Threshold = 1.7 },
			ColorCorrection = { Contrast = 0.04, Saturation = 0.04, TintColor = { 250, 244, 255 } },
		},
	},
	-- Emberfall's night keeps the warm glow: a dusky red-brown ambient (never darker than the plain Night row in any channel) so the
	-- basalt reads against the lava, orange fog, bloom with a low threshold for the lava, the vents and the lanterns.
	[4] = {
		Night = {
			Ambient = { 96, 64, 90 },
			OutdoorAmbient = { 132, 98, 132 },
			ColorShift_Top = { 70, 30, 20 },
			Atmosphere = { Density = 0.38, Offset = 0.1, Color = { 120, 54, 54 }, Decay = { 90, 36, 70 }, Glare = 0, Haze = 2 },
			Bloom = { Intensity = 0.5, Size = 18, Threshold = 1.4 },
			ColorCorrection = { Saturation = 0.2, TintColor = { 255, 226, 226 } },
		},
	},
	-- The Eclipse is always night (data/Worlds fixedClock = 0), so this row is its look: a readable violet ambient (never darker than
	-- the plain Night row in any channel) so the stone and the gold trim read as shapes, a violet sky light from above, violet fog
	-- over a magenta horizon, and bloom with a low threshold so the gate, the crystals and the braziers glow. Stars stay.
	[7] = {
		Night = {
			Brightness = 2,
			Ambient = { 116, 108, 138 },
			OutdoorAmbient = { 158, 148, 184 },
			ColorShift_Top = { 60, 40, 96 },
			ExposureCompensation = 0.25,
			Atmosphere = { Density = 0.34, Offset = 0.1, Color = { 64, 40, 120 }, Decay = { 160, 64, 190 }, Glare = 0, Haze = 2.2 },
			Bloom = { Intensity = 0.4, Size = 16, Threshold = 1.6 },
			ColorCorrection = { Saturation = 0.08, TintColor = { 252, 248, 255 } },
		},
	},
	[1] = {
		Night = {
			Ambient = { 74, 92, 128 },
			OutdoorAmbient = { 108, 134, 172 },
			ColorShift_Top = { 20, 40, 64 },
			-- A soft blue-green fog; the Offset is raised from 0.25 so far trees keep their outline against the sky.
			Atmosphere = { Density = 0.33, Offset = 0.3, Color = { 84, 110, 160 }, Decay = { 52, 96, 140 }, Glare = 0, Haze = 1.4 },
			Bloom = { Intensity = 0.5, Size = 20, Threshold = 1.5 },
			ColorCorrection = { Saturation = 0.2, TintColor = { 226, 238, 255 } },
			-- The ground wore its day green into the night (Studio retest 2026-10-14: "green field at night") and then, in the
			-- indigo version, went navy (job 53 step 5): it is lerped toward a teal, so the Meadow floor (6FBF4A) reads 5CA164,
			-- a cool green that is still a ground but no longer a daytime field.
			groundTint = { color = { 64, 116, 138 }, strength = 0.4 },
		},
	},
}

-- A condition seen from one biome (the biome the local player stands in, Types.Biome; each biome name belongs to
-- one world, so no world key). Merged after the world's refinement of the same condition, so it is the stronger
-- version: the Forest at night is the Moonlit Forest proper. Same floor as the world row, so a Forest is never
-- darker than the plain Night: only the colour, the fog, the bloom and the tint go further. The Forest's own row
-- is the one the fireflies and light drips (data/Weather Layers) sit in; the Meadow keeps the milder world row.
local BiomeConditions: { [string]: ConditionLooks } = {
	Forest = {
		Night = {
			-- Violet in the shade, teal-blue from the sky, a lift of exposure on top: the trees keep their blue-violet and teal and the
			-- ground its moss, lit from the lanterns' warm pools (Lamps below), never one dark navy (job 53 step 5).
			Ambient = { 120, 114, 156 },
			OutdoorAmbient = { 124, 146, 182 },
			ColorShift_Top = { 50, 64, 120 },
			ExposureCompensation = 0.4,
			-- Denser, more violet fog with a higher Offset, its decay teal so the horizon glows teal under the violet: the far trees
			-- stand as silhouettes in it.
			Atmosphere = { Density = 0.38, Offset = 0.42, Color = { 92, 100, 172 }, Decay = { 52, 104, 150 }, Glare = 0, Haze = 1.8 },
			-- The threshold sits above a lit surface so only the Neon lamps, glowcaps and motes bloom: at 0.9 every lit tree glowed white.
			Bloom = { Intensity = 0.85, Size = 32, Threshold = 1.15 },
			ColorCorrection = { Saturation = 0.3, TintColor = { 238, 236, 255 } },
			-- Teal-violet and stronger than the Meadow's: every ground part is tinted by it while the player stands in the Forest
			-- (the Forest's own patch, 2E6B2B, reads 315D5B, a mossy teal; the Meadow floor reads 5CA164).
			groundTint = { color = { 52, 80, 140 }, strength = 0.5 },
		},
	},
}

-- The warm lamps of the generated worlds (lanterns, the campfire, the glowcaps, the crystals): every recipe PointLight of
-- data/WorldKit carries the tag; the client's LampDirector keeps only the nearest few lit (a phone cannot light 55 lamps),
-- fades the rest, and at night lifts the ones that stay: brightness x NightBrightnessScale, range x NightRangeScale, so a
-- lantern throws a warm pool on the path while its day value (the recipe's own) is a barely visible fill. The recipe's colour,
-- range and brightness stay in tools/blocky/worlds/kit.json; these are the caps and the night lift.
local Lamps = {
	Tag = "RecipeLamp", -- the CollectionService tag the server puts on every recipe PointLight (Services/Meadow)
	MaxLit = 12, -- lamps lit at once: the nearest to the camera
	MaxLitTouch = 7, -- the same on a touch device (a phone)
	Radius = 90, -- studs from the camera past which a lamp is never lit, however few are near
	CheckSeconds = 0.5, -- how often the nearest are re-picked
	FadeSeconds = 0.6, -- a lamp fades in or out over this when the pick changes
	NightBrightnessScale = 1.9, -- brightness multiplier at night (eased in with the lighting tween)
	DayBrightnessScale = 0.45, -- by day a lamp only warms its own post (at 1 the pools bleached pale paving, seen 2026-12-16)
	NightRangeScale = 1.25, -- range multiplier at night
	-- A world whose ground is pale takes its own night brightness multiplier instead. World 2: at 1.9 the ice lanterns' pools clipped
	-- the snow to flat white on any quality level that draws them (seen at level 21, 2026-12-15); at 0.7 the snow keeps its cells.
	NightBrightnessByWorld = { [0] = 1.2, [1] = 0.9, [2] = 1, [3] = 0.5, [5] = 0.8, [6] = 0.7, [7] = 0.45 } :: { [number]: number },
}

-- Round 18 (Flags.Round18): merged over a world's own row. Verdant, board B3: a warm afternoon, the sun's top light eased so a
-- cream hull keeps its panel lines (at 1.7 with the old bloom it clipped to white), the greens pulled back from neon, a pale warm
-- haze toward the horizon so the far terraces sit behind the crash site instead of competing with it.
local Round18Worlds: { [number]: Look } = {
	[1] = {
		Brightness = 1.25,
		OutdoorAmbient = { 138, 140, 120 },
		ColorShift_Top = { 50, 30, 6 },
		Atmosphere = { Density = 0.3, Offset = 0.2, Color = { 208, 224, 196 }, Decay = { 120, 170, 200 }, Glare = 0.25, Haze = 1.9 },
		Bloom = { Intensity = 0.3, Size = 22, Threshold = 1.3 },
		ColorCorrection = { Contrast = 0.08, Saturation = -0.06, TintColor = { 255, 243, 220 } },
	},
}

-- Round 19B (Flags.Round19B, the owner after playing 19A: "Improve lighting, nighttime atmosphere"): merged after the Round 18 row.
-- Day: the Round 18 haze flattened the island (the independent review scored the light 3 of 10: pale sky, no depth). A clearer blue
-- air, a warm sun against a cooler shade so every block face separates, crisper shadows, a touch more contrast.
local Round19BWorlds: { [number]: Look } = {
	[1] = {
		Brightness = 1.6,
		OutdoorAmbient = { 128, 130, 132 },
		ColorShift_Top = { 58, 36, 6 },
		ShadowSoftness = 0.22,
		EnvironmentDiffuseScale = 0.7,
		Atmosphere = { Density = 0.25, Offset = 0.16, Color = { 198, 226, 238 }, Decay = { 92, 158, 216 }, Glare = 0.2, Haze = 1.3 },
		Bloom = { Intensity = 0.35, Size = 24, Threshold = 1.35 },
		ColorCorrection = { Contrast = 0.12, Saturation = 0.02, TintColor = { 255, 247, 232 } },
		SunRays = { Intensity = 0.1, Spread = 0.6 },
	},
}

-- Round 19B night, merged after the world's own row of the same condition and before the biome's (the Starhollow Forest keeps its
-- own moonlit look). The 19A night was a daytime scene with a blue filter: neon green lawns under royal blue cliffs. This one is a
-- moonlit dusk: the ambient sits just above the plain Night row (tests hold that floor), the saturation comes down, the ground is
-- pulled hard toward a deep teal, the air thickens to a dark blue, and the bloom threshold drops so lanterns, glow flowers and
-- crystals are what the eye finds.
local Round19BConditions: { [number]: ConditionLooks } = {
	[1] = {
		Night = {
			Ambient = { 54, 62, 90 },
			OutdoorAmbient = { 86, 100, 134 },
			ColorShift_Top = { 22, 34, 62 },
			Atmosphere = { Density = 0.36, Offset = 0.24, Color = { 46, 64, 108 }, Decay = { 30, 72, 112 }, Glare = 0, Haze = 1.7 },
			Bloom = { Intensity = 0.75, Size = 28, Threshold = 1.15 },
			ColorCorrection = { Contrast = 0.12, Saturation = -0.08, TintColor = { 208, 222, 255 } },
			groundTint = { color = { 38, 82, 100 }, strength = 0.62 },
		},
	},
}

return {
	-- Place-level engine settings, applied once by the director (not tweened, not per look).
	Style = "Realistic", -- Enum.LightingStyle item name: "Realistic" or "Soft". Players on graphics quality below 4 are forced to Soft by the engine.
	PrioritizeLightingQuality = true, -- true keeps shadows and shaders good near the camera as quality drops; false keeps view distance
	Technology = "Future", -- Enum.Technology item name. LightingStyle supersedes it; kept as the fallback for older clients.
	GroundTag = "GroundTint", -- the CollectionService tag the server puts on every ground part (a hand-built ground part needs it by hand)
	-- How the ground eases to and from the night tint (shared/GroundFade): the list is walked Passes times over Config.LightingTweenSeconds, at
	-- most MaxPerFrame colour writes a frame (12,550 parts x 4 over 2.5 s is about 335 a frame at 60 frames a second).
	GroundFade = { Passes = 4, MaxPerFrame = 500 },
	Base = Base,
	Worlds = Worlds,
	Round18Worlds = Round18Worlds,
	Round19BWorlds = Round19BWorlds,
	Round19BConditions = Round19BConditions,
	Conditions = Conditions,
	WorldConditions = WorldConditions,
	BiomeConditions = BiomeConditions,
	Lamps = Lamps,
	-- A biome that wears a condition's look at any hour while the local player stands in it (B48: the Starhollow Forest, World 1's
	-- Forest region, is moonlit night even at noon). LightingDirector counts the condition as active there, so the Night row, World 1's
	-- refinement and the Forest's own row all merge, eases the sky's ClockTime to Config.NightClockTime on the client (the server's
	-- clock is untouched and comes back on the way out), and WeatherFx and WorldFx run their night layers there.
	BiomeAlways = { Forest = "Night" } :: { [string]: string },
	-- Merge order: the first listed is applied first, so the last active one listed here wins.
	ConditionOrder = { "Fog", "Snow", "Night", "Aurora", "Rain", "Blizzard", "Shower" },
}

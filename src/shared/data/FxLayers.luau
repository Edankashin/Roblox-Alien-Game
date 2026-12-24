--!strict
-- White-layer effect library (Round 16 prototype). Five layer kinds, each drawn white and tinted at play time, combined per rarity
-- tier by a recipe. Textures come from data/Icons.Particles (the Pixel sprites, tintable; an id of 0 or a failed load falls back to
-- the engine's soft default sprite through World/SpriteGuard). Every number is here; Shared/FxLayerMath and World/FxLayers read it.
--   ring    expands and fades            sparks  burst outward, shrink        glow    one soft pulse (never a flash)
--   motes   rise slowly                  energy  a writhing beam column (omitted under Reduced Motion)

export type Layer = {
	form: string, -- "ring" | "sparks" | "glow" | "motes" | "energy"
	delay: number, -- seconds after the effect starts
	count: number, -- particles (a beam or a ring counts as 1)
	life: number, -- seconds this layer lives
	size: number, -- studs (a ring's final width, a glow's peak width, a spark's start size)
	speed: number,
	tintMix: number, -- 0 = white, 1 = fully the tint colour
}
export type Recipe = { layers: { Layer }, accent: boolean? } -- accent: take the tint as is (no tier colour lookup)

local Kinds: { [string]: { sprite: string, lightEmission: number, transparencyStart: number } } = {
	ring = { sprite = "PixelRing", lightEmission = 0.6, transparencyStart = 0.1 },
	sparks = { sprite = "PixelSpark", lightEmission = 0.8, transparencyStart = 0 },
	glow = { sprite = "PixelHalo", lightEmission = 1, transparencyStart = 0.55 }, -- never opaque: a soft bloom, not a flash
	motes = { sprite = "PixelMote", lightEmission = 0.7, transparencyStart = 0.1 },
	energy = { sprite = "PixelSparkle", lightEmission = 1, transparencyStart = 0.2 },
}

local Budget = {
	MaxLayers = 6, -- a recipe never resolves to more layers than this
	ParticlesPerPlay = { Common = 10, Uncommon = 16, Rare = 28, Epic = 44, Legendary = 64, Cosmic = 80, Secret = 80, Bob = 4 } :: { [string]: number },
	LiveParticles = 160, -- across every effect still alive; a play that would pass it drops its heaviest layers
	Pool = 6, -- idle stages kept; beyond MaxLive a play is dropped
	MaxLive = 8, -- effects alive at once
	GlowMaxStuds = 7, -- a glow never grows past this, so it can never fill the screen
	GlowSoftFactor = 0.5, -- with Flashes off the glow's peak brightness is multiplied by this and it lasts longer
	GlowSoftLife = 1.6,
	ReducedKinds = { ring = true, sparks = true, glow = true, motes = true } :: { [string]: boolean }, -- Reduced Motion drops the rest
	ReducedCountFactor = 0.5,
	MeaningfulMin = 1, -- a layer keeps at least this many particles however low the Particles setting
	Slack = 0.3, -- seconds past the longest layer before a stage is recycled
}

local Recipes: { [string]: Recipe } = {
	-- Common: quick and satisfying, one ring and a few sparks, 0.45 s
	Common = { layers = { { form = "ring", delay = 0, count = 1, life = 0.4, size = 5, speed = 0, tintMix = 0.8 }, { form = "sparks", delay = 0, count = 6, life = 0.45, size = 0.5, speed = 9, tintMix = 0.8 } } },
	Uncommon = { layers = { { form = "ring", delay = 0, count = 1, life = 0.45, size = 6, speed = 0, tintMix = 0.8 }, { form = "sparks", delay = 0, count = 10, life = 0.5, size = 0.55, speed = 10, tintMix = 0.8 } } },
	Rare = { layers = { { form = "ring", delay = 0, count = 1, life = 0.5, size = 7, speed = 0, tintMix = 0.8 }, { form = "sparks", delay = 0, count = 12, life = 0.6, size = 0.6, speed = 11, tintMix = 0.8 }, { form = "glow", delay = 0, count = 1, life = 0.8, size = 4, speed = 0, tintMix = 0.9 } } },
	Epic = {
		layers = {
			{ form = "ring", delay = 0, count = 1, life = 0.55, size = 8, speed = 0, tintMix = 0.8 },
			{ form = "ring", delay = 0.2, count = 1, life = 0.6, size = 11, speed = 0, tintMix = 0.9 },
			{ form = "sparks", delay = 0, count = 14, life = 0.7, size = 0.65, speed = 12, tintMix = 0.8 },
			{ form = "glow", delay = 0, count = 1, life = 1, size = 5, speed = 0, tintMix = 0.9 },
			{ form = "motes", delay = 0.15, count = 10, life = 1.2, size = 0.45, speed = 3, tintMix = 0.9 },
		},
	},
	Legendary = {
		layers = {
			{ form = "ring", delay = 0, count = 1, life = 0.6, size = 10, speed = 0, tintMix = 0.8 },
			{ form = "ring", delay = 0.25, count = 1, life = 0.7, size = 14, speed = 0, tintMix = 0.9 },
			{ form = "sparks", delay = 0, count = 18, life = 0.8, size = 0.7, speed = 14, tintMix = 0.8 },
			{ form = "glow", delay = 0, count = 1, life = 1.3, size = 6, speed = 0, tintMix = 0.9 },
			{ form = "motes", delay = 0.2, count = 14, life = 1.6, size = 0.5, speed = 3.5, tintMix = 0.9 },
			{ form = "energy", delay = 0.1, count = 1, life = 1.5, size = 7, speed = 0, tintMix = 1 },
		},
	},
	Cosmic = {
		layers = {
			{ form = "ring", delay = 0, count = 1, life = 0.7, size = 12, speed = 0, tintMix = 0.8 },
			{ form = "ring", delay = 0.3, count = 1, life = 0.8, size = 17, speed = 0, tintMix = 1 },
			{ form = "sparks", delay = 0, count = 22, life = 1, size = 0.75, speed = 15, tintMix = 0.9 },
			{ form = "glow", delay = 0.1, count = 1, life = 1.6, size = 7, speed = 0, tintMix = 1 },
			{ form = "motes", delay = 0.3, count = 18, life = 2, size = 0.5, speed = 4, tintMix = 1 },
			{ form = "energy", delay = 0.2, count = 1, life = 2.2, size = 8, speed = 0, tintMix = 1 },
		},
	},
	-- Secret: the same shape as Cosmic in its dark tint (the tier colour is near black), a hair shorter
	Secret = {
		layers = {
			{ form = "ring", delay = 0, count = 1, life = 0.7, size = 12, speed = 0, tintMix = 1 },
			{ form = "ring", delay = 0.3, count = 1, life = 0.8, size = 16, speed = 0, tintMix = 1 },
			{ form = "sparks", delay = 0, count = 20, life = 1, size = 0.7, speed = 14, tintMix = 1 },
			{ form = "glow", delay = 0.1, count = 1, life = 1.5, size = 6, speed = 0, tintMix = 1 },
			{ form = "motes", delay = 0.3, count = 16, life = 1.8, size = 0.5, speed = 4, tintMix = 1 },
			{ form = "energy", delay = 0.2, count = 1, life = 2.2, size = 7, speed = 0, tintMix = 1 },
		},
	},
	-- Bob: extremely rare and intentionally plain, a collector joke. One small ring, three sparks, 0.35 s, no glow, no tint of its
	-- own. It must not gain layers however rare it is.
	Bob = { layers = { { form = "ring", delay = 0, count = 1, life = 0.35, size = 3, speed = 0, tintMix = 0.3 }, { form = "sparks", delay = 0, count = 3, life = 0.35, size = 0.4, speed = 5, tintMix = 0.3 } } },
}

-- A species whose effect is its own recipe, not its tier's.
local SpeciesRecipes: { [string]: string } = { Bob = "Bob" }

return { Kinds = Kinds, Budget = Budget, Recipes = Recipes, SpeciesRecipes = SpeciesRecipes }

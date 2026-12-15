--!strict
-- ReplicatedStorage.Shared.data.EffectsCube: where the effect points of data/Effects sit on the CUBE models (data/CubeAssets),
-- read only for a model that carries the CubeModel attribute (data/Flags.CubeModels on). The cube models were built from other
-- boards than the B46 models, so the props data/Effects.Pieces names (a ring, a halo, a comet, three candles) are not parts of
-- them: without a row here such a layer falls back to its piece's body region. One row a species, one entry a point name (a
-- piece of Effects.Pieces or a region of Effects.Attach) that needs its own place on that species' cube model:
--   { x, y, z }            a fixed point of the model's bounds, as Effects.Attach writes them (x and z from the centre, -0.5 to
--                          0.5, the face toward -z and the alien's right at +x; y from the feet 0 to the top 1);
--   { part, spot }         on a moving part of the species' data/RigsCube row, so it rides that part: `spot` is fractions of
--                          the part's box from its centre along the MODEL's axes (same directions as above, -0.5 to 0.5 a side).
-- Measured, not guessed: `python3 -I tools/voxel/hand/fxsheet.py <Alien> --data` draws the export from the front and the side
-- with this grid and marks every point of this file. tests/EffectsCube.spec.luau checks the names, parts and ranges, that no
-- piece a cube species uses is left to fall back, and the placing (EffectsMath.PlaceOn).
local Types = require(script.Parent.Parent.types.Types)

local points: { [string]: { [string]: Types.FxCubePoint } } = {
	Capybubble = { -- no planet ring on the cube model: the bubbles stand either side of the fruit on its head
		Ring = { x = 0.36, y = 0.9, z = 0 },
		RingB = { x = -0.36, y = 0.9, z = 0 },
	},
	Fenripup = { -- no crescent, no satellite ring: over the head, on the neck ruff, at the chest chain
		Moon = { x = 0, y = 0.98, z = -0.1 },
		Mane = { x = 0.25, y = 0.62, z = -0.12 },
		Phases = { x = 0, y = 0.35, z = -0.36 },
	},
	Frostfang = { -- the tall middle crystals, and the pink crystal on its right
		Crown = { x = 0, y = 0.95, z = -0.02 },
		CrownTip = { x = 0.3, y = 0.85, z = -0.14 },
	},
	Gaiabloom = { -- the leaf mantle over the back; the chest ornament
		Mantle = { x = 0, y = 0.46, z = 0.05 },
		Medallion = { x = 0, y = 0.45, z = -0.42 },
	},
	Gloomoth = { -- the big cyan gem of each wing
		Panes = { part = "wingR", spot = { -0.2, 0.2, -0.4 } },
		PanesL = { part = "wingL", spot = { 0.2, 0.2, -0.4 } },
	},
	Nebulyn = { -- the high end of the tilted ring (back left)
		Comet = { part = "ring", spot = { -0.42, 0.4, 0.38 } },
		CometTail = { part = "ring", spot = { -0.42, 0.5, 0.38 } },
	},
	Panpipe = { -- the chime frame's post over the back, the frame's right end, over the chest pipes, the loose notes behind
		Eclipse = { part = "pipesR", spot = { 0, 0.35, 0 } },
		EclipseRim = { x = 0.25, y = 0.95, z = 0.2 },
		Echo = { x = 0, y = 0.42, z = -0.42 },
		Shards = { x = 0, y = 0.62, z = 0.36 },
	},
	Radish = { -- the sun disc behind the head is the moving part `halo`: its front face, its back face, above the front
		Sunstones = { part = "halo", spot = { 0, 0, -0.5 } },
		SunstonesB = { part = "halo", spot = { 0, 0, 0.5 } },
		SunstonesTop = { part = "halo", spot = { 0, 0.15, -0.5 } },
	},
	Reindazzle = { -- the ice antlers are the moving parts chimeR and chimeL; the red nose is the part `noseL`
		Antlers = { part = "chimeR", spot = { 0, 0.1, 0 } },
		AntlersL = { part = "chimeL", spot = { 0, 0.1, 0 } },
		Mouth = { part = "noseL", spot = { 0, 0, -0.4 } },
	},
	Rocklobber = { -- the lit orange crystal on the back
		Geode = { x = 0.1, y = 0.86, z = 0 },
	},
	Shellberg = { -- the two tallest ice shards of the shell
		Summit = { x = -0.15, y = 0.95, z = 0.08 },
		SummitB = { x = 0.2, y = 0.86, z = 0.32 },
	},
	Shimmerlynx = { -- the curled tail is the moving part `tail`: its top, its root
		Plume = { part = "tail", spot = { 0, 0.45, -0.07 } },
		PlumeBase = { part = "tail", spot = { 0, -0.33, -0.36 } },
	},
	Skaddle = { -- no rune halo: the gold crest, and the rune on the scarf
		Runes = { x = 0, y = 0.94, z = 0 },
		RunesB = { x = -0.1, y = 0.3, z = -0.32 },
	},
	Sparkfox = { -- the cyan chest gem
		Palette = { x = 0.02, y = 0.31, z = -0.4 },
	},
	Spookum = { -- no candles: the two ends of the hat brim and the hat's tip
		Candles = { x = 0.33, y = 0.7, z = -0.15 },
		CandlesB = { x = -0.33, y = 0.7, z = -0.15 },
		CandlesC = { x = -0.22, y = 1, z = 0.2 },
	},
	Thunderhog = { -- under the storm mane over the back; the bolt emblem on its right flank
		Cloud = { x = 0, y = 0.8, z = 0.2 },
		Charge = { x = 0.4, y = 0.37, z = -0.05 },
	},
	Wisplet = { -- the lantern's front and back, at the wisp
		Glass = { x = 0, y = 0.42, z = -0.4 },
		GlassB = { x = 0, y = 0.42, z = 0.4 },
	},
	Zapfinch = { -- the two top corners of the tail fan (the moving part `tail`)
		Arc = { part = "tail", spot = { 0.42, 0.4, 0 } },
		ArcEnd = { part = "tail", spot = { -0.42, 0.4, 0 } },
	},
}

return {
	Points = points,
}

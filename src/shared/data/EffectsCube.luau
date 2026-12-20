--!strict
-- ReplicatedStorage.Shared.data.EffectsCube: where the effect points of data/Effects sit on the CUBE models (data/CubeAssets),
-- read only for a model that carries the CubeModel attribute (data/Flags.CubeModels on). The cube models were built from other
-- boards than the B46 models, so the props data/Effects.Pieces names (a ring, a halo, a comet, three candles) are not parts of
-- them: without a row here such a layer falls back to its piece's body region. One row a species, one entry a point name (a
-- piece of Effects.Pieces or a region of Effects.Attach) that needs its own place on that species' cube model:
--   { part, spot }         on a part of the cube model, so it rides that part: `part` is a moving part of the species'
--                          data/RigsCube row, or "Body" (the one mesh that holds everything that does not move on its own:
--                          a point there follows the body's bob and hop and is not thrown off by a swaying tail or ear);
--                          `spot` is fractions of the part's box from its centre along the MODEL's axes (x: the alien's right
--                          is +, y: up is +, z: the face is toward -; -0.5 to 0.5 is the box, a little past it is allowed);
--   { x, y, z }            a fixed point of the whole model's bounds, as Effects.Attach writes them. Not used today: the
--                          bounds are measured while the rig sways the parts, which moved such a point by up to a quarter of
--                          the width on a narrow alien with a big tail (Sparkfox, seen in Play 2026-12-14).
-- Measured, not guessed: `python3 -I tools/voxel/hand/fxsheet.py <Alien> --data` draws the export from the front and the side
-- with this grid and marks every point of this file. tests/EffectsCube.spec.luau checks the names, parts and ranges, that no
-- piece a cube species uses is left to fall back, and the placing (EffectsMath.PlaceOn).
local Types = require(script.Parent.Parent.types.Types)

local points: { [string]: { [string]: Types.FxCubePoint } } = {
	Capybubble = { -- no planet ring on the cube model: the bubbles stand either side of the fruit on its head
		Ring = { part = "Body", spot = { 0.31, 0.5, 0 } },
		RingB = { part = "Body", spot = { -0.31, 0.5, 0 } },
	},
	Fenripup = { -- no crescent, no satellite ring: over the head, on the neck ruff, at the chest chain
		Moon = { part = "Body", spot = { 0, 0.56, -0.06 } },
		Mane = { part = "Body", spot = { 0.25, 0.17, -0.08 } },
		Phases = { part = "Body", spot = { 0, -0.12, -0.35 } },
	},
	Frostfang = { -- the tall middle crystals, and the pink crystal on its right
		Crown = { part = "Body", spot = { 0, 0.45, 0.01 } },
		CrownTip = { part = "Body", spot = { 0.34, 0.34, -0.12 } },
	},
	Gaiabloom = { -- the leaf mantle over the back; the chest ornament
		Mantle = { part = "Body", spot = { 0, 0.12, 0.17 } },
		Medallion = { part = "Body", spot = { 0, 0.11, -0.4 } },
	},
	Gloomoth = { -- the big cyan gem of each wing
		Panes = { part = "wingR", spot = { -0.2, 0.2, -0.4 } },
		PanesL = { part = "wingL", spot = { 0.2, 0.2, -0.4 } },
	},
	Kevin = { -- the iris is the front of the eyeball (Body); the scanning rings are the moving part `ring`, which turns round it
		Iris = { part = "Body", spot = { 0, 0, -0.5 } },
		Rings = { part = "ring", spot = { 0.45, 0, 0 } },
	},
	Nebulyn = { -- the high end of the tilted ring (back left)
		Comet = { part = "ring", spot = { -0.42, 0.4, 0.38 } },
		CometTail = { part = "ring", spot = { -0.42, 0.5, 0.38 } },
	},
	Panpipe = { -- the chime frame's post over the back, the frame's right end, over the chest pipes, the loose notes behind
		Eclipse = { part = "pipesR", spot = { 0, 0.35, 0 } },
		EclipseRim = { part = "Body", spot = { 0.25, 0.45, 0.25 } },
		Echo = { part = "Body", spot = { 0, -0.08, -0.41 } },
		Shards = { part = "Body", spot = { 0, 0.12, 0.43 } },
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
		Geode = { part = "Body", spot = { 0.12, 0.36, -0.02 } },
	},
	Shellberg = { -- the two tallest ice shards of the shell
		Summit = { part = "Body", spot = { -0.15, 0.45, 0.08 } },
		SummitB = { part = "Body", spot = { 0.2, 0.36, 0.32 } },
	},
	Shimmerlynx = { -- the curled tail is the moving part `tail`: its top, its root
		Plume = { part = "tail", spot = { 0, 0.45, -0.07 } },
		PlumeBase = { part = "tail", spot = { 0, -0.33, -0.36 } },
	},
	Skaddle = { -- no rune halo: the gold crest, and the rune on the scarf
		Runes = { part = "Body", spot = { -0.05, 0.44, 0 } },
		RunesB = { part = "Body", spot = { -0.3, -0.2, -0.32 } },
	},
	Sparkfox = { -- the cyan chest gem
		Palette = { part = "Body", spot = { 0.06, -0.04, -0.35 } },
	},
	Spookum = { -- no candles: the two ends of the hat brim and the hat's tip
		Candles = { part = "Body", spot = { 0.45, 0.2, -0.15 } },
		CandlesB = { part = "Body", spot = { -0.45, 0.2, -0.15 } },
		CandlesC = { part = "Body", spot = { -0.3, 0.5, 0.2 } },
	},
	Thunderhog = { -- under the storm mane over the back; the bolt emblem on its right flank
		Cloud = { part = "Body", spot = { 0, 0.28, 0.2 } },
		Charge = { part = "Body", spot = { 0.4, -0.19, -0.05 } },
	},
	Wisplet = { -- the lantern's front and back, at the wisp
		Glass = { part = "Body", spot = { 0.05, -0.08, -0.4 } },
		GlassB = { part = "Body", spot = { 0.05, -0.08, 0.4 } },
	},
	Zapfinch = { -- the two top corners of the tail fan (the moving part `tail`)
		Arc = { part = "tail", spot = { 0.42, 0.4, 0 } },
		ArcEnd = { part = "tail", spot = { -0.42, 0.4, 0 } },
	},
}

return {
	Points = points,
	PartYawDegrees = 180, -- how every part of an imported cube model stands turned about Y against the export's axes (measured in
	-- Play on 15 species, 2026-12-14: a part's own +Z is the alien's face side and its own +X the alien's left); World.SpeciesFx
	-- turns a spot by it. The model's pivot cannot be used for this: the renderers turn and spin the parts against the pivot.
}

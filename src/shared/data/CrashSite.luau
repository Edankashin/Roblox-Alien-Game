--!strict
-- ReplicatedStorage.Shared.data.CrashSite: every number, colour and piece list of the Verdant crash site set (Round 18, behind
-- Flags.Round18, World 1 only; owner feedback O10 O11 O12 O14, reference art E-First-Encounter.png and B-Verdant B3). Built by
-- ServerScriptService.Server.Services.CrashSite (parts under Workspace.World.CrashSite) and read by Meadow (the site circle that clears
-- props and regrasses the ground), Tutorial (the Moop's point) and World.CrashSiteSky (the ringed planet). All distances are studs;
-- x and z are world coordinates (+X is the player's right when facing -Z); heights come from the real ground, never from here.
-- Colours are plain hex strings. Angles are degrees. Nudge any value here; nothing is computed from the words.

local Flags = require(script.Parent.Flags)

local CrashSite = {
	WorldId = 1,
	DetailEnabled = true, -- false: small decorative parts (attribute Detail = true) are not built at all
	Seed = 18,

	-- The site circle: inside it Meadow skips the camp dressing and regrasses the plaza, paths and sand.
	Site = { x = -6, z = -4, radius = 62 },
	CoreRadius = 34, -- inside this smaller circle the low flora is skipped too (the lane must read at avatar eye height)
	GroundRadius = 46, -- ground recolour radius (around Site x, z)
	GroundMaxTop = 1.5, -- only caps this low (never cliffs) are recoloured
	-- Meadow's generated props removed anywhere in the site circle.
	OldWreckProp = "CrashShip", -- the generated scenery ship: removed everywhere in World 1 under the flag
	OldWreckLandmark = "CrashWreck", -- the landmark model beside the pad: not placed under the flag
	SkipProps = { "Fence", "Lantern", "CampBanner", "CampCrate", "CampFlag", "CampAwning", "Campfire", "Bush", "Signpost", "SightPost", "SignArmHigh", "SignArmMid", "SignArmLow", "Log" },
	-- ... and these only inside CoreRadius.
	CoreSkipProps = { "FlowerPatch", "Undergrowth", "UndergrowthGlow", "GlowFlower", "GlowFlowerViolet", "BroadLeaf", "JungleFern", "SpiralFern", "SpiralFernBig", "GiantClover", "GlowFern", "GlowBulb", "GlowcapSmall", "CyanCrystals", "MeadowRockB", "WildTree", "WildTreeB", "BloomBedViolet", "VineArch", "RuinArch", "PetalBloom", "PetalBloomViolet", "PetalBed", "PetalBedViolet", "VineArch19B", "RuinArch19B" },
	-- Circles where EVERY generated prop is removed (the tree and the tents stand here).
	ClearCircles = {
		{ x = -38, z = 10, radius = 16 },
		{ x = -30, z = -11, radius = 16 },
	},
	-- Ground kind swaps inside GroundRadius: kind -> { kind for even cells, kind for odd cells }.
	GroundRemap = {
		plaza = { "grass", "cloverGrass" },
		path = { "grass", "cloverGrass" },
		sand = { "grass", "cloverGrass" },
	},
	-- The camp deck and its curbs (low solids that do not walk) near the origin are skipped inside this radius.
	DeckClearRadius = 22,
	DeckClearMaxTop = 1,

	-- The player spawn (the pad under the avatar becomes invisible) and the tutorial Moop.
	Spawn = { x = -12, z = 16 },
	SpawnPadSize = 4,
	SpawnPadThickness = 0.2,
	MoopPoint = { x = -6, z = 3 },

	-- Flat painted ground (thin blocks and discs laid on the real surface; they never change heights).
	Ground = {
		Thickness = 0.14,
		Lift = 0.05,
		PathColor = "B8814F",
		PathEdgeColor = "A06A3E",
		PathMaterial = "Ground",
		-- polyline control points of the winding dirt path, from the spawn to the wreck ramp; the branch leads to the tents
		PathWidth = 4.6,
		PathPoints = { { -12, 22 }, { -12.5, 15 }, { -11.5, 9 }, { -10.5, 3 }, { -7.5, -3 }, { -3, -8 }, { 1, -11 }, { 2.5, -14 } },
		BranchWidth = 3.2,
		BranchPoints = { { -11.5, 9 }, { -16, 6 }, { -22, 0 }, { -25, -4 }, { -26, -8 } },
		-- the round patch of warm earth under Moop
		MoopPatchRadius = 3.6,
		MoopPatchColor = "A5703F",
		MoopPatchRingRadius = 4.9,
		MoopPatchRingColor = "B98552",
		-- the gouged scar the shuttle dug, trailing toward +X and -Z
		ScarColor = "6B452C",
		ScarEdgeColor = "7A5238",
		ScarWidth = 6.2,
		ScarPoints = { { 18, -22 }, { 23, -24 }, { 28, -26 }, { 33, -28 } },
		ScarClods = { { 22, -21, 1.4 }, { 26, -29, 1.8 }, { 31, -24, 1.2 }, { 29, -29.5, 1.1 }, { 21, -25, 1.0 }, { 25, -22.5, 0.9 }, { 32, -26.5, 1.0 } },
		ClodColor = "6A4630",
		Fragments = { { 24, -27.2, 20 }, { 30, -25, 70 }, { 20.5, -26, 120 }, { 27, -22.6, 35 }, { 32, -29, 160 }, { 28, -23.2, 90 } }, -- x, z, yaw
		FragmentSize = { 1.6, 0.14, 1.0 },
		FragmentColor = "F3E9D2",
	},

	-- The torn panel edge and cables on the ground at the wreck's +X side.
	TornPanel = { x = 21.5, z = -16.5, yaw = 20, tilt = 7, size = { 4.2, 0.35, 3.2 }, color = "F3E9D2", stripeColor = "5DAA3C", edgeColor = "C9BFA6" },
	Cables = {
		{ { 19, -14 }, { 22, -12.5 }, { 25, -13.5 }, { 28, -11.5 } },
		{ { 19.5, -17 }, { 23, -19.5 }, { 26, -18 }, { 29, -21 } },
		{ { 20, -20 }, { 22, -22.5 }, { 24.5, -22 } },
	},
	CableThickness = 0.28,
	CableColor = "2A2A2E",

	-- The Wreck Plate prop (a tilted cream slab with a broad green stripe propped on a grey rock) beside Moop.
	Plate = {
		x = -2.5, z = 2,
		size = { 6, 0.4, 4.5 }, tilt = 35, yaw = 0,
		color = "F3E9D2", stripeColor = "5DAA3C", stripeSize = { 5.4, 0.08, 1.4 }, boltColor = "3A3A40", boltSize = 0.5,
		rockColor = "A6A19A", rockColor2 = "8C8780", rockSize = { 5, 2.5, 2.4 }, rockZ = 0.0,
	},

	-- The great arching tree on the left. Control points are relative to the base (x, y, z); the base sits TreeSink below the ground.
	Tree = {
		x = -38, z = 10,
		sink = 1.2,
		baseWidth = 7, tipWidth = 2.4,
		segments = 12,
		trunkColors = { "65432C", "755036" },
		points = { { 0, -1, 0 }, { -1, 7, 1.5 }, { 1, 14, 0 }, { 6, 20, -2 }, { 12, 24, -3 }, { 18, 24, -3.5 }, { 22, 21, -3 } },
		limbPoints = { { 1, 13, 0 }, { 2, 17, -6 }, { 5, 20, -11 }, { 8, 21, -15 } },
		limbSegments = 6,
		limbBaseWidth = 3, limbTipWidth = 1.6,
		rootCount = 7, rootLength = 7, rootWidth = 2.6,
		leafColors = { "4E9E3C", "5FB04A", "2F9A84" },
		-- relative to the base: x, y, z, size
		leaves = {
			{ -1, 22, 2, 9 }, { 4, 25, 0, 10 }, { 10, 27, -2, 11 }, { 16, 27, -3, 10 }, { 21, 24, -3, 9 }, { 23, 20, -4, 7 },
			{ 8, 23, 2, 7 }, { 14, 23, 1, 7 }, { 2, 18, 4, 6 }, { 3, 22, -7, 7 }, { 6, 23, -12, 6 }, { -3, 14, 3, 5 },
			{ 12, 22, -8, 5 }, { 19, 22, 0, 5 },
		},
		-- hanging vines: top x, y, z (relative to the base), length, segment count
		vines = {
			{ 4, 22, 3, 9, 5 }, { 9, 23, 2, 11, 5 }, { 13, 23, 1.5, 7, 4 }, { 16, 23, 1, 12, 6 }, { 19, 22, 0, 8, 4 },
			{ 6, 21, 4, 6, 4 }, { 11, 22, 3.5, 6, 4 }, { 21, 20, -1, 7, 4 }, { 1, 21, 3, 8, 4 }, { 3, 20, -9, 8, 4 },
		},
		vineColor = "3F9A2E",
		leafBit = "6FCB3F",
		-- bellflowers: hang point (relative to the base), stem length, scale
		bells = {
			{ 9, 22.8, -3.5, 9, 0.8 },
			{ 12.5, 22.8, -4.5, 6.5, 0.65 },
			{ 15.5, 22.8, -4, 10.5, 0.9 },
		},
		bellColors = { "EE5A44", "FF8466" },
		bellStemColor = "5A7A30",
		bulbColor = "FFD84A",
		bulbLight = { color = "FFC25A", range = 12, brightness = 0.7 },
	},

	-- Ridge tents: centre, door faces the (faceX, faceZ) point. 10 wide, 12 deep, 9 to the ridge.
	TentSize = { 10, 12, 9 },
	TentFabric = { "F58A32", "EE7A24" },
	TentInner = "2A1D16",
	TentFrame = "6B4A2E",
	TentDoor = { 3.6, 5.6 },
	TentEmblem = { disc = "FFFFFF", ring = "F4F4F4", discRadius = 1.3, ringLength = 4.6, ringTilt = 22 },
	Tents = {
		{ x = -36, z = -7, faceX = -22, faceZ = 11 },
		{ x = -26, z = -15, faceX = -12, faceZ = 3 },
	},
	TentStakeDistance = 4.5,
	RopeColor = "CDB985",
	StakeColor = "5B4128",

	-- Pole with a hanging lantern between the tents, and the rope line to the tents' ridge fronts.
	Pole = { x = -27.6, z = -6.1, height = 7.5, width = 0.5, armLength = 1.8, color = "6B4A2E", lanternColor = "F7D774", lanternFrame = "3D3228", light = { color = "FFC25A", range = 16, brightness = 1.8 } },

	-- Expedition supplies: grey metal crates with orange clasps, and the computer table.
	CrateColor = "7D8794",
	CrateLid = "69727E",
	ClaspColor = "E8872A",
	Crates = {
		{ x = -31.5, z = 0.5, yaw = 30, size = { 3.8, 2.4, 2.8 } },
		{ x = -31.2, z = 0.6, yaw = 55, size = { 3.0, 1.9, 2.2 }, stack = true },
		{ x = -28.6, z = -1.4, yaw = 12, size = { 3.2, 2.0, 2.4 } },
		{ x = -22.5, z = -5.5, yaw = 70, size = { 2.8, 1.8, 2.0 } },
		{ x = -33, z = -2, yaw = 80, size = { 3.2, 2.2, 2.4 } },
	},
	Table = { x = -24.8, z = -8.2, yaw = 35, size = { 5, 0.4, 2.4 }, height = 3, color = "8A6238", legColor = "6B4A2E", monitorColor = "2B2F38", screenColor = "3AB5FF", keyboardColor = "4A4F58" },

	-- Boulders: x, z, size, yaw. Two intersecting-block greys.
	BoulderColors = { "A6A19A", "8C8780" },
	Boulders = {
		{ -17.5, -4, 2.6, 20 }, { 3.5, 7.5, 3.0, 50 }, { 7, 2.5, 2.2, 10 }, { -25, 23, 3.4, 75 }, { -31, 16, 2.8, 35 },
		{ 13, -37, 3.2, 60 }, { 28, 3, 3.2, 5 },
	},

	-- Flower clumps: x, z, colour index into FlowerColors (cube heads on thin stems).
	FlowerColors = { "F25FA8", "FFFFFF", "54A9FF", "FF7FC8", "B05CD6", "FFE066" },
	FlowerStem = "3F8F2E",
	FlowerCentre = "FFD84A",
	FlowerPerClump = 6,
	FlowerRadius = 1.7,
	Flowers = {
		{ -33, 14, 1 }, { -28, 11, 2 }, { -24, 19, 3 }, { 2, 9.5, 1 }, { 5.5, 4.5, 2 }, { 9, 7, 3 }, { 11, 1.5, 4 },
		{ -15, -1, 5 }, { -30, -16, 2 }, { -39, -3, 1 }, { -14, -7, 3 }, { 27, -6, 4 }, { 24, 10, 1 }, { 1, -37, 2 },
	},

	-- Broad-leaf plants: x, z, leaf count.
	PlantColors = { "4FB04A", "2E9A4E" },
	Plants = { { -22, 10, 5 }, { -21, 2, 5 }, { 5, 11, 5 }, { 9.5, 9, 5 }, { -30, 8, 5 }, { -16, 16.5, 5 } },
	PlantLeaf = { 0.7, 0.12, 4.6 },

	-- Simplified teal round-canopy trees on the rim: x, z, scale.
	TealColors = { "2BA6A0", "3CC4B0", "1F8A8C" },
	TealTrunk = "7A4B2A",
	TealTrees = { { -46, -24, 1.0 }, { 36, -38, 1.2 }, { 52, -14, 1.0 }, { -10, -50, 1.1 } },

	-- The big ringed planet in the sky (client piece World.CrashSiteSky).
	Sky = {
		Distance = 900,
		AzimuthDegrees = 30, -- from -Z toward +X
		ElevationDegrees = 35,
		Radius = 140,
		BodyColor = "E4ECFA",
		ShadeColor = "BDCBE6",
		RingColor = "F6F8FF",
		RingRadius = 300,
		RingThickness = 3,
		RingTiltDegrees = 22,
		RingRollDegrees = -14,
	},
}

-- Round 19C (Flags.Round19C, the recomposed first encounter): where the player stands, where Moop waits in its clover patch beyond the wreck's nose, where
-- the first Wreck Plate node should stand and where the decor plate prop moves to. Designed with Shared/CinematicMath.EncounterSolve on the camp's ship pad
-- (data/CrashArrival.Round19C.Encounter.Nominal; tests/EncounterLayout.spec.luau): at the hand-over the avatar, Moop, the wreck, the first plate and the HUD's
-- objective plate and Moop's prompt do not overlap on 16:9 or 568x320. With the flag on, the fields above (Spawn, MoopPoint, Plate x and z) read these.
-- `FirstPlate` is for Tutorial.PlatePoints[1]'s owner to adopt: the cinematic itself always lands the hull plate on the real nearest Wreck Plate node.
CrashSite.Round19C = {
	Spawn = { x = -8, z = 18 },
	MoopPoint = { x = -13.5, z = 5 }, -- open grass between the spawn and the wreck, left of the avatar (7-stud clearance scan in Studio; -22,0 sat against the supply crates)
	FirstPlate = { x = 22, z = -8 }, -- clear grass right of the wreck beside the impact scar (-28,-20 was inside Tent2); Tutorial.PlatePoints[1] reads it
	PlateProp = { x = 22, z = -36 },
	-- Moop noses out of clover: low clumps (offsets from MoopPoint; none within MinFromPoint of it, none taller than MaxHeight) of three-lobed leaves.
	Clover = {
		Offsets = { { 3, 1.5 }, { -2.5, 2.5 }, { 2.2, -2.8 }, { -3.2, -1.6 }, { 0.5, 3.6 } },
		MinFromPoint = 1.5,
		MaxHeight = 1.2,
		Leaf = { 0.62, 0.1, 0.5 }, -- one lobe
		LobeColors = { "5FB04A", "6FCB3F" },
		StemHeight = 0.5,
	},
}
if Flags.Round19B and Flags.Round19C then
	local layout = CrashSite.Round19C
	CrashSite.Spawn = layout.Spawn
	CrashSite.MoopPoint = layout.MoopPoint
	CrashSite.Plate.x = layout.PlateProp.x
	CrashSite.Plate.z = layout.PlateProp.z
end

return CrashSite

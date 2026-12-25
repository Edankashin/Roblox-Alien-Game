--!strict
-- Layout numbers for World 3, Neon Nexus (preview), the server builds under Workspace.World when the Workspace attribute WorldId
-- is 3 (world3.project.json). Same keys as Meadow.luau; data/Layouts.luau types all of them as one Layout shape. The ground is the
-- generated pilot district (data/WorldGen3, tools/blocky/worlds/world3.json): 200 by 200 studs with the camp deck at the origin and
-- the shrine slot at x 0, z 56 before the Data Spire. Everything the floor numbers below say is only the fallback camp and the
-- scatter bounds; the district draws no coloured biome patches (Regions is empty, so the whole place reads as the base biome until
-- the district biomes are drawn), no scatter (the generator places every prop) and no hero landmark meshes yet.
export type Region = {
	x: number,
	z: number,
	radius: number,
	floorColor: string,
	treeCount: number,
	rockCount: number,
	roofHeight: number?,
	roofColor: string?,
	wallCount: number?,
	wallColor: string?,
	coneCount: number?,
	coneRadius: number?,
	coneHeight: number?,
	coneColor: string?,
}

-- The Server Farm is a region for the biome lookup only (Shared/Biomes.At): the generated district never draws region patches, scatter or
-- walls (Services/Meadow returns before buildRegion), so these colours and counts are inert. Centre and size follow the generated Server
-- Farm cluster (tools/blocky/worlds/world3.json landmark ServerFarm at -66, 0). The Undercity (24, -44, r 14, floor -8) joined in R9 once it had
-- species (Nori, Benny, Otis, Atlas). Region circles must not overlap (tests/Layouts.spec).
local Regions: { [string]: Region } = {
	ServerFarm = { x = -66, z = 0, radius = 34, floorColor = "1B1F3B", treeCount = 0, rockCount = 0 },
	Undercity = { x = 24, z = -44, radius = 14, floorColor = "141830", treeCount = 0, rockCount = 0 },
}

return {
	WorldId = 3,
	BaseBiome = "Rooftops", -- everywhere outside a region (data/Worlds[3].biomes names it first); data/Spawns has its table
	Regions = Regions,
	RegionPatchThickness = 0.3,
	RegionRoofThickness = 1,
	RegionEdgeMargin = 6,
	RegionWallRadius = 4,
	-- the shrine slot just before the Data Spire: a dark metal ring with a violet glow
	Shrine = { x = 0, z = 56, radius = 6, stoneCount = 8, stoneHeight = 6, stoneColor = "3A4468", pedestalColor = "5C6C9C", glowColor = "FF2BD6", glowLight = { range = 30, brightness = 2 } },
	-- no imported meshes yet: every piece is the block-built placeholder
	Props = { tree = {}, rock = {}, cone = {}, shrineStone = "", pedestal = "", shrine = nil },
	Landmarks = {},
	Seed = 20261203, -- deterministic, so every server builds the same city
	FloorSize = 200, -- the pilot district's side (data/WorldGen3: 100 columns of 2 studs)
	FloorSizeR19 = nil, -- only World 1 has a larger Round 19A ground
	FloorThickness = 1,
	FloorColor = "1B1F3B", -- the street colour (data/WorldKit street)
	CampPadRadius = 12,
	CampPadThickness = 0.4,
	CampPadColor = "A9A4C4",
	SpawnPadSize = 6,
	SpawnPadThickness = 0.2,
	SpawnPadColor = "FFC83D",
	RockCount = 0,
	RockColor = "3A4468",
	RockSizeMin = 2,
	RockSizeMax = 6,
	TreeCount = 0,
	TrunkColor = "3A4468",
	TrunkRadius = 1.2,
	TrunkHeightMin = 6,
	TrunkHeightMax = 10,
	LeavesColor = "3FE6F5",
	LeavesRadiusMin = 3,
	LeavesRadiusMax = 5,
	ScatterMinFromCamp = 36,
	ScatterEdgeMargin = 15,
	NodeSeed = 20261204,
	NodeMinFromCamp = 40,
	NodeMaxFromCamp = 85,
	NodeMinSeparation = 8,
	NodeSize = 3,
	NodeHoverStuds = 0.5,
	NodeSpinSeconds = 8,
	NodeWaitingTransparency = 0.6,
	PlotCells = nil,
	PlotCellStuds = nil,
	PlotOffsetStuds = nil,
	PlotColor = nil,
	PlotThickness = nil,
	HangarCenterZ = nil,
	HangarSpacingStuds = nil,
	HangarScale = nil,
	HangarPadRadius = nil,
	HangarPadColor = nil,
	Kiosk = nil,
	KioskSize = nil,
	KioskColor = nil,
	KioskInteractDistance = nil,
	Mailbox = nil,
	MailboxSize = nil,
	MailboxColor = nil,
	MailboxInteractDistance = nil,
}

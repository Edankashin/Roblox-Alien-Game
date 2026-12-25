--!strict
-- Layout numbers for World 5, Pearlreef (preview), the server builds under Workspace.World when the Workspace attribute WorldId
-- is 5 (world5.project.json). Same keys as Meadow.luau; data/Layouts.luau types all of them as one Layout shape. The ground is the
-- generated pilot district (data/WorldGen5, tools/blocky/worlds/world5.json): 240 by 240 studs with the camp deck at the origin and
-- the shrine slot at x 0, z 44 on the sand between the camp and the Pearl Temple. Everything the floor numbers below say is only the fallback camp and the
-- scatter bounds; the district draws no coloured biome patches (Regions is empty, so the whole place reads as the base biome until
-- the district biomes are drawn), no scatter (the generator places every prop) and no hero landmark meshes yet. Tides, current tunnels and the reel catch are not built.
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

local Regions: { [string]: Region } = {}

return {
	WorldId = 5,
	BaseBiome = "Reef", -- everywhere (data/Worlds[5].biomes names it first); no spawn table exists for it yet, so nothing spawns
	Regions = Regions,
	RegionPatchThickness = 0.3,
	RegionRoofThickness = 1,
	RegionEdgeMargin = 6,
	RegionWallRadius = 4,
	-- the shrine slot on the sand north of the camp: pearl-pink shell stones round a pale pedestal, a cyan glow
	Shrine = { x = 0, z = 44, radius = 6, stoneCount = 8, stoneHeight = 5, stoneColor = "F2C6D8", pedestalColor = "F7E9F2", glowColor = "7FE8FF", glowLight = { range = 30, brightness = 2 } },
	-- no imported meshes yet: every piece is the block-built placeholder
	Props = { tree = {}, rock = {}, cone = {}, shrineStone = "", pedestal = "", shrine = nil },
	Landmarks = {},
	Seed = 20261205, -- deterministic, so every server builds the same reef
	FloorSize = 240, -- the pilot district's side (data/WorldGen5: 120 columns of 2 studs)
	FloorSizeR19 = nil, -- only World 1 has a larger Round 19A ground
	FloorThickness = 1,
	FloorColor = "EBDDB0", -- the reef sand colour (data/WorldKit reefSand)
	CampPadRadius = 12,
	CampPadThickness = 0.4,
	CampPadColor = "FFF4DC",
	SpawnPadSize = 6,
	SpawnPadThickness = 0.2,
	SpawnPadColor = "FFC83D",
	RockCount = 0,
	RockColor = "6D7FD0",
	RockSizeMin = 2,
	RockSizeMax = 6,
	TreeCount = 0,
	TrunkColor = "6D7FD0",
	TrunkRadius = 1.2,
	TrunkHeightMin = 6,
	TrunkHeightMax = 10,
	LeavesColor = "3FC4B8",
	LeavesRadiusMin = 3,
	LeavesRadiusMax = 5,
	ScatterMinFromCamp = 36,
	ScatterEdgeMargin = 15,
	NodeSeed = 20261206,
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

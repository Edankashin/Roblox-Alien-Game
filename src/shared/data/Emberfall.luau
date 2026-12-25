--!strict
-- Layout numbers for World 4, Emberfall (preview), the server builds under Workspace.World when the Workspace attribute WorldId
-- is 4 (world4.project.json). Same keys as Meadow.luau; data/Layouts.luau types all of them as one Layout shape. The ground is the
-- generated pilot district (data/WorldGen4, tools/blocky/worlds/world4.json): 240 by 240 studs with the camp deck at the origin and
-- the shrine slot at x 12, z 34 on the basalt between the camp and the volcano's lava pool. Everything the floor numbers below say is only the fallback camp and the
-- scatter bounds; the district draws no coloured biome patches (Regions is empty), no scatter (the generator places every prop) and no
-- hero landmark meshes yet. The heat meter, eruption platforms, ashfall and the overheating reset are not built.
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
	WorldId = 4,
	BaseBiome = "LavaFields", -- everywhere (data/Worlds[4].biomes names it first); no spawn table exists for it yet, so nothing spawns
	Regions = Regions,
	RegionPatchThickness = 0.3,
	RegionRoofThickness = 1,
	RegionEdgeMargin = 6,
	RegionWallRadius = 4,
	-- the shrine slot on the basalt north-east of the camp: dark stones round a pale pedestal, an ember glow
	Shrine = { x = 12, z = 34, radius = 6, stoneCount = 8, stoneHeight = 5, stoneColor = "3A3440", pedestalColor = "B0B4C8", glowColor = "FF8A33", glowLight = { range = 30, brightness = 2 } },
	-- no imported meshes yet: every piece is the block-built placeholder
	Props = { tree = {}, rock = {}, cone = {}, shrineStone = "", pedestal = "", shrine = nil },
	Landmarks = {},
	Seed = 20261204, -- deterministic, so every server builds the same world
	FloorSize = 240, -- the pilot district's side (data/WorldGen4: 120 columns of 2 studs)
	FloorSizeR19 = nil, -- only World 1 has a larger Round 19A ground
	FloorThickness = 1,
	FloorColor = "5C4448", -- the ground colour (data/WorldKit emberBasalt)
	CampPadRadius = 12,
	CampPadThickness = 0.4,
	CampPadColor = "B98E62",
	SpawnPadSize = 6,
	SpawnPadThickness = 0.2,
	SpawnPadColor = "FFC83D",
	RockCount = 0,
	RockColor = "3A3440",
	RockSizeMin = 2,
	RockSizeMax = 6,
	TreeCount = 0,
	TrunkColor = "241E2A",
	TrunkRadius = 1.2,
	TrunkHeightMin = 6,
	TrunkHeightMax = 10,
	LeavesColor = "FF7A1A",
	LeavesRadiusMin = 3,
	LeavesRadiusMax = 5,
	ScatterMinFromCamp = 36,
	ScatterEdgeMargin = 15,
	NodeSeed = 20262204,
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

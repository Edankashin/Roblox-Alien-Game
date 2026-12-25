--!strict
-- Layout numbers for World 7, The Eclipse (preview), the server builds under Workspace.World when the Workspace attribute WorldId
-- is 7 (world7.project.json). Same keys as Meadow.luau; data/Layouts.luau types all of them as one Layout shape. The ground is the
-- generated pilot district (data/WorldGen7, tools/blocky/worlds/world7.json): 240 by 240 studs with the camp deck at the origin and
-- the shrine slot at x 14, z 40 on the violet ground beside the road to the Eclipse Gate. Everything the floor numbers below say is only the fallback camp and the
-- scatter bounds; the district draws no coloured biome patches (Regions is empty), no scatter (the generator places every prop) and no
-- hero landmark meshes yet. The endgame logic, the Nyxling fight, the eclipse weather and the all-Warden gate are not built.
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
	WorldId = 7,
	BaseBiome = "Gate", -- everywhere (data/Worlds[7].biomes names it first); no spawn table exists for it yet, so nothing spawns
	Regions = Regions,
	RegionPatchThickness = 0.3,
	RegionRoofThickness = 1,
	RegionEdgeMargin = 6,
	RegionWallRadius = 4,
	-- the shrine slot on the violet ground beside the gate road: grey stones round an ivory pedestal, a soft violet glow
	Shrine = { x = 14, z = 40, radius = 6, stoneCount = 8, stoneHeight = 5, stoneColor = "9C98B2", pedestalColor = "E8E0D0", glowColor = "C890FF", glowLight = { range = 30, brightness = 2 } },
	-- no imported meshes yet: every piece is the block-built placeholder
	Props = { tree = {}, rock = {}, cone = {}, shrineStone = "", pedestal = "", shrine = nil },
	Landmarks = {},
	Seed = 20261207, -- deterministic, so every server builds the same world
	FloorSize = 240, -- the pilot district's side (data/WorldGen7: 120 columns of 2 studs)
	FloorSizeR19 = nil, -- only World 1 has a larger Round 19A ground
	FloorThickness = 1,
	FloorColor = "3A2E62", -- the ground colour (data/WorldKit voidGround)
	CampPadRadius = 12,
	CampPadThickness = 0.4,
	CampPadColor = "B8AECC",
	SpawnPadSize = 6,
	SpawnPadThickness = 0.2,
	SpawnPadColor = "F5C842",
	RockCount = 0,
	RockColor = "5A4E78",
	RockSizeMin = 2,
	RockSizeMax = 6,
	TreeCount = 0,
	TrunkColor = "5A4E78",
	TrunkRadius = 1.2,
	TrunkHeightMin = 6,
	TrunkHeightMax = 10,
	LeavesColor = "B060F0",
	LeavesRadiusMin = 3,
	LeavesRadiusMax = 5,
	ScatterMinFromCamp = 36,
	ScatterEdgeMargin = 15,
	NodeSeed = 20262207,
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

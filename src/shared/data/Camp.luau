--!strict
local Types = require(script.Parent.Parent.types.Types)
-- Placeholder layout of a player's camp around the pad at the origin: the ship (five module parts that
-- appear as each module completes) and the three stations with a row of worker slots beside each.
-- The client renders its own camp from these numbers; nothing here is replicated.
export type PlaceholderPart = { offset: Vector3, size: Vector3, color: string, shape: "Ball" | "Block" | "Cylinder" }
export type StationLayout = { offset: Vector3, size: Vector3, color: string, slotDirection: Vector3 }
export type StationLook = { variant: string, boxes: { Types.RecipeBox } }

local Modules: { [string]: PlaceholderPart } = {
	HullFrame = { offset = Vector3.new(0, 2, 0), size = Vector3.new(10, 4, 16), color = "C8CCD4", shape = "Block" },
	Thrusters = { offset = Vector3.new(0, 1.5, 9.5), size = Vector3.new(8, 3, 3), color = "FF8C42", shape = "Block" },
	LifePod = { offset = Vector3.new(0, 6.5, -2), size = Vector3.new(6, 5, 6), color = "68C9FE", shape = "Ball" },
	NavArray = { offset = Vector3.new(0, 10.5, -5), size = Vector3.new(3, 1, 1), color = "FFC83D", shape = "Cylinder" },
	EngineCore = { offset = Vector3.new(0, 2.5, 4.5), size = Vector3.new(4, 4, 4), color = "C026D3", shape = "Ball" },
	-- Worlds 2 and 3 (R8 coordinator, 2026-12-20): every world's five modules fill the same five slots, in data/Modules order (hull, thrusters,
	-- pod, array, engine). Without these rows CampRenderer skipped the module (no layout), so a World 2 or 3 repair showed nothing on the ship.
	-- Same offsets and sizes as World 1's slot; the colour is the world's.
	HeatShield = { offset = Vector3.new(0, 2, 0), size = Vector3.new(10, 4, 16), color = "DCEBF5", shape = "Block" },
	IceDrill = { offset = Vector3.new(0, 1.5, 9.5), size = Vector3.new(8, 3, 3), color = "7FD3F7", shape = "Block" },
	CryoPod = { offset = Vector3.new(0, 6.5, -2), size = Vector3.new(6, 5, 6), color = "A5F3FC", shape = "Ball" },
	BeaconArray = { offset = Vector3.new(0, 10.5, -5), size = Vector3.new(3, 1, 1), color = "F7F9FC", shape = "Cylinder" },
	FrostEngine = { offset = Vector3.new(0, 2.5, 4.5), size = Vector3.new(4, 4, 4), color = "60A5FA", shape = "Ball" },
	CircuitHull = { offset = Vector3.new(0, 2, 0), size = Vector3.new(10, 4, 16), color = "2B2F45", shape = "Block" },
	PlasmaThrusters = { offset = Vector3.new(0, 1.5, 9.5), size = Vector3.new(8, 3, 3), color = "FF4FD8", shape = "Block" },
	HoloPod = { offset = Vector3.new(0, 6.5, -2), size = Vector3.new(6, 5, 6), color = "3FE6F5", shape = "Ball" },
	LinkArray = { offset = Vector3.new(0, 10.5, -5), size = Vector3.new(3, 1, 1), color = "FFC83D", shape = "Cylinder" },
	CityGrid = { offset = Vector3.new(0, 4.3, 0), size = Vector3.new(11, 0.6, 17), color = "00E5FF", shape = "Block" }, -- R12: the deck-light ring over the hull (World 3 only, the sixth module)
	NexusEngine = { offset = Vector3.new(0, 2.5, 4.5), size = Vector3.new(4, 4, 4), color = "A855F7", shape = "Ball" },
}

local Stations: { [string]: StationLayout } = {
	-- Picnic Table: a low wide slab
	Gather = { offset = Vector3.new(-17, 0, 6), size = Vector3.new(6, 1.5, 3), color = "FFC83D", slotDirection = Vector3.new(0, 0, 1) },
	-- Treehouse Bench: a taller block
	Build = { offset = Vector3.new(17, 0, 6), size = Vector3.new(5, 2.5, 3), color = "8B5A2B", slotDirection = Vector3.new(0, 0, 1) },
	-- Glow Flower: a thin bright column
	Spark = { offset = Vector3.new(0, 0, 19), size = Vector3.new(2, 4, 2), color = "A855F7", slotDirection = Vector3.new(1, 0, 0) },
	-- Gadget Nook (World 3's Tinker job, R8): a workbench with a console, behind the Spark lamp on the camp's far side. Its slots run toward -X
	-- from x -8 at z 27, clear of the Gather row (x -17, z 9.5 to 21.5) and the Spark row (z 19).
	Tinker = { offset = Vector3.new(-8, 0, 27), size = Vector3.new(5, 2.5, 3), color = "3FE6F5", slotDirection = Vector3.new(-1, 0, 0) },
}

-- The Gadget Nook's placeholder look, built from parts by the camp renderer in place of an imported mesh (same recipe shape as
-- data/StationSkins, studs with feet at y = 0 and centred on the station). Temporary development look until a mesh exists.
local TinkerLook: StationLook = { variant = "Tinker", boxes = {
	{ size = { 5, 0.4, 3 }, at = { 0, 1.2, 0 }, color = "2A2F5C", material = "Metal" },
	{ size = { 0.5, 1.2, 2.6 }, at = { -2.2, 0.6, 0 }, color = "363B72", material = "Metal" },
	{ size = { 0.5, 1.2, 2.6 }, at = { 2.2, 0.6, 0 }, color = "363B72", material = "Metal" },
	{ size = { 3.4, 1.6, 0.3 }, at = { 0, 2.2, -1.2 }, color = "3FE6F5", material = "Neon", neon = true },
	{ size = { 3.8, 0.2, 0.2 }, at = { 0, 1.45, 1.4 }, color = "FF2BD6", material = "Neon", neon = true },
	{ size = { 0.6, 0.3, 0.6 }, at = { -1, 1.55, 0 }, color = "FFE600", material = "Neon", neon = true },
	{ size = { 0.6, 0.3, 0.6 }, at = { 1, 1.55, 0 }, color = "00E5FF", material = "Neon", neon = true },
} }

-- Imported camp meshes (Shared/Props names): the ship's hull stands on the landing slab and one model per
-- station job; the renderer uses the placeholder parts above wherever a name was never imported.
local Props: { ship: string, stations: { [string]: string } } = {
	ship = "ShipHull",
	stations = { Gather = "GatherStation", Build = "BuildStation", Spark = "SparkStation" },
}

return {
	ShipOffset = Vector3.new(0, 0, -20), -- from the camp pad centre; the spawn faces -Z so the ship is straight ahead
	PeddlerOffset = Vector3.new(-26, 0, -8), -- the merchant ship lands here, left of the camp (moved from the right, where the crash wreck stands at x 28, z -12)
	TutorialSpawnOffset = Vector3.new(-30, 0, 4), -- the tutorial's guaranteed aliens wait here, left of the camp, outside the spawn clearance
	PeddlerSize = Vector3.new(8, 3, 6),
	PeddlerColor = "FFC83D",
	ShipBaseSize = Vector3.new(12, 0.5, 20), -- a landing pad under the ship
	ShipBaseColor = "5B6472",
	GhostTransparency = 0.8, -- modules not yet built render as ghosts
	ActivePulseSeconds = 1.2, -- the module being built pulses between ghost and half-visible
	SnapPopScale = 1.3, -- a completed module pops in from this scale
	Modules = Modules,
	Stations = Stations,
	TinkerLook = TinkerLook, -- the Gadget Nook's parts (data/Tinker holds its production and Dot's introduction)
	Props = Props,
	SlotSpacing = 3, -- studs between worker slots beside a station
	SlotOffsetFromStation = 3.5, -- the slot row sits this far from the station centre
	WorkerScale = 0.7, -- workers render smaller than wild aliens
	WorkerBobStuds = 0.2,
	WorkerBobHz = 1.2,
	-- Round 18 (Flags.Round18): the wrecked shuttle on the pad and the first contribution (data/WreckShip, data/ExpeditionStations)
	ConsolePlateDistance = 7, -- Round 18 (O10): station and crew name plates show only this close, so the first view carries no floating text
	WreckBeaconLift = 8, -- studs: the "Your Ship" light column starts above the wreck's roof, not inside the hull
	PayoutHops = { First = 5, Every = 10, Cue = "ScrapCollect" }, -- a confirmed crew payout hops into the ship fund: each of the first First, then every Everyth
}

--!strict
-- ReplicatedStorage.Shared.data.CityAlive: the Neon Nexus "city comes alive" prototype (Round 9 directive section 7). As the player repairs the
-- ship and finishes objectives, selected city props wake up: street lamps, fans and a scrolling sign, then lit windows and a roof beacon.
-- Progress is read from what the profile already saves (World 3 modules finished, Field Notes steps done, whether the Gadget Nook has a crew)
-- plus the repairs this session announced (TinkerRepair); nothing new is saved. Each client lights only its own city (client-rendered under
-- Workspace.CityAliveLocal), so players at different progress share a server without conflict. Flags.CityAlive = false removes it all.
-- Nothing waits, nothing is sold, no permanent map change: only toggling lights, materials and animation on block props added here.
-- DEV ART: block-built placeholders until real art exists.
export type Point = { x: number, z: number }
export type Element = {
	id: string,
	kind: string, -- "Lamp" | "Fan" | "Scroll" | "Window" | "Beacon"
	wake: number, -- the stage that wakes it (it stays awake in every later stage)
	pos: Point,
	color: string, -- the lit colour (hex)
	row: number?, -- Window only: which row of the tower grid (1 = lowest)
}

local Score = {
	-- Points per unit of progress, each source capped so no single source reaches the top alone.
	PerModule = 2, -- a World 3 ship module finished (6 exist since the R12 "Light Up Neon Nexus" module, 12 points)
	GridModule = "CityGrid", -- R12: finishing this module (data/Modules) lights the whole city at once
	GridPoints = 8, -- the score it adds on top of its PerModule points: with the other four modules before it, 8 + 10 reaches the top stage (14)
	PerNote = 1, -- a World 3 Field Notes step done (5 exist)
	PerRepair = 1, -- a Tinker repair announced this session
	MaxRepairs = 3,
	CrewPoints = 1, -- the Gadget Nook has somebody seated (saved, so it survives a rejoin)
}

-- Stage s is reached once the score is at least Stages[s].minScore; stage 0 is the dark city.
local Stages = {
	{ id = "Streets", minScore = 2, note = "the district street lamps light" }, -- the first repair plus the crew, or a first module
	{ id = "Machines", minScore = 5, note = "fans spin, the scroll sign runs" },
	{ id = "Windows", minScore = 9, note = "half the tower windows light" },
	{ id = "Alive", minScore = 14, note = "every window and the roof beacon" },
}

local Lamp = { PoleHeight = 8, Brightness = 0.8, Range = 12, DarkColor = "2A2F5C" } -- R9 Studio check: 2.5 / 26 washed the neon street white
local Fan = { Radius = 3, SecondsPerHalfTurn = 0.9, Height = 3.5 }
local Scroll = { Size = { 9, 2.4, 0.4 }, Height = 6, CycleSeconds = 4, StudsPerCycle = 3 }
local Window = { Size = { 1.4, 1.8, 0.2 }, DarkColor = "1B1F3B", Columns = 4, Rows = 3, Pitch = { 2.2, 2.8 } }
local Tower = { Foot = { x = -60, z = -30 } :: Point, Size = { 10.5, 14, 6 }, Color = "363B72" }
local Beacon = { Brightness = 1.2, Range = 20 }

-- Tower windows: a 4 x 3 grid on the tower's front face (Window.Columns, Window.Rows, Window.Pitch); the lower six wake at stage 3, the rest at stage 4.
local Elements: { Element } = {
	{ id = "Lamp1", kind = "Lamp", wake = 1, pos = { x = -30, z = -26 }, color = "FFE9A8" },
	{ id = "Lamp2", kind = "Lamp", wake = 1, pos = { x = -20, z = -26 }, color = "FFE9A8" },
	{ id = "Lamp3", kind = "Lamp", wake = 1, pos = { x = -10, z = -26 }, color = "FFE9A8" },
	{ id = "Lamp4", kind = "Lamp", wake = 1, pos = { x = 0, z = -26 }, color = "FFE9A8" },
	{ id = "Fan1", kind = "Fan", wake = 2, pos = { x = -44, z = -30 }, color = "3FE6F5" },
	{ id = "Fan2", kind = "Fan", wake = 2, pos = { x = -38, z = -30 }, color = "3FE6F5" },
	{ id = "Scroll1", kind = "Scroll", wake = 2, pos = { x = -48, z = -22 }, color = "FF2BD6" },
	{ id = "Window1", kind = "Window", wake = 3, pos = { x = -63.3, z = -30 }, row = 1, color = "FFE600" },
	{ id = "Window2", kind = "Window", wake = 3, pos = { x = -61.1, z = -30 }, row = 1, color = "00E5FF" },
	{ id = "Window3", kind = "Window", wake = 3, pos = { x = -58.9, z = -30 }, row = 1, color = "FFE600" },
	{ id = "Window4", kind = "Window", wake = 3, pos = { x = -56.7, z = -30 }, row = 1, color = "00E5FF" },
	{ id = "Window5", kind = "Window", wake = 3, pos = { x = -63.3, z = -30 }, row = 2, color = "00E5FF" },
	{ id = "Window6", kind = "Window", wake = 3, pos = { x = -61.1, z = -30 }, row = 2, color = "FFE600" },
	{ id = "Window7", kind = "Window", wake = 4, pos = { x = -58.9, z = -30 }, row = 2, color = "00E5FF" },
	{ id = "Window8", kind = "Window", wake = 4, pos = { x = -56.7, z = -30 }, row = 2, color = "FFE600" },
	{ id = "Window9", kind = "Window", wake = 4, pos = { x = -63.3, z = -30 }, row = 3, color = "FFE600" },
	{ id = "Window10", kind = "Window", wake = 4, pos = { x = -61.1, z = -30 }, row = 3, color = "00E5FF" },
	{ id = "Window11", kind = "Window", wake = 4, pos = { x = -58.9, z = -30 }, row = 3, color = "FFE600" },
	{ id = "Window12", kind = "Window", wake = 4, pos = { x = -56.7, z = -30 }, row = 3, color = "00E5FF" },
	{ id = "Beacon1", kind = "Beacon", wake = 4, pos = { x = -60, z = -30 }, color = "FF2BD6" },
}

-- R13 restoration blackout (dev, owner wants the "Light Up Neon Nexus" milestone kept): the city's own neon (parts under Workspace.World Scatter and
-- Landmarks) is dim on arrival and comes back as World 3 modules finish; shared/CityAliveMath picks which parts, World/CityBlackout dims and restores
-- them. Client-only presentation read from the saved modules; no cost, save or server outcome changes.
-- To revert: set Blackout = false (the city is always lit, as in R12). A player who has launched from World 3 always sees it lit.
local BlackoutLook = {
	Emergency = 0.12, -- the share of neon parts (and lights) that never dim: stable by position, so the dark city stays navigable and pretty
	Shares = { -- the extra share of the dimmed neon each finished module restores; "CityGrid" restores everything left, so it is not listed
		-- Round 14, measured in Studio: at 0.10 each the first module lit no new part (416 of 2,218 before and after) and the second 59,
		-- because the nearest parts are already on the walking route. The first two steps now restore enough to be seen.
		CircuitHull = 0.24,
		PlasmaThrusters = 0.14,
		HoloPod = 0.12,
		LinkArray = 0.12,
		NexusEngine = 0.12,
	} :: { [string]: number },
	DistanceWeight = 0.5, -- 0 = restored parts are scattered by hash alone, 1 = strictly nearest the camp first
	MaxDistance = 140, -- studs from the camp (the origin) at which the distance rank saturates
	DimTint = "1A1D3A", -- a dimmed part is its own colour blended this far toward this
	DimBlend = 0.72,
	ModuleSweepSeconds = 1.2, -- a normal module's restore wave, outward from the camp
	GridSweepSeconds = 3.5, -- the Light Up Neon Nexus sweep
	MaxPerFrame = 40, -- parts switched per frame during a sweep (low-graphics friendly); no per-frame work otherwise
	Ambient = { Brightness = -0.07, Saturation = -0.2, Tint = "C8D0F0" }, -- a ColorCorrectionEffect at full blackout, eased to nothing as the city returns
	AmbientSeconds = 2.5,
	-- T-R14-NEON: a bright walking route. Neon parts and lights within Width/2 studs (flat distance) of any segment of these polylines never dim,
	-- so the arrival is navigable: ship pad and the camp loop to the three station rows and the Gadget Nook, then the road to the shrine slot at z 56.
	-- Points are (x, z) in world studs from data/Camp (ShipOffset 0,-20; Stations Gather -17,6, Build 17,6, Spark 0,19, Tinker -8,27) and data/NeonNexus (Shrine 0,56).
	Route = {
		Width = 16,
		Lines = {
			{ { x = 0, z = -20 }, { x = 0, z = 0 }, { x = 0, z = 19 }, { x = 0, z = 56 } }, -- ship, camp, Spark row, the shrine road
			{ { x = -17, z = 6 }, { x = 0, z = 6 }, { x = 17, z = 6 } }, -- Gather and Build
			{ { x = 0, z = 19 }, { x = -8, z = 27 } }, -- the Gadget Nook
		},
	},
	-- The toast when a module restores its share (keys in strings/en); the colour is a hex. CityGrid (the whole city) has its own line.
	Cues = {
		Color = "3FE6F5",
		Seconds = 4,
		Keys = {
			CircuitHull = "TOAST_CITY_CIRCUITHULL",
			PlasmaThrusters = "TOAST_CITY_PLASMATHRUSTERS",
			HoloPod = "TOAST_CITY_HOLOPOD",
			LinkArray = "TOAST_CITY_LINKARRAY",
			CityGrid = "TOAST_CITY_CITYGRID",
			NexusEngine = "TOAST_CITY_NEXUSENGINE",
		} :: { [string]: string },
	},
}

return {
	WorldId = 3,
	Blackout = true, -- dev switch: false = the neon city is always lit, as before R13
	BlackoutLook = BlackoutLook,
	Score = Score,
	Stages = Stages,
	Elements = Elements,
	Lamp = Lamp,
	Fan = Fan,
	Scroll = Scroll,
	Window = Window,
	Tower = Tower,
	Beacon = Beacon,
	DevStepAttribute = "DevBlackoutStep", -- Studio only: set on Workspace to 0..6 to force the step shown (the first N modules of the world finished); nil follows progress
	StudioAttribute = "CityAliveStage", -- Dev's /alive sets this Player attribute; the client forces that stage (Studio only; -1 or unset follows progress)
}

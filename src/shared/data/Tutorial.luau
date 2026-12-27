--!strict
-- The first eight minutes as data (docs/PRE_PRODUCTION.md 3.1, trimmed to the systems that exist).
-- The server advances tutorialStep when a step's trigger fires; the client shows the hint (strings key)
-- and a waypoint. A step with `spawn` keeps one reserved alien of that species near the camp for the
-- player until it is caught, so the trainee beats never depend on luck.
export type Trigger = {
	kind: "collect" | "catchSpecies" | "catchCount" | "moduleStarted" | "moduleComplete" | "biome",
	material: string?,
	species: string?,
	moduleId: string?,
	biome: string?,
	count: number?,
}
export type Step = {
	id: string,
	hint: string, -- strings key
	trigger: Trigger,
	waypoint: "node" | "spawn" | "wild" | "ship" | "biome" | "none", -- what the marker points at
	waypointTarget: string?, -- material id for node, biome name for biome
	spawn: { species: string }?,
	line19: string?, -- Round 19A: the console plate's instruction (strings key); with `why`, the cause-and-effect line under it
	why: string?,
}

export type Point = { x: number, z: number }

local Steps: { Step } = {
	-- Round 5 FTUE order: the catch first (the game's promise inside the first minute), then the plates, then the Hull Frame. The
	-- ids keep their meaning (T2 is still "Catch a Moop", which HudStages names); the order is the array's.
	{ id = "T2", hint = "TUT_2", line19 = "TUT_2_R19", why = "TUT_2_WHY", trigger = { kind = "catchSpecies", species = "Mossbop" }, waypoint = "spawn", spawn = { species = "Mossbop" } },
	{ id = "T1", hint = "TUT_1", line19 = "TUT_1_R19", why = "TUT_1_WHY", trigger = { kind = "collect", material = "WreckPlate", count = 3 }, waypoint = "node", waypointTarget = "WreckPlate" },
	{ id = "T3", hint = "TUT_3", line19 = "TUT_3_R19", why = "TUT_3_WHY", trigger = { kind = "moduleStarted", moduleId = "HullFrame" }, waypoint = "ship" },
	{ id = "T4", hint = "TUT_4", line19 = "TUT_4_R19", why = "TUT_4_WHY", trigger = { kind = "catchSpecies", species = "Puffpuff" }, waypoint = "spawn", spawn = { species = "Puffpuff" } },
	{ id = "T5", hint = "TUT_5", line19 = "TUT_5_R19", why = "TUT_5_WHY", trigger = { kind = "catchCount", count = 3 }, waypoint = "wild" },
	{ id = "T6", hint = "TUT_6", line19 = "TUT_6_R19", why = "TUT_6_WHY", trigger = { kind = "moduleComplete", moduleId = "HullFrame" }, waypoint = "ship" },
	{ id = "T7", hint = "TUT_7", line19 = "TUT_7_R19", why = "TUT_7_WHY", trigger = { kind = "biome", biome = "Forest" }, waypoint = "biome", waypointTarget = "Forest" },
}

-- The tutorial is this world's script (its nodes, trainees and biomes are World 1's); a profile whose
-- current world is any other is past the tutorial and is marked done.
local World = 1

-- Where the trainee and the first plates wait, from the camp pad centre (the origin), on open flat ground inside the camp's keep-clear
-- circle (world1.json keepClear 0,0,38) so no flora hides them. The spawn faces -Z with the ship pad straight ahead (z -10 to -30):
-- the trainee stands ahead-left about 21 studs off, in the first view; the plates ring the pad's far side, 34 to 36 studs out.
-- Materials places the world's first WreckPlate nodes at PlatePoints, in order, before it scatters the rest (see the round 5 report).
-- Round 16 (first impressions): it stood at (-13, -17) on green grass between a lantern, a banner and the camp flag, and a small green
-- Moop was lost there. It now waits on the open tan plaza 11 studs ahead-right of the spawn, clear of every prop, with the wrecked
-- ship behind it: green on tan, beside the avatar (never behind it), and the ship it "wants to help" with in the same view.
local TraineeOffset: Point = { x = 8, z = -8 } -- plain numbers, so the headless runner can load this table
local PlatePoints: { Point } = { { x = -24, z = -26 }, { x = -8, z = -35 }, { x = 12, z = -34 } }
do -- Round 19C: the first plate lies right of the wreck beside the impact scar, where the cinematic's thrown plate lands (data/CrashSite Round19C.FirstPlate)
	local Flags = require(script.Parent.Flags)
	if Flags.Round19B and Flags.Round19C then
		PlatePoints[1] = { x = 22, z = -8 }
	end
end

-- The five-minute script (docs/vault/01-game-design/Growth-Playbook.md section 6, decision 18): the first
-- Welcome Week gift lands as the payoff of the first finished module, and the server-wide events that would
-- pull a new player off the loop (the Peddler's landing banner, the Meteor Shower chip and banner) stay
-- quiet on the client until the tutorial is done. All presentation: the server's events and timers run as ever.
local Script = {
	GiftPopAfterStep = "T6", -- once this step completes, the Gifts screen opens if the day-1 gift is unclaimed
	GiftPopWaitSeconds = 8, -- how long to wait for the module-complete camera pan and any open panel before giving up on the pop
	GiftPopPollSeconds = 0.25, -- how often that wait re-checks
	HoldEventBannersWhileActive = true, -- Peddler arrival banner, shower countdown chip and shower banner wait for the tutorial to end
	-- The loud steps (playtest 1, 2026-11-05: "unclear what to do or where to go", "put arrows pointing where to go"; Decide-Now 55):
	-- through this step the goal card is bigger with bigger words (data/Hud Goal.Loud), the world marker is bigger (data/Hud
	-- Waypoint.LoudScale), and the objective reads as an instruction. From the next step the quiet HUD of the Clean pass. "T3" is
	-- Decide-Now 55 a; the last step's id is b; "" is c (never loud).
	LoudUntilStep = "T3",
}

-- The quiet HUD grows with the player (docs/vault/05-ui-design/Clean-UI-Pass.md, "The first five minutes"): an element shows once the
-- named step is complete ("T0": from the first frame), and a finished tutorial shows all of them at once. Shared/HudStages is the rule;
-- UI/Hud and UI/Compass apply it. Open question for Ethan, default as written: the Shop and the Starter Pack wait for the first catch
-- ("T2" is "Catch a Moop"); set Shop to "T0" to show them from the first frame, nothing else changes.
local HudStages = {
	Shop = "T2", -- the Shop and the gold Starter Pack beside it
	Aliens = "T2", -- the Aliens button under the Shop (Decide-Now 54a, 2026-11-14): there is an alien to look at after the first catch
	Menu = "T2",
	ShipBar = "T3", -- the ship bar slides in once the Hull Frame is paid
	PlaceChip = "T4",
	EventChip = "T7",
	Landmarks = "T7", -- the compass's cave, shrine and vent diamonds
	Radar = "T7", -- the radar column (Radar Mk1 from the Explorer Pack included): the spec names no earlier stage, so it waits for the end of the tutorial
}

return { Steps = Steps, World = World, TraineeOffset = TraineeOffset, PlatePoints = PlatePoints, Script = Script, HudStages = HudStages }

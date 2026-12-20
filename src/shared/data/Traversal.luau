--!strict
-- Every number of the rooftop verb (Services/Traversal, client World/TraversalFx) and the rules a world's traversal block must respect.
-- WHERE things stand is data/Traversal<N> (generated from tools/blocky/worlds/world<N>.json); how they behave is here, so worlds 4 to 7
-- reuse the service with their own generated file. Numbers marked PROVISIONAL wait for a Play session.
local Types = require(script.Parent.Parent.types.TraversalTypes)

-- the world's real constants the generator and the specs check against (read by tools/blocky/traversal_gen.py: keep `Key = number`)
local Limits = {
	Gravity = 196.2, -- Workspace.Gravity default; a vent's arc is solved with it
	MaxVentHorizontal = 55, -- studs/s sideways a vent may need; MoveGuard is told to allow the flight
	MaxVentSeconds = 3.2, -- longest airtime of a vent
	MaxZipStuds = 140, -- longest cable
	MapHalf = 100, -- the district is 200 by 200 studs
}

local Traversal = {
	Limits = Limits,
	Vent = {
		TriggerRadius = 3, -- flat studs from the pad centre that fire it
		TriggerHeight = 4, -- studs above the pad surface a player may be and still fire it (a jump over it does not)
		ScanSeconds = 0.1,
		CooldownSeconds = 1.5, -- per player, so a rider is not re-fired by the landing pad next door
		AllowSlackSeconds = 1.5, -- MoveGuard.Allow(flight + this): lag and the landing run
		PadDiameter = 6,
		PadHeight = 0.5,
		PadColor = "3FE6F5",
		LandingColor = "FF2BD6",
		LandingDiameter = 4,
		ArrowColor = "FFFFFF",
	},
	Zip = {
		SpeedStudsPerSecond = 50, -- PROVISIONAL: a 120 stud cable takes 2.4 s
		PromptDistance = 9, -- ProximityPrompt reach at the start post; the server checks ReachStuds on the request
		ReachStuds = 12,
		CooldownSeconds = 3,
		PostColor = "3A4468",
		CableColor = "3FE6F5",
		CableThickness = 0.25,
		HandleColor = "FFC83D",
	},
	-- Jet Boost (Gear JetBoost, Field Notes step 2 of World 3): a short vertical burst on a cooldown, server-judged like a vent
	JetBoost = {
		Gear = "JetBoost",
		RiseStuds = 24, -- PROVISIONAL: apex above the take-off point
		CooldownSeconds = 6,
		AllowSeconds = 2.5,
		-- The client's trigger: a jump press while airborne (a double jump), so the phone's jump button, Space and a gamepad's
		-- A all work with no new button. AirborneSeconds: time off the ground before a press counts (the take-off's own press
		-- repeats for a moment). ToastSeconds: the shortest gap between two "recharging" toasts.
		AirborneSeconds = 0.2,
		ToastSeconds = 2,
	},
	Arcade = {
		GrateColor = "FF2BD6", -- dim magenta grate in the Undercity floor
		DuctColor = "3A4468",
		DuctTrim = "3FE6F5",
		PlatformSize = 8,
		DropAllowSeconds = 3,
		RoomColor = "1B1F3B",
		RoomNeon = "FF2BD6",
		CabinetColor = "7A3BFF",
		CabinetCount = 3,
		ExitDiameter = 4,
		ReenterCooldownSeconds = 2,
	},
	Fall = {
		CheckSeconds = 0.5, -- how often the kill plane is checked
		AllowSeconds = 3, -- MoveGuard.Allow for the respawn move
	},
	Hidden = {
		Attribute = "FoundArcade", -- Player attribute set (and the hook fired) the first time the arcade room is reached this session
	},
}

function Traversal.ForWorld(worldId: number): Types.TraversalWorld?
	if worldId == 3 then
		return require(script.Parent.Traversal3)
	end
	return nil -- worlds 4 to 7 add their generated Traversal<N> and one line here
end

return Traversal

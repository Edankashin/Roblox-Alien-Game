--!strict
-- ReplicatedStorage.Shared.data.Tinker: World 3's Tinker job and Dot's introduction (R8 lane A). Every number of both lives here.
--
-- What the Tinker job is (decided 2026-12-20, GAME_DESIGN names the job and station only): the Gadget Nook is a fourth station that works exactly
-- like the other three, so it pays Scrap (Economy.stationRate), speeds the assembly of the modules whose job is "Tinker" (data/Modules: the Link
-- Array) and grows its workers (workedSeconds). On top of that it has a work CYCLE: every Cycle.Seconds of the station's summed work speed
-- (Economy.stationSpeed, so a faster crew finishes a cycle sooner) the server announces one finished repair (Services/Tinker through
-- Shared/TinkerMath.Advance); the client plays the worker repairing a circuit and the Signs row lights up. Companions.PerkByJob.Tinker (radar
-- range) stays as designed: a Tinker companion lengthens the radar once the Radar lane reads it. The cycle pays nothing itself: it is the world's
-- visible proof that the Tinker is really working, never a source of Scrap, materials or progress.
--
-- Dot's introduction (Services/Tinker, World/TinkerRenderer): a traffic light near the arrival camp blinks out of rhythm; when the player
-- walks within Intro.TriggerRadius the server spawns Dot as a wild alien reserved for that player (so only they can catch it; Catching gives a
-- reserved non-Warden spawn the wide trainee zones) at Intro.CatchSpot after Intro.HopSeconds, while the client draws Dot hopping down from the
-- light. Caught, Dot seats itself at the Gadget Nook (Economy seats a newcomer at its first open job), and the first real cycle lights the signs.
-- DEV ART: the light, the signs and Dot's hop are block-built placeholders until real art exists.
export type Point = { x: number, z: number }

local Intro = {
	Species = "Dot",
	TrafficLight = { x = -17, z = -14 } :: Point, -- the arrival plaza's west side, in view from the camp spawn
	TriggerRadius = 18, -- studs, flat: the player is "near" inside this
	CatchSpot = { x = -12, z = -10 } :: Point, -- the safe catching spot Dot hops down to, open ground beside the ship pad
	HopSeconds = 1.1, -- the hop from the light to the spot; the wild Dot appears when it ends
	HopHeight = 5, -- studs the hop arcs above the straight line
	PollSeconds = 0.5, -- how often the server steps every player: the Gadget Nook's cycle and where each player stands
	RetrySeconds = 20, -- after a Dot that left uncaught, the intro may trigger again no sooner than this
	LightHeight = 9, -- the pole's height; the lenses stack at its top
	-- the lenses blink out of rhythm: seconds each lens stays lit then dark, repeated per lens (red, amber, green), unequal on purpose
	Blink = { { on = 0.6, off = 0.9 }, { on = 0.35, off = 1.4 }, { on = 0.8, off = 0.5 } },
	LensColors = { "FF4D4D", "FFC83D", "4DFF88" },
}

-- The row of signs the repair lights: along the camp's far side behind the Gadget Nook, one after another.
local Signs = {
	Count = 5,
	First = { x = -26, z = 34 } :: Point, -- the first sign's foot
	Step = { x = 5, z = 0 } :: Point, -- from one sign to the next
	PoleHeight = 4,
	PanelSize = { 3.4, 1.8, 0.3 }, -- width, height, depth of a sign panel
	DarkColor = "2A2F5C",
	LitColors = { "00E5FF", "FF2BD6", "FFE600", "4DFF88", "FF8C42" }, -- one per sign, lit in order
	StepSeconds = 0.25, -- between one sign lighting and the next
	LitSeconds = 12, -- they stay lit this long after the last one, then go dark until the next repair
}

-- The repair play at the worker's slot: a ring of sparks.
local Repair = {
	SparkCount = 8,
	SparkSeconds = 0.7,
	SparkRise = 4, -- studs the sparks drift up
	SparkColor = "3FE6F5",
	RingSeconds = 0.6,
	RingRadius = 5,
	RingColor = "FFE600",
}

return {
	WorldId = 3,
	Job = "Tinker",
	-- One finished repair per this many seconds of the station's summed work speed (a lone Common at speed 1: every Cycle.Seconds).
	Cycle = { Seconds = 40, MaxPerStep = 1, StepMaxSeconds = 5 }, -- StepMaxSeconds caps one poll's dt, so a stalled server never fires a burst
	-- A new station copies the slots of the Gather station (its slot count and bought bonus), so a player who already grew the camp meets a Gadget
	-- Nook of the same size; before any growth it starts with Config.StationStartSlots.
	StationCopiesFrom = "Gather",
	Intro = Intro,
	Signs = Signs,
	Repair = Repair,
}
